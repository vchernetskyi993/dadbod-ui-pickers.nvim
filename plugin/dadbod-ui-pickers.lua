if vim.g.loaded_dadbod_ui_pickers then
  return
end
vim.g.loaded_dadbod_ui_pickers = true

-- Track query outputs from the start, whether or not a picker was opened.
-- Cheap: the module is only required once a query actually runs.
vim.api.nvim_create_autocmd("User", {
  group = vim.api.nvim_create_augroup("DadbodUiPickers", {}),
  pattern = "*/DBExecutePre",
  callback = function(args)
    require("dadbod-ui-pickers.sources.outputs").record(args.match)
  end,
})
