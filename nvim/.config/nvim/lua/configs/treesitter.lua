local M = {}

M.ensure_installed = {
  -- Base & Shell
  'bash',
  'make',
  'cmake',
  'toml',
  'yaml',
  'printf',
  'diff',

  -- C / C++ / Rust
  'c',
  'cpp',
  'rust',

  -- Go
  'go',
  'gomod',
  'gosum',
  'gotmpl',
  'gowork',

  -- Web & Docs
  'html',
  'markdown',
  'markdown_inline',
  'query',
  'javascript',
  'tsx',
  'typescript',

  -- Neovim / Lua
  'lua',
  'luadoc',
  'vim',
  'vimdoc',

  -- others
  'python',
  'regex',
  'java',
}

-- Runs after nvim-treesitter is installed or updated
M.build = function(kind)
  local treesitter = require 'nvim-treesitter'
  if kind ~= 'install' then
    treesitter.update()
    return
  end
  -- Also rebuild parsers from an earlier setup, their queries still link to its folder
  local languages = vim.list_extend(treesitter.get_installed 'parsers', M.ensure_installed)
  treesitter.install(vim.list.unique(languages), { force = true })
end

return M
