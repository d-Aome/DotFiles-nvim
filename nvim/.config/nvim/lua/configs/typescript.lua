-- JavaScript and TypeScript language server. prettier formats (configs/conform.lua) and
-- eslint_d lints (configs/lint.lua), so tsserver leaves both to them
local eslint_configs = { '.eslintrc', '.eslintrc.js', '.eslintrc.cjs', '.eslintrc.json', '.eslintrc.yml' }
for _, ext in ipairs { 'js', 'mjs', 'cjs', 'ts', 'mts', 'cts' } do
  table.insert(eslint_configs, 'eslint.config.' .. ext)
end

-- Unused variable, all imports unused, unused type, all destructured variables unused
local unused_codes = { [6133] = true, [6192] = true, [6196] = true, [6198] = true }

return {
  on_attach = function(client)
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
  end,
  handlers = {
    -- ESLint reports unused code too, so don't show it twice in projects that use ESLint
    ['textDocument/publishDiagnostics'] = function(err, result, ctx)
      if result and vim.fs.root(vim.uri_to_fname(result.uri), eslint_configs) then
        result.diagnostics = vim.tbl_filter(function(d) return not unused_codes[d.code] end, result.diagnostics)
      end
      vim.lsp.diagnostic.on_publish_diagnostics(err, result, ctx)
    end,
  },
}
