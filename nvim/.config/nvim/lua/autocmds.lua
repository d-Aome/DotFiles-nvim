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

-- Clear the command line a few seconds after running a : command, so the old command or
-- message doesn't stay there. :messages still has the messages
local clear_after_ms = 5000
local clear_timer = assert(vim.uv.new_timer())

autocmd('CmdlineLeave', {
  group = augroup('clear_cmdline', { clear = true }),
  pattern = ':',
  callback = function()
    -- Restarts the countdown if it is already running
    clear_timer:start(
      clear_after_ms,
      0,
      vim.schedule_wrap(function()
        -- Leave it alone while typing a command or answering a prompt
        if vim.api.nvim_get_mode().mode:find '^[cr]' then return end
        vim.api.nvim_echo({ { '' } }, false, {})
      end)
    )
  end,
})
