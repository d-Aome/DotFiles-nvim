-- Enable faster startup by caching compiled Lua modules (keep this first)
vim.loader.enable()

local o = vim.o
local g = vim.g
local opt = vim.opt

-- ============================================================
-- Globals
-- ============================================================
g.have_nerd_font = true -- set true if a Nerd Font is installed and selected in the terminal
g.c_syntax_for_h = 1 -- treat .h files as C, not C++

-- ============================================================
-- UI / Appearance
-- ============================================================
opt.termguicolors = true
o.number = true
o.relativenumber = true
o.signcolumn = 'yes' -- always show, so text doesn't shift
o.cursorline = true
o.laststatus = 3 -- one global statusline
o.showmode = false -- mode is already in the statusline
o.showcmd = false
o.scrolloff = 10 -- lines kept above/below cursor
opt.list = false -- don't show whitespace chars (see :help 'listchars')
vim.opt.guicursor = 'a:block-blinkwait1-blinkon1-blinkoff1,n:blinkon0'

-- ============================================================
-- Indentation & Tabs
-- ============================================================
o.tabstop = 4
o.softtabstop = 4
o.shiftwidth = 4
o.expandtab = true
o.breakindent = true

-- ============================================================
-- Search & Substitution
-- ============================================================
o.ignorecase = true -- case-insensitive...
o.smartcase = true -- ...unless \C or a capital letter is used
o.inccommand = 'split' -- live preview of :s substitutions

-- ============================================================
-- Splits
-- ============================================================
o.splitright = true
o.splitbelow = true

-- ============================================================
-- Folding
-- ============================================================
opt.foldmethod = 'manual'
opt.foldenable = false

-- ============================================================
-- Editing Behavior
-- ============================================================
o.mouse = 'a'
o.undofile = true -- persistent undo history
o.confirm = true -- ask to save instead of failing on :q etc.
o.updatetime = 250
o.timeoutlen = 500 -- mapped sequence wait time
o.exrc = true -- load project-local .nvim.lua / .exrc
o.follow = true

-- Sync clipboard with the OS. Scheduled after UiEnter to keep startup fast.
vim.schedule(function() o.clipboard = 'unnamedplus' end)

-- ============================================================
-- Platform / PATH (Mason binaries, per-container dir)
-- ============================================================
local is_windows = vim.fn.has 'win32' ~= 0
local sep = is_windows and '\\' or '/'
local delim = is_windows and ';' or ':'
local mason_dir = vim.env.CONTAINER_ID and ('mason-' .. vim.env.CONTAINER_ID) or 'mason'
vim.env.PATH = table.concat({ vim.fn.stdpath 'data', mason_dir, 'bin' }, sep) .. delim .. vim.env.PATH
