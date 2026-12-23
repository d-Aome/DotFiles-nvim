local autocmd = vim.api.nvim_create_autocmd

vim.api.nvim_create_autocmd('FileType', {
  pattern = '*',
  callback = function() pcall(vim.treesitter.start) end,
})

vim.api.nvim_create_user_command(
  'TSInstallAll',
  function() require('nvim-treesitter').install(require('configs.treesitter').ensure_installed) end,
  { desc = 'Install all Treesitter parsers from configs/treesitter.lua' }
)

vim.api.nvim_create_autocmd({ 'RecordingEnter', 'RecordingLeave' }, {
  -- Redraw the statusline immediately. Scheduled because reg_recording() is still set in RecordingLeave
  callback = vim.schedule_wrap(function()
    if package.loaded.lualine then require('lualine').refresh { place = { 'statusline' } } end
  end),
})

vim.cmd.cnoreabbrev 'OS OverseerShell'
-- Only apply to specific filetypes or your own code files
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'c', 'cpp', 'rust', 'go', 'python', 'lua', 'javascript', 'typescript' },
  callback = function() vim.opt_local.formatoptions:remove { 'c', 'o' } end,
})

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)

    -- Check if the client supports inlay hints
    if client and client.server_capabilities.inlayHintProvider then
      -- Enable the hints for this specific buffer
      vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
      vim.api.nvim_set_hl(0, 'LspInlayHint', { fg = '#b5b0a3' })
    end
  end,
})

vim.opt.number = true
vim.opt.relativenumber = true

local augroup = vim.api.nvim_create_augroup

augroup('numbertoggle', { clear = true })

autocmd({ 'BufEnter', 'FocusGained', 'InsertLeave', 'CmdlineLeave' }, {
  group = 'numbertoggle',
  callback = function()
    if vim.opt.nu:get() then vim.opt.relativenumber = true end
  end,
})

autocmd({ 'BufLeave', 'FocusLost', 'InsertEnter', 'CmdlineEnter' }, {
  group = 'numbertoggle',
  callback = function()
    if vim.opt.nu:get() then vim.opt.relativenumber = false end
  end,
})

vim.api.nvim_create_user_command('VMan', function(opts) vim.cmd('vert Man ' .. opts.args) end, {
  nargs = '*',
  complete = function(arg_lead, cmd_line) return require('man').man_complete(arg_lead, cmd_line) end,
})

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'make',
  callback = function()
    vim.opt_local.expandtab = false -- insert real <Tab> characters
    vim.opt_local.tabstop = 4 -- how wide a tab looks
    vim.opt_local.shiftwidth = 0 -- 0 = follow tabstop for >> and <<
    vim.opt_local.softtabstop = 0 -- 0 = don't mix spaces in when you press <Tab>
  end,
})

-- Keep the command line blank after running a : command: remove the command right away,
-- and anything it printed (like "written" or an error) after a few seconds. :messages still has them
local clear_after_ms = 3000
local clear_timer = assert(vim.uv.new_timer())

local function clear_cmdline()
  if vim.api.nvim_get_mode().mode:find '^[cr]' then return end -- typing a command or answering a prompt
  vim.api.nvim_echo({ { '' } }, false, {})
end

autocmd('CmdlineLeave', {
  group = augroup('clear_cmdline', { clear = true }),
  pattern = ':',
  callback = function()
    local command = ':' .. vim.fn.getcmdline()
    vim.schedule(function()
      -- The command itself is still on screen only if it didn't print anything
      local row = vim.o.lines - vim.o.cmdheight + 1
      local shown = ''
      for col = 1, math.min(#command, vim.o.columns) do
        shown = shown .. vim.fn.screenstring(row, col)
      end
      if shown == command:sub(1, #shown) then clear_cmdline() end
    end)
    clear_timer:start(clear_after_ms, 0, vim.schedule_wrap(clear_cmdline))
  end,
})
