-- Format on save and with <leader>f.
-- https://github.com/stevearc/conform.nvim

-- Java: google-java-format in every project, on every save. Where the
-- project's pom.xml sets up Spotless with google-java-format, the style
-- comes from that pom; elsewhere the same settings as in those projects
-- apply (AOSP, Javadoc left alone), so all Java code looks alike.
-- Returns the flags for the code pass.
local function gjf_flags(bufnr)
    -- Spotless sorts imports the Google way in every style, so the import
    -- pass is separate (gjf_imports) and this pass leaves them alone.
    -- --cleanup=false: no rewrites beyond layout, as in Spotless.
    local flags = { "--skip-sorting-imports", "--cleanup=false" }
    local aosp, javadoc = true, false
    local pom = vim.fs.find("pom.xml", {
        upward = true,
        path = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)),
    })[1]
    local block = pom
        and table
            .concat(vim.fn.readfile(pom), "\n")
            :match("<googleJavaFormat>(.-)</googleJavaFormat>")
    if block then
        aosp = block:match("<style>%s*AOSP%s*</style>") ~= nil
        javadoc = not block:match("<formatJavadoc>%s*false%s*</formatJavadoc>")
    end
    if aosp then
        table.insert(flags, "--aosp")
    end
    if not javadoc then
        table.insert(flags, "--skip-javadoc-formatting")
    end
    return flags
end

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
            local ft = vim.bo[bufnr].filetype
            if ft == "java" then
                -- two JVM starts take about a second, hence the longer
                -- timeout
                return { timeout_ms = 5000, lsp_format = "never" }
            end
            -- no LSP formatting on save for C and C++: no agreed style there
            local no_lsp = { c = true, cpp = true }
            return {
                timeout_ms = 500,
                lsp_format = no_lsp[ft] and "never" or "fallback",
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
            java = { "gjf_imports", "gjf_code" },
        },
        formatters = {
            gjf_imports = {
                command = "google-java-format",
                args = { "--fix-imports-only", "-" },
            },
            gjf_code = {
                command = "google-java-format",
                args = function(_, ctx)
                    return vim.list_extend(gjf_flags(ctx.buf), { "-" })
                end,
            },
        },
    },
}
