-- import global vim settings
require("settings")

-- import key mappings
require("keymaps")

-- import custom commands
require("commands")

-- import autocommands
require("autocmds")

-- load lazy package manager
require("config.lazy")

-- settings after loading plugins
vim.cmd('colorscheme olive')
vim.opt.showtabline = 1

-- knowledge-base commands/keymaps (mirrors the `nt` CLI)
require("notes").setup()
