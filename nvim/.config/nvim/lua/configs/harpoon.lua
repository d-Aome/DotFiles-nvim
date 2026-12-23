local M = {}

M.setup = function() require('harpoon'):setup { settings = { save_on_toggle = true, sync_on_ui_close = true } } end

-- Pick a harpoon file with Telescope
M.telescope = function()
  local conf = require('telescope.config').values
  local file_paths = {}
  for _, item in ipairs(require('harpoon'):list().items) do
    table.insert(file_paths, item.value)
  end

  require('telescope.pickers')
    .new({}, {
      prompt_title = 'Harpoon',
      finder = require('telescope.finders').new_table { results = file_paths },
      previewer = conf.file_previewer {},
      sorter = conf.generic_sorter {},
    })
    :find()
end

return M
