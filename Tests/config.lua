-- Each case runs in a fresh Nvim process to keep lazy loading and startup checks isolated.
local checks = {}

checks['plugins'] = function()
  local mappings = {
    '<leader>u',
    '<leader>wp',
    '<leader>gd',
    '<leader>gb',
    '<leader>gB',
    '-',
    '<leader>sp',
    '<leader>z',
    '<leader>Z',
    '<leader><leader>',
    '<leader>sb',
    '<leader>cp',
  }
  for _, lhs in ipairs(mappings) do
    assert(vim.fn.maparg(lhs, 'n') ~= '', lhs .. ' mapping is missing')
  end
  assert(vim.o.winborder == 'rounded', 'winborder must be rounded')
  assert(vim.o.scrolloffpad == 1, 'scrolloffpad must be enabled')
  assert(vim.fn.maparg('Q', 'n') == '', 'Q must remain native for multicursor')
  local wk_opts = require('which-key.config').options
  assert(wk_opts.preset == 'helix', 'which-key preset must be helix')
  local groups = {}
  for _, spec in ipairs(wk_opts.spec) do
    groups[spec[1]] = spec.group
  end
  assert(groups['<leader>g'] == '[G]it', 'Git which-key group is missing')
  assert(groups['<leader>w'] == '[W]orkspace', 'Workspace which-key group is missing')
  assert(groups['<leader>m'] == '[M]arks', 'Marks which-key group is missing')
  assert(groups['<leader>x'] == '[X] Diagnostics', 'Diagnostics which-key group is missing')
  assert(groups['<leader>c'] == '[C]ode / Copy', 'Code/Copy which-key group is missing')
  local plugins = require('lazy.core.config').plugins
  assert(plugins['telescope-undo.nvim'], 'telescope-undo plugin is missing')
  assert(plugins['codediff.nvim'], 'codediff plugin is missing')
  assert(plugins['diffbandit.nvim'], 'DiffBandit plugin is missing')
  assert(not package.loaded.diffbandit, 'DiffBandit should load on demand')
  assert(not plugins['diffview.nvim'], 'diffview plugin must be removed')
  assert(plugins['grug-far.nvim'], 'grug-far plugin is missing')
  assert(not plugins['nvim-spectre'], 'nvim-spectre plugin must be removed')
  assert(plugins['inc-rename.nvim'], 'inc-rename plugin is missing')
  assert(plugins['quicker.nvim'], 'quicker plugin is missing')
  assert(plugins['ts-comments.nvim'], 'ts-comments plugin is missing')
  assert(plugins['snacks.nvim'], 'snacks plugin is missing')
  assert(plugins['mini.icons'], 'mini.icons plugin is missing')
  assert(plugins['tiny-inline-diagnostic.nvim'], 'tiny-inline-diagnostic plugin is missing')
  assert(plugins['nvim-highlight-colors'], 'nvim-highlight-colors plugin is missing')
  assert(plugins['colorful-winsep.nvim'], 'colorful-winsep plugin is missing')
  assert(plugins['oil-git-status.nvim'], 'oil-git-status plugin is missing')
  for _, removed in ipairs { 'dressing.nvim', 'FTerm.nvim', 'nvim-web-devicons', 'go.nvim', 'guihua.lua', 'gopher.nvim' } do
    assert(not plugins[removed], removed .. ' must be removed')
  end
  local icon = require('nvim-web-devicons').get_icon 'init.lua'
  assert(type(icon) == 'string' and icon ~= '', 'mini.icons did not mock nvim-web-devicons')
  assert(plugins['nvim-dap-virtual-text'], 'DAP virtual text plugin is missing')
  assert(plugins['nvim-treesitter'].branch == 'main' and plugins['nvim-treesitter'].lazy == false, 'Treesitter must use non-lazy main')
  assert(plugins['nvim-treesitter-textobjects'].branch == 'main', 'Treesitter textobjects must use main')
  local version = vim.system({ 'tree-sitter', '--version' }, { text = true }):wait()
  local parsed = vim.version.parse(version.stdout or '')
  assert(version.code == 0 and parsed and vim.version.ge(parsed, '0.26.1'), 'tree-sitter CLI 0.26.1 or newer is required')
end

checks['undo'] = function()
  require('lazy').load { plugins = { 'telescope.nvim' } }
  assert(require('telescope.config').values.sorting_strategy == 'ascending', 'Telescope sorting_strategy wrong before undo load')
  assert(require('telescope.config').values.layout_config.prompt_position == 'top', 'Telescope prompt_position wrong before undo load')
  vim.cmd 'Lazy load telescope-undo.nvim'
  assert(require('telescope.config').values.sorting_strategy == 'ascending', 'telescope-undo overwrote sorting_strategy')
  assert(require('telescope.config').values.layout_config.prompt_position == 'top', 'telescope-undo overwrote prompt_position')
  vim.cmd 'enew'
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'first' })
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'second' })
  require('telescope').extensions.undo.undo()
  assert(vim.bo.filetype == 'TelescopePrompt', 'undo picker did not open')
end

checks['window-picker'] = function()
  vim.cmd 'Lazy load nvim-window-picker'
  vim.cmd 'vsplit'
  local target = vim.api.nvim_get_current_win()
  vim.cmd 'wincmd p'
  package.loaded['window-picker'] = {
    pick_window = function()
      return target
    end,
  }
  vim.fn.maparg('<leader>wp', 'n', false, true).callback()
  assert(vim.api.nvim_get_current_win() == target, 'window picker mapping did not switch windows')
end

checks['last-position'] = function()
  vim.cmd 'enew'
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'first', 'second', 'third' })
  vim.api.nvim_buf_set_mark(0, '"', 2, 0, {})
  vim.api.nvim_win_set_cursor(0, { 1, 0 })
  vim.api.nvim_exec_autocmds('BufReadPost', { buf = 0 })
  assert(vim.api.nvim_win_get_cursor(0)[1] == 2, 'last position was not restored')
end

checks['textobjects'] = function()
  vim.cmd 'enew'
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'local function add(a, b)', '  return a + b', 'end', '', 'local result = call(first, second)' })
  vim.cmd 'setfiletype lua'
  vim.cmd 'doautocmd BufReadPost'
  assert(vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()], 'Treesitter highlighter is inactive')
  for _, lhs in ipairs { 'af', 'if', 'ac', 'ic', 'aC', 'iC', 'ad', 'id', 'aL', 'iL' } do
    assert(vim.fn.maparg(lhs, 'x') ~= '', lhs .. ' textobject is missing')
  end
  for _, lhs in ipairs { 'ab', 'ib', 'as', 'is', 'al', 'il' } do
    assert(vim.fn.maparg(lhs, 'x') == '' and vim.fn.maparg(lhs, 'o') == '', lhs .. ' must remain native')
  end
  vim.api.nvim_win_set_cursor(0, { 2, 4 })
  vim.fn.maparg('af', 'x', false, true).callback()
  assert(vim.api.nvim_get_mode().mode == 'v', 'function textobject did not enter visual mode')
  assert(vim.fn.getpos('v')[2] == 1, 'function textobject starts on the wrong line')
  assert(vim.api.nvim_win_get_cursor(0)[1] == 3, 'function textobject ends on the wrong line')
  vim.api.nvim_feedkeys(vim.keycode '<Esc>', 'nx', false)
  vim.api.nvim_win_set_cursor(0, { 5, 20 })
  vim.fn.maparg('<leader>a', 'n', false, true).callback()
  vim.api.nvim_feedkeys('', 'x', false)
  assert(vim.api.nvim_get_current_line() == 'local result = call(second, first)', 'parameter swap failed')
end

checks['ruby'] = function()
  vim.cmd 'enew'
  vim.treesitter.language.register('lua', 'ruby')
  vim.cmd 'setfiletype ruby'
  assert(vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()], 'Ruby Treesitter highlighter is inactive')
  assert(vim.bo.syntax == 'ON', 'Ruby regex highlighting is disabled')
  assert(not vim.bo.indentexpr:find 'nvim%-treesitter', 'Ruby Treesitter indentation is enabled')
end

checks['parser-install'] = function()
  vim.cmd 'enew'
  vim.cmd 'setfiletype python'
  assert(not vim.b.ts_test_attached, 'missing parser attached too early')
  assert(type(_G.ts_install_done) == 'function', 'install completion callback is missing')
  _G.ts_parser_ready = true
  _G.ts_install_done(nil, true)
  assert(
    vim.wait(1000, function()
      return vim.b.ts_test_attached
    end),
    'buffer was not attached after parser installation'
  )
end

checks['dap'] = function()
  vim.cmd 'Lazy load nvim-dap'
  local dap = require 'dap'
  assert(package.loaded['nvim-dap-virtual-text'], 'DAP virtual text did not load with DAP')
  assert(vim.fn.exists ':DapVirtualTextToggle' == 2, 'DAP virtual text commands are missing')
  assert(dap.listeners.after.event_terminated['nvim-dap-virtual-text'], 'DAP virtual text listeners are missing')
  assert(vim.fn.executable 'dlv' == 1, 'dlv is unavailable')
end

checks['lua-lsp'] = function()
  vim.cmd.edit 'init.lua'
  assert(
    vim.wait(5000, function()
      return #vim.lsp.get_clients { bufnr = 0, name = 'lua_ls' } > 0
    end),
    'lua_ls did not attach'
  )
  assert(vim.fn.maparg('<C-t>', 'n') == '', '<C-t> must remain native')
  assert(vim.fn.maparg('<leader>tf', 'n') ~= '', 'Floating terminal mapping is missing')
  assert(vim.fn.maparg('<leader>x', 'n') == '', '<leader>x must remain a prefix')
  assert(vim.fn.maparg('<leader>cx', 'n') ~= '', 'executable mapping is missing')
  assert(vim.fn.maparg('<leader>th', 'n') ~= '', 'theme toggle mapping is missing')
  assert(vim.fn.maparg('<leader>rn', 'n', false, true).expr == 1, 'LSP rename must use IncRename expr')
  local inc_cmd = vim.api.nvim_get_commands({})['IncRename']
  assert(inc_cmd and inc_cmd.preview, 'IncRename must register its preview callback on LspAttach')
end

checks['go-lsp'] = function()
  vim.cmd.edit(vim.fn.tempname() .. '.go')
  assert(
    vim.wait(7000, function()
      return #vim.lsp.get_clients { bufnr = 0, name = 'gopls' } > 0
    end),
    'gopls did not attach'
  )
  local formatters = require('conform').list_formatters(0)
  assert(formatters[1].name == 'goimports' and formatters[2].name == 'gofumpt', 'unexpected Go formatter chain')
end

checks['plugin-options'] = function()
  vim.cmd 'Lazy load neoscroll.nvim'
  vim.cmd 'Lazy load nvim-ufo'
  vim.cmd 'Lazy load aerial.nvim'
  vim.cmd 'Lazy load nvim-lint'
  vim.cmd 'Lazy load codediff.nvim'
  vim.cmd 'Lazy load inc-rename.nvim'
  local scroll = require('neoscroll.config').opts
  assert(
    scroll.easing == 'sine' and scroll.duration_multiplier == 0.6 and scroll.easing_function == nil and scroll.performance_options == nil,
    'invalid Neoscroll configuration'
  )
  local provider_selector = require('ufo.config').provider_selector
  local providers = provider_selector(0, 'python', '')
  assert(providers[1] == 'treesitter' and providers[2] == 'indent', 'Python folding provider is disabled')
  assert(provider_selector(0, 'neo-tree', 'nofile') == '', 'Neo-tree folding provider is enabled')
  assert(provider_selector(0, 'codediff-explorer', 'nofile') == '', 'CodeDiff explorer folding provider is enabled')
  assert(provider_selector(0, 'grug-far', 'nofile') == '', 'grug-far folding provider is enabled')
  assert(provider_selector(0, 'qf', 'quickfix') == '', 'quickfix folding provider is enabled')
  assert(provider_selector(0, 'snacks_input', 'prompt') == '', 'snacks_input folding provider is enabled')
  assert(provider_selector(0, 'directory', 'nofile') == '', 'directory folding provider is enabled')

  -- Sidebar filetypes pin their non-floating window against :only.
  local main_win = vim.api.nvim_get_current_win()
  vim.cmd.vsplit()
  vim.cmd.enew()
  local pinned_win = vim.api.nvim_get_current_win()
  vim.bo.filetype = 'aerial'
  assert(vim.wo[pinned_win].winpinned == true, 'sidebar window was not pinned')
  vim.api.nvim_set_current_win(main_win)
  vim.cmd.only()
  assert(#vim.api.nvim_tabpage_list_wins(0) == 2, 'pinned sidebar was closed by :only')
  vim.api.nvim_win_close(pinned_win, true)
  assert(require('codediff.config').options.diff.layout == 'inline', 'CodeDiff must default to inline')
  assert(vim.fn.exists ':IncRename' == 2, 'IncRename command is missing')
  require('aerial').sync_load()
  local aerial = require 'aerial.config'
  assert(aerial.layout.min_width == 24 and aerial.layout.max_width[1] == 48 and aerial.show_numbers == nil, 'invalid Aerial configuration')
  for _, autocmd in ipairs(vim.api.nvim_get_autocmds { group = 'lint' }) do
    assert(autocmd.event ~= 'InsertLeave' and autocmd.event ~= 'BufEnter', 'lint runs too frequently')
  end
  local hint = require 'custom.mode_hint'
  vim.cmd 'enew'
  assert(hint.hint() == '', 'normal buffer should have no mode hint')
  vim.bo.filetype = 'oil'
  assert(hint.hint():find('CR 打开', 1, true), 'oil mode hint missing')
  vim.bo.filetype = 'qf'
  assert(hint.hint():find('展开上下文', 1, true), 'qf mode hint missing')
  vim.bo.filetype = 'grug-far'
  assert(hint.hint():find('Space r', 1, true), 'grug-far mode hint missing')
  vim.bo.filetype = ''
  vim.t.codediff_mode = 'history'
  local history_hint = hint.hint()
  vim.t.codediff_mode = nil
  assert(
    history_hint:find('切换', 1, true) and not history_hint:find('Space hs', 1, true) and not history_hint:find('Space e', 1, true),
    'codediff history mode hint should not show explorer actions'
  )

  require('lazy').load { plugins = { 'oil.nvim', 'gitsigns.nvim', 'colorful-winsep.nvim' } }
  local oil_cfg = require 'oil.config'
  assert(oil_cfg.win_options.statuscolumn == '', 'oil win_options.statuscolumn should stay empty for oil-git-status signs')
  assert(oil_cfg.win_options.signcolumn == 'yes:2', 'oil win_options.signcolumn should reserve two columns')
  assert(require('gitsigns.config').config.max_file_length == 20000, 'gitsigns max_file_length should align with large_file')
  assert(require('colorful-winsep.config').opts.animate.enabled == false, 'colorful-winsep animation should be disabled')

  -- Repeatable quickfix navigation: ]q then ; moves forward, , moves backward, and operator-pending d; does not repeat list jumps.
  local tmp = vim.fn.tempname()
  vim.fn.writefile({ 'one', 'two', 'three' }, tmp)
  vim.fn.setqflist {
    { filename = tmp, lnum = 1, col = 1, text = '1' },
    { filename = tmp, lnum = 2, col = 1, text = '2' },
    { filename = tmp, lnum = 3, col = 1, text = '3' },
  }
  vim.cmd.edit(tmp)
  local qf_buf = vim.api.nvim_get_current_buf()
  vim.api.nvim_win_set_cursor(0, { 1, 0 })
  vim.api.nvim_feedkeys(vim.keycode ']q', 'xt', false)
  assert(vim.api.nvim_win_get_cursor(0)[1] == 2, ']q did not move to second quickfix item')
  vim.api.nvim_feedkeys(';', 'xt', false)
  assert(vim.api.nvim_win_get_cursor(0)[1] == 3, '; did not repeat quickfix forward')
  vim.api.nvim_feedkeys(';', 'xt', false)
  assert(vim.api.nvim_win_get_cursor(0)[1] == 3, 'past-end ; should safely stay on last quickfix item')
  vim.api.nvim_feedkeys(',', 'xt', false)
  assert(vim.api.nvim_win_get_cursor(0)[1] == 2, ', did not repeat quickfix backward')
  vim.api.nvim_feedkeys(vim.keycode 'd;', 'xt', false)
  assert(vim.api.nvim_get_mode().mode == 'n' and vim.api.nvim_win_get_cursor(0)[1] == 2, 'd; should not advance quickfix in operator-pending mode')
  assert(#vim.api.nvim_buf_get_lines(qf_buf, 0, -1, false) == 3, 'd; after ]q should leave buffer lines intact')
  vim.cmd.enew()
  vim.api.nvim_buf_delete(qf_buf, { force = true })
  vim.fn.delete(tmp)

  require('lazy').load { plugins = { 'noice.nvim' } }
  vim.api.nvim_exec_autocmds('VimEnter', { modeline = false })
  assert(require('noice.config').options.lsp.progress.enabled == false, 'noice lsp progress should be disabled while fidget handles it')
  require('noice').disable()
end

checks['git-overview'] = function()
  local api = vim.api
  require('lazy').load { plugins = { 'mini.nvim', 'gitsigns.nvim' } }
  local map = require 'mini.map'
  local directory = vim.fn.tempname()
  vim.fs.mkdir(directory, { parents = true })
  local function git(...)
    local command = { 'git', '-C', directory }
    vim.list_extend(command, { ... })
    local result = vim.system(command, { text = true }):wait()
    assert(result.code == 0, result.stderr)
  end
  git('init', '-q')
  local lines = {}
  for i = 1, 120 do
    lines[i] = 'line ' .. i
  end
  local path = directory .. '/overview.txt'
  vim.fn.writefile(lines, path)
  git('add', '.')
  git('-c', 'user.name=Test', '-c', 'user.email=test@example.com', '-c', 'commit.gpgsign=false', 'commit', '-qm', 'baseline')
  table.remove(lines, 1)
  lines[60] = 'changed middle'
  lines[#lines + 1] = 'added end'
  vim.fn.writefile(lines, path)
  vim.cmd.edit(path)
  local source = api.nvim_get_current_buf()
  local function map_win()
    return map.current.win_data[api.nvim_get_current_tabpage()]
  end
  local function marks()
    local buf = map.current.buf_data.map
    return buf and api.nvim_buf_get_extmarks(buf, api.nvim_get_namespaces().MiniMapIntegrations, 0, -1, { details = true }) or {}
  end
  assert(
    vim.wait(3000, function()
      return map_win() and #marks() >= 3
    end),
    'Git overview did not show real Git hunks'
  )
  local height = api.nvim_win_get_height(map_win())
  local found = {}
  for _, mark in ipairs(marks()) do
    found[mark[2]] = mark[4].hl_group
  end
  assert(found[0] == 'GitSignsDelete', 'top deletion is missing')
  assert(found[math.floor(59 * height / 120)] == 'GitSignsChange', 'middle change is misplaced or miscolored')
  assert(found[height - 1] == 'GitSignsAdd', 'bottom addition is missing')
  assert(api.nvim_win_get_width(map_win()) == 2 and not api.nvim_win_get_config(map_win()).focusable, 'overview must be narrow and unfocusable')
  assert(map.config.symbols.scroll_view == '', 'viewport indicator must be hidden')
  assert(api.nvim_buf_get_lines(map.current.buf_data.map, 0, 1, false)[1] == ' │', 'overview must use a thin separator')
  assert(api.nvim_get_hl(0, { name = 'MiniMapNormal' }).link == 'WinSeparator', 'overview must follow the window separator color')
  local function check_cursor(line, row)
    api.nvim_win_set_cursor(0, { line, 0 })
    api.nvim_exec_autocmds('CursorMoved', { buf = source })
    assert(
      vim.wait(1000, function()
        local cursor_marks = api.nvim_buf_get_extmarks(map.current.buf_data.map, api.nvim_get_namespaces().MiniMapScrollLine, 0, -1, { details = true })
        return #cursor_marks == 1 and cursor_marks[1][2] == row and cursor_marks[1][3] == 0 and cursor_marks[1][4].virt_text[1][1] == '▸'
      end),
      'cursor marker did not follow the source position'
    )
  end
  check_cursor(1, 0)
  check_cursor(60, math.floor(59 * height / 120))
  check_cursor(120, height - 1)
  for _, mark in ipairs(marks()) do
    assert(mark[3] == 1, 'cursor marker must not obscure Git colors')
  end

  vim.o.lines = vim.o.lines + 10
  api.nvim_exec_autocmds('VimResized', {})
  assert(
    vim.wait(1000, function()
      return api.nvim_win_get_height(map_win()) == height + 10 and api.nvim_buf_line_count(map.current.buf_data.map) == height + 10
    end),
    'overview did not resize with editor'
  )
  check_cursor(120, height + 9)
  api.nvim_buf_set_lines(source, 0, -1, false, { 'one', 'two', 'three' })
  api.nvim_exec_autocmds('TextChanged', { buf = source })
  assert(
    vim.wait(1000, function()
      return api.nvim_buf_line_count(map.current.buf_data.map) == 3
    end),
    'short file was stretched'
  )
  check_cursor(2, 1)

  vim.fn.maparg('<leader>tm', 'n', false, true).callback()
  assert(not map_win(), 'toggle did not hide overview')
  vim.fn.maparg('<leader>tm', 'n', false, true).callback()
  assert(map_win(), 'toggle did not restore overview')
  vim.cmd 'enew!'
  vim.bo.buftype = 'nofile'
  assert(
    vim.wait(1000, function()
      return not map_win()
    end),
    'special buffer retained overview'
  )
  api.nvim_set_current_buf(source)
  vim.b.large_file = true
  api.nvim_exec_autocmds('BufEnter', { buf = source })
  vim.wait(100)
  assert(not map_win(), 'large-file mode retained overview')
  vim.fn.delete(directory, 'rf')
end

checks['folds'] = function()
  vim.cmd 'enew'
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'def outer():', '    if True:', '        return 1', '', 'outer()' })
  vim.bo.filetype = 'python'
  vim.cmd 'doautocmd BufReadPost'
  vim.wo.foldlevel = 0
  assert(
    vim.wait(2000, function()
      return vim.fn.foldlevel(1) > 0
    end),
    'Python folds were not produced'
  )
  assert(vim.fn.foldclosed(1) == 1, 'Python fold did not close')
end

local name = assert(vim.env.NVIM_CHECK_CASE, 'NVIM_CHECK_CASE is required')
local check = assert(checks[name], 'Unknown configuration check: ' .. name)
check()
print('configuration check passed: ' .. name)
vim.cmd 'qa!'
