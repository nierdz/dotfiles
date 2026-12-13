-- ~/.config/nvim, symlinked from the dotfiles repository.
-- Port of the former ~/.vimrc. Plugins are managed by lazy.nvim, which installs
-- itself on first launch; lazy-lock.json (versions) is committed in this directory.

-- Space is the leader key: press it and wait, which-key lists every shortcut.
-- Must be set before plugins load.
vim.g.mapleader = " "

-- General
vim.opt.termguicolors = true
vim.opt.background = "dark"
vim.opt.mouse = "" -- no mouse support
vim.opt.shada = "!,'100,<9999,s100" -- 100 marks, 9999 lines and 100 KB max per register
vim.opt.undofile = true -- undo history survives closing the file
vim.opt.signcolumn = "auto" -- sign column only when ALE reports something
vim.opt.scrolloff = 5 -- keep 5 lines visible above/below the cursor
vim.opt.cursorline = true -- highlight the current line
vim.opt.splitright = true -- new splits open on the right...
vim.opt.splitbelow = true -- ...and below, like kitty

-- Search
vim.opt.ignorecase = true
vim.opt.smartcase = true -- case-sensitive as soon as the pattern has a capital

-- Tabs, spaces and indenting
vim.opt.expandtab = true
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2

-- Netrw (file explorer)
vim.g.netrw_banner = 0
vim.g.netrw_liststyle = 3
vim.g.netrw_browse_split = 4
vim.g.netrw_altv = 1
vim.g.netrw_winsize = 25

-- ALE (must be set before the plugin loads)
vim.g.ale_echo_msg_error_str = "E"
vim.g.ale_echo_msg_warning_str = "W"
vim.g.ale_echo_msg_format = "[%linter%] %s [%severity%]"
vim.g.ale_virtualtext_cursor = "current" -- inline message only on the cursor line

-- Shortcuts, all under <space>, each with a description shown by which-key
local map = vim.keymap.set
-- Space alone does nothing (it moves the cursor by default), so which-key can
-- show the shortcuts in normal and visual mode
map({ "n", "x" }, "<Space>", "<Nop>")
map("n", "<leader>a", "<cmd>ALEToggleBuffer<cr>", { desc = "Toggle ALE (this file)" })
map("n", "<leader>A", "<cmd>ALEToggle<cr>", { desc = "Toggle ALE (everywhere)" })
map("n", "<leader>n", "<Plug>(ale_next_wrap)", { desc = "Next lint error" })
map("n", "<leader>p", "<Plug>(ale_previous_wrap)", { desc = "Previous lint error" })
map("n", "<leader>f", "<cmd>Files<cr>", { desc = "Find file (fzf)" })
map("n", "<leader>g", "<cmd>Rg<cr>", { desc = "Search text in project (ripgrep)" })
map("n", "<leader>b", "<cmd>Buffers<cr>", { desc = "Open buffers" })
map("n", "<leader>e", "<cmd>Lexplore<cr>", { desc = "File explorer (toggle)" })
-- Visual mode
map("x", "<leader>y", '"+y', { desc = "Copy to the system clipboard" })
map("x", "<leader>g", '"zy:<C-u>Rg <C-r>z<cr>', { desc = "Search the selection in project (ripgrep)" })

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  {
    "tinted-theming/tinted-vim", -- successor of chriskempson/base16-vim
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("base16-material")
    end,
  },
  { "folke/which-key.nvim", event = "VeryLazy", opts = {} },
  { "lukas-reineke/indent-blankline.nvim", main = "ibl", opts = {} },
  "dense-analysis/ale",
  "lepture/vim-jinja",
  "ervandew/supertab",
  { "junegunn/fzf.vim", dependencies = { "junegunn/fzf" } },
}, {
  install = { colorscheme = { "base16-material", "habamax" } },
  checker = { enabled = false },
})
