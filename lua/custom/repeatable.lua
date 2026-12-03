local M = {}
local last_move

local function hide_flash_char()
  if package.loaded['flash.plugins.char'] then
    local flash_char = require 'flash.plugins.char'
    if flash_char.state then
      flash_char.state:hide()
    end
  end
end

local function make_move(next_fn, prev_fn)
  return function(opts)
    hide_flash_char()
    if opts.forward then
      next_fn()
    else
      prev_fn()
    end
  end
end

--- Wrap a pair of forward/backward jump functions so `;` and `,` repeat them.
function M.pair(next_fn, prev_fn)
  local move_fn = make_move(next_fn, prev_fn)

  local function invoke(forward)
    local opts = { forward = forward, normal_only = true }
    last_move = { func = move_fn, opts = opts }
    if package.loaded['nvim-treesitter-textobjects.repeatable_move'] then
      require('nvim-treesitter-textobjects.repeatable_move').last_move = {
        func = move_fn,
        opts = opts,
        additional_args = {},
      }
    end
    move_fn(opts)
  end

  return function()
    invoke(true)
  end, function()
    invoke(false)
  end
end

local function repeat_move(forward)
  if package.loaded['flash.plugins.char'] then
    local flash_char = require 'flash.plugins.char'
    if flash_char.visible() then
      flash_char.jumping = true
      local ok, err = pcall(flash_char.jump, forward and ';' or ',')
      vim.schedule(function()
        flash_char.jumping = false
      end)
      if not ok then
        error(err)
      end
      return
    end
  end

  local is_normal = vim.api.nvim_get_mode().mode == 'n'

  if package.loaded['nvim-treesitter-textobjects.repeatable_move'] then
    local rm = require 'nvim-treesitter-textobjects.repeatable_move'
    if rm.last_move and (is_normal or not (rm.last_move.opts and rm.last_move.opts.normal_only)) then
      if forward then
        rm.repeat_last_move_next()
      else
        rm.repeat_last_move_previous()
      end
      return
    end
  end

  if last_move and (is_normal or not (last_move.opts and last_move.opts.normal_only)) then
    last_move.func { forward = forward }
    return
  end

  pcall(vim.cmd.normal, { args = { vim.v.count1 .. (forward and ';' or ',') }, bang = true })
end

--- Bind `;` and `,` to repeat the last Flash char, Treesitter, or paired jump.
function M.setup()
  vim.keymap.set({ 'n', 'x', 'o' }, ';', function()
    repeat_move(true)
  end, { silent = true, desc = 'Repeat last jump forward' })

  vim.keymap.set({ 'n', 'x', 'o' }, ',', function()
    repeat_move(false)
  end, { silent = true, desc = 'Repeat last jump backward' })
end

return M
