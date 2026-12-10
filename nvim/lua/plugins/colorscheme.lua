-- Colorscheme: catppuccin mocha
-- Plugin integrations come from catppuccin's auto_integrations and LazyVim's spec.
return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "mocha",
      custom_highlights = function(colors)
        local highlights = {
          Comment = { style = { "italic" } },
          ["@comment"] = { style = { "italic" } },
          CursorLine = { bg = colors.surface0 },
          CursorLineNr = { fg = colors.peach, style = { "bold" } },
          NoiceMini = { fg = colors.text, bg = colors.mantle },
        }
        for _, level in ipairs({ "Trace", "Debug", "Info", "Warn", "Error" }) do
          highlights["SnacksNotifier" .. level] = { fg = colors.text, bg = colors.mantle }
        end
        return highlights
      end,
    },
  },
}
