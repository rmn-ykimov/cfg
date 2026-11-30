-- File structure panel (classes, methods, fields), like Structure in IDEA.
-- Symbols come from treesitter, or from the language server as a fallback.
-- In the panel: <CR> jump, q close, { } previous/next symbol.
-- https://github.com/stevearc/aerial.nvim
return {
    "stevearc/aerial.nvim",
    cmd = { "AerialToggle", "AerialNavToggle" },
    keys = {
        {
            "<leader>a",
            "<cmd>AerialToggle<CR>",
            desc = "Structure ([A]erial)",
        },
    },
    dependencies = {
        "nvim-treesitter/nvim-treesitter",
        "nvim-tree/nvim-web-devicons",
    },
    opts = {},
}
