-- Frontend tooling added by the nvimbtw book (chapters 06, 07).
-- The heavy lifting is done by LazyVim extras in lazyvim.json:
--   lang.typescript, lang.vue, lang.tailwind, lang.json, formatting.prettier,
--   linting.eslint, test.core, dap.core
-- This file adds the pieces those extras leave to you.
return {
  -- ch. 07: neotest adapter for Vitest (test.core gives the framework, this gives it eyes)
  {
    "nvim-neotest/neotest",
    dependencies = { "marilari88/neotest-vitest" },
    opts = {
      adapters = {
        ["neotest-vitest"] = {
          -- run vitest from the project that owns the test file
          vitestCommand = "npx vitest",
        },
      },
    },
  },

  -- ch. 07: emmet for HTML / Vue templates / CSS  (type  ul>li*3  then accept the completion)
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        emmet_language_server = {
          filetypes = { "html", "vue", "css", "scss", "javascriptreact", "typescriptreact" },
        },
      },
    },
  },

  -- ch. 06: make sure Mason has the frontend tools even before the first .ts file is opened
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "prettier", "js-debug-adapter", "emmet-language-server" })
    end,
  },

  -- ch. 06: vtsls tweaks on top of the extra: show all inlay hints, prefer non-relative imports
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        vtsls = {
          settings = {
            typescript = {
              preferences = { importModuleSpecifier = "non-relative" },
              inlayHints = { variableTypes = { enabled = true } },
            },
          },
        },
      },
    },
  },
}
