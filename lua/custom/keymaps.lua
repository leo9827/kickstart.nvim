vim.keymap.set('v', 'J', ":m '>+1<CR>gv=gv", { desc = 'Move line down' })
vim.keymap.set('v', 'K', ":m '<-2<CR>gv=gv", { desc = 'Move line up' })
vim.keymap.set('n', 'J', function()
  local cursor = vim.api.nvim_win_get_cursor(0)
  vim.cmd.normal { args = { (vim.v.count > 0 and tostring(vim.v.count) or '') .. 'J' }, bang = true }
  vim.api.nvim_win_set_cursor(0, cursor)
end, { desc = 'Join lines' })
vim.keymap.set('n', '=ap', function()
  local view = vim.fn.winsaveview()
  vim.cmd.normal { args = { '=ap' }, bang = true }
  vim.fn.winrestview(view)
end, { desc = 'Format paragraph' })

vim.keymap.set('x', '<leader>p', [["_dP]], { desc = 'Paste without yanking' })
vim.keymap.set({ 'n', 'v' }, '<leader>y', [["+y]], { desc = 'Yank to system clipboard' })
vim.keymap.set('n', '<leader>Y', [["+Y]], { desc = 'Yank line to system clipboard' })
vim.keymap.set({ 'n', 'v' }, '<leader>d', '"_d', { desc = 'Delete without yanking' })
vim.keymap.set({ 'n', 'v' }, '<leader>cc', '"_c', { desc = 'Change without yanking' })

vim.keymap.set('n', '<leader>S', [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], {
  desc = 'Substitute word under cursor',
})
vim.keymap.set('n', '<leader>cx', '<cmd>!chmod +x %<CR>', { silent = true, desc = 'Make file executable' })

local repeatable = require 'custom.repeatable'
local function step_list(cmd)
  if pcall(vim.cmd, cmd) then
    vim.cmd 'normal! zz'
  end
end
local next_qf, prev_qf = repeatable.pair(function()
  step_list 'cnext'
end, function()
  step_list 'cprev'
end)
local next_loc, prev_loc = repeatable.pair(function()
  step_list 'lnext'
end, function()
  step_list 'lprev'
end)
vim.keymap.set('n', '[q', prev_qf, { desc = 'Previous quickfix' })
vim.keymap.set('n', ']q', next_qf, { desc = 'Next quickfix' })
vim.keymap.set('n', '[l', prev_loc, { desc = 'Previous location' })
vim.keymap.set('n', ']l', next_loc, { desc = 'Next location' })

-- Close auxiliary read-only buffers uniformly with `q`.
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('QuickClose', { clear = true }),
  pattern = { 'help', 'qf', 'man', 'checkhealth', 'notify', 'gitsigns-blame', 'startuptime', 'query' },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.keymap.set('n', 'q', function()
      if #vim.api.nvim_tabpage_list_wins(0) > 1 then
        pcall(vim.cmd.close)
      else
        pcall(vim.cmd.bdelete)
      end
    end, { buf = ev.buf, silent = true, nowait = true, desc = 'Close window' })
  end,
})

-- Keep non-floating sidebar windows pinned across `:only`.
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('PinSidebars', { clear = true }),
  pattern = { 'neo-tree', 'aerial' },
  callback = function(ev)
    local win = ev.win and ev.win ~= 0 and ev.win or vim.fn.bufwinid(ev.buf)
    if win ~= -1 and vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_config(win).relative == '' then
      vim.wo[win].winpinned = true
    end
  end,
})

-- Create missing parent directories automatically when saving a new file path.
vim.api.nvim_create_autocmd('BufWritePre', {
  group = vim.api.nvim_create_augroup('AutoCreateDir', { clear = true }),
  callback = function(ev)
    if ev.match:match '^%w%w+:[\\/][\\/]' then
      return
    end
    local file = vim.uv.fs_realpath(ev.match) or ev.match
    vim.fs.mkdir(vim.fn.fnamemodify(file, ':p:h'), { parents = true })
  end,
})

vim.keymap.set('n', '<leader>gs', '<cmd>Telescope git_status<CR>', { desc = 'Git status' })
vim.keymap.set('n', '<leader>sm', '<cmd>Telescope git_status<CR>', { desc = 'Search modified files (Git status)' })
vim.keymap.set('n', '<leader>th', require('custom.theme').toggle, { desc = 'Toggle light/dark theme' })

repeatable.setup()
require('custom.jump_beacon').setup()

require('custom.return_ticket').setup()
require('custom.context_copy').setup()
require('custom.yank_history').setup()
require('custom.checkpoint').setup()
require('custom.search_scope').setup()
require('custom.go_tests').setup()
