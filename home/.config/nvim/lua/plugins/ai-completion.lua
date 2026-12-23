-- Inline AI completion / ghost text (chapter 13).
--
-- Option A (recommended if you have a GitHub Copilot subscription):
--   enable the `ai.copilot` extra in :LazyExtras, restart, run :Copilot auth.
--   With vim.g.ai_cmp = false (set in options.lua) suggestions appear as ghost text and <Tab> accepts them.
--   <M-]> / <M-[> cycle suggestions. Nothing else is needed; this file only adds a toggle.
--
-- Option B (free): the `ai.codeium` extra (Windsurf). Enable it instead, restart, run :Codeium Auth.
--   Same ghost-text behaviour and the same <Tab> accept.
--
-- Do not enable both. Keep ghost text OFF during drills (see <leader>uA below).
return {
  {
    "zbirenbaum/copilot.lua",
    optional = true, -- only configures Copilot when the extra is enabled
    opts = function(_, opts)
      -- ch. 13: a toggle so you can silence suggestions while practicing
      Snacks.toggle({
        name = "Copilot suggestions",
        get = function()
          return not require("copilot.client").is_disabled()
        end,
        set = function(state)
          if state then
            require("copilot.command").enable()
          else
            require("copilot.command").disable()
          end
        end,
      }):map("<leader>uA")
      -- do not suggest inside the book's drills or in .env files
      opts.filetypes = vim.tbl_extend("force", opts.filetypes or {}, { text = false, sh = false })
      return opts
    end,
  },
}
