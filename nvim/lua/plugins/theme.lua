return {
  {
    "olimorris/onedarkpro.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      colors = {
        onedark = {
          bg = "#282c34",
          bg_panel = "#21252b",
          bg_cursorline = "#2c313c",
          bg_visual = "#3a3f4b",
          fg = "#abb2bf",
          fg_bright = "#e5e9f0",
          comment = "#5c6370",
          blue = "#61afef",
          pink = "#ff79c6",
          purple = "#c678dd",
          red = "#e06c75",
          green = "#98c379",
          yellow = "#e5c07b",
          cyan = "#56b6c2",
          orange = "#d19a66",
          border = "#6a7180",
        },
      },
      highlights = {
        -- Floating panels with solid background
        TelescopeNormal = { bg = "${bg_panel}" },
        TelescopeBorder = { fg = "${pink}", bg = "${bg_panel}" },
        TelescopePromptNormal = { bg = "${bg_panel}" },
        TelescopePromptBorder = { fg = "${pink}", bg = "${bg_panel}" },
        TelescopePreviewNormal = { bg = "${bg_panel}" },
        TelescopePreviewBorder = { fg = "${pink}", bg = "${bg_panel}" },
        TelescopeResultsNormal = { bg = "${bg_panel}" },
        TelescopeResultsBorder = { fg = "${pink}", bg = "${bg_panel}" },

        -- Which-key popup
        WhichKeyNormal = { bg = "${bg_panel}" },
        WhichKeyBorder = { fg = "${pink}", bg = "${bg_panel}" },
        WhichKeyFloat = { bg = "${bg_panel}" },

        -- Diagnostic floating popups
        DiagnosticFloatingError = { bg = "${bg_panel}" },
        DiagnosticFloatingWarn = { bg = "${bg_panel}" },
        DiagnosticFloatingInfo = { bg = "${bg_panel}" },
        DiagnosticFloatingHint = { bg = "${bg_panel}" },

        -- NeoTree (file explorer)
        NeoTreeNormal = { bg = "${bg_panel}" },
        NeoTreeNormalNC = { bg = "${bg_panel}" },
        NeoTreeBorder = { fg = "${pink}" },
        NeoTreeTitleBar = { fg = "${blue}", bg = "${bg_panel}" },

        -- Bufferline (tabs)
        BufferLineBackground = { bg = "${bg_panel}" },
        BufferLineSeparator = { fg = "${pink}" },
        BufferLineSeparatorSelected = { fg = "${pink}" },
        BufferLineSeparatorVisible = { fg = "${pink}" },

        -- Mason (package manager UI)
        MasonNormal = { bg = "${bg_panel}" },
        MasonBorder = { fg = "${pink}" },

        -- Noice (notifications/popups)
        NoicePopup = { bg = "${bg_panel}" },
        NoiceBorder = { fg = "${pink}" },
        NoiceCmdlinePopup = { bg = "${bg_panel}" },
        NoiceCmdlinePopupBorder = { fg = "${pink}" },

        -- Lazy.nvim UI
        LazyNormal = { bg = "${bg_panel}" },
        LazyBorder = { fg = "${pink}" },

        -- CursorLine and Visual with pink tint
        CursorLine = { bg = "${bg_cursorline}" },
        Visual = { bg = "${bg_visual}" },

        -- Git signs following the ecosystem pattern
        GitSignsAdd = { fg = "${green}" },
        GitSignsChange = { fg = "${yellow}" },
        GitSignsDelete = { fg = "${red}" },

        -- Diagnostics (same colors as p10k)
        DiagnosticError = { fg = "${red}" },
        DiagnosticWarn = { fg = "${yellow}" },
        DiagnosticInfo = { fg = "${cyan}" },
        DiagnosticHint = { fg = "${green}" },
        DiagnosticVirtualTextError = { fg = "${red}" },
        DiagnosticVirtualTextWarn = { fg = "${yellow}" },
        DiagnosticVirtualTextInfo = { fg = "${cyan}" },
        DiagnosticVirtualTextHint = { fg = "${green}" },

        -- Comments
        Comment = { fg = "${comment}", italic = true },

        -- LSP references
        LspReferenceText = { bg = "${bg_visual}" },
        LspReferenceRead = { bg = "${bg_visual}" },
        LspReferenceWrite = { bg = "${bg_visual}" },

        -- Statusline
        StatusLine = { bg = "NONE", fg = "${fg}" },
        StatusLineNC = { bg = "NONE", fg = "${comment}" },

        -- Tabline
        TabLine = { bg = "NONE", fg = "${comment}" },
        TabLineSel = { bg = "NONE", fg = "${pink}" },
        TabLineFill = { bg = "NONE" },
      },
      options = {
        cursorline = true,
        transparency = true,
        terminal_colors = true,
        lualine_transparency = true,
      },
      styles = {
        comments = "italic",
        keywords = "NONE",
        functions = "NONE",
        methods = "NONE",
        variables = "NONE",
        parameters = "NONE",
        conditionals = "NONE",
        constants = "NONE",
        types = "NONE",
        operators = "NONE",
        virtual_text = "NONE",
      },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "onedark",
    },
  },
}
