require('rose-pine').setup {
  variant = 'main',
  dark_variant = 'main',
  styles = { transparency = true, italic = false },
  highlight_groups = {
    LspInlayHint = { fg = '#b5b0a3', bg = 'NONE' },
    Comment = { fg = '#b5b0a3', italic = true },
    ['@comment'] = { fg = '#b5b0a3', italic = true },
    NormalFloat = { bg = '#000000' },
    FloatBorder = { bg = '#000000' },
    EndOfBuffer = { bg = 'NONE' }, -- The tildes (~) at the end of the file
    Folded = { bg = 'NONE' },
    OilGitIgnore = { fg = '#908caa' },
    BlinkCmpMenu = { bg = '#000000', fg = '#ffffff' },
    BlinkCmpMenuBorder = { bg = '#000000' },
  },
}
vim.cmd.colorscheme 'rose-pine'
