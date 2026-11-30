-- Colour schemes. The active one loads at start (lazy = false, high
-- priority); the others stay installed and load on `:colorscheme <name>`.
return {
    {
        -- https://github.com/sainnhe/everforest
        "sainnhe/everforest",
        lazy = false,
        priority = 1000, -- before every other start plugin
        init = function()
            -- plain (non-italic) comments, as with the previous scheme
            vim.g.everforest_disable_italic_comment = 1
        end,
        config = function()
            vim.cmd.colorscheme("everforest")
        end,
    },
    {
        -- https://github.com/folke/tokyonight.nvim
        -- previous scheme: :colorscheme tokyonight-night
        "folke/tokyonight.nvim",
        lazy = true,
    },
}
