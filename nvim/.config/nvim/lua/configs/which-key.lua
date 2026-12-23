local M = {}

M.opts = {
  -- This registers the group names so the menu shows "+Find", "+Git", etc.
  spec = {
    { '<leader>c', group = 'Code / LSP' },
    { '<leader>f', group = 'Find (Telescope)' },
    { '<leader>g', group = 'Git' },
    { '<leader>n', group = 'Notifications / Neogen' },
    { '<leader>t', group = 'Toggle / Themes' },
    { '<leader>w', group = 'Window / WhichKey' },
    { '<leader>x', group = 'Diagnostics (Trouble)' },
  },
}

M.setup = function()
  require('which-key').setup(M.opts)

  -- Fix <C-o> in insert mode. which-key reads the keys after it (gUiw, zz, ...) and then types them
  -- again, but by then Neovim is back in insert mode and they end up as text. Send <C-o> again first.
  local state = require 'which-key.state'
  local execute = state.execute
  state.execute = function(s, key, node)
    -- niI, niR and niV: one normal mode command, started from insert or replace mode
    local after_ctrl_o = vim.api.nvim_get_mode().mode:find '^ni' ~= nil
    local result = execute(s, key, node)
    if after_ctrl_o and not (node and node.action) then
      -- 'i' puts this in front of the keys that which-key just queued, 'n' skips the <C-o> mapping
      vim.api.nvim_feedkeys(vim.keycode '<C-o>', 'nit', false)
    end
    return result
  end
end

return M
