-- General keys. Keys that belong to a plugin live in that plugin's file.

-- Leader key; must be set before plugins load
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Nerd Font icons in plugins (needs a Nerd Font in the terminal)
vim.g.have_nerd_font = true

local map = vim.keymap.set

-- Desc for which-key and <leader>sk; silent so the command line stays quiet
local function o(desc)
	return { silent = true, desc = desc }
end

-- Search highlight off
map("n", "<Esc>", "<cmd>nohlsearch<CR>", o("Clear search highlight"))

-- Diagnostics
map(
	"n",
	"<leader>q",
	vim.diagnostic.setloclist,
	o("Open diagnostic [Q]uickfix list")
)
map(
	"n",
	"<leader>d",
	vim.diagnostic.open_float,
	o("Open floating diagnostic message")
)

-- Leave terminal mode with <Esc><Esc> instead of <C-\><C-n>
-- (some terminals and tmux swallow it)
map("t", "<Esc><Esc>", "<C-\\><C-n>", o("Exit terminal mode"))

-- jk as Esc in insert mode
map("i", "jk", "<Esc>", o("Leave insert mode"))

-- Space only works as the leader
map({ "n", "v" }, "<Space>", "<Nop>", { silent = true })

-- Move between windows with CTRL+<hjkl>
map("n", "<C-h>", "<C-w><C-h>", o("Move focus to the left window"))
map("n", "<C-l>", "<C-w><C-l>", o("Move focus to the right window"))
map("n", "<C-j>", "<C-w><C-j>", o("Move focus to the lower window"))
map("n", "<C-k>", "<C-w><C-k>", o("Move focus to the upper window"))

-- Files
map("n", "<C-s>", "<cmd>w<CR>", o("Save file"))
map("n", "<leader>sn", "<cmd>noautocmd w<CR>", o("Save without formatting"))
map("n", "<C-q>", "<cmd>q<CR>", o("Quit window"))

-- Editing
map("n", "x", '"_x', o("Delete character (keep register)"))
map("v", "<", "<gv", o("Indent left, keep selection"))
map("v", ">", ">gv", o("Indent right, keep selection"))
map("v", "p", '"_dP', o("Paste, keep register"))

-- Scroll and search keep the cursor centred
map("n", "<C-d>", "<C-d>zz", o("Half page down, centred"))
map("n", "<C-u>", "<C-u>zz", o("Half page up, centred"))
map("n", "n", "nzzzv", o("Next match, centred"))
map("n", "N", "Nzzzv", o("Previous match, centred"))

-- Resize windows with the arrows
map("n", "<Up>", "<cmd>resize -2<CR>", o("Window height -2"))
map("n", "<Down>", "<cmd>resize +2<CR>", o("Window height +2"))
map("n", "<Left>", "<cmd>vertical resize -2<CR>", o("Window width -2"))
map("n", "<Right>", "<cmd>vertical resize +2<CR>", o("Window width +2"))

-- Buffers
map("n", "<Tab>", "<cmd>bnext<CR>", o("Next buffer"))
map("n", "<S-Tab>", "<cmd>bprevious<CR>", o("Previous buffer"))
map("n", "<leader>x", "<cmd>bdelete!<CR>", o("Close buffer"))
map("n", "<leader>b", "<cmd>enew<CR>", o("New buffer"))

-- Windows
map("n", "<leader>v", "<C-w>v", o("Split window vertically"))
map("n", "<leader>h", "<C-w>s", o("Split window horizontally"))
map("n", "<leader>se", "<C-w>=", o("Make splits equal size"))
map("n", "<leader>xs", "<cmd>close<CR>", o("Close split window"))

-- Tabs
map("n", "<leader>to", "<cmd>tabnew<CR>", o("[T]ab [o]pen"))
map("n", "<leader>tx", "<cmd>tabclose<CR>", o("[T]ab close"))
map("n", "<leader>tn", "<cmd>tabn<CR>", o("[T]ab [n]ext"))
map("n", "<leader>tp", "<cmd>tabp<CR>", o("[T]ab [p]revious"))

-- Toggle line wrapping
map("n", "<leader>lw", "<cmd>set wrap!<CR>", o("Toggle line [w]rap"))

-- Undo history as a tree (built-in since Neovim 0.12, loaded on first use);
-- moving in the tree window shows that version of the file
map("n", "<leader>u", function()
	vim.cmd.packadd("nvim.undotree")
	require("undotree").open()
end, o("[U]ndo tree"))
