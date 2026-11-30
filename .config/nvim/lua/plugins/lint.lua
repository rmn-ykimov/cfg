-- Linters that are not language servers (markdownlint for markdown).
-- https://github.com/mfussenegger/nvim-lint
return {
    {
        "mfussenegger/nvim-lint",
        event = { "BufReadPre", "BufNewFile" },
        config = function()
            local lint = require("lint")
            lint.linters_by_ft = {
                markdown = { "markdownlint" },
            }

            local lint_augroup =
                vim.api.nvim_create_augroup("lint", { clear = true })
            vim.api.nvim_create_autocmd(
                { "BufEnter", "BufWritePost", "InsertLeave" },
                {
                    group = lint_augroup,
                    callback = function()
                        -- only editable buffers: skips LSP hover pop-ups,
                        -- which are markdown too
                        if vim.opt_local.modifiable:get() then
                            lint.try_lint()
                        end
                    end,
                }
            )
        end,
    },
}
