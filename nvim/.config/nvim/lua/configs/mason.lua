return {
  -- options.lua already puts Mason's bin folder on PATH
  PATH = 'skip',
  -- Each distrobox gets its own folder
  install_root_dir = vim.fn.stdpath 'data'
    .. (vim.env.CONTAINER_ID and ('/mason-' .. vim.env.CONTAINER_ID) or '/mason'),
  ui = {
    icons = {
      package_pending = ' ',
      package_installed = ' ',
      package_uninstalled = ' ',
    },
  },
  max_concurrent_installers = 10,
}
