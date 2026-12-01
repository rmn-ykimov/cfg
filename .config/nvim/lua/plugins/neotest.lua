-- Tests, set up as in LazyVim (extras test.core + lang.python): neotest
-- with neotest-python, keys on <leader>t. Java uses the same keys through
-- nvim-jdtls instead (see jdtls.lua), because neotest has no adapter for
-- TestNG.
-- As everywhere in Neovim, the project is the folder nvim was started in:
-- `cd project && nvim`. The test tree and "all tests" work from there.
-- https://github.com/nvim-neotest/neotest
-- https://github.com/nvim-neotest/neotest-python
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

return {
    "nvim-neotest/neotest",
    dependencies = {
        "nvim-neotest/nvim-nio",
        "nvim-lua/plenary.nvim",
        "nvim-treesitter/nvim-treesitter",
        "nvim-neotest/neotest-python",
    },
    cmd = { "Neotest" },
    opts = function()
        return {
            adapters = { require("neotest-python")({ python = python }) },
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
