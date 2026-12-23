-- Same layout as the old NvChad statusline:
-- mode, file, git, macro | LSP progress | diagnostics, LSP, cursor, cwd
local function macro()
  local register = vim.fn.reg_recording()
  return register == '' and '' or '󰑋 Rec @' .. register
end

local progress = ''
vim.api.nvim_create_autocmd('LspProgress', {
  group = vim.api.nvim_create_augroup('LualineLspProgress', { clear = true }),
  callback = function(ev)
    local value = ev.data.params.value
    if type(value) ~= 'table' then return end
    if value.kind == 'end' then
      progress = ''
    else
      local percent = value.percentage and value.percentage .. '%% ' or ''
      progress = percent .. ((value.title or '') .. ' ' .. (value.message or '')):gsub('%%', '%%%%')
    end
    require('lualine').refresh { place = { 'statusline' } }
  end,
})

require('lualine').setup {
  options = {
    theme = 'rose-pine',
    globalstatus = true,
    component_separators = '',
    section_separators = '',
    disabled_filetypes = { statusline = { 'ministarter' } },
  },
  sections = {
    lualine_a = { 'mode' },
    lualine_b = {
      { 'filetype', icon_only = true, padding = { left = 1, right = 0 } },
      { 'filename', padding = { left = 0, right = 1 } },
    },
    lualine_c = {
      'branch',
      'diff',
      { macro, color = 'DiagnosticError' },
      '%=',
      { function() return progress end },
    },
    lualine_x = { 'diagnostics' },
    lualine_y = { { 'lsp_status', icon = '', symbols = { done = '', separator = ' ' } } },
    lualine_z = {
      'location',
      { function() return '󰉋 ' .. vim.fn.fnamemodify(vim.fn.getcwd(), ':t') end },
    },
  },
}
