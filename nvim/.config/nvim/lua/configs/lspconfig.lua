local severity = vim.diagnostic.severity
vim.diagnostic.config {
  virtual_text = false, -- tiny-inline-diagnostic shows them instead
  signs = {
    text = { [severity.ERROR] = '󰅙', [severity.WARN] = '', [severity.INFO] = '󰋼', [severity.HINT] = '󰌵' },
  },
  underline = true,
  float = { border = 'single' },
}

-- ========================================== --
-- Keymaps, set for every language server
-- ========================================== --
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('LspKeymaps', { clear = true }),
  callback = function(ev)
    local function map(lhs, rhs, desc) vim.keymap.set('n', lhs, rhs, { buffer = ev.buf, desc = 'LSP ' .. desc }) end

    map('gD', vim.lsp.buf.declaration, 'Go to declaration')
    map('gd', vim.lsp.buf.definition, 'Go to definition')
    map('<leader>wa', vim.lsp.buf.add_workspace_folder, 'Add workspace folder')
    map('<leader>wr', vim.lsp.buf.remove_workspace_folder, 'Remove workspace folder')
    map('<leader>wl', function() print(vim.inspect(vim.lsp.buf.list_workspace_folders())) end, 'List workspace folders')
    map('<leader>D', vim.lsp.buf.type_definition, 'Go to type definition')
  end,
})

-- ========================================== --
-- Defaults, used by every language server
-- ========================================== --
-- Semantic highlighting is off unless a server below overrides on_init
local on_init = function(_, _bufnr) end

vim.lsp.config('*', {
  capabilities = require('blink.cmp').get_lsp_capabilities(),
  on_init = function(client) client.server_capabilities.semanticTokensProvider = nil end,
})

-- list of servers configured with default config.
local default_servers = {
  'html',
  'cssls',
  'bashls',
  'zls',
  'glsl_analyzer',
  'taplo',
}

-- lsps with default config
for _, lsp in ipairs(default_servers) do
  vim.lsp.config(lsp, {
    on_init = on_init,
  })
end

-- C/C++
vim.lsp.config('clangd', {
  on_attach = function(client)
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
  end,
  cmd = {
    'clangd',
    '--clang-tidy',
  },
  on_init = on_init,
})

-- Go
-- Don't set root_dir to lspconfig.util.root_pattern(): it never calls Neovim's on_dir callback, so
-- gopls doesn't start. nvim-lspconfig already finds go.work, go.mod and .git
vim.lsp.config('gopls', {
  on_attach = function(client)
    -- conform formats Go
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
  end,
  on_init = on_init,
  settings = {
    gopls = {
      analyses = { unusedparams = true },
      completeUnimported = true,
      usePlaceholders = true,
      staticcheck = true,
    },
  },
})

-- Lua
vim.lsp.config('lua_ls', {
  on_init = on_init,

  settings = {
    Lua = {
      runtime = { version = 'LuaJIT' },
      workspace = {
        library = {
          vim.fn.expand '$VIMRUNTIME/lua',
          vim.fn.expand '$VIMRUNTIME/lua/vim/lsp',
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
-- Neocmake
vim.lsp.config('neocmake', {
  on_init = on_init,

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
  init_options = {
    markupKindPrefered = 'markdown',
  },
})

vim.lsp.config('ruff', {
  on_attach = function(client) client.server_capabilities.hoverProvider = false end,
})

vim.lsp.config('bacon_ls', {
  init_options = {
    cargo = { updateOnInsert = true },
  },
  on_init = on_init,
  settings = {
    bacon_ls = {
      backend = 'cargo',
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

-- Any TOML file can pick its own schema with a first line like this, which wins over everything here:
--   #:schema https://www.schemastore.org/pyproject.json
vim.lsp.config('taplo', {
  settings = {
    evenBetterToml = {
      schema = {
        -- Filename regex to schema URL, for files without a #:schema line
        associations = {
          ['pyproject\\.toml$'] = 'https://www.schemastore.org/pyproject.json',
        },
      },
    },
  },
})

-- TypeScript 7 and newer. Only starts in projects that use it, typescript-tools handles the rest
vim.lsp.config('tsc', require('configs.typescript').native)
vim.lsp.enable 'tsc'

-- mason-lspconfig enables the servers that Mason installs.
-- These come from elsewhere, so enable the ones that are actually on this machine.
for server, command in pairs {
  asm_lsp = 'asm-lsp',
  racket_langserver = 'racket',
  glsl_analyzer = 'glsl_analyzer',
  arduino_language_server = 'arduino-language-server',
  zls = 'zls',
  taplo = 'taplo',
  neocmake = 'neocmakelsp',
  bacon_ls = 'bacon-ls',
} do
  if vim.fn.executable(command) == 1 then vim.lsp.enable(server) end
end

-- Mason can enable a server after the first file's FileType event but before startup ends.
-- Neovim doesn't look back at that file, so start its servers here.
vim.api.nvim_create_autocmd('VimEnter', {
  once = true,
  callback = function()
    if vim.fn.exists '#nvim.lsp.enable#FileType' == 0 then return end
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype ~= '' then
        vim.api.nvim_exec_autocmds('FileType', { group = 'nvim.lsp.enable', buffer = buf, modeline = false })
      end
    end
  end,
})
