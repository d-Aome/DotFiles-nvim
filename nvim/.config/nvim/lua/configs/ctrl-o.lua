-- <C-o> in insert mode, with the cursor visibly on the character before it. For example,
-- after typing "bar", <C-o> puts the cursor on the "r" and gUiw then makes it "BAR".
-- Afterwards the cursor goes back to where you were typing, unless the command moved it
-- or changed the length of the line.
local M = {}

-- Where insert mode was left. nil when no <C-o> command is running
local origin

local function finish()
  if not origin then return end
  local mode = vim.api.nvim_get_mode().mode
  if mode == 'n' then origin = nil end -- left insert mode completely
  -- Otherwise still busy: which-key sent <C-o> again, or the command is waiting for more keys
  if mode ~= 'i' then return end
  local start = origin
  origin = nil

  local cursor = vim.api.nvim_win_get_cursor(0)
  local moved = cursor[1] ~= start.row or cursor[2] ~= start.stepped_col
  if vim.api.nvim_get_current_buf() == start.buf and not moved and #vim.api.nvim_get_current_line() == start.length then
    vim.api.nvim_win_set_cursor(0, { start.row, start.col })
  end
end

M.press = function()
  -- which-key presses <C-o> a second time when it replays keys, so only step back once
  if not origin then
    local row, col = unpack(vim.api.nvim_win_get_cursor(0))
    if col > 0 then vim.cmd.normal { 'h', bang = true } end
    origin = {
      buf = vim.api.nvim_get_current_buf(),
      row = row,
      col = col,
      stepped_col = vim.api.nvim_win_get_cursor(0)[2],
      length = #vim.api.nvim_get_current_line(),
    }
  end
  -- 'n': the built-in <C-o>, 'i': before any keys that are already waiting
  vim.api.nvim_feedkeys(vim.keycode '<C-o>', 'ni', false)
end

vim.api.nvim_create_autocmd('ModeChanged', {
  group = vim.api.nvim_create_augroup('ctrl_o', { clear = true }),
  callback = function()
    -- Scheduled, because running a command can pass through other modes for a moment
    if origin then vim.schedule(finish) end
  end,
})

return M
