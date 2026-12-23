local luasnip = require 'luasnip'
luasnip.config.set_config { history = true, updateevents = 'TextChanged,TextChangedI', enable_autosnippets = false }

require('luasnip.loaders.from_vscode').lazy_load()
require('luasnip.loaders.from_snipmate').lazy_load()
require('luasnip.loaders.from_lua').lazy_load()

-- Leave the snippet when leaving insert mode (LuaSnip #258)
vim.api.nvim_create_autocmd('InsertLeave', {
  callback = function(ev)
    if luasnip.session.current_nodes[ev.buf] and not luasnip.session.jump_active then luasnip.unlink_current() end
  end,
})
