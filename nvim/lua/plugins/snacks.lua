return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        layout = {
          cycle = false, -- j/k でリストの端まで行ったら止まる
        },
        sources = {
          explorer = {
            ignored = true, -- .gitignore 対象を表示する
            watch = false, -- 更新されなくなる。有効だと検索が上手くいかないのでfalse
            layout = {
              -- explorer の幅を狭くする
              layout = {
                width = 25,
                min_width = 25,
              },
            },
          },
        },
      },
      lazygit = {
        -- lazygit を大きく表示する
        win = {
          width = 0,
          height = 0,
        },
      },
    },
  },
}
