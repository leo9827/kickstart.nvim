return {
  'MagicDuck/grug-far.nvim',
  cmd = { 'GrugFar', 'GrugFarWithin' },
  opts = {
    helpLine = {
      enabled = true,
    },
  },
  keys = {
    {
      '<leader>sp',
      function()
        require('grug-far').toggle_instance {
          instanceName = 'far',
          staticTitle = 'Find and Replace',
        }
      end,
      desc = 'Search & Replace (GrugFar)',
    },
    {
      '<leader>sc',
      function()
        require('grug-far').open {
          transient = true,
          prefills = { search = vim.fn.expand '<cword>' },
        }
      end,
      desc = 'Search & Replace current word',
    },
    {
      '<leader>sc',
      function()
        require('grug-far').with_visual_selection { transient = true }
      end,
      mode = 'v',
      desc = 'Search & Replace selection',
    },
    {
      '<leader>sF',
      function()
        require('grug-far').open {
          transient = true,
          prefills = {
            paths = vim.fn.expand '%',
            search = vim.fn.expand '<cword>',
          },
        }
      end,
      desc = 'Search & Replace in current file',
    },
  },
}
