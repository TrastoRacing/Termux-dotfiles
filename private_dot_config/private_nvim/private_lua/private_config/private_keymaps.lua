-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Built-in textual undotree
vim.cmd.packadd("nvim.undotree")
vim.keymap.set("n", "<leader>uu", "<cmd>Undotree<cr>", { desc = "Toggle Undotree" })

-- Restart keeping session or clean
vim.keymap.set("n", "<leader>qr", "<cmd>restart<cr>", { desc = "Restart Neovim (with session)" })
vim.keymap.set("n", "<leader>qR", "<cmd>restart!<cr>", { desc = "Restart Neovim (clean)" })

-- Clear multicursors on Normal-mode <Esc> (<C-l> is used by smart-splits)
vim.keymap.set("n", "<esc>", function()
  local mc_ns = vim.api.nvim_get_namespaces()["nvim.multicursor"]
  if mc_ns then
    vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
  end
  vim.cmd("noh")
  LazyVim.cmp.actions.snippet_stop()
  return "<esc>"
end, { expr = true, desc = "Escape, clear search and multicursors" })

-- Switch between running Neovim instances
vim.keymap.set("n", "<leader>fS", "<cmd>FzfLua serverlist<cr>", { desc = "Neovim Instances (serverlist)" })
