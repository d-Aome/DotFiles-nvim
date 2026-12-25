-- Opens the disassembly nvim-dap shows after a crash in a split on the right, so it doesn't
-- take over the main window. Used as nvim-dap's switchbuf in configs/dap.lua
local api = vim.api
local M = {}

-- nvim-dap names buffers that have no file on disk "dap-src://...".
-- For C/C++/Rust that is the disassembly.
local function is_asm(buf) return vim.startswith(api.nvim_buf_get_name(buf), 'dap-src://') end

-- A normal editing window: not a float, dap-ui panel, REPL, terminal or asm.
local function is_main(win)
  local buf = api.nvim_win_get_buf(win)
  return api.nvim_win_get_config(win).relative == ''
    and vim.bo[buf].buftype == ''
    and not vim.wo[win].winfixbuf
    and not is_asm(buf)
end

local function find_win(predicate)
  local wins = { api.nvim_get_current_win(), vim.fn.win_getid(vim.fn.winnr '#') }
  vim.list_extend(wins, api.nvim_tabpage_list_wins(0))
  for _, win in ipairs(wins) do
    if win ~= 0 and predicate(win) then return win end
  end
end

function M.jump(bufnr, line, column)
  local asm = is_asm(bufnr)

  -- 1. already visible  2. reuse the asm split / main window  3. new split
  local win = find_win(function(w) return api.nvim_win_get_buf(w) == bufnr end)
    or find_win(asm and function(w) return is_asm(api.nvim_win_get_buf(w)) end or is_main)

  if win then
    api.nvim_win_set_buf(win, bufnr)
  else
    win = api.nvim_open_win(bufnr, false, {
      split = 'right',
      win = find_win(is_main) or -1,
    })
  end

  pcall(api.nvim_win_set_cursor, win, { line, math.max(column - 1, 0) })
  api.nvim_win_call(win, function() vim.cmd 'normal! zvzz' end)

  -- Focus follows real source, but stays put for asm and in the REPL.
  if not asm and vim.bo.filetype ~= 'dap-repl' then api.nvim_set_current_win(win) end
end

return M
