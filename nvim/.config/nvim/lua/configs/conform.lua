local prettier_filetypes = {
  'javascript',
  'json',
  'javascriptreact',
  'typescript',
  'typescriptreact',
  'yaml',
  'markdown',
  'vue',
  'css',
  'html',
  'jsonc',
  'graphql',
}

-- Build the formatters_by_ft table cleanly
local formatters_by_ft_table = {
  lua = { 'stylua' },
  python = { 'ruff_format' },
  c = { 'clang_format' },
  cpp = { 'clang_format' },
  go = { 'goimports', 'gofumpt', 'golines' },
  sh = { 'shfmt' },
  make = { 'mbake' },
  cmake = { 'cmakefmt' },
}

-- Safely merge the prettier filetypes into formatters_by_ft
for _, ft in ipairs(prettier_filetypes) do
  formatters_by_ft_table[ft] = { 'prettier' }
end

local options = {
  formatters_by_ft = formatters_by_ft_table,
  formatters = {
    mbake = {
      command = 'mbake',
      args = { 'format', '--stdin' },
    },
    cmakefmt = {
      command = 'cmakefmt',
      args = { '-', '--stdin-path', '$FILENAME' },
    },
    ['clang_format'] = {
      prepend_args = {
        '--style={ \
                IndentWidth: 4, \
                UseTab: Never, \
                ColumnLimit: 120, \
                AccessModifierOffset: 0,\
                IndentAccessModifiers: true, \
                ContinuationIndentWidth: 4, \
                PackConstructorInitializers: Never, \
                SortIncludes: false, \
                AlignArrayOfStructures: Left, \
                KeepEmptyLinesAtTheStartOfBlocks: true, \
                AlignAfterOpenBracket: BlockIndent, \
                Cpp11BracedListStyle: false, \
                BinPackArguments: true, \
                BinPackParameters: true, \
                DerivePointerAlignment: false,\
                AllowShortFunctionsOnASingleLine: None,\
                AllowShortIfStatementsOnASingleLine: AllIfsAndElse, \
                PointerAlignment: Right }',
      },
    },
    ['stylua'] = {
      prepend_args = {
        '--line-endings',
        'Unix',
        '--quote-style',
        'ForceSingle',
      },
    },
    ['prettier'] = {
      prepend_args = {
        '--single-quote',
        '--jsx-single-quote',
        '--trailing-comma',
        'all',
        '--print-width',
        '120',
        -- A project's .prettierrc wins over the options above, so ESLint and prettier agree
        '--config-precedence',
        'prefer-file',
      },
    },
    ['golines'] = {
      prepend_args = { '--max-len=100' },
    },
  },

  format_on_save = {
    timeout_ms = 500,
    lsp_format = 'never',
  },
}

require('conform').setup(options)
