-- Tests, set up as in LazyVim (extras test.core + lang.python): neotest
-- with adapters for Python (pytest), Vitest and Playwright, keys on
-- <leader>t. Java uses the same keys through nvim-jdtls instead (see
-- jdtls.lua), because neotest has no adapter for TestNG.
-- As everywhere in Neovim, the project is the folder nvim was started in:
-- `cd project && nvim`. The test tree and "all tests" work from there.
-- https://github.com/nvim-neotest/neotest
-- https://github.com/nvim-neotest/neotest-python
-- https://github.com/marilari88/neotest-vitest
-- https://github.com/thenbe/neotest-playwright
local function neotest()
    return require("neotest")
end

-- Python of the nearest .venv above the test file, else the adapter's own
-- lookup (VIRTUAL_ENV, <project>/.venv). Same result when nvim is started
-- in the project; also finds the .venv for a test file opened from
-- elsewhere.
local function python(root)
    local venv = vim.fs.find(".venv", {
        upward = true,
        type = "directory",
        path = vim.fs.dirname(vim.api.nvim_buf_get_name(0)),
    })[1]
    local exe = venv and venv .. "/bin/python"
    if exe and vim.uv.fs_stat(exe) then
        return { exe }
    end
    return require("neotest-python.base").get_python_command(root)
end

-- Vitest and Playwright both name tests *.spec.ts / *.test.ts, so which
-- runner owns a file is asked from Playwright itself: the files that
-- `playwright test --list` shows for the nearest playwright.config are
-- Playwright's, every other test file is Vitest's. Each Playwright run
-- uses that nearest config, its own node_modules/.bin/playwright and its
-- folder, as `npx playwright test` there would.

-- Test file names both adapters accept by default: *.spec.ts, *.test.tsx,
-- *.e2e.js and so on, or anything under __tests__
local function is_js_test_name(path)
    if path:find("/__tests__/", 1, true) then
        return true
    end
    for _, kind in ipairs({ "spec", "test", "e2e" }) do
        if path:match("%." .. kind .. "%.[jt]sx?$") then
            return true
        end
    end
    return false
end

local function playwright_config(path)
    return vim.fs.find({
        "playwright.config.ts",
        "playwright.config.js",
        "playwright.config.mjs",
    }, { upward = true, path = vim.fs.dirname(path) })[1]
end

local function playwright_bin(config)
    return vim.fs.find("node_modules/.bin/playwright", {
        upward = true,
        path = vim.fs.dirname(config),
    })[1]
end

-- Test files of one config, listed once (a few seconds) and kept
local playwright_lists = {}
local function playwright_files(config)
    if playwright_lists[config] then
        return playwright_lists[config]
    end
    local files = {}
    local bin = playwright_bin(config)
    if bin then
        -- neotest calls this from its async tasks, where only async
        -- process calls are allowed
        local _, res = require("neotest.lib").process.run(
            { bin, "test", "--config", config, "--list", "--reporter=json" },
            { stdout = true }
        )
        local ok, report = pcall(vim.json.decode, res and res.stdout or "")
        local root = ok and report.config and report.config.rootDir
        for _, suite in ipairs(root and report.suites or {}) do
            files[vim.fs.joinpath(root, suite.file)] = true
        end
    end
    playwright_lists[config] = files
    return files
end

local function is_playwright_test(path)
    local config = playwright_config(path)
    return config ~= nil and playwright_files(config)[path] == true
end

-- A spec file saved for the first time is not on the list yet: list again
vim.api.nvim_create_autocmd("BufWritePost", {
    group = vim.api.nvim_create_augroup("playwright-list", { clear = true }),
    pattern = { "*.spec.*", "*.test.*" },
    callback = function(args)
        local config = playwright_config(args.file)
        local files = config and playwright_lists[config]
        if files and not files[vim.fs.normalize(args.match)] then
            playwright_lists[config] = nil
        end
    end,
})

-- Playwright settings for the file in the current buffer
local function current_playwright_config()
    return playwright_config(vim.api.nvim_buf_get_name(0))
        or vim.uv.cwd() .. "/playwright.config.ts"
end

return {
    "nvim-neotest/neotest",
    dependencies = {
        "nvim-neotest/nvim-nio",
        "nvim-lua/plenary.nvim",
        "nvim-treesitter/nvim-treesitter",
        "nvim-neotest/neotest-python",
        "marilari88/neotest-vitest",
        "thenbe/neotest-playwright",
    },
    cmd = { "Neotest" },
    opts = function()
        return {
            adapters = {
                require("neotest-python")({ python = python }),
                require("neotest-vitest")({
                    is_test_file = function(path)
                        return is_js_test_name(path)
                            and not is_playwright_test(path)
                    end,
                }),
                require("neotest-playwright").adapter({
                    options = {
                        is_test_file = is_playwright_test,
                        get_playwright_config = current_playwright_config,
                        get_playwright_binary = function()
                            return playwright_bin(current_playwright_config())
                        end,
                        get_cwd = function()
                            return vim.fs.dirname(current_playwright_config())
                        end,
                    },
                }),
            },
            -- result of each test as text at the end of its line
            status = { virtual_text = true },
            -- output window opens when a single run finishes
            output = { open_on_run = true },
            -- failures go to the quickfix list, opened after a run
            quickfix = {
                open = function()
                    vim.cmd("copen")
                end,
            },
        }
    end,
    config = function(_, opts)
        -- failure messages on one line next to the failing line
        local ns = vim.api.nvim_create_namespace("neotest")
        vim.diagnostic.config({
            virtual_text = {
                format = function(d)
                    return (d.message:gsub("%s+", " "):gsub("^%s+", ""))
                end,
            },
        }, ns)
        require("neotest").setup(opts)
    end,
    keys = {
        { "<leader>t", "", desc = "+test" },
        {
            "<leader>tt",
            function()
                neotest().run.run(vim.fn.expand("%"))
            end,
            desc = "Run file",
        },
        {
            "<leader>tT",
            function()
                neotest().run.run(vim.uv.cwd())
            end,
            desc = "Run all test files",
        },
        {
            "<leader>tr",
            function()
                neotest().run.run()
            end,
            desc = "Run nearest",
        },
        {
            "<leader>tl",
            function()
                neotest().run.run_last()
            end,
            desc = "Run last",
        },
        {
            "<leader>ts",
            function()
                neotest().summary.toggle()
            end,
            desc = "Toggle summary",
        },
        {
            "<leader>to",
            function()
                neotest().output.open({ enter = true, auto_close = true })
            end,
            desc = "Show output",
        },
        {
            "<leader>tO",
            function()
                neotest().output_panel.toggle()
            end,
            desc = "Toggle output panel",
        },
        {
            "<leader>tS",
            function()
                neotest().run.stop()
            end,
            desc = "Stop",
        },
        {
            "<leader>tw",
            function()
                neotest().watch.toggle(vim.fn.expand("%"))
            end,
            desc = "Toggle watch",
        },
        {
            "<leader>ta",
            function()
                neotest().run.attach()
            end,
            desc = "Attach to test",
        },
    },
}
