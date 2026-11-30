-- Obsidian vault ~/Zettel: links, search, templates, image paste.
-- https://github.com/obsidian-nvim/obsidian.nvim
return {
    "obsidian-nvim/obsidian.nvim",
    version = "*", -- latest release, not the latest commit
    lazy = false,
    -- Load only where the vault exists (skipped on the work WSL box).
    cond = function()
        return vim.fn.isdirectory(vim.fn.expand("~/Zettel")) == 1
    end,
    -- only set where the plugin loads, so no error on machines without
    -- the vault
    keys = {
        {
            "<leader>so",
            "<cmd>Obsidian search<CR>",
            desc = "[S]earch [O]bsidian",
        },
    },
    dependencies = {
        "nvim-lua/plenary.nvim",
    },

    opts = {
        legacy_commands = false,

        workspaces = {
            {
                name = "personal",
                path = "~/Zettel",
            },
        },

        templates = {
            folder = "Templates",
            date_format = "%Y-%m-%d",
            time_format = "%H:%M",
            substitutions = {},
        },

        frontmatter = {
            enabled = false,
        },

        -- Note file name: the title if given, otherwise a timestamp with
        -- four random capital letters
        ---@param title string|?
        ---@return string
        note_id_func = function(title)
            if title ~= nil then
                return title
            else
                local suffix = ""
                for _ = 1, 4 do
                    suffix = suffix .. string.char(math.random(65, 90))
                end
                return tostring(os.time()) .. "-" .. suffix
            end
        end,

        notes_subdir = "Action/0. Inbox",
        new_notes_location = "notes_subdir",

        -- newest first
        search = {
            sort_by = "modified",
            sort_reversed = true,
        },

        open_notes_in = "current",

        attachments = {
            -- relative to the vault root
            folder = "assets/imgs",

            -- pasted image name starts with a timestamp
            ---@return string
            img_name_func = function()
                return string.format("%s-", os.time())
            end,

            ---@param client obsidian.Client
            ---@param path obsidian.Path the absolute path to the image file
            ---@return string
            img_text_func = function(client, path)
                path = client:vault_relative_path(path) or path
                return string.format("![%s](%s)", path.name, path)
            end,
        },
    },
}
