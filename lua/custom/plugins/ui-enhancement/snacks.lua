return {
  'folke/snacks.nvim',
  priority = 1000,
  lazy = false,
  opts = {
    input = { enabled = true },
    picker = {
      enabled = true,
      ui_select = true,
    },
    statuscolumn = { enabled = true },
    terminal = {
      enabled = true,
      win = {
        position = 'float',
        border = 'rounded',
        width = 0.9,
        height = 0.9,
      },
    },
    zen = { enabled = true },
  },
  keys = {
    {
      '<leader><leader>',
      function()
        Snacks.picker.smart()
      end,
      desc = 'Smart Find Files',
    },
    {
      '<leader>tf',
      function()
        Snacks.terminal.toggle()
      end,
      mode = { 'n', 't' },
      desc = 'Floating Terminal',
    },
    {
      '<leader>z',
      function()
        Snacks.zen.zoom()
      end,
      desc = 'Zoom window',
    },
    {
      '<leader>Z',
      function()
        Snacks.zen()
      end,
      desc = 'Zen mode',
    },
  },
}
