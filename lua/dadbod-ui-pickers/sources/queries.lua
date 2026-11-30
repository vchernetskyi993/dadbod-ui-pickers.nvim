-- DBUI saved queries and query buffers, across all connections (not only the
-- ones expanded or connected in the drawer).
--
-- Saved queries are read from `g:db_ui_save_location/<db name>/*`; query
-- buffers are loaded buffers tagged by DBUI with `b:dbui_db_key_name`.

local util = require("dadbod-ui-pickers.util")

---@class DbuiPickers.Query
---@field kind "buffer"|"saved"
---@field db string
---@field name string
---@field path string
---@field bufnr integer|nil
---@field sort integer

---Current query text: the buffer if loaded (unsaved edits), else the file.
---@param query DbuiPickers.Query
---@return string[]
local function lines(query)
  if query.bufnr and vim.api.nvim_buf_is_loaded(query.bufnr) then
    return vim.api.nvim_buf_get_lines(query.bufnr, 0, -1, false)
  end
  if vim.fn.filereadable(query.path) == 1 then
    return vim.fn.readfile(query.path)
  end
  return {}
end

---Query buffers by last use, then saved queries by last change.
---@return DbuiPickers.Query[]
local function list()
  ---@type table<string, DbuiPickers.Query>
  local by_path = {}
  local results = {}

  local save_location = vim.g.db_ui_save_location
  if save_location and save_location ~= "" then
    local root = vim.fn.fnamemodify(save_location, ":p"):gsub("/$", "")
    for _, path in ipairs(vim.fn.glob(root .. "/*/*", true, true)) do
      if vim.fn.isdirectory(path) == 0 then
        local query = {
          kind = "saved",
          db = vim.fn.fnamemodify(path, ":h:t"),
          name = vim.fn.fnamemodify(path, ":t"),
          path = path,
          sort = vim.fn.getftime(path),
        }
        by_path[path] = query
        table.insert(results, query)
      end
    end
  end

  for _, info in ipairs(vim.fn.getbufinfo { bufloaded = 1 }) do
    local key = vim.fn.getbufvar(info.bufnr, "dbui_db_key_name")
    if key ~= "" then
      local path = vim.api.nvim_buf_get_name(info.bufnr)
      local saved = by_path[path]
      if saved then
        saved.bufnr = info.bufnr
        saved.sort = math.max(saved.sort, info.lastused)
      else
        table.insert(results, {
          kind = "buffer",
          db = util.connection_name(key),
          name = vim.fn.fnamemodify(path, ":t"),
          path = path,
          bufnr = info.bufnr,
          sort = info.lastused,
        })
      end
    end
  end

  table.sort(results, function(a, b)
    if a.kind ~= b.kind then
      return a.kind == "buffer"
    end
    return a.sort > b.sort
  end)
  return results
end

---@param query DbuiPickers.Query
local function open(query)
  util.leave_dbui_windows()

  if query.bufnr and vim.api.nvim_buf_is_valid(query.bufnr) then
    vim.cmd.buffer(query.bufnr)
  else
    vim.cmd.edit(vim.fn.fnameescape(query.path))
  end

  -- Attach a saved query to its connection the same way DBUI does when it is
  -- opened from the drawer. Skip unknown connections: DBUI would prompt.
  if vim.b.dbui_db_key_name == nil and query.kind == "saved" and util.is_connection(query.db) then
    vim.fn["db_ui#find_buffer"]()
  end
end

---@type DbuiPickers.Source
return {
  title = "DB queries",
  empty_message = "No saved queries or query buffers",
  layout = { {}, {}, { max = 40 }, { remaining = true } },
  items = function()
    return vim.tbl_map(function(query)
      local text = util.collapse(lines(query))
      return {
        value = query,
        columns = {
          { query.kind, "Comment" },
          { query.db, "Identifier" },
          { query.name },
          { text, "Comment" },
        },
        search = table.concat({ query.db, query.name, text }, " "),
      }
    end, list())
  end,
  preview = function(query)
    return lines(query), "sql"
  end,
  open = open,
}
