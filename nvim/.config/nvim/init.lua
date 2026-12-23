vim.g.mapleader = ' '

-- Make tools installed with cargo available, even when Neovim isn't started from a shell
local cargo_bin = vim.fn.expand '~/.cargo/bin'
if vim.fn.isdirectory(cargo_bin) == 1 and not string.find(vim.env.PATH, cargo_bin, 1, true) then
  vim.env.PATH = cargo_bin .. ':' .. vim.env.PATH
end

-- Built-in plugins that are never used (oil.nvim replaces netrw)
for _, name in ipairs {
  '2html_plugin',
  'gzip',
  'matchit',
  'netrw',
  'netrwPlugin',
  'nvim_dir_plugin',
  'remote_plugins',
  'spellfile_plugin',
  'tar',
  'tarPlugin',
  'tutor_mode_plugin',
  'zip',
  'zipPlugin',
} do
  vim.g['loaded_' .. name] = 1
end

require 'options'
require 'autocmds'
require('pack').setup(require 'plugins')

vim.schedule(function() require 'mappings' end)
-- #vim: et:ts=4:sw=4
