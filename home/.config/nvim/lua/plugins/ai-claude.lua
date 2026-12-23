-- Claude Code inside Neovim (chapter 12).
-- The `ai.claudecode` extra in lazyvim.json installs coder/claudecode.nvim with these default keys:
--   <leader>ac toggle   <leader>af focus   <leader>ar resume   <leader>aC continue
--   <leader>ab add current buffer   <leader>as (visual) send selection   <leader>as (in a file tree) add file
--   <leader>aa accept diff   <leader>ad deny diff
-- This file only adjusts options. See :h claudecode (via <leader>sh) for the full list.
return {
  {
    "coder/claudecode.nvim",
    opts = {
      -- Claude opens on the right, 35% wide, using the snacks terminal (integrates with <C-/> and friends).
      terminal = {
        split_side = "right",
        split_width_percentage = 0.35,
        provider = "snacks",
        auto_close = true,
      },
      -- Diffs Claude proposes open as a vertical split next to the file; accept with <leader>aa, deny with <leader>ad.
      diff_opts = {
        layout = "vertical",
        open_in_new_tab = false,
        auto_resize_terminal = true,
      },
      -- Keep the cursor in the editor after sending a selection; focus Claude explicitly with <leader>af.
      focus_after_send = false,
      track_selection = true,
      log_level = "warn",
    },
    keys = {
      -- ch. 12: send the current diagnostic line as context in one key
      {
        "<leader>ax",
        function()
          local d = vim.diagnostic.get(0, { lnum = vim.api.nvim_win_get_cursor(0)[1] - 1 })[1]
          if not d then
            return vim.notify("No diagnostic on this line", vim.log.levels.WARN)
          end
          vim.cmd("ClaudeCodeAdd % " .. (d.lnum + 1) .. "-" .. (d.end_lnum + 1))
          vim.cmd("ClaudeCodeFocus")
        end,
        desc = "Send diagnostic line to Claude",
      },
    },
  },
}
