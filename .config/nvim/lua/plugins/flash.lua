-- Jump anywhere on the screen: press the key, type 1-2 letters of the
-- target, then the label shown next to it.
--   gs         jump
--   gS         select a syntax node (argument, call, block)
--   f F t T    work as before, across lines, with labels on the matches
-- (plain g, not <leader>g: the git keys start with <leader>)
-- https://github.com/folke/flash.nvim
return {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {
        modes = {
            char = { jump_labels = true },
        },
    },
    keys = {
        {
            "gs",
            mode = { "n", "x", "o" },
            function()
                require("flash").jump()
            end,
            desc = "Flash jump",
        },
        {
            "gS",
            mode = { "n", "x", "o" },
            function()
                require("flash").treesitter()
            end,
            desc = "Flash select syntax node",
        },
    },
}
