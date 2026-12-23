local map = vim.keymap.set

local mc_ns = vim.api.nvim_create_namespace 'nvim.multicursor'

-- ========================================================================== --
--                             CORE KEYBINDINGS                               --
-- ========================================================================== --
map('i', '<C-o>', function()
  local pos = vim.api.nvim_win_get_cursor(0)
  local row, col = pos[1], pos[2]

  -- Move left 1 character before running the <C-o> command
  if col > 0 then vim.api.nvim_win_set_cursor(0, { row, col - 1 }) end

  -- Prompt for the Normal mode command (e.g., gUiw, x, dw)
  -- Alternatively, return "<C-o>" and restore position via an InsertEnter autocmd
  vim.api.nvim_create_autocmd('InsertEnter', {
    once = true,
    callback = function() pcall(vim.api.nvim_win_set_cursor, 0, { row, col }) end,
  })

  return '<C-o>'
end, { expr = true, desc = 'Ctrl-O on previous char and restore cursor' })

map('n', '<leader>ra', vim.lsp.buf.rename, { desc = 'LSP rename' })
map('t', '<ESC>', '<C-\\><C-n>')
map('c', '<ESC>', '<C-c>')
map('n', '<Esc>', function()
  vim.cmd.nohlsearch()
  vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
end, { desc = 'Clear highlights + cursors' })
-- -- File & Window Management --

map('n', '<leader>q', '<cmd>close<cr>', { desc = 'Window: Close' })

-- -- Navigation between Buffer's --

-- In init.lua
map('n', '\'', '`', { desc = 'Jump to exact mark position' })
-- -- Navigation & Centering --
map({ 'n', 'v' }, '<C-d>', '<C-d>zz', { desc = 'Jump Down Half Page (Center)' })
map({ 'n', 'v' }, '<C-u>', '<C-u>zz', { desc = 'Jump Up Half Page (Center)' })
map('n', 'n', 'nzzzv', { desc = 'Next Match (Center)' })
map('n', 'N', 'Nzzzv', { desc = 'Prev Match (Center)' })
-- -- Line Manipulation & Yanking --

map('n', 'J', function()
  if vim.bo.filetype == 'rust' then
    vim.cmd.RustLsp 'joinLines'
  else
    vim.cmd 'normal! mzJ`z'
  end
end, { desc = 'Join lines (keep cursor)' })

map('n', '<leader>o', 'o<ESC>', { desc = 'Insert line below' })
map('n', '<leader>O', 'O<ESC>', { desc = 'Insert line above' })

map('v', '<C-j>', ':m \'>+1<CR>gv=gv', { desc = 'Move Line Down' })
map('v', '<C-k>', ':m \'<-2<CR>gv=gv', { desc = 'Move Line Up' })
map('v', '<', '<gv', { desc = 'Indent Left' })
map('v', '>', '>gv', { desc = 'Indent Right' })
map('x', '<leader>p', '"_dP', { desc = 'Paste over selection (Keep clipboard)' })

-- -- TMUX Navigation --
map('n', '<C-h>', '<cmd>TmuxNavigateLeft<cr>', { desc = 'Window: Left' })
map('n', '<C-j>', '<cmd>TmuxNavigateDown<cr>', { desc = 'Window: Down' })
map('n', '<C-k>', '<cmd>TmuxNavigateUp<cr>', { desc = 'Window: Up' })
map('n', '<C-l>', '<cmd>TmuxNavigateRight<cr>', { desc = 'Window: Right' })
map('n', '<leader>\\', '<cmd>TmuxNavigatePrevious<cr>', { desc = 'Window: Previous' })

-- -- Utility --
map('n', '<leader>/', 'gcc', { desc = 'Toggle Comment', remap = true })
map('v', '<leader>/', 'gc', { desc = 'Toggle Comment', remap = true })
map('n', '-', '<CMD>Oil<CR>', { desc = 'Open Parent Directory (Oil)' })
map('n', 'gx', '<cmd>:URLOpenUnderCursor<CR>')
-- ========================================================================== --
--                           LSP & FORMATTING                                --
-- ========================================================================== --
map('n', '<leader>roc', function() vim.cmd.RustLsp 'openCargo' end, { desc = 'RustLsp: Open Cargo.toml' })

map('n', '<leader>rod', function() vim.cmd.RustLsp 'openDocs' end, { desc = 'Rust: Open Docs (under cursor)' })

vim.keymap.set({ 'n', 'x' }, '<leader>ca', function()
  if vim.bo.filetype == 'rust' then
    vim.cmd.RustLsp 'codeAction'
    return
  end
  require('tiny-code-action').code_action()
end, { silent = true })

-- Formatting
map(
  { 'n', 'x' },
  '<leader>fm',
  function() require('conform').format { lsp_fallback = true } end,
  { desc = 'Format Buffer' }
)

map('n', 'K', function()
  -- Check if we are in a Cargo.toml file
  if vim.fn.expand '%:t' == 'Cargo.toml' then
    require('crates').show_popup()
    return
  end

  require('pretty_hover').hover()
end, { desc = 'Hover doc (Lspsaga / crates.nvim)' })

vim.keymap.set('n', 'gK', function() require('hover').enter() end, { desc = 'hover.nvim (enter)' })

-- Todo comments
vim.keymap.set('n', ']t', function() require('todo-comments').jump_next() end, { desc = 'Next todo comment' })

vim.keymap.set('n', '[t', function() require('todo-comments').jump_prev() end, { desc = 'Previous todo comment' })

-- -- Git (Neogit) --
map('n', '<leader>gg', function() require('neogit').open { kind = 'vsplit' } end, { desc = 'Open Neogit' })
-- -- Themes --
map(
  'n',
  '<leader>th',
  function() require('telescope.builtin').colorscheme { enable_preview = true } end,
  { desc = 'Themes' }
)

-- -- Trouble --
map('n', '<leader>xx', '<cmd>Trouble diagnostics toggle<cr>', { desc = 'Trouble: Diagnostics' })
map('n', '<leader>xX', '<cmd>Trouble diagnostics toggle filter.buf=0<cr>', { desc = 'Trouble: Buffer Diagnostics' })
map(
  'n',
  '<leader>xl',
  '<cmd>Trouble lsp toggle focus=false win.position=right<cr>',
  { desc = 'Trouble: LSP Definitions' }
)

-- -- Notifications --
map(
  'n',
  '<leader>nd',
  function() require('notify').dismiss { silent = true, pending = true } end,
  { desc = 'Dismiss Notifications' }
)

-- -- WhichKey Direct --
map('n', '<leader>wK', '<cmd>WhichKey <CR>', { desc = 'Show All Keymaps' })
map('n', '<leader>wk', function() vim.cmd('WhichKey ' .. vim.fn.input 'WhichKey: ') end, { desc = 'WhichKey Lookup' })
-- Overseer --

map('n', '<leader>to', '<cmd>OverseerToggle <CR>', { desc = 'Toggle Overseer Output Buffer' })
map('n', '<leader>cd', '<cmd>Codedocs<CR>', { desc = 'Insert annotation' })

-- simple keep cursor position when uppercsing or lowercaswing word
for _, op in ipairs { 'gU', 'gu', 'g~' } do
  for _, obj in ipairs { 'iw', 'aw', 'iW', 'aW' } do
    vim.keymap.set('n', op .. obj, function()
      local pos = vim.api.nvim_win_get_cursor(0)
      vim.cmd('normal! ' .. op .. obj)
      vim.api.nvim_win_set_cursor(0, pos)
    end)
  end
end

-- ========================================================================== --
--                       TELESCOPE, DEBUGGING & TESTING                       --
-- ========================================================================== --
for _, module in ipairs { 'configs.telescope', 'configs.dap' } do
  for _, key in ipairs(require(module).keys) do
    map('n', key[1], key[2], { desc = key.desc })
  end
end

map('n', '<leader>tr', function() require('neotest').run.run() end, { desc = 'Test: Run Nearest' })
map('n', '<leader>tso', function() require('neotest').output.open { enter = true } end, { desc = 'Test: Show Output' })
map('n', '<leader>tf', function()
  if vim.bo.filetype == 'rust' then
    vim.cmd.RustLsp 'testables'
  else
    require('neotest').run.run(vim.fn.expand '%')
  end
end, { desc = 'Test: Run File' })
map('n', '<leader>ts', function() require('neotest').summary.toggle() end, { desc = 'Test: Toggle Summary' })

-- -- Language extras --
map('n', ',v', '<cmd>VenvSelect<cr>', { desc = 'Python: Select venv' })
map('n', '<leader>lf', '<cmd>Lspsaga finder<CR>', { desc = 'LSPsaga finder' })
map('n', '<leader>ec', '<cmd>RustLsp explainError cycle<CR>', { desc = 'Rust: Explain Error (Cycle)' })

-- -- Spell check --
map('n', '<leader>tw', function() require('configs.fastspell').toggle() end, { desc = 'Toggle Spell Check' })

-- -- Neogen --
map('n', '<leader>nf', function() require('neogen').generate() end, { desc = 'Neogen: annotate function' })
map('n', '<leader>nc', function() require('neogen').generate { type = 'class' } end, { desc = 'Neogen: annotate class' })
