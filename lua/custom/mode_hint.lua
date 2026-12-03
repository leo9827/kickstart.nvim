local M = {}

--- Return a concise shortcut hint for special editing/debug modes, or '' in normal code buffers.
function M.hint(tabpage)
  local tab = tabpage or vim.api.nvim_get_current_tabpage()
  local mode = vim.api.nvim_tabpage_is_valid(tab) and vim.t[tab].codediff_mode or nil
  local ft = vim.bo.filetype

  if mode then
    if ft == 'codediff-explorer' then
      return 'Enter 进代码 · j/k 预览 · - 暂存 · X 丢弃 · Space e 隐藏 · ? 帮助 · q 退出'
    end
    if ft == 'codediff-history' then
      return 'Enter 展开/查看 · ]f/[f 切换 · R 刷新 · ? 帮助 · q 退出'
    end
    if mode == 'standalone' then
      return ']c/[c 改动 · do/dp 同步 · t 布局 · gc 折叠 · g? 帮助 · q 退出'
    end
    if mode == 'history' then
      return ']c/[c 改动 · ]f/[f 切换 · t 布局 · gc 折叠 · g? 帮助 · q 退出'
    end
    return ']c/[c 改动 · ]f/[f 文件 · Space hs 暂存 · t 布局 · Space e 栏 · g? 帮助 · q 退出'
  end

  if ft == 'oil' then
    return 'CR 打开 · - 上级 · <C-v>/<C-s> 分屏 · <C-p> 预览 · :w 保存 · g? 帮助'
  end
  if ft == 'qf' then
    return 'CR 跳转 · >/< 展开上下文 · :w 写回 · q 关闭'
  end
  if ft == 'grug-far' then
    return 'Space r 替换 · Space s 同步 · Space q 进QF · Space c 关闭 · g? 帮助'
  end
  if package.loaded.dap and require('dap').session() ~= nil then
    return 'F5 继续 · F2 步过 · F1 步入 · F3 步出 · Space b 断点 · F7 UI'
  end

  return ''
end

--- Check whether a contextual mode hint is active in the current window/tab.
function M.is_active(tabpage)
  return M.hint(tabpage) ~= ''
end

return M
