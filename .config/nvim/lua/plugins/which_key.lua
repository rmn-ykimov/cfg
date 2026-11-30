-- Pop-up with the keys that can follow the ones already pressed.
-- https://github.com/folke/which-key.nvim
return {
    "folke/which-key.nvim",
    event = "VimEnter",
    opts = {
        -- open at once (independent of 'timeoutlen')
        delay = 0,
        icons = {
            -- Nerd Font icons, or plain-text key names without one
            mappings = vim.g.have_nerd_font,
            keys = vim.g.have_nerd_font and {} or {
                Up = "<Up> ",
                Down = "<Down> ",
                Left = "<Left> ",
                Right = "<Right> ",
                C = "<C-…> ",
                M = "<M-…> ",
                D = "<D-…> ",
                S = "<S-…> ",
                CR = "<CR> ",
                Esc = "<Esc> ",
                ScrollWheelDown = "<ScrollWheelDown> ",
                ScrollWheelUp = "<ScrollWheelUp> ",
                NL = "<NL> ",
                BS = "<BS> ",
                Space = "<Space> ",
                Tab = "<Tab> ",
                F1 = "<F1>",
                F2 = "<F2>",
                F3 = "<F3>",
                F4 = "<F4>",
                F5 = "<F5>",
                F6 = "<F6>",
                F7 = "<F7>",
                F8 = "<F8>",
                F9 = "<F9>",
                F10 = "<F10>",
                F11 = "<F11>",
                F12 = "<F12>",
            },
        },

        -- Names for the <leader> groups shown in the pop-up. Each plugin keeps
        -- its own keys in its own file; this only labels the groups.
        spec = {
            { "<leader>b", group = "[B]reakpoint and buffer" },
            { "<leader>c", group = "[C]ode", mode = { "n", "x" } },
            { "<leader>d", group = "[D]ocument" },
            { "<leader>g", group = "[G]it" },
            { "<leader>r", group = "[R]ename" },
            { "<leader>s", group = "[S]earch" },
            { "<leader>w", group = "[W]indows and workspace" },
            { "<leader>x", group = "Close buffer or split" },
            { "<leader>t", group = "[T]abs and toggles" },
            { "<leader>h", group = "Git [H]unk", mode = { "n", "v" } },
        },
    },
}
