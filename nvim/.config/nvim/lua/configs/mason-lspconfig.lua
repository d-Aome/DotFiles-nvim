-- List of servers to ignore during install
-- (rustaceanvim starts rust_analyzer itself)
local ignore_install = { 'rust_analyzer', 'neocmake' }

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
  'bacon_ls',
  'arduino_language_server',
  'yamlls',
}

-- Drop ignored servers from the list
for i = #all_servers, 1, -1 do
  if table_contains(ignore_install, all_servers[i]) then table.remove(all_servers, i) end
end

require('mason-lspconfig').setup {
  ensure_installed = all_servers,
  automatic_installation = false,
}
