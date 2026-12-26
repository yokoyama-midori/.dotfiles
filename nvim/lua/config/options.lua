-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.opt.timeoutlen = 60000 -- <leader> 押したときにwhich-keyの表示を閉じないように

-- ヤンクをクリップボードに登録する
if vim.fn.has("wsl") == 1 then
  -- BOM付き UTF-16 で出力し、clip.exe に UTF-16LE として認識させる
  local copy = { "sh", "-c", "iconv -f UTF-8 -t UTF-16 | clip.exe" }
  local paste = {
    "powershell.exe",
    "-NoProfile",
    "-Command",
    "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; Get-Clipboard -Raw",
  }

  vim.g.clipboard = {
    name = "WslClipboard",
    copy = {
      ["+"] = copy,
      ["*"] = copy,
    },
    paste = {
      ["+"] = paste,
      ["*"] = paste,
    },
    cache_enabled = 0,
  }
  vim.opt.clipboard = "unnamedplus"
end
