-- Autocommands that are not tied to one plugin.

-- Highlight the yanked text for a moment
vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight when yanking (copying) text",
    group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
    callback = function()
        vim.hl.on_yank()
    end,
})

-- Markdown: hide link targets and emphasis markers (shown on the cursor line)
vim.api.nvim_create_autocmd("FileType", {
    desc = "Conceal markdown markup",
    group = vim.api.nvim_create_augroup("markdown-conceal", { clear = true }),
    pattern = "markdown",
    callback = function()
        vim.wo.conceallevel = 2
    end,
})

-- Line length (numbers in core/line_length.lua). Code is wrapped by the
-- formatters on save (stylua, nixfmt, ruff; Java keeps the team's own
-- formatter). Comments in code are wrapped while typing. Markdown and text
-- wrap at the code width, so every line stays left of the marker column;
-- commit messages follow the git convention. Code itself is never wrapped
-- while typing ("t" off), because a blind break can split a string or a
-- Python expression. Runs after the filetype plugin, which sets its own
-- 'formatoptions'.
local len = require("core.line_length")
local text_width =
    { markdown = len.text, text = len.text, gitcommit = len.commit }
vim.api.nvim_create_autocmd("FileType", {
    desc = "Line length and wrapping per filetype",
    group = vim.api.nvim_create_augroup("line-length", { clear = true }),
    callback = function(args)
        vim.schedule(function()
            if not vim.api.nvim_buf_is_valid(args.buf) then
                return
            end
            local bo = vim.bo[args.buf]
            local width = text_width[bo.filetype]
            bo.textwidth = width or len.comment
            local fo = bo.formatoptions:gsub("[ct]", "") .. "c"
            if width then
                fo = fo .. "t"
            end
            bo.formatoptions = fo
        end)
    end,
})
