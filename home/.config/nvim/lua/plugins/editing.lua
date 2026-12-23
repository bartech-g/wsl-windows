-- Editing helpers added by the nvimbtw book (chapters 04, 09, 10).
-- mini.surround and yanky come from the LazyVim extras `coding.mini-surround` and `coding.yanky`
-- (listed in lazyvim.json), so they are not declared here.
return {
  -- ch. 04: a second colorscheme to try with <leader>uC
  { "catppuccin/nvim", name = "catppuccin", lazy = true },

  -- ch. 04: smoother experience on WSL: disable the scroll animation (comment out if you like it)
  { "folke/snacks.nvim", opts = { scroll = { enabled = false } } },

  -- ch. 09: seamless <C-h/j/k/l> across Neovim windows AND tmux panes.
  -- Uncomment once tmux is part of your daily layout. Requires the matching tmux bindings
  -- (see the plugin README; the shipped tmux.conf uses prefix+hjkl instead, so both work without it).
  -- {
  --   "christoomey/vim-tmux-navigator",
  --   cmd = { "TmuxNavigateLeft", "TmuxNavigateDown", "TmuxNavigateUp", "TmuxNavigateRight" },
  --   keys = {
  --     { "<c-h>", "<cmd>TmuxNavigateLeft<cr>" },
  --     { "<c-j>", "<cmd>TmuxNavigateDown<cr>" },
  --     { "<c-k>", "<cmd>TmuxNavigateUp<cr>" },
  --     { "<c-l>", "<cmd>TmuxNavigateRight<cr>" },
  --   },
  -- },

  -- ch. 10: extra treesitter parsers used by the playground and by REST files
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      vim.list_extend(opts.ensure_installed, { "graphql", "http", "scss", "dockerfile" })
    end,
  },
}
