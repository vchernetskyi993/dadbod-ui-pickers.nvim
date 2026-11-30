-- Query outputs (`*.dbout`), with the database each query ran on.
--
-- DBUI keeps its output list private and does not record which database an
-- output came from, so outputs are tracked here: vim-dadbod fires
-- `User <output>/DBExecutePre` while the SQL buffer (tagged by DBUI with
-- `b:dbui_db_key_name`) is still current. `plugin/dadbod-ui-pickers.lua`
-- calls `record()` from that event.

local util = require("dadbod-ui-pickers.util")

---@class DbuiPickers.Output
---@field file string
---@field db string
---@field query string
---@field time integer

---@type table<string, DbuiPickers.Output>
local outputs = {}

---@param key string|nil DBUI key name, `<name>_<source>`
---@param url string|nil
---@return string
local function db_name(key, url)
  if key and key ~= "" then
    return util.connection_name(key)
  end
  if url and url ~= "" then
    return vim.fn["db#url#safe_format"](url)
  end
  return "?"
end

---@param input string|nil
---@return string
local function read_query(input)
  if not input or vim.fn.filereadable(input) == 0 then
    return ""
  end
  return util.collapse(vim.fn.readfile(input, "", 200))
end

---Record an output from a `User <output>/DBExecutePre` event.
---@param match string the event's `<amatch>`
local function record(match)
  local file = match:gsub("/DBExecutePre$", "")
  local query = vim.fn.getbufvar(file, "db", {})
  if type(query) ~= "table" or vim.tbl_isempty(query) then
    query = {}
  end
  outputs[file] = {
    file = file,
    db = db_name(vim.b.dbui_db_key_name, query.db_url),
    query = read_query(query.input),
    time = os.time(),
  }
end

---Outputs whose files still exist, newest first.
---@return DbuiPickers.Output[]
local function list()
  local results = vim.tbl_filter(function(out)
    return vim.fn.filereadable(out.file) == 1
  end, vim.tbl_values(outputs))
  table.sort(results, function(a, b)
    if a.time ~= b.time then
      return a.time > b.time
    end
    return a.file > b.file
  end)
  return results
end

---Open an output in the preview window, like DBUI's drawer does.
---@param out DbuiPickers.Output
local function open(out)
  util.leave_dbui_windows()
  vim.cmd("pedit " .. vim.fn.fnameescape(out.file))
end

---@type DbuiPickers.Source
return {
  title = "DB outputs",
  empty_message = "No query outputs yet",
  layout = { {}, {}, { remaining = true } },
  items = function()
    return vim.tbl_map(function(out)
      return {
        value = out,
        columns = {
          { os.date("%H:%M:%S", out.time), "Comment" },
          { out.db, "Identifier" },
          { out.query },
        },
        search = out.db .. " " .. out.query,
      }
    end, list())
  end,
  preview = function(out)
    return vim.fn.readfile(out.file), "dbout"
  end,
  open = open,
  record = record,
}
