return {
  'debugloop/telescope-undo.nvim',
  dependencies = { 'nvim-telescope/telescope.nvim' },
  keys = {
    { '<leader>u', '<cmd>Telescope undo<CR>', desc = 'Search undo history' },
  },
  config = function()
    require('telescope').load_extension 'undo'
  end,
}
