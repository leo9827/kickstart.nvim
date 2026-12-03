return {
  'rachartier/tiny-inline-diagnostic.nvim',
  event = 'VeryLazy',
  opts = {
    preset = 'modern',
    options = {
      show_source = {
        enabled = true,
        if_many = true,
      },
      multilines = {
        enabled = true,
      },
      severity = {
        vim.diagnostic.severity.ERROR,
        vim.diagnostic.severity.WARN,
      },
    },
  },
  config = function(_, opts)
    require('tiny-inline-diagnostic').setup(opts)
    local group = vim.api.nvim_create_augroup('TinyInlineDiagnosticTheme', { clear = true })
    vim.api.nvim_create_autocmd('User', {
      group = group,
      pattern = 'NvThemeReload',
      callback = function()
        require('tiny-inline-diagnostic').change()
      end,
    })
  end,
}
