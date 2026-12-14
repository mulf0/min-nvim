-- Runtime ftplugin uses tabs with sw=0 (falls back to 'tabstop'), so 4 here
-- gives 4-column indents while staying gofmt-compatible.
vim.opt_local.tabstop = 4
vim.opt_local.softtabstop = 4
