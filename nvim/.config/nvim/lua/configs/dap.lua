local M = {}

-- ========================================== --
-- 1. Core Engine & C/Rust Setup
-- ========================================== --
M.core = function()
  local dap = require 'dap'
  local dap_view = require 'dap-view'
  -- Mason Setup
  require('mason-nvim-dap').setup {
    automatic_installation = true,
    handlers = {},
    ensure_installed = vim.env.CONTAINER_ID and {
      'codelldb',
      'delve',
      'js',
    } or {
      'codelldb',
      'delve',
      'debugpy',
      'js',
    },
  }

  -- DAP View Setup
  dap_view.setup {
    windows = {
      size = 0.25,
      position = 'below',
      terminal = {
        size = 0.5,
        position = 'right',
        hide = {},
      },
    },
    auto_toggle = true,
    winbar = {
      controls = {
        enabled = true,
      },
    },
  }

  -- C++ / C / RUST
  dap.adapters.codelldb = {
    type = 'server',
    port = '${port}',
    executable = {
      command = require('mason.settings').current.install_root_dir .. '/bin/codelldb',
      args = { '--port', '${port}' },
    },
  }

  local cpp_config = {
    {
      name = 'Launch file',
      type = 'codelldb',
      request = 'launch',
      program = function() return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/target/debug', 'file') end,
      cwd = '${workspaceFolder}',
      stopOnEntry = false,
    },
  }

  dap.configurations.cpp = cpp_config
  dap.configurations.c = cpp_config
  dap.configurations.rust = cpp_config

  -- Only codelldb: the JavaScript debugger also uses dap-src:// buffers, but for real code
  dap.defaults.codelldb.switchbuf = require('configs.dap-asm').jump
end

-- ========================================== --
-- 2. Python Setup
-- ========================================== --
M.python = function()
  local python_path = require('mason.settings').current.install_root_dir .. '/packages/debugpy/venv/bin/python'
  require('dap-python').setup(python_path)

  vim.keymap.set(
    'n',
    '<leader>dpr',
    function() require('dap-python').test_method() end,
    { desc = 'Run DAP Python test method' }
  )
end

-- ========================================== --
-- 3. Go Setup
-- ========================================== --
M.go = function()
  require('dap-go').setup {
    delve = {
      detached = vim.fn.has 'win32' == 0,
    },
  }
end

-- ========================================== --
-- 4. JavaScript / TypeScript Setup
-- ========================================== --

-- Asks for the page to debug. Suggests the first live server port that is in use:
-- 5500 (VS Code's Live Server, live-server.nvim), then 8080 (live-server from npm)
local function live_server_url()
  local port = 8080
  for _, candidate in ipairs { 5500, 8080 } do
    local ok, channel = pcall(vim.fn.sockconnect, 'tcp', 'localhost:' .. candidate)
    if ok and channel > 0 then
      vim.fn.chanclose(channel)
      port = candidate
      break
    end
  end
  local url = vim.fn.input('Live server URL: ', 'http://localhost:' .. port)
  return url ~= '' and url or require('dap').ABORT
end

M.javascript = function()
  local dap = require 'dap'

  -- Use the vscode-js-debug clone in the home folder if it is built, otherwise Mason's copy of it.
  -- It has to be dapDebugServer.js: vsDebugServer.js is for Visual Studio and never hits breakpoints
  local js_debug = vim.fn.expand '~/vscode-js-debug/dist/src/dapDebugServer.js'
  local executable = { command = 'node', args = { js_debug, '${port}' } }
  if vim.fn.filereadable(js_debug) == 0 then
    local mason_dir = require('mason.settings').current.install_root_dir
    executable = { command = mason_dir .. '/bin/js-debug-adapter', args = { '${port}' } }
  end

  dap.adapters['pwa-node'] = {
    type = 'server',
    host = 'localhost',
    port = '${port}',
    executable = executable,
  }
  dap.adapters['node-terminal'] = dap.adapters['pwa-node']
  dap.adapters['pwa-chrome'] = dap.adapters['pwa-node']

  -- Start the live server first, and open Neovim in the folder it serves
  local live_server = {
    type = 'pwa-chrome',
    request = 'launch',
    name = 'Browser: Live server (Chrome)',
    url = live_server_url,
    webRoot = '${workspaceFolder}',
    sourceMaps = true,
    skipFiles = { '<node_internals>/**', '**/node_modules/**' },
  }
  dap.configurations.html = { live_server }

  local js_based_languages = { 'typescript', 'javascript', 'typescriptreact', 'javascriptreact' }
  for _, language in ipairs(js_based_languages) do
    local configs = {
      {
        name = 'Local: Next.js: launch and debug',
        type = 'pwa-node',
        request = 'launch',
        program = '${workspaceFolder}/node_modules/next/dist/bin/next',
        args = { 'dev' },
        cwd = '${workspaceFolder}',
        console = 'integratedTerminal',
        skipFiles = { '<node_internals>/**', 'node_modules/**' },
        runtimeArgs = { '--inspect' },
      },
      {
        type = 'pwa-node',
        request = 'launch',
        name = 'Local: Launch file (Normal Node)',
        program = '${file}',
        cwd = '${workspaceFolder}',
        stopOnEntry = true,
        console = 'integratedTerminal',
      },
      {
        type = 'pwa-node',
        request = 'attach',
        name = 'Local: Attach to Node process',
        processId = require('dap.utils').pick_process,
        cwd = vim.fn.getcwd(),
      },
      live_server,
    }

    if language == 'typescript' or language == 'typescriptreact' then
      table.insert(configs, 1, {
        type = 'pwa-node',
        request = 'launch',
        name = 'Local: Launch Current File (ts-node)',
        program = '${file}',
        cwd = '${workspaceFolder}',
        runtimeArgs = { '--loader', 'ts-node/esm' },
        sourceMaps = true,
        stopOnEntry = true,
        console = 'integratedTerminal',
      })
    end

    dap.configurations[language] = configs
  end
end

M.keys = {
  -- ========================================== --
  --                 DEBUGGING                  --
  -- ========================================== --
  {
    '<leader>db',
    function() require('dap').toggle_breakpoint() end,
    desc = 'Toggle Breakpoint',
  },
  {
    '<leader>dc',
    function() require('dap').continue() end,
    desc = 'Continue',
  },
  {
    '<leader>di',
    function() require('dap').step_into() end,
    desc = 'Step Into',
  },
  {
    '<leader>do',
    function() require('dap').step_over() end,
    desc = 'Step Over',
  },
  {
    '<F5>',
    function() require('dap').continue() end,
    desc = 'Debug: Start/Continue',
  },
  {
    '<F1>',
    function() require('dap').step_into() end,
    desc = 'Debug: Step Into',
  },
  {
    '<F2>',
    function() require('dap').step_over() end,
    desc = 'Debug: Step Over',
  },
  {
    '<F3>',
    function() require('dap').step_out() end,
    desc = 'Debug: Step Out',
  },
  {
    '<leader>b',
    function() require('dap').toggle_breakpoint() end,
    desc = 'Debug: Toggle Breakpoint',
  },
  {
    '<leader>B',
    function() require('dap').set_breakpoint(vim.fn.input 'Breakpoint condition: ') end,
    desc = 'Debug: Set Breakpoint',
  },
  {
    '<F7>',
    function() require('dap-view').toggle() end,
    desc = 'Debug: Toggle DAP View',
  },
}
-- ========================================================================== --
--                                 DEBUGGING                                  --
-- ========================================================================== --

return M
