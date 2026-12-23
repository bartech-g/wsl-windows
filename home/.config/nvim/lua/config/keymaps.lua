-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Added by the nvimbtw book. Each one is explained in the chapter noted.

local map = vim.keymap.set

-- ch. 02: keep the cursor centered when jumping half pages and between search results
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")

-- ch. 02: paste over a selection without losing the register (the deleted text goes to the black hole)
map("x", "<leader>p", [["_dP]], { desc = "Paste without yanking" })

-- ch. 04: copy the current file's path (relative to the project) to the clipboard
map("n", "<leader>fy", function()
  local p = vim.fn.expand("%:.")
  vim.fn.setreg("+", p)
  vim.notify("Copied " .. p)
end, { desc = "Copy relative file path" })

-- ch. 05: toggle relative numbers (your first exercise; LazyVim also has <leader>uL)
map("n", "<leader>tn", function()
  vim.wo.relativenumber = not vim.wo.relativenumber
end, { desc = "Toggle relative number" })

-- ch. 07: run a package.json script in the floating terminal (picker over "scripts")
map("n", "<leader>cP", function()
  local root = LazyVim.root()
  local pkg = root .. "/package.json"
  local f = io.open(pkg, "r")
  if not f then
    return vim.notify("No package.json at " .. root, vim.log.levels.WARN)
  end
  local ok, data = pcall(vim.json.decode, f:read("*a"))
  f:close()
  if not ok or type(data.scripts) ~= "table" then
    return vim.notify("No scripts in package.json", vim.log.levels.WARN)
  end
  local names = vim.tbl_keys(data.scripts)
  table.sort(names)
  vim.ui.select(names, {
    prompt = "Run script",
    format_item = function(n) return n .. "  →  " .. data.scripts[n] end,
  }, function(choice)
    if not choice then return end
    local pm = vim.uv.fs_stat(root .. "/pnpm-lock.yaml") and "pnpm"
      or vim.uv.fs_stat(root .. "/bun.lockb") and "bun"
      or "npm"
    Snacks.terminal({ pm, "run", choice }, { cwd = root, interactive = true })
  end)
end, { desc = "Run package.json script" })

-- ch. 09: quick access to a horizontal terminal at the bottom (in addition to the floating <C-/>)
map("n", "<leader>fh", function()
  Snacks.terminal(nil, { cwd = LazyVim.root(), win = { position = "bottom", height = 0.3 } })
end, { desc = "Terminal (bottom split)" })

-- ch. 10: search and replace the word under the cursor in the whole file, with confirmation
map("n", "<leader>sR", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gc<Left><Left><Left>]], { desc = "Replace word under cursor (file)" })
