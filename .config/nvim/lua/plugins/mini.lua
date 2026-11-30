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

        -- Start page when nvim opens without a file: recent files and a
        -- few actions. Type the start of an item to narrow the list, Enter
        -- opens it.
        local starter = require("mini.starter")
        local config = vim.fn.stdpath("config")
        local function action(name, cmd)
            return { name = name, action = cmd, section = "Actions" }
        end
        starter.setup({
            evaluate_single = true,
            header = "Neovim",
            items = {
                starter.sections.recent_files(5, true, false),
                starter.sections.recent_files(5, false, false),
                action("Find file", "Telescope find_files"),
                action("Grep text", "Telescope live_grep"),
                action("Config", "edit " .. config .. "/init.lua"),
                action("Lazy", "Lazy"),
                action("Quit", "qall"),
            },
            content_hooks = {
                starter.gen_hook.adding_bullet("- "),
                starter.gen_hook.aligning("center", "center"),
            },
            footer = "Type the start of an item, Enter to open",
        })
    end,
}
