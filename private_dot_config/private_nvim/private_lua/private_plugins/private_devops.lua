-- Early filetype registration so LSP, Treesitter, and nvim-lint bind on buffer open
vim.treesitter.language.register("bash", "dotenv")

local function is_ansible_project(bufnr)
  return vim.fs.root(bufnr, { "ansible.cfg", ".ansible-lint" }) ~= nil
end

vim.filetype.add({
  filename = {
    [".env"] = "dotenv",
    ["docker-compose.yml"] = "yaml.docker-compose",
    ["docker-compose.yaml"] = "yaml.docker-compose",
    ["compose.yml"] = "yaml.docker-compose",
    ["compose.yaml"] = "yaml.docker-compose",
  },
  pattern = {
    [".*%.env%.[%w_.-]+"] = { "dotenv", { priority = 10 } },
    ["docker%-compose%.[^/]+%.ya?ml"] = { "yaml.docker-compose", { priority = 10 } },
    [".*/docker%-compose%.[^/]+%.ya?ml"] = { "yaml.docker-compose", { priority = 10 } },
    ["compose%.[^/]+%.ya?ml"] = { "yaml.docker-compose", { priority = 10 } },
    [".*/compose%.[^/]+%.ya?ml"] = { "yaml.docker-compose", { priority = 10 } },
    [".*/playbooks/.*%.ya?ml"] = { "yaml.ansible", { priority = 5 } },
    ["site%.ya?ml"] = {
      function(_, bufnr)
        if is_ansible_project(bufnr) then
          return "yaml.ansible"
        end
      end,
      { priority = 5 },
    },
    [".*/site%.ya?ml"] = {
      function(_, bufnr)
        if is_ansible_project(bufnr) then
          return "yaml.ansible"
        end
      end,
      { priority = 5 },
    },
  },
})

return {
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        yaml = { "yamllint" },
        ["yaml.docker-compose"] = { "yamllint" },
        -- ansible-lint runs yamllint internally; skip duplicate YAML diagnostics
        ["yaml.ansible"] = { "ansible_lint" },
        dotenv = { "dotenv_linter" },
      },
    },
  },

  {
    "cenk1cenk2/schema-companion.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      {
        "<leader>cy",
        function()
          require("schema-companion").select_schema()
        end,
        desc = "Select YAML/K8s Schema",
      },
      {
        "<leader>cY",
        function()
          require("schema-companion").select_matching_schema()
        end,
        desc = "Select Matching Schema (K8s/CRD)",
      },
    },
  },

  {
    "neovim/nvim-lspconfig",
    dependencies = { "cenk1cenk2/schema-companion.nvim" },
    opts = function(_, opts)
      local sc = require("schema-companion")
      opts.servers = opts.servers or {}

      -- Use Termux native helm_ls binary (pkg install helm-ls)
      opts.servers.helm_ls = vim.tbl_deep_extend("force", opts.servers.helm_ls or {}, {
        mason = false,
      })

      opts.servers.yamlls = sc.setup_client(
        sc.adapters.yamlls.setup({
          sources = {
            sc.sources.matchers.kubernetes.setup({ version = "master" }),
            sc.sources.lsp.setup(),
            sc.sources.schemas.setup({
              {
                name = "Kubernetes master",
                uri = "https://raw.githubusercontent.com/yannh/kubernetes-json-schema/master/master-standalone-strict/all.json",
              },
            }),
          },
        }),
        opts.servers.yamlls or {}
      )

      opts.servers.helm_ls = sc.setup_client(
        sc.adapters.helmls.setup({
          sources = {
            sc.sources.matchers.kubernetes.setup({ version = "master" }),
          },
        }),
        opts.servers.helm_ls
      )
    end,
  },

  {
    "ph1losof/ecolog.nvim",
    branch = "v1",
    event = "VeryLazy",
    cmd = { "EcologSelect", "EcologPeek", "EcologGoto", "EcologRefresh" },
    opts = {
      env_file_patterns = { ".env", ".env.*", "*.env" },
      load_shell = false,
      types = true,
      integrations = {
        blink_cmp = true,
        fzf = true,
      },
      shelter = {
        configuration = {
          mask_char = "*",
        },
        modules = {
          cmp = true,
          peek = false,
          -- cloak.nvim keeps ownership of buffer masking on .env* files
          files = false,
          fzf = true,
          fzf_previewer = true,
          snacks = true,
          snacks_previewer = true,
        },
      },
    },
    keys = {
      { "<leader>ce", "<cmd>EcologSelect<cr>", desc = "Ecolog: Select .env" },
      { "<leader>cE", "<cmd>EcologPeek<cr>", desc = "Ecolog: Peek Env Var" },
    },
  },

  {
    "saghen/blink.cmp",
    optional = true,
    opts = {
      sources = {
        default = { "ecolog" },
        providers = {
          ecolog = {
            name = "ecolog",
            module = "ecolog.integrations.cmp.blink_cmp",
            -- Avoid ecolog.nvim warnings on compound filetypes (yaml.docker-compose, yaml.ansible)
            enabled = function()
              local ft = vim.bo.filetype
              return ft ~= "" and not ft:find("%.")
            end,
          },
        },
      },
    },
  },

  {
    "folke/which-key.nvim",
    optional = true,
    opts = {
      spec = {
        { "<leader>k", group = "k8s/sops" },
      },
    },
  },

  {
    "folke/snacks.nvim",
    optional = true,
    init = function()
      require("config.sops").setup()
    end,
    keys = {
      {
        "<leader>kk",
        function()
          Snacks.terminal("k9s")
        end,
        desc = "K9s (Kubernetes TUI)",
      },
      { "<leader>ks", "<cmd>SopsDecrypt<cr>", desc = "SOPS: Decrypt in memory" },
      { "<leader>kS", "<cmd>SopsEncrypt<cr>", desc = "SOPS: Encrypt buffer" },
    },
  },
}
