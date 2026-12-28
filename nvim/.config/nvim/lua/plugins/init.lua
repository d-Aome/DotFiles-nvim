-- Plugin list. See lua/pack.lua for what each field does.
return {
  -- ========================================================================== --
  --                              LSP & LANGUAGES                               --
  --          Servers, Autocompletion, and Language-Specific Plugins            --
  -- ========================================================================== --
  {
    'neovim/nvim-lspconfig',
    event = { 'BufReadPre', 'BufNewFile' },
    config = function() require 'configs.lspconfig' end,
  },
  {
    'mason-org/mason.nvim',
    cmd = { 'Mason', 'MasonInstall', 'MasonUninstall', 'MasonUpdate', 'MasonLog' },
    main = 'mason',
    opts = require 'configs.mason',
  },
  {
    'mason-org/mason-lspconfig.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    dependencies = { 'mason-org/mason.nvim', 'neovim/nvim-lspconfig' },
    config = function() require 'configs.mason-lspconfig' end,
  },
  {
    'linux-cultist/venv-selector.nvim',
    ft = 'python',
    cmd = 'VenvSelect',
    dependencies = { 'nvim-telescope/telescope.nvim' },
    opts = { options = {}, search = {} },
  },
  -- Loaded by configs/lspconfig.lua
  { 'b0o/schemastore.nvim' },
  {
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
      },
      enabled = function(root_dir)
        -- The config is usually a symlink into the dotfiles repo, so compare real paths
        local config = vim.uv.fs_realpath(vim.fn.stdpath 'config')
        return config ~= nil and vim.startswith(vim.uv.fs_realpath(root_dir) or root_dir, config)
      end,
    },
  },
  {
    'saghen/blink.cmp',
    -- v2 is unreleased and breaks this config
    version = vim.version.range '1.*',
    event = { 'InsertEnter', 'CmdlineEnter' },
    dependencies = { 'L3MON4D3/LuaSnip', 'windwp/nvim-autopairs', 'disrupted/blink-cmp-conventional-commits' },
    opts = function() return require 'configs.blink' end,
  },
  {
    'L3MON4D3/LuaSnip',
    build = { 'make', 'install_jsregexp' },
    dependencies = { 'rafamadriz/friendly-snippets' },
    config = function() require 'configs.luasnip' end,
  },
  {
    'windwp/nvim-autopairs',
    event = 'InsertEnter',
    opts = { fast_wrap = {}, disable_filetype = { 'TelescopePrompt', 'vim' } },
  },
  {
    'nvimdev/lspsaga.nvim',
    cmd = 'Lspsaga',
    dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' },
    opts = { lightbulb = { enable = false }, symbol_in_winbar = { enable = false } },
  },
  {
    -- Already lazy: does nothing until a Rust file is opened
    'mrcjkb/rustaceanvim',
    lazy = false,
    init = function()
      vim.g.rustaceanvim = function() return require('configs.rust').setup() end
    end,
  },
  { 'saecki/crates.nvim', ft = 'toml', config = function() require 'configs.crates' end },
  {
    -- TypeScript 6 and older. configs/lspconfig.lua sets up tsc for TypeScript 7
    'pmizio/typescript-tools.nvim',
    ft = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' },
    dependencies = { 'nvim-lua/plenary.nvim', 'neovim/nvim-lspconfig' },
    opts = function() return require('configs.typescript').tools end,
  },
  {
    'nvim-java/nvim-java',
    ft = 'java',
    dependencies = {
      'MunifTanjim/nui.nvim',
      'mfussenegger/nvim-dap',
      { 'JavaHello/spring-boot.nvim', version = '218c0c26c14d99feca778e4d13f5ec3e8b1b60f0' },
    },
    config = function()
      require('java').setup()
      vim.lsp.config('jdtls', { settings = { java = { format = { enabled = true } } } })
      vim.lsp.enable 'jdtls'
    end,
  },
  { 'Fildo7525/pretty_hover', event = 'LspAttach', opts = {} },

  -- ========================================================================== --
  --                                TREESITTER                                  --
  --             Syntax Highlighting, Indentation & Language Parsers            --
  -- ========================================================================== --
  {
    'nvim-treesitter/nvim-treesitter',
    -- Pinned: newer commits use a rewritten Vim parser that rainbow-delimiters and
    -- nvim-treesitter-textobjects don't support yet
    version = 'd3b72927d068ca6d30a7e2abf2eea660a14414a9',
    event = { 'BufReadPre', 'BufNewFile' },
    cmd = { 'TSInstall', 'TSUpdate', 'TSUninstall', 'TSLog' },
    build = function(_, kind) require('configs.treesitter').build(kind) end,
  },
  { 'nvim-treesitter/nvim-treesitter-textobjects', version = 'main' },
  {
    'HiPhish/rainbow-delimiters.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    config = function() require 'configs.rainbow' end,
  },
  {
    'MeanderingProgrammer/render-markdown.nvim',
    ft = { 'markdown', 'codecompanion', 'Avante' },
    dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' },
    main = 'render-markdown',
    opts = {
      latex = {
        enabled = true,
        converter = 'latex2text',
      },
      win_options = {
        conceallevel = { default = 3, rendered = 3 },
        wrap = { default = true, rendered = true },
        -- Add these to improve Java/Rust doc readability:
        linebreak = { default = true, rendered = true },
        breakindent = { default = true, rendered = true },
      },
    },
  },

  -- ========================================================================== --
  --                           FORMATTING & LINTING                             --
  -- ========================================================================== --
  {
    'stevearc/conform.nvim',
    event = 'BufWritePre',
    cmd = 'ConformInfo',
    config = function() require 'configs.conform' end,
  },
  {
    'zapling/mason-conform.nvim',
    event = 'VeryLazy',
    dependencies = { 'mason-org/mason.nvim', 'stevearc/conform.nvim' },
    config = function() require 'configs.mason-conform' end,
  },
  { 'mfussenegger/nvim-lint', config = function() require 'configs.lint' end },
  {
    'rshkarin/mason-nvim-lint',
    event = 'VeryLazy',
    dependencies = { 'mason-org/mason.nvim', 'mfussenegger/nvim-lint' },
    config = function() require 'configs.mason-lint' end,
  },

  -- ========================================================================== --
  --                           DEBUGGING & TESTING                              --
  --                          DAP Engines and Neotest                           --
  -- ========================================================================== --
  {
    'mfussenegger/nvim-dap',
    event = 'VeryLazy',
    dependencies = { 'igorlfs/nvim-dap-view', 'mason-org/mason.nvim', 'jay-babu/mason-nvim-dap.nvim' },
    config = function()
      require('configs.dap').core()
      require('configs.dap').javascript()
    end,
  },
  {
    -- Shows variable values next to the code while debugging. :DapVirtualTextToggle turns it off
    'theHamsta/nvim-dap-virtual-text',
    event = 'VeryLazy',
    dependencies = { 'mfussenegger/nvim-dap', 'nvim-treesitter/nvim-treesitter' },
    opts = {
      all_references = true, -- every line that uses a variable, which also covers loop variables
      virt_text_pos = 'eol', -- end of the line, so values don't push the code around
    },
  },
  {
    'mfussenegger/nvim-dap-python',
    ft = 'python',
    dependencies = { 'mfussenegger/nvim-dap' },
    config = function() require('configs.dap').python() end,
  },
  {
    'leoluz/nvim-dap-go',
    ft = 'go',
    dependencies = { 'mfussenegger/nvim-dap' },
    config = function() require('configs.dap').go() end,
  },
  {
    'nvim-neotest/neotest',
    cmd = 'Neotest',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'nvim-neotest/nvim-nio',
      'antoinemadec/FixCursorHold.nvim',
      'nvim-neotest/neotest-jest',
      'nvim-neotest/neotest-python',
      { 'fredrikaverpil/neotest-golang', version = vim.version.range '*' },
    },
    config = function() require 'configs.neotest' end,
  },

  -- ========================================================================== --
  --                           NAVIGATION & SEARCH                              --
  --                 Telescope, File Explorers & Marks                          --
  -- ========================================================================== --
  {
    'nvim-telescope/telescope.nvim',
    cmd = 'Telescope',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'nvim-tree/nvim-web-devicons',
      { 'nvim-telescope/telescope-fzf-native.nvim', build = { 'make' } },
      { 'nvim-telescope/telescope-frecency.nvim', version = vim.version.range '*' },
    },
    config = function() require('configs.telescope').setup() end,
  },
  {
    'stevearc/oil.nvim',
    cmd = 'Oil',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function()
      require('oil').setup(require 'configs.oil')
      require('pack').load 'oil-git-status.nvim'
    end,
    init = function()
      -- Oil replaces netrw, so load it when Neovim opens a directory (nvim .)
      vim.api.nvim_create_autocmd('BufEnter', {
        callback = function(ev)
          if package.loaded.oil then return true end
          local dir = vim.api.nvim_buf_get_name(ev.buf)
          if vim.fn.isdirectory(dir) == 1 then
            vim.schedule(function() require('oil').open(dir) end)
            return true
          end
        end,
      })
    end,
  },
  -- Runs git in the background. oil-git.nvim blocked on `git status` for every typed character
  { 'refractalize/oil-git-status.nvim', main = 'oil-git-status', opts = {} },
  {
    'chentoast/marks.nvim',
    event = 'VeryLazy',
    main = 'marks',
    opts = {
      builtin_marks = { '.', '<', '>' },
      refresh_interval = 250, -- Force it to safely debounce updates (in ms)
      sign_priority = { lower = 10, upper = 15, builtin = 8, bookmark = 20 },
    },
  },
  {
    'christoomey/vim-tmux-navigator',
    cmd = {
      'TmuxNavigateLeft',
      'TmuxNavigateDown',
      'TmuxNavigateUp',
      'TmuxNavigateRight',
      'TmuxNavigatePrevious',
      'TmuxNavigatorProcessList',
    },
  },

  -- ========================================================================== --
  --                             GIT INTEGRATION                                --
  -- ========================================================================== --
  {
    'NeogitOrg/neogit',
    cmd = 'Neogit',
    dependencies = { 'nvim-lua/plenary.nvim', 'sindrets/diffview.nvim', 'nvim-telescope/telescope.nvim' },
    opts = {},
  },
  {
    'sindrets/diffview.nvim',
    cmd = { 'DiffviewOpen', 'DiffviewClose', 'DiffviewToggleFiles', 'DiffviewFocusFiles', 'DiffviewFileHistory' },
  },
  { 'tpope/vim-fugitive', cmd = { 'G', 'Git' } },
  {
    'lewis6991/gitsigns.nvim',
    event = { 'BufReadPost', 'BufNewFile' },
    opts = { signs = { delete = { text = '󰍵' }, changedelete = { text = '󱕖' } } },
  },

  -- ========================================================================== --
  --                             UI & DIAGNOSTICS                               --
  --                Theme, Status Line & Inline Diagnostics                     --
  -- ========================================================================== --
  {
    'rose-pine/neovim',
    name = 'rose-pine',
    lazy = false,
    config = function() require 'configs.theme' end,
  },
  {
    'nvim-lualine/lualine.nvim',
    event = 'VeryLazy',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function() require 'configs.lualine' end,
  },
  { 'nvim-tree/nvim-web-devicons', main = 'nvim-web-devicons', opts = {} },
  {
    'rcarriga/nvim-notify',
    init = function()
      -- Loads on the first notification
      vim.notify = function(...)
        local args = { ... }
        if vim.in_fast_event() then
          vim.schedule(function() require 'notify'(unpack(args)) end)
        else
          return require 'notify'(...)
        end
      end
    end,
    config = function()
      require('notify').setup { merge_duplicates = true }
      vim.notify = require 'notify'
    end,
  },
  { 'folke/trouble.nvim', cmd = 'Trouble', opts = {} },
  {
    'rachartier/tiny-inline-diagnostic.nvim',
    event = 'LspAttach',
    config = function()
      require('tiny-inline-diagnostic').setup(require('configs.tiny').opts)
      vim.diagnostic.config { virtual_text = false }
    end,
  },
  {
    'rachartier/tiny-code-action.nvim',
    dependencies = { 'nvim-lua/plenary.nvim', 'nvim-telescope/telescope.nvim' },
    opts = {},
  },
  {
    'folke/todo-comments.nvim',
    event = { 'BufReadPost', 'BufNewFile' },
    cmd = { 'TodoQuickFix', 'TodoLocList', 'TodoTelescope', 'TodoTrouble' },
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = require 'configs.todo-comments',
  },

  -- ========================================================================== --
  --                           UTILITIES & WORKFLOW                             --
  -- ========================================================================== --
  {
    'danymat/neogen',
    cmd = 'Neogen',
    dependencies = { 'nvim-treesitter/nvim-treesitter', 'L3MON4D3/LuaSnip' },
    opts = {
      snippet_engine = 'luasnip',
      languages = {
        python = { template = { annotation_convention = 'google_docstrings' } },
        -- c / cpp default to doxygen; set them explicitly if you want something else
        typescript = { template = { annotation_convention = 'tsdoc' } },
      },
    },
  },
  {
    'lucaSartore/fastspell.nvim',
    ft = require('configs.fastspell').filetypes,
    build = { 'sh', 'lua/scripts/install.sh' },
    config = function() require('configs.fastspell').setup() end,
  },
  {
    'lukas-reineke/indent-blankline.nvim',
    event = { 'BufReadPost', 'BufNewFile' },
    config = function()
      local hooks = require 'ibl.hooks'
      hooks.register(hooks.type.WHITESPACE, hooks.builtin.hide_first_space_indent_level)
      require('ibl').setup {
        indent = { char = '│', highlight = 'IblIndent' },
        scope = { char = '│', show_start = false, show_end = false, highlight = 'IblScope' },
      }
    end,
  },
  { 'wakatime/vim-wakatime', event = 'VeryLazy' },
  {
    -- Fork of folke/which-key.nvim that fixes <C-o> in insert mode, so <C-o>gUiw isn't typed as text
    'd-Aome/which-key.nvim',
    event = 'VeryLazy',
    cmd = 'WhichKey',
    opts = {
      -- This registers the group names so the menu shows "+Find", "+Git", etc.
      spec = {
        { '<leader>c', group = 'Code / LSP' },
        { '<leader>f', group = 'Find (Telescope)' },
        { '<leader>g', group = 'Git' },
        { '<leader>n', group = 'Notifications / Neogen' },
        { '<leader>t', group = 'Toggle / Themes' },
        { '<leader>w', group = 'Window / WhichKey' },
        { '<leader>x', group = 'Diagnostics (Trouble)' },
      },
    },
  },
  { 'nmac427/guess-indent.nvim', event = 'VeryLazy', config = function() require 'configs.guess-indent' end },
  {
    'nvim-mini/mini.nvim',
    event = 'VeryLazy',
    dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-treesitter/nvim-treesitter-textobjects' },
    init = function() require('configs.dashboard').init() end,
    config = function() require 'configs.mini' end,
  },
  {
    'Civitasv/cmake-tools.nvim',
    ft = { 'c', 'cpp', 'objc', 'objcpp', 'cmake' },
    dependencies = { 'nvim-lua/plenary.nvim', 'stevearc/overseer.nvim' },
    config = function() require('cmake-tools').setup(require('configs.cmake-tools').get_opts()) end,
  },
  {
    'stevearc/overseer.nvim',
    cmd = {
      'OverseerOpen',
      'OverseerClose',
      'OverseerToggle',
      'OverseerRun',
      'OverseerShell',
      'OverseerTaskAction',
    },
    opts = {},
  },
  { 'chrisgrieser/nvim-early-retirement', event = 'VeryLazy', main = 'early-retirement', opts = {} },
  { 'sontungexpt/url-open', cmd = 'URLOpenUnderCursor', main = 'url-open', opts = {} },
}
