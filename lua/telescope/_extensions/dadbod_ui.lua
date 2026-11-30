-- `:Telescope dadbod_ui queries` / `:Telescope dadbod_ui outputs`.
-- Options from `extensions.dadbod_ui` in telescope's setup apply to both.

local pickers = require("dadbod-ui-pickers")

local ext_config = {}

local function with_config(opts)
  return vim.tbl_deep_extend("force", ext_config, opts or {}, { picker = "telescope" })
end

return require("telescope").register_extension {
  setup = function(config)
    ext_config = config or {}
  end,
  exports = {
    queries = function(opts)
      pickers.queries(with_config(opts))
    end,
    outputs = function(opts)
      pickers.outputs(with_config(opts))
    end,
  },
}
