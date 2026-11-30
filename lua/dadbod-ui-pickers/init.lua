-- Pickers for vim-dadbod-ui: saved queries and query buffers, and query
-- outputs with the database they ran on.
--
--   require("dadbod-ui-pickers").queries()
--   require("dadbod-ui-pickers").outputs()
--
-- Sources (`dadbod-ui-pickers.sources.*`) know about DBUI; adapters
-- (`dadbod-ui-pickers.<picker>`) only render sources. Only telescope exists
-- so far.

local util = require("dadbod-ui-pickers.util")

local M = {}

---@class DbuiPickers.Config
---@field picker "telescope"

---@type DbuiPickers.Config
M.config = {
  picker = "telescope",
}

---@param config DbuiPickers.Config|nil
function M.setup(config)
  M.config = vim.tbl_deep_extend("force", M.config, config or {})
end

---@class DbuiPickers.PickOpts
---@field picker "telescope"|nil override `config.picker`
---@field [string] any passed to the picker

---@param name "queries"|"outputs"
---@param opts DbuiPickers.PickOpts|nil
local function pick(name, opts)
  if not util.ensure_dbui() then
    return
  end
  opts = vim.deepcopy(opts or {})
  local picker = opts.picker or M.config.picker
  opts.picker = nil
  local source = require("dadbod-ui-pickers.sources." .. name)
  require("dadbod-ui-pickers." .. picker).pick(source, opts)
end

---DBUI saved queries and query buffers, across all connections.
---@param opts DbuiPickers.PickOpts|nil
function M.queries(opts)
  pick("queries", opts)
end

---Query outputs, newest first, with the database each ran on.
---@param opts DbuiPickers.PickOpts|nil
function M.outputs(opts)
  pick("outputs", opts)
end

return M
