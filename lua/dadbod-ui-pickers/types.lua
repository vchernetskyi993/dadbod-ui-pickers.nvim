-- Shared shapes between sources (what to list) and adapters (how to show it).
-- Adapters must only rely on these, so a new picker backend never needs to
-- know about DBUI.

---@class DbuiPickers.Column
---@field [1] string text
---@field [2] string|nil highlight group

---@class DbuiPickers.ColumnSpec
---@field max integer|nil cap on width computed from content
---@field remaining boolean|nil take the rest of the line (last column only)

---@class DbuiPickers.Item
---@field value any passed back to `source.open`
---@field columns DbuiPickers.Column[]
---@field search string text to fuzzy-match against

---@class DbuiPickers.Source
---@field title string
---@field empty_message string
---@field layout DbuiPickers.ColumnSpec[] one per column in `Item.columns`
---@field items fun(): DbuiPickers.Item[] in display order, best first
---@field preview fun(value: any): string[], string lines and filetype
---@field open fun(value: any)

return {}
