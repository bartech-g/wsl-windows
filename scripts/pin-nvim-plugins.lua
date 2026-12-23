-- Check out every installed plugin at the commit saved in lazy-lock.json.
-- Usage: nvim -l pin-nvim-plugins.lua <lazy-lock.json>
local lock = vim.json.decode(table.concat(vim.fn.readfile(arg[1]), "\n"))
local root = vim.fn.stdpath("data") .. "/lazy/"

local jobs = {}
for name, entry in pairs(lock) do
  local dir = root .. name
  if vim.uv.fs_stat(dir) then
    jobs[name] = vim.system({ "git", "-C", dir, "checkout", "--quiet", "--force", "--detach", entry.commit })
  else
    jobs[name] = false
  end
end

local failed = {}
for name, job in pairs(jobs) do
  if not job or job:wait(60000).code ~= 0 then
    table.insert(failed, name)
  end
end

if #failed > 0 then
  table.sort(failed)
  print("Not at the saved version: " .. table.concat(failed, ", "))
  os.exit(1)
end
