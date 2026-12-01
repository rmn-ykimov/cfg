-- Fuzzy finder: files, text, help, LSP symbols and more.
-- In a picker, <C-/> (insert) or ? (normal) lists its keys.
-- https://github.com/nvim-telescope/telescope.nvim
return {
    "nvim-telescope/telescope.nvim",
    event = "VimEnter",
    branch = "master",
    dependencies = {
        "nvim-lua/plenary.nvim",
        {
            -- native sorter, built once on install or update
            "nvim-telescope/telescope-fzf-native.nvim",
            build = "make",
            cond = function()
                return vim.fn.executable("make") == 1
            end,
        },
        { "nvim-telescope/telescope-ui-select.nvim" },
        { "nvim-tree/nvim-web-devicons", enabled = vim.g.have_nerd_font },
    },
    config = function()
        require("telescope").setup({
            extensions = {
                ["ui-select"] = {
                    require("telescope.themes").get_dropdown(),
                },
            },
        })

        pcall(require("telescope").load_extension, "fzf")
        pcall(require("telescope").load_extension, "ui-select")

        local builtin = require("telescope.builtin")

        -- Search the project of the current buffer (core/root.lua), as in
        -- LazyVim; the capital-letter key searches Neovim's working
        -- directory instead. The prompt title names the folder searched.
        local function in_root(picker, title)
            return function()
                local root = require("core.root").get()
                builtin[picker]({
                    cwd = root,
                    prompt_title = title .. " (" .. vim.fn.fnamemodify(
                        root,
                        ":~"
                    ) .. ")",
                })
            end
        end
        local function in_cwd(picker, title)
            return function()
                builtin[picker]({
                    prompt_title = title
                        .. " (cwd "
                        .. vim.fn.fnamemodify(vim.fn.getcwd(), ":~")
                        .. ")",
                })
            end
        end

        vim.keymap.set(
            "n",
            "<leader>sh",
            builtin.help_tags,
            { desc = "[S]earch [H]elp" }
        )
        vim.keymap.set(
            "n",
            "<leader>sk",
            builtin.keymaps,
            { desc = "[S]earch [K]eymaps" }
        )
        vim.keymap.set(
            "n",
            "<leader>sf",
            in_root("find_files", "Find Files"),
            { desc = "[S]earch [F]iles (project)" }
        )
        vim.keymap.set(
            "n",
            "<leader>sF",
            in_cwd("find_files", "Find Files"),
            { desc = "[S]earch [F]iles (cwd)" }
        )
        vim.keymap.set(
            "n",
            "<leader>ss",
            builtin.builtin,
            { desc = "[S]earch [S]elect Telescope" }
        )
        vim.keymap.set(
            "n",
            "<leader>sw",
            in_root("grep_string", "Word"),
            { desc = "[S]earch current [W]ord (project)" }
        )
        vim.keymap.set(
            "n",
            "<leader>sW",
            in_cwd("grep_string", "Word"),
            { desc = "[S]earch current [W]ord (cwd)" }
        )
        vim.keymap.set(
            "n",
            "<leader>sg",
            in_root("live_grep", "Grep"),
            { desc = "[S]earch by [G]rep (project)" }
        )
        vim.keymap.set(
            "n",
            "<leader>sG",
            in_cwd("live_grep", "Grep"),
            { desc = "[S]earch by [G]rep (cwd)" }
        )
        vim.keymap.set(
            "n",
            "<leader>sd",
            builtin.diagnostics,
            { desc = "[S]earch [D]iagnostics" }
        )
        vim.keymap.set(
            "n",
            "<leader>sr",
            builtin.resume,
            { desc = "[S]earch [R]esume" }
        )
        vim.keymap.set(
            "n",
            "<leader>s.",
            builtin.oldfiles,
            { desc = '[S]earch Recent Files ("." for repeat)' }
        )
        vim.keymap.set(
            "n",
            "<leader><leader>",
            builtin.buffers,
            { desc = "[ ] Find existing buffers" }
        )

        -- Search in the current file, small dropdown without preview
        vim.keymap.set("n", "<leader>/", function()
            builtin.current_buffer_fuzzy_find(
                require("telescope.themes").get_dropdown({
                    winblend = 10,
                    previewer = false,
                })
            )
        end, { desc = "[/] Fuzzily search in current buffer" })

        -- Grep only in the open files
        vim.keymap.set("n", "<leader>s/", function()
            builtin.live_grep({
                grep_open_files = true,
                prompt_title = "Live Grep in Open Files",
            })
        end, { desc = "[S]earch [/] in Open Files" })

        -- Files of this Neovim config
        vim.keymap.set("n", "<leader>sn", function()
            builtin.find_files({ cwd = vim.fn.stdpath("config") })
        end, { desc = "[S]earch [N]eovim files" })
    end,
}
