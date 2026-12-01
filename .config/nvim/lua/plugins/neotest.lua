-- Tests, laid out as in LazyVim: neotest for every language that has an
-- adapter (here Python), the same <leader>t keys everywhere. Java uses the
-- same keys through nvim-jdtls instead (see jdtls.lua), because neotest
-- has no adapter for TestNG.
-- https://github.com/nvim-neotest/neotest
-- https://github.com/nvim-neotest/neotest-python
local function neotest()
    return require("neotest")
end

return {
    "nvim-neotest/neotest",
    dependencies = {
        "nvim-neotest/nvim-nio",
        "nvim-lua/plenary.nvim",
        "nvim-treesitter/nvim-treesitter",
        -- pytest (or unittest) from the project's .venv, else from PATH
        "nvim-neotest/neotest-python",
    },
    cmd = { "Neotest" },
    opts = function()
        return {
            adapters = {
                require("neotest-python")({
                    -- the nearest .venv above the test file, so tests find
                    -- their packages wherever nvim was started; otherwise
                    -- the adapter's own lookup (VIRTUAL_ENV, root/.venv)
                    python = function(root)
                        local file = vim.api.nvim_buf_get_name(0)
                        local venv = vim.fs.find(".venv", {
                            upward = true,
                            type = "directory",
                            path = vim.fs.dirname(file),
                        })[1]
                        local python = venv and venv .. "/bin/python"
                        if python and vim.uv.fs_stat(python) then
                            return { python }
                        end
                        local base = require("neotest-python.base")
                        return base.get_python_command(root)
                    end,
                }),
            },
            -- result of each test as text at the end of its line
            status = { virtual_text = true },
            -- output window opens when a single run finishes
            output = { open_on_run = true },
        }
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
