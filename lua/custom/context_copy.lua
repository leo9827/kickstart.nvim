local M = {}
local api = vim.api

local function current_selection()
  local mode = vim.fn.mode()
  local first, last, lines
  if mode == 'v' or mode == 'V' or mode == '\22' then
    local anchor = vim.fn.getpos 'v'
    local cursor = vim.fn.getpos '.'
    local opts = { type = mode, exclusive = vim.o.selection == 'exclusive' }
    local region = vim.fn.getregionpos(anchor, cursor, opts)
    first, last = region[1][1][2], region[#region][2][2]
    lines = vim.fn.getregion(anchor, cursor, opts)
  else
    first = api.nvim_win_get_cursor(0)[1]
    last, lines = first, { api.nvim_get_current_line() }
  end
  local path = api.nvim_buf_get_name(0)
  local root = vim.fs.root(0, { '.git', 'go.mod', 'package.json' }) or vim.fn.getcwd()
  local relative = path ~= '' and (vim.fs.relpath(root, path) or path) or '[No Name]'
  return relative, first, last, lines
end

function M.copy(diagnostics)
  local relative, first, last, lines = current_selection()
  local fence = '```'
  for ticks in table.concat(lines, '\n'):gmatch '`+' do
    if #ticks >= #fence then
      fence = string.rep('`', #ticks + 1)
    end
  end
  local result = { ('%s:%d-%d'):format(relative, first, last), '', fence .. vim.bo.filetype }
  vim.list_extend(result, lines)
  result[#result + 1] = fence
  if diagnostics then
    local found = vim.diagnostic.get(0)
    table.sort(found, function(a, b)
      return a.lnum < b.lnum
    end)
    for _, diagnostic in ipairs(found) do
      local diagnostic_end = diagnostic.end_lnum or diagnostic.lnum
      local overlaps_selection = diagnostic.lnum < last and diagnostic_end >= first - 1
      if overlaps_selection then
        result[#result + 1] = ('- Line %d [%s]: %s'):format(
          diagnostic.lnum + 1,
          vim.diagnostic.severity[diagnostic.severity],
          diagnostic.message:gsub('\n', ' ')
        )
      end
    end
  end
  vim.fn.setreg('+', table.concat(result, '\n'), 'v')
  vim.notify('Copied code with source' .. (diagnostics and ' and diagnostics' or ''))
end

function M.copy_location()
  local relative, first, last = current_selection()
  local location = first == last and ('%s:%d'):format(relative, first) or ('%s:%d-%d'):format(relative, first, last)
  vim.fn.setreg('+', location, 'v')
  vim.notify('Copied location: ' .. location)
end

function M.setup()
  vim.keymap.set({ 'n', 'x' }, '<leader>cy', function()
    M.copy(false)
  end, { desc = 'Copy code with source' })
  vim.keymap.set({ 'n', 'x' }, '<leader>cY', function()
    M.copy(true)
  end, { desc = 'Copy code with source and diagnostics' })
  vim.keymap.set({ 'n', 'x' }, '<leader>cp', M.copy_location, { desc = 'Copy file path and line' })
end

return M
