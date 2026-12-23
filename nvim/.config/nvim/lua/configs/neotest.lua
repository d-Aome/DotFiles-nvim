require('neotest').setup {
  adapters = {
    require 'rustaceanvim.neotest',
    require 'neotest-python',
    require 'neotest-golang',
    require 'neotest-jest' {
      jestCommand = 'npm test --',
      jestArguments = function(defaultArgs, _) return defaultArgs end,
      jestConfigFile = 'custom.jest.config.ts',
      env = { CI = true },
      cwd = function(_) return vim.fn.getcwd() end,
      isTestFile = require('neotest-jest.jest-util').defaultIsTestFile,
    },
  },
}
