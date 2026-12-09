-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Neovim 0.12+ built-in textual Undotree
vim.cmd.packadd("nvim.undotree")
vim.keymap.set("n", "<leader>uu", "<cmd>Undotree<cr>", { desc = "Toggle Undotree (Built-in)" })

-- Neovim 0.13+ native :restart (with session) and :restart! (clean)
vim.keymap.set("n", "<leader>qr", "<cmd>restart<cr>", { desc = "Restart Neovim (with session)" })
vim.keymap.set("n", "<leader>qR", "<cmd>restart!<cr>", { desc = "Restart Neovim (clean)" })

-- Clear Neovim 0.13 native multicursors on Normal-mode <Esc>
-- (avoids <C-l> conflict with smart-splits without affecting Insert-mode <Esc>)
vim.keymap.set("n", "<esc>", function()
  local mc_ns = vim.api.nvim_get_namespaces()["nvim.multicursor"]
  if mc_ns then
    vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
  end
  vim.cmd("noh")
  LazyVim.cmp.actions.snippet_stop()
  return "<esc>"
end, { expr = true, desc = "Escape, clear search and multicursors" })

-- Live Neovim 0.13 instance switcher (:connect / serverlist) via fzf-lua
vim.keymap.set("n", "<leader>fS", "<cmd>FzfLua serverlist<cr>", { desc = "Neovim Instances (serverlist)" })
