return {
  'CoreyKaylor/diffbandit.nvim',
  cmd = { 'DiffBandit', 'DiffBanditLaunch' },
  keys = {
    { '<leader>gb', '<cmd>DiffBandit git<cr>', desc = 'DiffBandit: all changes' },
    { '<leader>gB', '<cmd>DiffBandit git --staged<cr>', desc = 'DiffBandit: staged changes' },
  },
  config = function()
    local bandit = require 'diffbandit'
    bandit.setup { git = { panel = { width = 28 } } }

    -- Reapply window-local wrapping when the file queue swaps buffers.
    vim.api.nvim_create_autocmd('User', {
      pattern = { 'DiffBanditSessionOpen', 'DiffBanditFileChanged' },
      callback = function(event)
        local session = bandit.get_session(event.data.tabpage)
        if not session or session.kind ~= 'diff' then
          return
        end
        for _, win in ipairs(vim.api.nvim_tabpage_list_wins(session.tabpage)) do
          local buf = vim.api.nvim_win_get_buf(win)
          if buf == session.left_buf or buf == session.right_buf then
            vim.wo[win].wrap = true
            vim.wo[win].linebreak = true
            vim.wo[win].breakindent = true
            vim.wo[win].showbreak = '↪ '
          end
        end
      end,
    })
  end,
}
