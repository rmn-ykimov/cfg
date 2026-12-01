-- General keys. Keys that belong to a plugin live in that plugin's file.

-- Leader key; must be set before plugins load
vim.g.mapleader = " "
vim.g.maplocalleader = " "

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
map("n", "<leader>W", "<cmd>noautocmd w<CR>", o("Save without formatting"))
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
-- Shift-h/l as in LazyVim (also ]b and [b, built in). Not <Tab>: most
-- terminals send <Tab> and <C-i> as one key, and <C-i> jumps forward.
map("n", "<S-l>", "<cmd>bnext<CR>", o("Next buffer"))
map("n", "<S-h>", "<cmd>bprevious<CR>", o("Previous buffer"))
-- without !, so unsaved changes are not thrown away
map("n", "<leader>x", "<cmd>bdelete<CR>", o("Close buffer"))
map("n", "<leader>bn", "<cmd>enew<CR>", o("[B]uffer [n]ew"))

-- Windows
map("n", "<leader>wv", "<C-w>v", o("[W]indow split [v]ertically"))
map("n", "<leader>wh", "<C-w>s", o("[W]indow split [h]orizontally"))
map("n", "<leader>se", "<C-w>=", o("Make splits equal size"))
map("n", "<leader>xs", "<cmd>close<CR>", o("Close split window"))

-- Tabs (as in LazyVim; <leader>t is for tests)
map("n", "<leader><Tab><Tab>", "<cmd>tabnew<CR>", o("New tab"))
map("n", "<leader><Tab>d", "<cmd>tabclose<CR>", o("Close tab"))
map("n", "<leader><Tab>]", "<cmd>tabnext<CR>", o("Next tab"))
map("n", "<leader><Tab>[", "<cmd>tabprevious<CR>", o("Previous tab"))

-- Toggles live on <leader>u (as in LazyVim)
map("n", "<leader>uw", "<cmd>set wrap!<CR>", o("Toggle line [w]rap"))

-- Undo history as a tree (built-in since Neovim 0.12, loaded on first use);
-- moving in the tree window shows that version of the file
map("n", "<leader>U", function()
    vim.cmd.packadd("nvim.undotree")
    require("undotree").open()
end, o("[U]ndo tree"))
