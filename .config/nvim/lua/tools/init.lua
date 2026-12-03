-- Every tool the config calls must exist as a program: language servers
-- from lsp.lua, formatters from conform.lua, linters from lint.lua and the
-- programs plugins need. The programs come from Nix
-- (nix/shared/packages.nix), the settings from this config, and nothing else
-- links the two; this module compares them.
--   :checkhealth tools  - full report
--   at start            - one warning if something is missing
local M = {}

-- Programs plugins call directly (not language servers or formatters)
local base = {
    git = "lazy.nvim, neogit, gitsigns",
    rg = "telescope live grep",
    fd = "telescope find files",
    make = "telescope-fzf-native build",
    ["tree-sitter"] = "nvim-treesitter parser builds",
    cc = "nvim-treesitter parser builds",
    magick = "image.nvim",
    jdtls = "nvim-jdtls (Java)",
}

-- Language servers whose command is a function in nvim-lspconfig (it picks
-- the project's own copy first): the program they fall back to
local lsp_programs = {
    eslint = "vscode-eslint-language-server",
}

-- Programs that exist on some machines only: not reported elsewhere
local is_mac = vim.fn.has("mac") == 1
local only_on = {
    ["sourcekit-lsp"] = { is_mac, "Swift, Xcode on the Mac" },
    swift = { is_mac, "Swift, Xcode on the Mac" },
}

local function first_word(cmd)
    if type(cmd) == "function" then
        local ok, res = pcall(cmd)
        cmd = ok and res or nil
    end
    if type(cmd) == "table" then
        cmd = cmd[1]
    end
    return type(cmd) == "string" and cmd or nil
end

-- List of { program, used_by } the config expects
function M.expected()
    local list = {}
    for prog, used_by in pairs(base) do
        table.insert(list, { prog, used_by })
    end

    -- Enabled language servers with a plain command (jdtls is started by
    -- nvim-jdtls and listed in `base`). A command given as a function is
    -- not called here, since calling it starts the server: such servers
    -- name their program in `lsp_programs`.
    for name, _ in pairs(vim.lsp.config._configs or {}) do
        if name ~= "*" and vim.lsp.is_enabled(name) then
            local cmd = vim.lsp.config[name].cmd
            local prog
            if type(cmd) == "function" then
                prog = lsp_programs[name]
            else
                prog = first_word(cmd)
            end
            if prog then
                table.insert(list, { prog, "LSP " .. name })
            end
        end
    end

    local ok_conform, conform = pcall(require, "conform")
    if ok_conform then
        for _, f in ipairs(conform.list_all_formatters()) do
            if f.command then
                table.insert(list, { f.command, "formatter " .. f.name })
            end
        end
    end

    local ok_lint, lint = pcall(require, "lint")
    if ok_lint then
        for _, names in pairs(lint.linters_by_ft) do
            for _, n in ipairs(names) do
                local l = lint.linters[n]
                if type(l) == "function" then
                    l = l()
                end
                local prog = l and first_word(l.cmd)
                if prog then
                    table.insert(list, { prog, "linter " .. n })
                end
            end
        end
    end

    table.sort(list, function(a, b)
        return a[1] < b[1]
    end)
    return list
end

-- Split into present, missing and skipped (not expected on this machine)
function M.check()
    local res = { ok = {}, missing = {}, skipped = {} }
    local seen = {}
    for _, item in ipairs(M.expected()) do
        local prog, used_by = item[1], item[2]
        local key = prog .. "|" .. used_by
        if not seen[key] then
            seen[key] = true
            local rule = only_on[prog]
            if rule and not rule[1] then
                table.insert(res.skipped, { prog, used_by, rule[2] })
            elseif vim.fn.executable(prog) == 1 then
                table.insert(res.ok, { prog, used_by })
            else
                table.insert(res.missing, { prog, used_by })
            end
        end
    end
    return res
end

-- One warning at start when something is missing (off the startup path)
function M.warn_on_start()
    vim.api.nvim_create_autocmd("VimEnter", {
        group = vim.api.nvim_create_augroup("tools-check", { clear = true }),
        callback = function()
            vim.defer_fn(function()
                local missing = M.check().missing
                if #missing == 0 then
                    return
                end
                local lines = {}
                for _, m in ipairs(missing) do
                    table.insert(lines, m[1] .. " (" .. m[2] .. ")")
                end
                vim.notify(
                    "Missing programs: "
                        .. table.concat(lines, ", ")
                        .. ". See :checkhealth tools",
                    vim.log.levels.WARN
                )
            end, 2000)
        end,
    })
end

return M
