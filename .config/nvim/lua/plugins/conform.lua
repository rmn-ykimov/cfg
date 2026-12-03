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

-- TypeScript and JavaScript: Prettier, the project's own copy and config
-- when it has them (conform takes node_modules/.bin/prettier first), so the
-- result matches the project's CI. Code outside such projects gets the
-- Prettier from Nix with the house style used for the other languages:
-- 79 columns (core/line_length.lua) and 4-space indents.
local js_fts = {
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
}

local function prettier_defaults(_, ctx)
    local own = vim.fs.find("node_modules/.bin/prettier", {
        upward = true,
        path = ctx.dirname,
    })[1]
    if own then
        return {}
    end
    vim.fn.system({ "prettier", "--find-config-path", ctx.filename })
    if vim.v.shell_error == 0 then
        return {}
    end
    -- Prettier reads indent and width from .editorconfig itself
    if
        vim.fs.find(".editorconfig", { upward = true, path = ctx.dirname })[1]
    then
        return {}
    end
    return {
        "--print-width=" .. require("core.line_length").code,
        "--tab-width=4",
    }
end

-- ESLint autofixes (the eslint language server, lsp.lua) run first, then
-- Prettier, as ruff_fix runs before ruff_format for Python
local function js_format_opts(bufnr)
    if vim.tbl_contains(js_fts, vim.bo[bufnr].filetype) then
        return {
            lsp_format = "first",
            filter = function(client)
                return client.name == "eslint"
            end,
        }
    end
end

return {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
        {
            "<leader>f",
            function()
                require("conform").format(
                    vim.tbl_extend(
                        "force",
                        { async = true, lsp_format = "fallback" },
                        js_format_opts(0) or {}
                    )
                )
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
            local js = js_format_opts(bufnr)
            if js then
                -- a Node start for Prettier plus the ESLint fixes
                return vim.tbl_extend("force", { timeout_ms = 3000 }, js)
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
            javascript = { "prettier" },
            javascriptreact = { "prettier" },
            typescript = { "prettier" },
            typescriptreact = { "prettier" },
        },
        formatters = {
            prettier = { prepend_args = prettier_defaults },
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
