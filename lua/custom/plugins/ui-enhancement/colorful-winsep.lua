local function apply_highlight()
  local fg = vim.o.background == 'light' and '#205ea6' or '#a0c4d7'
  vim.api.nvim_set_hl(0, 'ColorfulWinSep', { fg = fg, bg = 'NONE' })
end

return {
  'nvim-zh/colorful-winsep.nvim',
  event = 'WinLeave',
  opts = {
    border = 'rounded',
    animate = { enabled = false },
    excluded_ft = {
      'lazy',
      'TelescopePrompt',
      'mason',
      'alpha',
      'neo-tree',
      'codediff-explorer',
      'codediff-history',
      'codediff-help',
      'grug-far',
      'snacks_picker_list',
      'snacks_picker_input',
    },
    highlight = apply_highlight,
  },
  config = function(_, opts)
    require('colorful-winsep').setup(opts)
    local group = vim.api.nvim_create_augroup('ColorfulWinSepTheme', { clear = true })
    vim.api.nvim_create_autocmd('User', {
      group = group,
      pattern = 'NvThemeReload',
      callback = apply_highlight,
    })
  end,
}
