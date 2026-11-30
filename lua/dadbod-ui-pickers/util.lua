local M = {}

---Whether vim-dadbod-ui is loaded; loading it is up to the plugin manager.
---Also initializes DBUI here, as its connections can depend on the current
---buffer, which the picker changes.
---@return boolean
function M.ensure_dbui()
  if vim.fn.exists(":DBUI") ~= 2 then
    vim.notify("dadbod-ui-pickers: vim-dadbod-ui is not loaded", vim.log.levels.ERROR)
    return false
  end
  vim.fn["db_ui#connections_list"]()
  return true
end

---Connection name for a DBUI key (`b:dbui_db_key_name`, `<name>_<source>`).
---@param key string
---@return string
function M.connection_name(key)
  for _, conn in ipairs(vim.fn["db_ui#connections_list"]()) do
    if conn.name .. "_" .. conn.source == key then
      return conn.name
    end
  end
  return key
end

---@param name string
---@return boolean
function M.is_connection(name)
  return vim.iter(vim.fn["db_ui#connections_list"]()):any(function(conn)
    return conn.name == name
  end)
end

local max_query_length = 1000

---Query collapsed to one line, for display and searching.
---@param lines string[]
---@return string
function M.collapse(lines)
  local text = vim.trim(table.concat(lines, " "):gsub("%s+", " "))
  if #text > max_query_length then
    text = text:sub(1, max_query_length) .. "…"
  end
  return text
end

---@param win integer
---@return boolean
local function is_editable(win)
  return vim.api.nvim_win_get_config(win).relative == ""
    and not vim.wo[win].previewwindow
    and vim.bo[vim.api.nvim_win_get_buf(win)].filetype ~= "dbui"
end

---Leave the DBUI drawer or preview window before opening something, so it
---does not replace the drawer or result. Goes to the previous window, else
---another window in the tab, else a new split next to the drawer.
function M.leave_dbui_windows()
  if is_editable(vim.api.nvim_get_current_win()) then
    return
  end
  local prev = vim.fn.win_getid(vim.fn.winnr("#"))
  if prev ~= 0 and is_editable(prev) then
    vim.api.nvim_set_current_win(prev)
    return
  end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if is_editable(win) then
      vim.api.nvim_set_current_win(win)
      return
    end
  end
  local side = vim.g.db_ui_win_position == "right" and "topleft" or "botright"
  vim.cmd("vertical " .. side .. " new")
  vim.bo.bufhidden = "wipe"
end

return M
