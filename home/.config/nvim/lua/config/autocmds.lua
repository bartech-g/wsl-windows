-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
-- Added by the nvimbtw book (chapter 05).

local group = vim.api.nvim_create_augroup("nvimbtw", { clear = true })

-- Prose files: wrap, spell, and move by visual lines.
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "markdown", "gitcommit", "text" },
  callback = function(ev)
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
    vim.opt_local.linebreak = true
    vim.keymap.set({ "n", "x" }, "j", "gj", { buffer = ev.buf })
    vim.keymap.set({ "n", "x" }, "k", "gk", { buffer = ev.buf })
  end,
})

-- The book's drills are plain text; keep them undistracted (no spell, no wrap, no colorcolumn).
vim.api.nvim_create_autocmd("BufReadPost", {
  group = group,
  pattern = "*/playground/drills/*.txt",
  callback = function()
    vim.opt_local.spell = false
    vim.opt_local.wrap = false
    vim.opt_local.colorcolumn = ""
  end,
})

-- .env files are dotenv: highlight like shell, never spell-check.
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  group = group,
  pattern = { ".env", ".env.*" },
  callback = function()
    vim.bo.filetype = "sh"
    vim.opt_local.spell = false
  end,
})
