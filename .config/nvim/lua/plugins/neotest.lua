-- Tests, laid out as in LazyVim: neotest for every language that has an
-- adapter (here Python), the same <leader>t keys everywhere. Java uses the
-- same keys through nvim-jdtls instead (see jdtls.lua), because neotest
-- has no adapter for TestNG.
-- Like neogit, everything follows the project of the current file, not
-- the folder nvim was started in.
-- https://github.com/nvim-neotest/neotest
-- https://github.com/nvim-neotest/neotest-python
local function neotest()
    return require("neotest")
end

-- What marks a Python project: neotest-python's own markers plus .venv
-- and .git, so a folder with only a .venv or a git repository counts
local markers = {
    "pyproject.toml",
    "setup.cfg",
    "setup.py",
    "pytest.ini",
    "mypy.ini",
    ".venv",
    ".git",
}

-- Project folder of the current file, or Neovim's working folder when the
-- file is not in a project
local function project_dir()
    local file = vim.api.nvim_buf_get_name(0)
    return file ~= "" and vim.fs.root(0, markers) or vim.uv.cwd()
end

-- Python of the nearest .venv above the current file, so tests find their
-- packages; otherwise the adapter's own lookup (VIRTUAL_ENV, root/.venv)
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
        -- pytest (or unittest) from the project's .venv, else from PATH
        "nvim-neotest/neotest-python",
    },
    cmd = { "Neotest" },
    opts = function()
        local adapter = require("neotest-python")({ python = python })
        -- A project root only where markers are found. Without a marker
        -- neotest would take the working folder (e.g. ~) as the project and
        -- scan all of it; this way a test file opened from anywhere gets
        -- its own project, as the git keys do (neogit.lua).
        adapter.root =
            require("neotest.lib").files.match_root_pattern(unpack(markers))
        return {
            adapters = { adapter },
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
                neotest().run.run(vim.fn.expand("%:p"))
            end,
            desc = "Run file",
        },
        {
            "<leader>tT",
            function()
                neotest().run.run(project_dir())
            end,
            desc = "Run all tests of this project",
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
                neotest().watch.toggle(vim.fn.expand("%:p"))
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
