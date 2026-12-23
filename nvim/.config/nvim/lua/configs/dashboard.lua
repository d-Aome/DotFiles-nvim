-- Start screen, shown when Neovim opens without a file
local M = {}

M.init = function()
  vim.api.nvim_create_autocmd('VimEnter', {
    once = true,
    callback = function()
      local empty = vim.fn.argc() == 0
        and vim.api.nvim_buf_get_name(0) == ''
        and vim.api.nvim_buf_line_count(0) == 1
        and vim.api.nvim_buf_get_lines(0, 0, 1, false)[1] == ''
      if empty then M.open() end
    end,
  })
  vim.api.nvim_create_user_command('Dashboard', function() M.open() end, { desc = 'Open the start screen' })
end

M.open = function()
  local starter = require 'mini.starter'
  local function telescope(picker)
    return function() require('telescope.builtin')[picker]() end
  end
  starter.setup {
    autoopen = false,
    evaluate_single = true,
    header = 'Neovim',
    items = {
      { name = 'Find file', action = telescope 'find_files', section = 'Actions' },
      { name = 'Recent files', action = telescope 'oldfiles', section = 'Actions' },
      { name = 'Grep word', action = telescope 'live_grep', section = 'Actions' },
      { name = 'Themes', action = telescope 'colorscheme', section = 'Actions' },
      { name = 'Keymaps', action = telescope 'keymaps', section = 'Actions' },
      { name = 'Quit', action = 'qa', section = 'Actions' },
    },
    footer = '',
    content_hooks = { starter.gen_hook.adding_bullet(), starter.gen_hook.aligning('center', 'center') },
  }
  starter.open()
end

return M
