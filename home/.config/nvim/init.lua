-- Neovim config (modular) - Everforest aesthetic
vim.loader.enable()
-- Bootstrap & load core modules
require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.lazy")
