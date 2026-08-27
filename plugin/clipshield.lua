if vim.g.loaded_clipshield then return end
vim.g.loaded_clipshield = true

local clipshield = require("clipshield")
clipshield.bootstrap()

vim.api.nvim_create_user_command("YankRaw", function(opts)
  clipshield.yank_raw_range(opts.line1, opts.line2)
end, { range = true, desc = "Yank to the clipboard without masking Secrets" })

vim.api.nvim_create_user_command("ClipshieldAdd", function()
  clipshield.add_selection()
end, { range = true, desc = "Add the selection to the Watchlist" })

vim.api.nvim_create_user_command("ClipshieldList", function()
  clipshield.open()
end, { desc = "Open the Watchlist" })

vim.api.nvim_create_user_command("ClipshieldDelete", function()
  clipshield.delete()
end, { desc = "Remove an entry from the Watchlist" })
