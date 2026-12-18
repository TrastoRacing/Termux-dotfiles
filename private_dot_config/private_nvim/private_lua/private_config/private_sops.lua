local M = {}

local augroup = vim.api.nvim_create_augroup("UserSopsInMemory", { clear = true })

local function notify(msg, level)
  vim.notify("[SOPS] " .. msg, level or vim.log.levels.INFO)
end

local function extract_age_recipients(lines)
  local recipients = {}
  local seen = {}
  for _, line in ipairs(lines) do
    if line:match("sops") or line:match("recipient") or line:match("^%s*%- age1") then
      for key in line:gmatch("(age1[0-9a-z]+)") do
        if not seen[key] then
          seen[key] = true
          table.insert(recipients, key)
        end
      end
    end
  end
  return recipients
end

local function run_sops(args, stdin_text)
  return vim.system(vim.list_extend({ "sops" }, args), {
    stdin = stdin_text,
    text = true,
  }):wait()
end

local function encrypt_text(file, text, age_recipients)
  local cfg = vim.fs.find(".sops.yaml", { path = vim.fs.dirname(file), upward = true })[1]
  local base_args = cfg and { "--config", cfg, "encrypt", "--filename-override", file, "/dev/stdin" }
    or { "encrypt", "--filename-override", file, "/dev/stdin" }
  local res = run_sops(base_args, text)
  if res.code ~= 0 and age_recipients and #age_recipients > 0 then
    res = run_sops({ "encrypt", "--age", table.concat(age_recipients, ","), "--filename-override", file, "/dev/stdin" }, text)
  end
  return res
end

local function buffer_text(bufnr)
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local text = table.concat(lines, "\n")
  if vim.bo[bufnr].eol then
    text = text .. "\n"
  end
  return text
end

local function write_raw(file, content)
  local fd, err = vim.uv.fs_open(file, "w", 384) -- 0600
  if not fd then
    return false, err
  end
  local ok, werr = vim.uv.fs_write(fd, content, 0)
  vim.uv.fs_close(fd)
  if not ok then
    return false, werr
  end
  return true, nil
end

local function decrypt_buffer(bufnr)
  if vim.fn.executable("sops") ~= 1 then
    notify("Binary 'sops' was not found in PATH.", vim.log.levels.ERROR)
    return
  end

  local file = vim.api.nvim_buf_get_name(bufnr)
  if file == "" then
    notify("Current buffer has no file path.", vim.log.levels.WARN)
    return
  end
  if vim.b[bufnr].sops_decrypted then
    notify("This buffer is already decrypted in memory.", vim.log.levels.INFO)
    return
  end

  local orig_lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local age_recipients = extract_age_recipients(orig_lines)
  local res = run_sops({ "decrypt", "--filename-override", file, "/dev/stdin" }, buffer_text(bufnr))
  if res.code ~= 0 then
    notify("Decryption failed: " .. vim.trim(res.stderr or ""), vim.log.levels.ERROR)
    return
  end

  -- Disable disk artifacts so plaintext never leaks while editing
  vim.bo[bufnr].swapfile = false
  vim.bo[bufnr].undofile = false
  vim.b[bufnr].sops_decrypted = true
  vim.b[bufnr].sops_age_recipients = age_recipients

  local out_lines = vim.split(res.stdout or "", "\n", { plain = true })
  if #out_lines > 0 and out_lines[#out_lines] == "" then
    table.remove(out_lines)
  end
  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, out_lines)
  vim.bo[bufnr].modified = false

  vim.api.nvim_clear_autocmds({ group = augroup, buffer = bufnr })
  vim.api.nvim_create_autocmd("BufWriteCmd", {
    group = augroup,
    buffer = bufnr,
    callback = function(ev)
      local path = vim.api.nvim_buf_get_name(ev.buf)
      local enc = encrypt_text(path, buffer_text(ev.buf), vim.b[ev.buf].sops_age_recipients)
      if enc.code ~= 0 then
        notify("Encryption failed on save: " .. vim.trim(enc.stderr or ""), vim.log.levels.ERROR)
        return
      end
      local ok, werr = write_raw(path, enc.stdout or "")
      if not ok then
        notify("Failed writing encrypted file: " .. tostring(werr), vim.log.levels.ERROR)
        return
      end
      vim.bo[ev.buf].modified = false
      notify("Saved encrypted ciphertext to disk (buffer remains decrypted in memory).")
    end,
  })

  notify("Decrypted in memory. Writing with :w will re-encrypt on disk.")
end

local function encrypt_buffer(bufnr)
  if vim.fn.executable("sops") ~= 1 then
    notify("Binary 'sops' was not found in PATH.", vim.log.levels.ERROR)
    return
  end

  local file = vim.api.nvim_buf_get_name(bufnr)
  if file == "" then
    notify("Current buffer has no file path.", vim.log.levels.WARN)
    return
  end

  local enc = encrypt_text(file, buffer_text(bufnr), vim.b[bufnr].sops_age_recipients)
  if enc.code ~= 0 then
    notify("Encryption failed: " .. vim.trim(enc.stderr or ""), vim.log.levels.ERROR)
    return
  end

  local ok, werr = write_raw(file, enc.stdout or "")
  if not ok then
    notify("Failed writing encrypted file: " .. tostring(werr), vim.log.levels.ERROR)
    return
  end

  vim.api.nvim_clear_autocmds({ group = augroup, buffer = bufnr })
  vim.b[bufnr].sops_decrypted = false
  vim.b[bufnr].sops_age_recipients = nil

  local out_lines = vim.split(enc.stdout or "", "\n", { plain = true })
  if #out_lines > 0 and out_lines[#out_lines] == "" then
    table.remove(out_lines)
  end
  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, out_lines)
  vim.bo[bufnr].modified = false
  notify("Encrypted ciphertext written and reloaded into buffer.")
end

function M.setup()
  vim.api.nvim_create_user_command("SopsDecrypt", function()
    decrypt_buffer(vim.api.nvim_get_current_buf())
  end, { desc = "Decrypt SOPS file in memory only" })

  vim.api.nvim_create_user_command("SopsEncrypt", function()
    encrypt_buffer(vim.api.nvim_get_current_buf())
  end, { desc = "Encrypt buffer with SOPS and write to disk" })
end

return M
