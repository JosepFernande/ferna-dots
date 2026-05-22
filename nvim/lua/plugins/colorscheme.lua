return {
  {
    "rebelot/kanagawa.nvim",
    lazy = true,
    opts = {
      transparent = true,
      terminalColors = true,
      theme = "wave",
      background = {
        dark = "wave",
        light = "lotus",
      },
    },
  },

  {
    "Gentleman-Programming/gentleman-kanagawa-blur",
    name = "gentleman-kanagawa-blur",
    priority = 1000,
    lazy = false,
    config = function()
      vim.cmd("colorscheme gentleman-kanagawa-blur")

      -- Keep your WezTerm wallpaper/gradient visible
      vim.api.nvim_set_hl(0, "Normal", { bg = "NONE" })
      vim.api.nvim_set_hl(0, "NormalNC", { bg = "NONE" })
      vim.api.nvim_set_hl(0, "SignColumn", { bg = "NONE" })
      vim.api.nvim_set_hl(0, "EndOfBuffer", { bg = "NONE", fg = "#23272e" })

      -- Avoid monocromatic look while preserving readability
      vim.api.nvim_set_hl(0, "LineNr", { fg = "#c678dd", bg = "NONE" })
      vim.api.nvim_set_hl(0, "CursorLineNr", { fg = "#ff5370", bold = true, bg = "NONE" })
      vim.api.nvim_set_hl(0, "WinSeparator", { fg = "#c678dd", bg = "NONE" })

      -- Keep floating UI readable over transparency
      vim.api.nvim_set_hl(0, "NormalFloat", { bg = "#23272e", fg = "#e06c75" })
      vim.api.nvim_set_hl(0, "FloatBorder", { bg = "#23272e", fg = "#c678dd" })
      vim.api.nvim_set_hl(0, "Pmenu", { bg = "#23272e", fg = "#e06c75" })
      vim.api.nvim_set_hl(0, "PmenuSel", { bg = "#c678dd", fg = "#23272e", bold = true })
      vim.api.nvim_set_hl(0, "PmenuThumb", { bg = "#ff5370" })
      vim.api.nvim_set_hl(0, "TelescopeNormal", { bg = "#23272e", fg = "#e06c75" })
      vim.api.nvim_set_hl(0, "TelescopeBorder", { bg = "#23272e", fg = "#c678dd" })
    end,
  },

  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "gentleman-kanagawa-blur",
    },
  },
}
