-- local lspconfig = package.loaded["lspconfig"] -- pre nvim 0.11
local lspconfig = require 'nvchad.configs.lspconfig' -- nvim 0.11

-- List of servers to ignore during install
local ignore_install = { 'rust_analyzer', 'asm_lsp', 'racket_langserver', 'glsl_analyzer' }

-- Helper function to find if value is in table.
local function table_contains(table, value)
  for _, v in ipairs(table) do
    if v == value then return true end
  end
  return false
end

-- Build a list of lsp servers to install minus the ignored list.
local all_servers = {
  'clangd',
  'lua_ls',
  'gopls',
  'neocmake',
  'html',
  'cssls',
  'basedpyright',
  'ruff',
  'bashls',
  'vue_ls',
  'jdtls',
}

for _, s in ipairs(lspconfig.servers) do
  if not table_contains(ignore_install, s) then table.insert(all_servers, s) end
end

require('mason-lspconfig').setup {
  install_root_dir = vim.fn.stdpath 'data'
    .. (vim.env.CONTAINER_ID and ('/mason-' .. vim.env.CONTAINER_ID) or '/mason'),
  ensure_installed = all_servers,
  automatic_installation = false,
}
