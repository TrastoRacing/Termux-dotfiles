return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        -- Show diagnostics via built-in virtual_lines on the current line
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
