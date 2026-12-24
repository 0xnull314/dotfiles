-- Options
local opt = vim.opt

-- Ensure user-local tools are visible to Neovim (node, fd, lua-ls, pip bins, etc.)
local home = vim.env.HOME
local current_path = vim.env.PATH or ""
local extra_paths = {
  home .. "/.local/bin",
  home .. "/.local/opt/node/bin",
  home .. "/.local/share/nvim/mason/bin",
  home .. "/.cargo/bin",
  home .. "/.local/go/bin",
  home .. "/go/bin",
}
local to_prepend = {}
for _, p in ipairs(extra_paths) do
  if not current_path:find(p, 1, true) and vim.uv.fs_stat(p) then
    to_prepend[#to_prepend + 1] = p
  end
end
if #to_prepend > 0 then
  vim.env.PATH = table.concat(to_prepend, ":") .. ":" .. current_path
end

opt.number = true
opt.relativenumber = true
opt.mouse = "a"
opt.showmode = false
opt.clipboard = "unnamedplus"
opt.breakindent = true
opt.undofile = true
opt.ignorecase = true
opt.smartcase = true
opt.signcolumn = "yes"
opt.updatetime = 250
opt.timeoutlen = 300
opt.splitright = true
opt.splitbelow = true
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
opt.inccommand = "split"
opt.cursorline = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.termguicolors = true
opt.wrap = false
opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.smartindent = true
opt.fillchars = { eob = " " }
opt.laststatus = 3
opt.pumheight = 10
opt.conceallevel = 0
opt.confirm = true
opt.swapfile = false
opt.synmaxcol = 240

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- disable unused providers for faster startup
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

-- disable netrw (using neo-tree)
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
