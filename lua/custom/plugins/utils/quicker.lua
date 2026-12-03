return {
  'stevearc/quicker.nvim',
  ft = 'qf',
  opts = {
    keys = {
      {
        '>',
        function()
          require('quicker').expand { before = 2, after = 2, add_to_existing = true }
        end,
        desc = 'Expand quickfix context',
      },
      {
        '<',
        function()
          require('quicker').collapse()
        end,
        desc = 'Collapse quickfix context',
      },
    },
  },
  config = function(_, opts)
    require('quicker').setup(opts)
    local group = vim.api.nvim_create_augroup('QuickerTheme', { clear = true })
    vim.api.nvim_create_autocmd('User', {
      group = group,
      pattern = 'NvThemeReload',
      callback = function()
        require('quicker.highlight').set_highlight_groups()
      end,
    })
  end,
}
