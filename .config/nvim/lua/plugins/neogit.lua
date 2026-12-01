-- Git UI: status, commit, pull, push.
-- https://github.com/NeogitOrg/neogit
--
-- The keys work on the repository of the file in the current window, not on
-- Neovim's working directory, so a file opened from ~ still finds its repo.

-- Root of the repository that holds the current buffer's folder
-- (core/root.lua: the oil folder, the file's folder or Neovim's working
-- directory); that folder itself when it is not in a repository (neogit
-- then says so)
local function repo_dir()
    local dir = require("core.root").start_dir()
    local root = require("neogit.lib.git").cli.worktree_root(dir)
    return root ~= "" and root or dir
end

return {
    {
        "NeogitOrg/neogit",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "sindrets/diffview.nvim",
            "nvim-telescope/telescope.nvim",
        },
        config = function()
            local neogit = require("neogit")
            neogit.setup({})

            local function map(lhs, fn, desc)
                vim.keymap.set("n", lhs, fn, { silent = true, desc = desc })
            end

            map("<leader>gs", function()
                neogit.open({ cwd = repo_dir() })
            end, "Open Neogit status")
            map("<leader>gc", function()
                neogit.open({ "commit", cwd = repo_dir() })
            end, "Neogit commit")
            map("<leader>gp", function()
                neogit.open({ "pull", cwd = repo_dir() })
            end, "Neogit pull")
            map("<leader>gP", function()
                neogit.open({ "push", cwd = repo_dir() })
            end, "Neogit push")
            map("<leader>gb", function()
                require("telescope.builtin").git_branches({ cwd = repo_dir() })
            end, "Telescope git branches")
            map(
                "<leader>gB",
                "<cmd>Gitsigns blame<CR>",
                "Git blame (whole file)"
            )
        end,
    },
}
