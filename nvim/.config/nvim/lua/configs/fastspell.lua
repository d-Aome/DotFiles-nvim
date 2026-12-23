local fastspell = require 'fastspell'
fastspell.setup {}

-- Only check the lines that are on screen
vim.api.nvim_create_autocmd({ 'TextChanged', 'TextChangedI', 'BufEnter', 'WinScrolled' }, {
  callback = function() fastspell.sendSpellCheckRequest(vim.fn.line 'w0' - 1, vim.fn.line 'w$') end,
})
