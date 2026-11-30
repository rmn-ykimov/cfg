-- Edit a folder like a text buffer: rename, move, delete files by editing
-- lines, then :w.
-- https://github.com/stevearc/oil.nvim
return {
    {
        "stevearc/oil.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            require("oil").setup({
                columns = { "icon" },
                keymaps = {
                    -- keep CTRL+<hjkl> for moving between windows
                    ["<C-h>"] = false,
                    ["<C-l>"] = false,
                    ["<C-k>"] = false,
                    ["<C-j>"] = false,
                    ["<M-h>"] = "actions.select_split",
                },
                view_options = {
                    show_hidden = true,
                },
            })

            vim.keymap.set(
                "n",
                "-",
                "<cmd>Oil<CR>",
                { desc = "Open parent directory" }
            )
            vim.keymap.set(
                "n",
                "<leader>-",
                "<cmd>Oil --float<CR>",
                { desc = "Open parent directory in floating window" }
            )
        end,
    },
}
