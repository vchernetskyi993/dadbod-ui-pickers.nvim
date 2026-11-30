# dadbod-ui-pickers.nvim

Pickers for [vim-dadbod-ui](https://github.com/kristijanhusak/vim-dadbod-ui):

- **queries**: saved queries and query buffers from *all* connections, not only the ones expanded or connected in the drawer. Shows the connection, the name and the query text, and previews the query. Opening a saved query attaches it to its connection, like opening it from the drawer does.
- **outputs**: query results (`*.dbout`), newest first, with the connection each query ran on, which DBUI itself does not record. Opens the result in the preview window, like the drawer does.

Pickers: [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim). [snacks.nvim](https://github.com/folke/snacks.nvim) and [fzf-lua](https://github.com/ibhagwan/fzf-lua) are planned.

## Requirements

- Neovim 0.10+
- [vim-dadbod](https://github.com/tpope/vim-dadbod) and
  [vim-dadbod-ui](https://github.com/kristijanhusak/vim-dadbod-ui)
- [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim)

## Installation

The plugin does not load vim-dadbod-ui itself; your plugin manager has to load it first.

With [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "vchernetskyi993/dadbod-ui-pickers.nvim",
  dependencies = {
    "kristijanhusak/vim-dadbod-ui",
    "nvim-telescope/telescope.nvim",
  },
  keys = {
    { "<leader>fq", "<cmd>Telescope dadbod_ui queries<cr>", desc = "DB queries" },
    { "<leader>fo", "<cmd>Telescope dadbod_ui outputs<cr>", desc = "DB outputs" },
  },
}
```

Outputs are recorded from when this plugin loads, so it has to load no later than vim-dadbod-ui. Add it as a dependency of vim-dadbod-ui in your vim-dadbod-ui spec, so it loads first however vim-dadbod-ui is loaded:

```lua
{
  "kristijanhusak/vim-dadbod-ui",
  dependencies = {
    "vchernetskyi993/dadbod-ui-pickers.nvim",
  },
  -- your cmd, keys, init, ...
}
```

## Usage

```vim
:Telescope dadbod_ui queries
:Telescope dadbod_ui outputs
```

```lua
require("dadbod-ui-pickers").queries()
require("dadbod-ui-pickers").outputs()
```

Telescope options go in `extensions.dadbod_ui` of telescope's setup, or are passed to either call:

```lua
require("dadbod-ui-pickers").queries(require("telescope.themes").get_dropdown())
```

## Configuration

```lua
require("dadbod-ui-pickers").setup {
  picker = "telescope", -- the only one for now
}
```

## Notes

- Outputs are tracked from vim-dadbod's `DBExecutePre` event, so only queries run after the plugin loaded are listed.
- Query buffers are matched to connections through DBUI's internal `b:dbui_db_key_name` (`<name>_<source>`), and saved queries through its `g:db_ui_save_location/<connection>/` layout. Both may change between DBUI versions.

## License

MIT
