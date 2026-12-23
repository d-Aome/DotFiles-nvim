local M = {}

-- Change this to just return the table. Do not set vim.g.rustaceanvim directly here!

M.setup = function()
  local extension_path = require('mason.settings').current.install_root_dir .. '/packages/codelldb/extension/'
  local codelldb_path = extension_path .. 'adapter/codelldb'

  ---@type rustaceanvim.Opts
  local config = {
    ---@type rustaceanvim.tools.Opts
    tools = {
      code_actions = {
        ui_select_fallback = true,
      },
      executor = 'termopen',
      test_executor = 'termopen',
    },
    ---@type rustaceanvim.dap.Opts
    dap = {
      adapter = {
        type = 'server',
        port = '${port}',
        executable = {
          command = codelldb_path,
          args = { '--port', '${port}' },
        },
      },
    },
    ---@type rustaceanvim.lsp.ClientOpts
    server = {
      ---@type rustaceanvim.LoadRASettingsOpts
      default_settings = {
        ['rust-analyzer'] = {
          cargo = {
            targetDir = true,
          },
          checkOnSave = false,
          check = {
            command = 'check',
            allTargets = false,
          },
          diagnostics = {
            experimental = true,
          },
        },
      },
      lspmux = {
        enable = true,
        host = '127.0.0.1',
        port = '27631',
      },
    },
  }
  return config
end

vim.api.nvim_create_autocmd({ 'InsertLeave', 'TextChanged' }, {
  pattern = '*.rs',
  callback = function()
    if vim.bo.modified then vim.cmd 'silent! update' end
  end,
})
return M
