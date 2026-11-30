-- Git UI: status, commit, pull, push.
-- https://github.com/NeogitOrg/neogit
--
-- The keys work on the repository of the file in the current window, not on
-- Neovim's working directory, so a file opened from ~ still finds its repo.

-- Folder to look for the repository: the oil folder, the current file's
-- folder, or Neovim's working directory for other buffers
local function start_dir()
    if vim.bo.filetype == "oil" then
        local ok, oil = pcall(require, "oil")
        local dir = ok and oil.get_current_dir() or nil
        if dir then
            return dir
        end
    end
    local name = vim.api.nvim_buf_get_name(0)
    if vim.bo.buftype == "" and name ~= "" then
        local dir = vim.fn.fnamemodify(name, ":p:h")
        if vim.fn.isdirectory(dir) == 1 then
            return dir
        end
    end
    return vim.fn.getcwd()
end

-- Root of the repository that holds start_dir(); start_dir() itself when
-- it is not in a repository (neogit then says so)
local function repo_dir()
    local dir = start_dir()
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
