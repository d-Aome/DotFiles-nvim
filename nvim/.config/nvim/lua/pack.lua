-- Lazy loading on top of Neovim's built-in vim.pack / :packadd.
--
-- vim.pack installs and updates plugins (:packupdate, :packdel) but does not lazy load them.
-- This file registers every plugin without loading it, then runs :packadd when one of these fires:
--
--   lazy = false     at startup
--   event = ...      an autocmd event. 'VeryLazy' means right after the UI is up
--   ft = ...         a filetype
--   cmd = ...        a command, e.g. :Neogit
--   require 'x'      any require() of a module the plugin provides
--
-- Other fields of a plugin spec:
--   [1]              'owner/repo' or a full URL
--   name             folder name, defaults to the repo name
--   version          branch, tag, commit or vim.version.range()
--   dependencies     loaded first
--   opts, main       runs require(main).setup(opts). opts may be a function
--   config           function run after loading, instead of opts
--   init             function run at startup, before loading
--   build            shell command (list) or function(path, kind), run after install and update
local M = {}

---@type table<string, table>
M.plugins = {}
local order = {}

local function list(x)
  if x == nil then return {} end
  return type(x) == 'table' and x or { x }
end

-- ========================================================================== --
--                                  REGISTER                                  --
-- ========================================================================== --
local function register(spec)
  if type(spec) == 'string' then spec = { spec } end
  local src = spec[1]
  local name = spec.name or src:match '([^/]+)$'

  local plugin = M.plugins[name]
  if not plugin then
    plugin = { name = name, src = src:match '^https?://' and src or 'https://github.com/' .. src, deps = {} }
    M.plugins[name] = plugin
    order[#order + 1] = name
  end

  for _, dep in ipairs(list(spec.dependencies)) do
    table.insert(plugin.deps, register(dep))
  end
  for key, value in pairs(spec) do
    if key ~= 1 and key ~= 'dependencies' then plugin[key] = value end
  end
  return name
end

-- ========================================================================== --
--                                    LOAD                                    --
-- ========================================================================== --
function M.load(name)
  local plugin = M.plugins[name]
  if not plugin or plugin.loaded or not plugin.path then return end
  plugin.loaded = true

  for _, dep in ipairs(plugin.deps) do
    M.load(dep)
  end

  -- During startup Neovim sources plugin/ files itself, so only extend the runtimepath (:packadd!)
  local started = vim.v.vim_did_init == 1
  vim.cmd.packadd { name, bang = not started, magic = { file = false } }
  if started then
    -- :packadd skips after/plugin
    for _, file in ipairs(vim.fn.glob(plugin.path .. '/after/plugin/**/*.{vim,lua}', false, true)) do
      vim.cmd.source { file, magic = { file = false } }
    end
  end

  local ok, err = pcall(function()
    if plugin.config then
      plugin.config()
    elseif plugin.opts then
      local opts = type(plugin.opts) == 'function' and plugin.opts() or plugin.opts
      require(plugin.main or (name:gsub('%.nvim$', ''))).setup(opts)
    end
  end)
  if not ok then vim.notify(('Failed to set up %s:\n%s'):format(name, err), vim.log.levels.ERROR) end
end

-- ========================================================================== --
--                                  TRIGGERS                                  --
-- ========================================================================== --
local function autocmd_ids(event)
  local ids = {}
  for _, au in ipairs(vim.api.nvim_get_autocmds { event = event }) do
    if au.id then ids[au.id] = true end
  end
  return ids
end

-- A plugin loaded by an event registers its own autocmds too late to see that event.
-- Run just the new ones, so existing autocmds never fire twice.
local function replay(ev, before)
  local seen = {}
  for _, au in ipairs(vim.api.nvim_get_autocmds { event = ev.event }) do
    if au.id and not before[au.id] and au.group and not seen[au.group] then
      seen[au.group] = true
      if vim.api.nvim_buf_is_valid(ev.buf) then
        -- nvim_exec_autocmds takes either a buffer or a pattern; FileType matches on the buffer's filetype
        vim.api.nvim_exec_autocmds(ev.event, { buffer = ev.buf, group = au.group, data = ev.data, modeline = false })
      end
    end
  end
end

local function on_event(plugin)
  local events = vim.tbl_filter(function(e) return e ~= 'VeryLazy' end, list(plugin.event))
  if #events > 0 then
    vim.api.nvim_create_autocmd(events, {
      once = true,
      callback = function(ev)
        if plugin.loaded then return end
        local before = autocmd_ids(ev.event)
        M.load(plugin.name)
        replay(ev, before)
      end,
    })
  end
end

local function on_ft(plugin)
  local id
  id = vim.api.nvim_create_autocmd('FileType', {
    pattern = list(plugin.ft),
    callback = function(ev)
      vim.api.nvim_del_autocmd(id)
      if plugin.loaded then return end
      local before = autocmd_ids 'FileType'
      M.load(plugin.name)
      -- Neovim has already sourced ftplugin/ for this buffer, so catch up for the new plugin
      for _, file in ipairs(vim.fn.glob(('%s/ftplugin/%s.{vim,lua}'):format(plugin.path, ev.match), false, true)) do
        vim.api.nvim_buf_call(ev.buf, function() vim.cmd.source { file, magic = { file = false } } end)
      end
      replay(ev, before)
    end,
  })
end

local function on_cmd(plugin)
  for _, cmd in ipairs(list(plugin.cmd)) do
    local function load()
      -- Remove every placeholder first: the plugin defines the real commands
      for _, c in ipairs(list(plugin.cmd)) do
        pcall(vim.api.nvim_del_user_command, c)
      end
      M.load(plugin.name)
    end
    vim.api.nvim_create_user_command(cmd, function(ev)
      load()
      vim.cmd {
        cmd = cmd,
        args = ev.fargs,
        bang = ev.bang,
        mods = ev.smods,
        range = ev.range == 1 and { ev.line1 } or ev.range == 2 and { ev.line1, ev.line2 } or nil,
      }
    end, {
      nargs = '*',
      bang = true,
      range = true,
      complete = function(_, line)
        load()
        return vim.fn.getcompletion(line, 'cmdline')
      end,
    })
  end
end

-- Lets any config or keymap simply require() a plugin: it is loaded on first use
local function on_require()
  table.insert(package.loaders, function(mod)
    local path = mod:gsub('%.', '/')
    for _, name in ipairs(order) do
      local plugin = M.plugins[name]
      if not plugin.loaded and plugin.path then
        for _, file in ipairs { path .. '.lua', path .. '/init.lua' } do
          file = ('%s/lua/%s'):format(plugin.path, file)
          if vim.uv.fs_stat(file) then
            M.load(name)
            -- Its config may have required the module already
            local loaded = package.loaded[mod]
            if loaded ~= nil then
              return function() return loaded end
            end
            return assert(loadfile(file))
          end
        end
      end
    end
  end)
end

-- ========================================================================== --
--                                    BUILD                                   --
-- ========================================================================== --
local function on_build()
  vim.api.nvim_create_autocmd('PackChanged', {
    callback = function(ev)
      local name, kind, path = ev.data.spec.name, ev.data.kind, ev.data.path
      local plugin = M.plugins[name]
      if kind == 'delete' or not plugin or not plugin.build then return end

      if type(plugin.build) == 'function' then
        -- Wait until startup is done, the plugin may not be registered yet
        vim.schedule(function() plugin.build(path, kind) end)
        return
      end
      local result = vim.system(plugin.build, { cwd = path, text = true }):wait()
      if result.code ~= 0 then
        vim.notify(('Build failed for %s:\n%s'):format(name, result.stderr), vim.log.levels.ERROR)
      end
    end,
  })
end

-- ========================================================================== --
--                                    SETUP                                   --
-- ========================================================================== --
function M.setup(specs)
  for _, spec in ipairs(specs) do
    register(spec)
  end

  on_build()

  local packs = {}
  for _, name in ipairs(order) do
    local plugin = M.plugins[name]
    packs[#packs + 1] = { src = plugin.src, name = name, version = plugin.version }
  end
  -- A custom load function means vim.pack only installs, and leaves :packadd to us
  local ok, err = pcall(vim.pack.add, packs, {
    confirm = false,
    load = function(data) M.plugins[data.spec.name].path = data.path end,
  })
  if not ok then vim.notify(err, vim.log.levels.ERROR) end

  on_require()

  local very_lazy = {}
  for _, name in ipairs(order) do
    local plugin = M.plugins[name]
    if plugin.path then
      if plugin.init then plugin.init() end
      if plugin.event then on_event(plugin) end
      if plugin.ft then on_ft(plugin) end
      if plugin.cmd then on_cmd(plugin) end
      if vim.tbl_contains(list(plugin.event), 'VeryLazy') then very_lazy[#very_lazy + 1] = name end
    end
  end

  for _, name in ipairs(order) do
    if M.plugins[name].lazy == false then M.load(name) end
  end

  vim.api.nvim_create_autocmd('UIEnter', {
    once = true,
    callback = vim.schedule_wrap(function()
      for _, name in ipairs(very_lazy) do
        M.load(name)
      end
    end),
  })

  -- :PackStatus shows what is loaded, to check that lazy loading works
  vim.api.nvim_create_user_command('PackStatus', function()
    local loaded, waiting = {}, {}
    for _, name in ipairs(order) do
      table.insert(M.plugins[name].loaded and loaded or waiting, name)
    end
    print(
      ('Loaded (%d): %s\n\nNot loaded (%d): %s'):format(
        #loaded,
        table.concat(loaded, ', '),
        #waiting,
        table.concat(waiting, ', ')
      )
    )
  end, { desc = 'Show loaded and waiting plugins' })
end

return M
