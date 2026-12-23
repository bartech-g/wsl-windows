-- In-editor AI chat and inline edits (chapter 13): olimorris/codecompanion.nvim
--
-- Adapters configured here:
--   anthropic  → Claude via the API. Needs  export ANTHROPIC_API_KEY=...  in your shell.
--   ollama     → local models, offline, free. Uses the model set below (pull it once: ollama pull qwen2.5-coder:7b).
--   claude_code (ACP) → drives the Claude Code CLI from the chat buffer, using your Claude subscription login.
--
-- The default chat adapter is anthropic when the key is set, otherwise ollama, so the plugin always works.
-- Commands: :CodeCompanionChat   :CodeCompanionChat Toggle   :CodeCompanionActions   :CodeCompanion <prompt>
-- Keys (this file): <leader>aq chat toggle  <leader>aQ new chat  <leader>ai inline prompt  <leader>aA actions
-- In the chat buffer: <CR> send, q stop, gx clear, ga change adapter, ? help.
local has_anthropic = vim.env.ANTHROPIC_API_KEY ~= nil and vim.env.ANTHROPIC_API_KEY ~= ""
local default_adapter = has_anthropic and "anthropic" or "ollama"

return {
  {
    "olimorris/codecompanion.nvim",
    cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions", "CodeCompanionCmd" },
    dependencies = { "nvim-lua/plenary.nvim", "nvim-treesitter/nvim-treesitter" },
    opts = {
      interactions = {
        chat = { adapter = default_adapter },
        inline = { adapter = default_adapter },
        cmd = { adapter = default_adapter },
      },
      adapters = {
        http = {
          anthropic = function()
            return require("codecompanion.adapters").extend("anthropic", {
              env = { api_key = "ANTHROPIC_API_KEY" },
              schema = { model = { default = "claude-sonnet-5" } },
            })
          end,
          ollama = function()
            return require("codecompanion.adapters").extend("ollama", {
              env = { url = "http://127.0.0.1:11434" },
              schema = {
                model = { default = "qwen2.5-coder:7b" },
                num_ctx = { default = 16384 },
              },
            })
          end,
        },
        acp = {
          claude_code = function()
            -- uses the Claude Code CLI already installed and logged in on this machine
            return require("codecompanion.adapters").extend("claude_code", {})
          end,
        },
      },
      display = {
        chat = { window = { layout = "vertical", width = 0.4 } },
      },
    },
    keys = {
      { "<leader>aq", "<cmd>CodeCompanionChat Toggle<cr>", mode = { "n", "v" }, desc = "CodeCompanion chat" },
      { "<leader>aQ", "<cmd>CodeCompanionChat<cr>", mode = { "n", "v" }, desc = "CodeCompanion new chat" },
      { "<leader>aA", "<cmd>CodeCompanionActions<cr>", mode = { "n", "v" }, desc = "CodeCompanion actions" },
      { "<leader>ai", ":CodeCompanion ", mode = { "n", "v" }, desc = "CodeCompanion inline prompt" },
      { "<leader>ao", "<cmd>CodeCompanionChat ollama<cr>", mode = { "n", "v" }, desc = "Chat with local Ollama" },
    },
  },
  -- which-key group label for everything under <leader>a
  { "folke/which-key.nvim", opts = { spec = { { "<leader>a", group = "ai", mode = { "n", "v" } } } } },
}
