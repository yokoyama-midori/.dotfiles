return {
  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      -- markdownlint-cli2 の設定を nvim の設定ディレクトリから読み込む
      local lint = require("lint")
      lint.linters["markdownlint-cli2"].args = {
        "--config",
        vim.fn.stdpath("config") .. "/lint/markdownlint-cli2.jsonc",
        "-",
      }
      return opts
    end,
  },
}
