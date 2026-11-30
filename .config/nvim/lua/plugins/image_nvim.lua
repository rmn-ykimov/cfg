-- Images inside the editor: pictures in markdown and image files opened
-- directly. Everything else is left at the plugin defaults.
-- https://github.com/3rd/image.nvim
return {
    {
        "3rd/image.nvim",
        config = function()
            require("image").setup({
                backend = "kitty", -- terminal graphics protocol
                processor = "magick_cli", -- the `magick` program, no Lua rock
            })
        end,
    },
}
