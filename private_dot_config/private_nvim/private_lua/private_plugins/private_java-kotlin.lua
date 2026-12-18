return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- Mason points to an expired Eclipse snapshot URL (404); use the local ~/.local/bin/jdtls install instead
        jdtls = {
          mason = false,
        },
        kotlin_language_server = {
          cmd_env = {
            JAVA_OPTS = "-Xms128m -Xmx1G",
          },
          settings = {
            kotlin = {
              hints = {
                typeHints = true,
                parameterHints = true,
                chainedHints = false,
              },
            },
          },
        },
      },
    },
  },

  {
    "mfussenegger/nvim-jdtls",
    opts = function(_, opts)
      local jdtls_bin = vim.fn.exepath("jdtls")
      if jdtls_bin == "" then
        jdtls_bin = vim.fn.expand("~/.local/bin/jdtls")
      end

      local cmd = {
        jdtls_bin,
        -- Cap heap for Android tablets (-Xms128m overrides jdtls.py's internal -Xms1G)
        "--jvm-arg=-Xms128m",
        "--jvm-arg=-Xmx1G",
        "--jvm-arg=-XX:+UseG1GC",
        "--jvm-arg=-XX:+UseStringDeduplication",
      }

      local lombok_jar = vim.fn.expand("~/.local/share/jdtls/lombok.jar")
      if vim.fn.filereadable(lombok_jar) ~= 1 then
        lombok_jar = vim.fn.expand("$MASON/share/jdtls/lombok.jar")
      end
      if vim.fn.filereadable(lombok_jar) == 1 then
        table.insert(cmd, "--jvm-arg=-javaagent:" .. lombok_jar)
      end

      opts.cmd = cmd
      opts.settings = vim.tbl_deep_extend("force", opts.settings or {}, {
        java = {
          signatureHelp = { enabled = true },
          contentProvider = { preferred = "fernflower" },
          sources = {
            organizeImports = {
              starThreshold = 9999,
              staticStarThreshold = 9999,
            },
          },
        },
      })
    end,
  },

  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      if not vim.tbl_contains(opts.ensure_installed, "kotlin-debug-adapter") then
        table.insert(opts.ensure_installed, "kotlin-debug-adapter")
      end
    end,
  },

  {
    "jay-babu/mason-nvim-dap.nvim",
    optional = true,
    -- Prevent automatic downloads of native debug adapters incompatible with Android/Termux
    opts = {
      automatic_installation = false,
    },
  },
}
