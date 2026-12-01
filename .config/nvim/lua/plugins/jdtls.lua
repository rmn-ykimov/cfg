-- Java: language server (jdtls), debugger and test runner through
-- nvim-jdtls, as in LazyVim and AstroNvim. Its test runner handles TestNG
-- as well as JUnit.
-- The programs come from Nix: jdtls from nix/shared/packages.nix; the
-- debug and test extensions and the Lombok agent are linked by Home
-- Manager into ~/.local/share/nvim/jdtls (nix/shared/home.nix).
-- Formatting stays with google-java-format (conform.lua).
-- https://github.com/mfussenegger/nvim-jdtls
local extensions = vim.fn.stdpath("data") .. "/jdtls"

-- Jars jdtls loads as plugins: the debug adapter and the test runner. The
-- two jars below are started separately by the test run, not loaded.
local function bundles()
    local list = vim.fn.glob(
        extensions .. "/java-debug/com.microsoft.java.debug.plugin-*.jar",
        true,
        true
    )
    local skip = {
        ["com.microsoft.java.test.runner-jar-with-dependencies.jar"] = true,
        ["jacocoagent.jar"] = true,
    }
    for _, jar in
        ipairs(vim.fn.glob(extensions .. "/java-test/*.jar", true, true))
    do
        if not skip[vim.fs.basename(jar)] then
            table.insert(list, jar)
        end
    end
    return list
end

local function start(bufnr)
    -- Build files first, so a file in a git submodule (commons) joins the
    -- Maven project around it instead of starting a project of its own
    local root = vim.fs.root(bufnr, {
        { "pom.xml", "mvnw", "build.gradle", "gradlew" },
        ".git",
    })
    if not root then
        return
    end
    local jars = bundles()
    -- OSGi keeps installed bundles in its configuration folder; one folder
    -- per set of jar paths, so a Nix update that moves the jars starts
    -- clean instead of mixing old and new versions
    local state = vim.fn.stdpath("cache") .. "/jdtls"
    local config = state
        .. "/config-"
        .. vim.fn
            .sha256(vim.fn.exepath("jdtls") .. table.concat(jars))
            :sub(1, 8)
    local workspace = state
        .. "/workspace/"
        .. vim.fs.basename(root)
        .. "-"
        .. vim.fn.sha256(root):sub(1, 8)
    local cmd = { "jdtls", "-configuration", config, "-data", workspace }
    local lombok = extensions .. "/lombok.jar"
    if vim.uv.fs_stat(lombok) then
        table.insert(cmd, "--jvm-arg=-javaagent:" .. lombok)
    end
    require("jdtls").start_or_attach({
        name = "jdtls",
        cmd = cmd,
        root_dir = root,
        capabilities = require("blink.cmp").get_lsp_capabilities(),
        init_options = { bundles = jars },
        settings = {
            -- google-java-format formats on save, not the server
            java = { format = { enabled = false } },
        },
    }, { bufnr = bufnr })
end

-- Test keys: the same <leader>t keys as neotest (neotest.lua), set per
-- Java buffer so they win there, as in LazyVim
local function test_keys(bufnr)
    local dap = require("jdtls.dap")
    local function map(lhs, fn, desc)
        vim.keymap.set("n", lhs, fn, { buffer = bufnr, desc = desc })
    end
    map("<leader>tt", dap.test_class, "Run class (Java)")
    map("<leader>tr", dap.test_nearest_method, "Run nearest (Java)")
    map("<leader>tT", dap.pick_test, "Pick a test to run (Java)")
end

return {
    "mfussenegger/nvim-jdtls",
    ft = "java",
    dependencies = { "mfussenegger/nvim-dap", "saghen/blink.cmp" },
    config = function()
        local group = vim.api.nvim_create_augroup("jdtls", { clear = true })
        vim.api.nvim_create_autocmd("FileType", {
            desc = "Start or attach jdtls",
            group = group,
            pattern = "java",
            callback = function(args)
                start(args.buf)
            end,
        })
        vim.api.nvim_create_autocmd("LspAttach", {
            desc = "Java debugger and test keys",
            group = group,
            callback = function(args)
                local client = vim.lsp.get_client_by_id(args.data.client_id)
                if not client or client.name ~= "jdtls" then
                    return
                end
                -- debug adapter, plus a launch entry per main class (F5)
                require("jdtls").setup_dap({ hotcodereplace = "auto" })
                require("jdtls.dap").setup_dap_main_class_configs()
                test_keys(args.buf)
            end,
        })
        -- the plugin loads on the first Java buffer, after its FileType
        if vim.bo.filetype == "java" then
            start(vim.api.nvim_get_current_buf())
        end
    end,
}
