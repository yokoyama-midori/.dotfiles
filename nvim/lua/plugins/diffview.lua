return {
  {
    "sindrets/diffview.nvim",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    opts = {
      enhanced_diff_hl = true,
    },
    keys = {
      { "<leader>gv", "<cmd>DiffviewOpen<cr>", desc = "Diff View" },
      { "<leader>gV", "<cmd>DiffviewClose<cr>", desc = "Close Diff View" },
    },
  },
}
