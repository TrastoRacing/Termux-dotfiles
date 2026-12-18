return {
  {
    "okuuva/auto-save.nvim",
    cmd = "ASToggle",
    event = { "InsertLeave", "TextChanged" },
    opts = {
      enabled = true,
      trigger_events = {
        immediate_save = { "BufLeave", "FocusLost", "QuitPre", "VimSuspend" },
        defer_save = { "InsertLeave", "TextChanged" },
        cancel_deferred_save = { "InsertEnter" },
      },
      condition = function(buf)
        local bo = vim.bo[buf]
        if bo.buftype ~= "" or not bo.modifiable or vim.api.nvim_buf_get_name(buf) == "" then
          return false
        end
        if vim.b[buf].sops_decrypted then
          return false
        end
        if vim.tbl_contains({ "directory", "gitcommit", "gitrebase" }, bo.filetype) then
          return false
        end
        return true
      end,
      write_all_buffers = false,
      debounce_delay = 1000,
    },
    keys = {
      { "<leader>uv", "<cmd>ASToggle<cr>", desc = "Toggle Auto-Save" },
    },
  },
}
