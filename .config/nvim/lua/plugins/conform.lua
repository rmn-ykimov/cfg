-- Format on save and with <leader>f.
-- https://github.com/stevearc/conform.nvim
return {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
        {
            "<leader>f",
            function()
                require("conform").format({
                    async = true,
                    lsp_format = "fallback",
                })
            end,
            mode = "",
            desc = "[F]ormat buffer",
        },
    },
    opts = {
        notify_on_error = false,
        format_on_save = function(bufnr)
            -- no LSP formatting on save for C and C++: no agreed style there
            local disable_filetypes = { c = true, cpp = true }
            local lsp_format_opt
            if disable_filetypes[vim.bo[bufnr].filetype] then
                lsp_format_opt = "never"
            else
                lsp_format_opt = "fallback"
            end
            return {
                timeout_ms = 500,
                lsp_format = lsp_format_opt,
            }
        end,
        formatters_by_ft = {
            lua = { "stylua" },
            -- ruff_fix: lint autofixes; ruff_format: the formatter (79 columns
            -- from ~/.config/ruff/ruff.toml, a project's own config wins)
            python = { "ruff_fix", "ruff_format" },
            -- `swift format` from the Swift 6 toolchain (Xcode on the Mac);
            -- skipped where Swift is absent
            swift = { "swift" },
        },
    },
}
