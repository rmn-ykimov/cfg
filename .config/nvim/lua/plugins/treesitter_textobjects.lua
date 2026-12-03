-- Code text objects and moves from treesitter, as in LazyVim.
-- Selecting (vaf, dif, yac, cia, ...) is done by mini.ai with these queries
-- (mini.lua); this plugin brings the queries and the moves:
--   ]f [f  next / previous function start, ]F [F  its end
--   ]c [c  class (in a diff ]c [c keep jumping between changes)
--   ]a [a  parameter
-- Git hunks moved to ]h [h (gitsigns.lua) to free ]c.
-- https://github.com/nvim-treesitter/nvim-treesitter-textobjects (branch main)
local moves = {
    goto_next_start = {
        ["]f"] = "@function.outer",
        ["]c"] = "@class.outer",
        ["]a"] = "@parameter.inner",
    },
    goto_next_end = {
        ["]F"] = "@function.outer",
        ["]C"] = "@class.outer",
        ["]A"] = "@parameter.inner",
    },
    goto_previous_start = {
        ["[f"] = "@function.outer",
        ["[c"] = "@class.outer",
        ["[a"] = "@parameter.inner",
    },
    goto_previous_end = {
        ["[F"] = "@function.outer",
        ["[C"] = "@class.outer",
        ["[A"] = "@parameter.inner",
    },
}

-- Buffer keys only where the parser is installed and the language has
-- textobject queries. query.get() throws when the queries exist but the
-- parser does not, so check the parser first (language.add returns nil).
local function attach(buf)
    local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
    if not lang or not vim.treesitter.language.add(lang) then
        return
    end
    local ok, query = pcall(vim.treesitter.query.get, lang, "textobjects")
    if not ok or not query then
        return
    end
    for method, keys in pairs(moves) do
        for key, query in pairs(keys) do
            local what = query:match("@(%a+)")
            local desc = (key:sub(1, 1) == "]" and "Next " or "Prev ")
                .. what
                .. (key:sub(2, 2):match("%u") and " end" or " start")
            vim.keymap.set({ "n", "x", "o" }, key, function()
                -- in a diff ]c / [c stay Neovim's "next / previous change"
                if vim.wo.diff and key:find("[cC]") then
                    return vim.cmd("normal! " .. key)
                end
                require("nvim-treesitter-textobjects.move")[method](
                    query,
                    "textobjects"
                )
            end, { buffer = buf, desc = desc, silent = true })
        end
    end
end

return {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    lazy = false,
    config = function()
        require("nvim-treesitter-textobjects").setup({
            move = { set_jumps = true }, -- moves go into the jump list (<C-o>)
        })
        vim.api.nvim_create_autocmd("FileType", {
            desc = "Treesitter textobject moves",
            group = vim.api.nvim_create_augroup(
                "treesitter-textobjects",
                { clear = true }
            ),
            callback = function(ev)
                attach(ev.buf)
            end,
        })
        vim.tbl_map(attach, vim.api.nvim_list_bufs())
    end,
}
