require('guess-indent').setup {
  auto_cmd = true, -- Run automatically when opening a file
  override_editorconfig = false, -- If you have .editorconfig, use that instead
  filetype_exclude = { -- Don't run on these filetypes
    'netrw',
    'tutor',
    'make',
  },
  buftype_exclude = {
    'help',
    'nofile',
    'terminal',
    'prompt',
  },
  on_tab_options = { -- A table of vim options when tabs are detected
    ['expandtab'] = false,
  },
  on_space_options = { -- A table of vim options when spaces are detected
    ['expandtab'] = true,
    ['tabstop'] = 'detected', -- If the option value is 'detected', The value is set to the automatically detected indent size.
    ['softtabstop'] = 'detected',
    ['shiftwidth'] = 'detected',
  },
}
