require('mason-conform').setup {
  -- List of formatters to ignore during install
  ignore_install = vim.env.CONTAINER_ID and { 'goimports', 'gofumpt', 'golines' } or {},
}
