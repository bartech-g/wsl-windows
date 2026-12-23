-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Added by the nvimbtw book (chapter 04/05/13). Every line is optional; delete what you dislike.

-- AI ghost text (chapter 13): show Copilot/Codeium suggestions inline as virtual text and accept with <Tab>,
-- instead of mixing them into the completion menu. Set to true if you prefer them as menu items.
vim.g.ai_cmp = false

-- Prettier runs even when a project has no .prettierrc (LazyVim default). Set true to require a config file.
vim.g.lazyvim_prettier_needs_config = false

-- Keep more context around the cursor while scrolling (LazyVim default is 4).
vim.opt.scrolloff = 8

-- Persistent undo across sessions is already on in LazyVim (undofile). Keep more of it.
vim.opt.undolevels = 20000

-- Show a subtle guide at the typical line length for prose and code reviews.
-- vim.opt.colorcolumn = "100"

-- Spell check languages (used by <leader>us and in Markdown / git commits).
vim.opt.spelllang = { "en" }

-- WSL clipboard fallback. WSLg already provides wl-copy/wl-paste, which Neovim detects automatically.
-- Only uncomment this block if `:checkhealth` says no clipboard provider is available:
-- vim.g.clipboard = {
--   name = "win32yank",
--   copy = { ["+"] = "win32yank.exe -i --crlf", ["*"] = "win32yank.exe -i --crlf" },
--   paste = { ["+"] = "win32yank.exe -o --lf", ["*"] = "win32yank.exe -o --lf" },
--   cache_enabled = 0,
-- }
