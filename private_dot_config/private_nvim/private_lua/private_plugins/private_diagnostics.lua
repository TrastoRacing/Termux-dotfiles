return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        -- 100% native Neovim 0.13 diagnostics (wrapped virtual_lines, source labels, CursorHold debounce)
        virtual_text = false,
        virtual_lines = {
          current_line = true,
          source = true,
          overflow = "wrap",
        },
      },
    },
  },
}
