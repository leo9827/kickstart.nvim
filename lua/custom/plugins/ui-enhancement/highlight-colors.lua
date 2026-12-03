return {
  'brenoprata10/nvim-highlight-colors',
  event = { 'BufReadPost', 'BufNewFile' },
  opts = {
    render = 'virtual',
    virtual_symbol = '●',
    enable_tailwind = false,
    enable_named_colors = false,
    exclude_filetypes = { 'lazy', 'alpha', 'codediff-explorer', 'codediff-history', 'codediff-help' },
    exclude_buffer = function(bufnr)
      return require('custom.large_file').is_large(bufnr)
    end,
  },
}
