vim.g.base46_cache = vim.fn.stdpath 'data' .. '/base46/'
vim.g.mapleader = ' '

-- bootstrap lazy and all plugins
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  local repo = 'https://github.com/folke/lazy.nvim.git'
  vim.fn.system {
    'git',
    'clone',
    '--filter=blob:none',
    repo,
    '--branch=stable',
    lazypath,
  }
end

local cargo_bin = vim.fn.expand '~/.cargo/bin'

if vim.fn.isdirectory(cargo_bin) == 1 and not string.find(vim.env.PATH, cargo_bin, 1, true) then
  vim.env.PATH = cargo_bin .. ':' .. vim.env.PATH
end

vim.opt.rtp:prepend(lazypath)
vim.opt.exrc = true

local lazy_config = require 'configs.lazy'
-- load plugins
require('lazy').setup({
  {
    'NvChad/NvChad',
    lazy = false,
    branch = 'v2.5',
    import = 'nvchad.plugins',
  },

  { import = 'plugins' },
}, lazy_config)

dofile(vim.g.base46_cache .. 'defaults')
dofile(vim.g.base46_cache .. 'statusline')
require 'options'
require 'autocmds'
-- require 'load_test_lsp'

vim.schedule(function() require 'mappings' end)
-- #vim: et:ts=4:sw=4
-- load theme
