return {
  'esmuellert/codediff.nvim',
  cmd = 'CodeDiff',
  dependencies = {
    'echasnovski/mini.icons',
  },
  keys = {
    { '<leader>gd', '<cmd>CodeDiff<cr>', desc = 'Diff working changes' },
    { '<leader>gD', '<cmd>CodeDiff --staged<cr>', desc = 'Diff staged changes' },
    { '<leader>gh', '<cmd>CodeDiff history %<cr>', desc = 'File history' },
    { '<leader>gH', '<cmd>CodeDiff history<cr>', desc = 'Branch history' },
  },
  opts = {
    diff = {
      layout = 'side-by-side',
      disable_inlay_hints = true,
      cycle_next_hunk = true,
      cycle_next_file = true,
      jump_to_first_change = true,
    },
    explorer = {
      position = 'left',
      width = 28,
      view_mode = 'tree',
      flatten_dirs = true,
      initial_focus = 'explorer',
      auto_open_on_cursor = true,
      focus_on_select = true,
      line_stats = {
        enabled = true,
        count_untracked = true,
      },
    },
    history = {
      position = 'bottom',
      height = 12,
      view_mode = 'tree',
    },
    keymaps = {
      view = {
        quit = 'q',
        toggle_explorer = '<leader>e',
        focus_explorer = false,
        next_hunk = ']c',
        prev_hunk = '[c',
        next_file = ']f',
        prev_file = '[f',
        toggle_stage = '-',
        toggle_staged_view = 'gS',
        stage_hunk = '<leader>hs',
        unstage_hunk = '<leader>hu',
        discard_hunk = '<leader>hr',
        toggle_layout = 't',
        toggle_compact = 'gc',
        show_help = 'g?',
      },
      explorer = {
        select = '<CR>',
        hover = 'K',
        refresh = 'R',
        toggle_view_mode = 'i',
        stage_all = 'S',
        unstage_all = 'U',
        restore = 'X',
      },
      history = {
        select = '<CR>',
        toggle_view_mode = 'i',
        refresh = 'R',
      },
    },
  },
  config = function(_, opts)
    require('codediff').setup(opts)

    local group = vim.api.nvim_create_augroup('CodediffCustom', { clear = true })

    -- Re-derive DiffAdd/DiffDelete highlights when custom.theme toggles light/dark.
    vim.api.nvim_create_autocmd('User', {
      group = group,
      pattern = 'NvThemeReload',
      callback = function()
        require('codediff.ui.highlights').setup()
      end,
    })

    -- Track active CodeDiff tabs for statusline hints and mini.map suppression.
    vim.api.nvim_create_autocmd('User', {
      group = group,
      pattern = 'CodeDiffOpen',
      callback = function(ev)
        local data = ev.data or {}
        if data.tabpage and vim.api.nvim_tabpage_is_valid(data.tabpage) then
          vim.t[data.tabpage].codediff_mode = data.mode or 'explorer'
        end
        if package.loaded['mini.map'] then
          pcall(require('mini.map').close)
        end
        pcall(vim.cmd.redrawstatus)
      end,
    })

    vim.api.nvim_create_autocmd('User', {
      group = group,
      pattern = 'CodeDiffClose',
      callback = function(ev)
        local data = ev.data or {}
        if data.tabpage and vim.api.nvim_tabpage_is_valid(data.tabpage) then
          vim.t[data.tabpage].codediff_mode = nil
        end
        pcall(vim.cmd.redrawstatus)
      end,
    })

    -- Allow `?` in sidebar panels to open the keymap help popup without overriding `?` search in diff panes.
    vim.api.nvim_create_autocmd('FileType', {
      group = group,
      pattern = { 'codediff-explorer', 'codediff-history' },
      callback = function(ev)
        vim.keymap.set('n', '?', function()
          require('codediff.ui.keymap_help').toggle(vim.api.nvim_get_current_tabpage())
        end, { buffer = ev.buf, silent = true, nowait = true, desc = 'Show keymap help' })
      end,
    })

    -- Re-claim CodeDiff buffer keymaps when LSP or Gitsigns attaches asynchronously to a diff buffer.
    local function reclaim_keymaps(bufnr)
      if not bufnr or not vim.api.nvim_buf_is_valid(bufnr) then
        return
      end
      vim.schedule(function()
        if not vim.api.nvim_buf_is_valid(bufnr) then
          return
        end
        local lifecycle = require 'codediff.ui.lifecycle'
        for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
          if vim.t[tab].codediff_mode and not lifecycle.is_suspended(tab) then
            local sess = lifecycle.get_session(tab)
            if sess and (sess.original_bufnr == bufnr or sess.modified_bufnr == bufnr) then
              lifecycle.detach_keymap_buffer(tab, bufnr)
              if sess.reapply_keymaps then
                sess.reapply_keymaps()
              end
              break
            end
          end
        end
      end)
    end

    vim.api.nvim_create_autocmd('LspAttach', {
      group = group,
      callback = function(ev)
        reclaim_keymaps(ev.buf)
      end,
    })

    vim.api.nvim_create_autocmd('User', {
      group = group,
      pattern = 'GitsignsAttach',
      callback = function(ev)
        reclaim_keymaps(ev.data and ev.data.bufnr)
      end,
    })
  end,
}
