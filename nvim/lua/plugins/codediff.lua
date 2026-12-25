return {
  {
    "folke/snacks.nvim",
    keys = {
      { "<leader>gd", false },
      { "<leader>gD", false },
    },
  },
  {
    "esmuellert/codediff.nvim",
    cmd = "CodeDiff",
    opts = {
      diff = { layout = "inline", gutter_signs = true },
      explorer = { position = "left", width = 25 },
      history = { position = "left", width = 25 },
    },
    keys = {
      { "<leader>gL", "<cmd>CodeDiff history<cr>", desc = "Git Commit History" },
      { "<leader>gd", "<cmd>CodeDiff file HEAD<cr>", desc = "Git Diff Current File" },
      { "<leader>gD", "<cmd>CodeDiff HEAD<cr>", desc = "Git Diff All Files" },
    },
  },
}
