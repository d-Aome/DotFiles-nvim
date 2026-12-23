-- Spell check is on in these filetypes and off everywhere else.
-- <leader>tw turns it on or off for the current file.
local M = {}

M.filetypes = { 'markdown', 'text', 'gitcommit' }

local function is_enabled(buf)
  local choice = vim.b[buf].fastspell
  if choice ~= nil then return choice end
  return vim.tbl_contains(M.filetypes, vim.bo[buf].filetype)
end

-- Only check the lines that are on screen
local function check()
  if is_enabled(0) then require('fastspell').sendSpellCheckRequest(vim.fn.line 'w0' - 1, vim.fn.line 'w$') end
end

M.setup = function()
  require('fastspell').setup {}
  vim.api.nvim_create_autocmd({ 'TextChanged', 'TextChangedI', 'BufEnter', 'WinScrolled' }, { callback = check })
  check()
end

M.toggle = function()
  require('pack').load 'fastspell.nvim'
  local buf = vim.api.nvim_get_current_buf()
  local enabled = not is_enabled(buf)
  vim.b[buf].fastspell = enabled
  -- Also hides the marks that are already there
  vim.diagnostic.enable(enabled, { bufnr = buf, ns_id = vim.api.nvim_create_namespace 'fastspell' })
  check()
  vim.notify('Spell check ' .. (enabled and 'on' or 'off'))
end

return M
