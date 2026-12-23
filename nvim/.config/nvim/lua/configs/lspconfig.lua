local on_attach = require('nvchad.configs.lspconfig').on_attach
local on_init = function(_, _bufnr) end
local capabilities = require('nvchad.configs.lspconfig').capabilities
-- local lspconfig = require("lspconfig") -- pre nvim 0.11
local lspconfig = require 'nvchad.configs.lspconfig' -- nvim 0.11

capabilities = require('blink.cmp').get_lsp_capabilities(capabilities)

capabilities.textDocument.completion.completionItem = {
  documentationFormat = { 'markdown', 'plaintext' },
  snippetSupport = true,
  preselectSupport = true,
  insertReplaceSupport = true,
  labelDetailsSupport = true,
  deprecatedSupport = true,
  commitCharactersSupport = true,
  tagSupport = { valueSet = { 1 } },
  resolveSupport = {
    properties = {
      'documentation',
      'detail',
      'additionalTextEdits',
    },
  },
}

-- list of all servers configured.
lspconfig.servers = {
  'lua_ls',
  'neocmake',
  'clangd',
  'vue_ls',
  'asm_lsp',
  'racket_langserver',
  'arduino_language_server',
  'yamlls',
  'basedpyright',
  'ruff',
  'bacon_ls',
}

-- list of servers configured with default config.
local default_servers = {
  'html',
  'cssls',
  'gopls',
  'bashls',
  'zls',
  'glsl_analyzer',
  'taplo',
}

-- lsps with default config
for _, lsp in ipairs(default_servers) do
  -- lspconfig[lsp].setup({ -- pre nvim 0.11
  vim.lsp.config(lsp, { -- nvim 0.11
    on_attach = on_attach,
    on_init = on_init,
    capabilities = capabilities,
  })
end

-- C/C++
vim.lsp.config('clangd', { -- nvim 0.11
  on_attach = function(client, bufnr)
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
    on_attach(client, bufnr)
  end,
  cmd = {
    'clangd',
    '--clang-tidy',
  },
  on_init = on_init,
  capabilities = capabilities,
})

-- Golang
-- vim.lsp.config('gopls', { -- nvim 0.11
--   on_attach = function(client, bufnr)
--     client.server_capabilities.documentFormattingProvider = false
--     client.server_capabilities.documentRangeFormattingProvider = false
--     on_attach(client, bufnr)
--   end,
--   on_init = on_init,
--   capabilities = capabilities,
--   cmd = { 'gopls' },
--   filetypes = { 'go', 'gomod', 'gowork' },
--   -- root_dir = lspconfig.util.root_pattern("go.work", "go.mod", ".git"), -- pre nvim 0.11
--   root_dir = require('lspconfig.util').root_pattern('go.work', 'go.mod', '.git'), -- nvim 0.11
--   settings = {
--     gopls = {
--       analyses = {
--         unusedparams = true,
--       },
--       completeUnimported = true,
--       usePlaceholders = true,
--       staticcheck = true,
--     },
--   },
-- })

-- lspconfig.lua_ls.setup({ -- pre nvim 0.11
vim.lsp.config('lua_ls', { -- nvim 0.11
  on_attach = on_attach,
  on_init = on_init,
  capabilities = capabilities,

  settings = {
    Lua = {
      workspace = {
        library = {
          vim.fn.expand '$VIMRUNTIME/lua',
          vim.fn.expand '$VIMRUNTIME/lua/vim/lsp',
          vim.fn.stdpath 'data' .. '/lazy/ui/nvchad_types',
          vim.fn.stdpath 'data' .. '/lazy/lazy.nvim/lua/lazy',
          '${3rd}/love2d/library',
        },
        maxPreload = 100000,
        preloadFileSize = 10000,
      },
    },
  },
})
-- asm lsp
vim.lsp.config('asm_lsp', {
  filetypes = { 'asm', 's', 'S' },
  root_markers = { '.git' },
})
-- Neocmake with formatting enabled

vim.lsp.config('neocmake', {
  on_attach = on_attach,
  on_init = on_init,
  capabilities = capabilities,

  init_options = {
    format = { enable = false },
    lint = { enable = true },
    scan_cmake_in_package = false,
    semantic_token = false,
  },
})

vim.lsp.config('basedpyright', {
  settings = {
    basedpyright = {
      disableOrganizeImports = true,
      analysis = {
        typeCheckingMode = 'standard',
        diagnosticSeverityOverrides = {
          reportUnusedImports = 'none',
          reportUnusedVariable = 'none',
          reportUndefinedVariable = 'none',
        },
      },
    },
  },
  on_attach = on_attach,
  init_options = {
    markupKindPrefered = 'markdown',
  },
  capabilities = capabilities,
})

vim.lsp.config('ruff', {
  on_attach = function(client, bufnr)
    client.server_capabilities.hoverProvider = false
    on_attach(client, bufnr)
  end,
})

vim.lsp.config('bacon_ls', {
  init_options = {
    cargo = { updateOnInsert = true },
  },
  on_attach = on_attach,
  on_init = on_init,
  capabilities = capabilities,
  settings = {
    bacon_ls = {
      backend = 'bacon',
      cargo = {
        command = 'clippy',
        allTargets = false,
        noDefaultFeatures = false,
        updateOnInsertDebounceMillis = 500,
      },
    },
  },
})
vim.lsp.config('arduino_language_server', {
  cmd = {
    'arduino-language-server',
    '-clangd',
    '/usr/bin/clangd',
    '-cli-config',
    vim.fn.expand '~/.arduino15/arduino-cli.yaml',
    '-fqbn',
    'arduino:esp32:nano_nora',
  },
  capabilities = {
    textDocument = {
      semantic_tokens = vim.NIL,
    },
    workspace = {
      semantic_Tokens = vim.NIL,
    },
  },
  on_attach = on_attach,
  on_init = on_init,
})

vim.lsp.config('yamlls', {
  settings = {
    yaml = {
      schemaStore = { enable = false, url = '' },
    },
    schemas = require('schemastore').yaml.schemas(),
  },
})

vim.lsp.config('taplo', {
  settings = {
    eventBetterToml = {
      schema = {
        associations = {
          ['pyproject\\.toml$'] = 'Pyproject',
        },
      },
    },
  },
})
-- servers not installed by mason (mason-lspconfig only enables what it installs)
vim.lsp.enable { 'asm_lsp', 'racket_langserver', 'glsl_analyzer', 'arduino_language_server', 'neocmake', 'bacon_ls' }
