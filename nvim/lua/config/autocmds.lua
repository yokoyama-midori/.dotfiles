-- フォーカスが外れた時・インサートモードを抜けた時に自動保存
vim.api.nvim_create_autocmd({ "FocusLost", "InsertLeave" }, {
  pattern = "*",
  command = "update",
})

-- markdown で spell を無効にする
vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function()
    vim.opt_local.spell = false
  end,
})
