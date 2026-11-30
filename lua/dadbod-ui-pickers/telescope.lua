-- Telescope adapter: shows any `DbuiPickers.Source` as a telescope picker.

local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")
local conf = require("telescope.config").values
local entry_display = require("telescope.pickers.entry_display")
local finders = require("telescope.finders")
local pickers = require("telescope.pickers")
local previewers = require("telescope.previewers")
local preview_utils = require("telescope.previewers.utils")

local M = {}

---@param source DbuiPickers.Source
---@param items DbuiPickers.Item[]
local function displayer(source, items)
  local specs = {}
  for i, spec in ipairs(source.layout) do
    if spec.remaining then
      specs[i] = { remaining = true }
    else
      local width = 0
      for _, item in ipairs(items) do
        width = math.max(width, vim.fn.strdisplaywidth(item.columns[i][1]))
      end
      specs[i] = { width = spec.max and math.min(width, spec.max) or width }
    end
  end
  return entry_display.create { separator = "  ", items = specs }
end

---@param source DbuiPickers.Source
---@param opts table|nil telescope picker options
function M.pick(source, opts)
  opts = opts or {}
  local items = source.items()
  if #items == 0 then
    vim.notify(source.empty_message, vim.log.levels.INFO)
    return
  end
  local display = displayer(source, items)

  pickers
    .new(opts, {
      prompt_title = source.title,
      finder = finders.new_table {
        results = items,
        entry_maker = function(item)
          return {
            value = item.value,
            ordinal = item.search,
            display = function()
              return display(item.columns)
            end,
          }
        end,
      },
      sorter = conf.generic_sorter(opts),
      previewer = previewers.new_buffer_previewer {
        title = source.title,
        define_preview = function(self, entry)
          local lines, filetype = source.preview(entry.value)
          vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, lines)
          preview_utils.highlighter(self.state.bufnr, filetype)
        end,
      },
      attach_mappings = function(prompt_bufnr)
        actions.select_default:replace(function()
          local entry = action_state.get_selected_entry()
          actions.close(prompt_bufnr)
          if entry then
            source.open(entry.value)
          end
        end)
        return true
      end,
    })
    :find()
end

return M
