local M = {}

function M.setup()
  local map = require 'mini.map'
  map.setup {
    integrations = {
      map.gen_integration.gitsigns { add = 'GitSignsAdd', change = 'GitSignsDelete', delete = 'GitSignsDelete' },
    },
    symbols = {
      -- Identical symbols hide code shapes; one source row per cell keeps short files unscaled.
      encode = { '█', '█', resolution = { row = 1, col = 1 } },
      scroll_line = '▶',
      scroll_view = '',
    },
    -- Keep the cursor marker beside Git colors so neither hides the other.
    -- Stay above treesitter-context (zindex 20), below ordinary popup windows (50).
    window = { width = 2, winblend = 0, focusable = false, show_integration_count = false, zindex = 21 },
  }

  local enabled = true
  local function sync()
    if vim.api.nvim_win_get_config(0).relative ~= '' then
      return
    end
    vim.b.minimap_disable = vim.b.large_file == true
    local bandit = package.loaded.diffbandit
    local reviewing = vim.t.codediff_mode or (bandit and bandit.has_session())
    if enabled and not reviewing and vim.bo.buftype == '' and vim.api.nvim_buf_get_name(0) ~= '' and not vim.b.minimap_disable then
      map.open()
    else
      map.close()
    end
  end

  local group = vim.api.nvim_create_augroup('GitOverview', { clear = true })
  vim.api.nvim_create_autocmd({ 'BufEnter', 'WinEnter', 'TabEnter', 'BufWritePost' }, {
    group = group,
    callback = vim.schedule_wrap(sync),
  })
  local function highlights()
    vim.api.nvim_set_hl(0, 'MiniMapNormal', { link = 'Comment' })
    vim.api.nvim_set_hl(0, 'MiniMapSymbolLine', { link = 'DiagnosticInfo' })
  end
  vim.api.nvim_create_autocmd('ColorScheme', { group = group, callback = highlights })
  highlights()
  vim.keymap.set('n', '<leader>tm', function()
    enabled = not enabled
    sync()
  end, { desc = 'Toggle git overview' })
  vim.schedule(sync)
end

return M
