-- List of servers to ignore during install
-- (rustaceanvim starts rust_analyzer itself)
local ignore_install = { 'rust_analyzer', 'neocmake' }

-- Skip gopls inside distrobox and anywhere else without Go. Opening a Go file errors if gopls is
-- enabled but the go command is missing
local has_go = vim.fn.executable 'go' == 1
if vim.env.CONTAINER_ID or not has_go then table.insert(ignore_install, 'gopls') end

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
  'tombi',
}

-- Drop ignored servers from the list
for i = #all_servers, 1, -1 do
  if table_contains(ignore_install, all_servers[i]) then table.remove(all_servers, i) end
end

-- Never enable these, even if Mason has them installed. typescript-tools, tsc and eslint_d already
-- do their job, and tombi replaces taplo, so everything would show up twice
local exclude_enable = { 'ts_ls', 'vtsls', 'tsgo', 'eslint', 'taplo' }
if not has_go then table.insert(exclude_enable, 'gopls') end

require('mason-lspconfig').setup {
  ensure_installed = all_servers,
  automatic_installation = false,
  automatic_enable = { exclude = exclude_enable },
}
