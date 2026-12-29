-- LSP, Formatting & Treesitter plugins
-- LazyVim manages: nvim-lspconfig, mason, conform, treesitter
local function js_formatters(bufnr)
  if vim.fs.root(bufnr, { "deno.json", "deno.jsonc" }) then
    return { "deno_fmt" }
  end
  return { "prettier" }
end

return {
  -- nvim-lspconfig: Configure servers and diagnostics
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        virtual_text = false,
        virtual_lines = { current_line = true },
        -- Keep LazyVim's visible severity signs, underline and insert-mode policy.
        float = { border = "rounded" },
      },
      servers = {
        ["*"] = {
          keys = {
            {
              "K",
              vim.lsp.buf.hover,
              desc = "Hover",
              has = "hover",
              enabled = function(buf)
                return vim.bo[buf].filetype ~= "rust"
              end,
            },
            {
              "<leader>cC",
              function()
                vim.lsp.codelens.enable(false, { bufnr = 0 })
                vim.lsp.codelens.enable(true, { bufnr = 0 })
              end,
              desc = "Refresh CodeLens",
              has = "codeLens",
            },
          },
        },
        copilot = { enabled = false },
        -- lua_ls: LazyVim and lazydev.nvim provide Neovim types; no manual workspace.library.
        -- Web
        html = {},
        cssls = {},
        emmet_language_server = {}, -- maintained successor of emmet_ls
        -- Shell
        bashls = {},
        -- Go linting comes from the go extra (nvim-lint golangci-lint); golangci_lint_ls would duplicate it.
      },
    },
  },

  -- conform.nvim: Override formatters (let LazyVim manage format-on-save via <leader>uf)
  -- LazyVim already sets lua/sh; the terraform extra sets terraform.
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        typescript = js_formatters,
        javascript = js_formatters,
        typescriptreact = js_formatters,
        javascriptreact = js_formatters,
        bash = { "shfmt" },
        python = { "ruff_organize_imports", "ruff_format" },
        rust = { "rustfmt" },
        yaml = { "prettier" },
        ["yaml.docker-compose"] = { "prettier" },
        json = { "prettier" },
        markdown = { "prettier_markdown" },
      },
      formatters = {
        prettier_markdown = {
          inherit = "prettier",
          prepend_args = { "--prose-wrap", "never" },
        },
      },
    },
  },

  -- mason.nvim: Add only CLI tools. LSP servers are installed by mason-lspconfig
  -- from nvim-lspconfig's server names, so listing their Mason package names here
  -- can race LazyVim's LSP installer.
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = LazyVim.dedup(vim.list_extend(opts.ensure_installed or {}, {
        "prettier",
        "deno",
        "shellcheck",
      }))
    end,
  },

  -- nvim-lint: Disable markdownlint (too noisy for READMEs, CLAUDE.md, Marp slides)
  {
    "mfussenegger/nvim-lint",
    opts = { linters_by_ft = { markdown = {} } },
  },

  -- treesitter: LazyVim core and the language extras already install every parser
  -- this config needs except css. opts_extend appends to ensure_installed.
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "css" } },
  },
}
