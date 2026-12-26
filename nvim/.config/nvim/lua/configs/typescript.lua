-- JavaScript and TypeScript language servers, picked by the TypeScript version of the project:
--
--   7 and newer      tsc, the language server built into TypeScript itself (tsc --lsp)
--   6 and older      typescript-tools, which needs the tsserver.js that TypeScript 7 dropped
--
-- prettier formats (configs/conform.lua) and eslint_d lints (configs/lint.lua), so both servers
-- leave that to them
local M = {}

-- ========================================== --
-- Version check
-- ========================================== --
-- Where a project keeps TypeScript
local packages = {
  'node_modules/@typescript/native', -- 7 installed next to 6: "@typescript/native": "npm:typescript@7"
  'node_modules/typescript',
  '.yarn/sdks/typescript',
}

local function package_major(dir)
  local ok, json = pcall(function() return vim.json.decode(vim.fn.readblob(dir .. '/package.json')) end)
  local version = ok and vim.version.parse(json.version or '')
  return version and version.major
end

-- Only used outside projects that have TypeScript installed. Runs once, tsc can be slow to start
local global_major
local function get_global_major()
  if global_major == nil then
    global_major = false
    if vim.fn.executable 'tsc' == 1 then
      local result = vim.system({ 'tsc', '--version' }, { text = true, timeout = 5000 }):wait()
      local version = result.code == 0 and vim.version.parse(result.stdout or '')
      global_major = version and version.major or false
    end
  end
  return global_major
end

-- Returns the tsc command to run for a buffer, or nil if it belongs to typescript-tools.
-- The nearest TypeScript wins, so packages of a monorepo can use different versions
local function native_tsc(bufnr)
  for dir in vim.fs.parents(vim.api.nvim_buf_get_name(bufnr)) do
    for _, name in ipairs(packages) do
      local package = vim.fs.joinpath(dir, name)
      local major = package_major(package)
      if major then return major >= 7 and package .. '/bin/tsc' or nil end
    end
  end
  local major = get_global_major()
  return major and major >= 7 and 'tsc' or nil
end

-- ========================================== --
-- Shared by both servers
-- ========================================== --
local eslint_configs = { '.eslintrc', '.eslintrc.js', '.eslintrc.cjs', '.eslintrc.json', '.eslintrc.yml' }
for _, ext in ipairs { 'js', 'mjs', 'cjs', 'ts', 'mts', 'cts' } do
  table.insert(eslint_configs, 'eslint.config.' .. ext)
end

-- Unused variable, all imports unused, unused type, all destructured variables unused
local unused_codes = { [6133] = true, [6192] = true, [6196] = true, [6198] = true }

-- ESLint reports unused code too, so don't show it twice in projects that use ESLint
local function drop_unused(uri, diagnostics)
  if not vim.fs.root(vim.uri_to_fname(uri), eslint_configs) then return diagnostics end
  return vim.tbl_filter(function(d) return not unused_codes[d.code] end, diagnostics)
end

local function on_attach(client)
  client.server_capabilities.documentFormattingProvider = false
  client.server_capabilities.documentRangeFormattingProvider = false
end

-- ========================================== --
-- TypeScript 6 and older (typescript-tools)
-- ========================================== --
M.tools = {
  on_attach = on_attach,
  -- Not calling on_dir means the server doesn't start for this buffer
  root_dir = function(bufnr, on_dir)
    if not native_tsc(bufnr) then on_dir(require('typescript-tools.utils').get_root_dir(bufnr)) end
  end,
  handlers = {
    ['textDocument/publishDiagnostics'] = function(err, result, ctx)
      if result then result.diagnostics = drop_unused(result.uri, result.diagnostics) end
      vim.lsp.diagnostic.on_publish_diagnostics(err, result, ctx)
    end,
  },
}

-- ========================================== --
-- TypeScript 7 and newer (tsc)
-- ========================================== --
local root_markers = { 'package-lock.json', 'yarn.lock', 'pnpm-lock.yaml', 'bun.lockb', 'bun.lock' }
local commands = {} -- project root -> tsc command

M.native = {
  on_attach = on_attach,
  -- One server per repo: tsc finds the tsconfig.json of each package by itself
  root_dir = function(bufnr, on_dir)
    local tsc = native_tsc(bufnr)
    if not tsc then return end
    local root = vim.fs.root(bufnr, { root_markers, '.git' }) or vim.fn.getcwd()
    commands[root] = tsc
    on_dir(root)
  end,
  cmd = function(dispatchers, config)
    return vim.lsp.rpc.start({ commands[config.root_dir] or 'tsc', '--lsp', '--stdio' }, dispatchers)
  end,
  handlers = {
    -- tsc waits to be asked for diagnostics instead of publishing them
    ['textDocument/diagnostic'] = function(err, result, ctx)
      if result and result.items then result.items = drop_unused(ctx.params.textDocument.uri, result.items) end
      vim.lsp.diagnostic.on_diagnostic(err, result, ctx)
    end,
  },
}

return M
