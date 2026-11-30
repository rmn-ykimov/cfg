-- Small independent modules from mini.nvim.
-- https://github.com/nvim-mini/mini.nvim
return {
    "nvim-mini/mini.nvim",
    config = function()
        -- Around/inside text objects, e.g. va) yinq ci'
        require("mini.ai").setup({ n_lines = 500 })

        -- Add/delete/replace surroundings: saiw) sd' sr)'
        require("mini.surround").setup()

        -- Status line; location shown as LINE:COLUMN
        local statusline = require("mini.statusline")
        statusline.setup({ use_icons = vim.g.have_nerd_font })
        ---@diagnostic disable-next-line: duplicate-set-field
        statusline.section_location = function()
            return "%2l:%-2v"
        end
    end,
}
