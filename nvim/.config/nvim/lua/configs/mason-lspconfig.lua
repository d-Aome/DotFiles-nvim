-- local lspconfig = package.loaded["lspconfig"] -- pre nvim 0.11
local lspconfig = require 'nvchad.configs.lspconfig' -- nvim 0.11

-- List of servers to ignore during install
local ignore_install = { 'rust_analyzer', 'asm_lsp', 'racket_langserver', 'glsl_analyzer', 'neocmake' }

-- Skip Go tooling inside distrobox (no Go toolchain there)
if vim.env.CONTAINER_ID then table.insert(ignore_install, 'gopls') end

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
  'html',
  'cssls',
  'basedpyright',
  'ruff',
  'bashls',
  'vue_ls',
  'jdtls',
  'bacon_ls',
}

for _, s in ipairs(lspconfig.servers) do
  if not table_contains(ignore_install, s) and not table_contains(all_servers, s) then table.insert(all_servers, s) end
end

-- Also drop ignored servers from the hardcoded list above
for i = #all_servers, 1, -1 do
  if table_contains(ignore_install, all_servers[i]) then table.remove(all_servers, i) end
end

require('mason-lspconfig').setup {
  ensure_installed = all_servers,
  automatic_installation = false,
}
