-- Plugin manager. Every file in lua/plugins/ returns one plugin spec (or a
-- list of specs) and is picked up automatically: a new plugin = a new file.
-- https://github.com/folke/lazy.nvim

-- Install lazy.nvim on the first start
local function ensure_lazy()
    local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
    if not vim.uv.fs_stat(lazypath) then
        local lazyrepo = "https://github.com/folke/lazy.nvim.git"
        local out = vim.fn.system({
            "git",
            "clone",
            "--filter=blob:none",
            "--branch=stable",
            lazyrepo,
            lazypath,
        })
        if vim.v.shell_error ~= 0 then
            error("Error cloning lazy.nvim:\n" .. out)
        end
    end
    vim.opt.rtp:prepend(lazypath)
end

-- `:Lazy` window icons: Nerd Font ones, or plain unicode without it
local function get_lazy_options()
    return {
        -- No LuaRocks builds. The only plugin with a rockspec is image.nvim,
        -- and its `magick` rock serves only the magick_rock processor; this
        -- config uses magick_cli (the `magick` program), so the rock is not
        -- needed, and building it wants a Lua 5.1 that is not installed.
        rocks = { enabled = false },
        ui = {
            icons = vim.g.have_nerd_font and {} or {
                cmd = "⌘",
                config = "🛠",
                event = "📅",
                ft = "📂",
                init = "⚙",
                keys = "🗝",
                plugin = "🔌",
                runtime = "💻",
                require = "🌙",
                source = "📄",
                start = "🚀",
                task = "📌",
                lazy = "💤 ",
            },
        },
    }
end

local function setup()
    ensure_lazy()
    require("lazy").setup({ { import = "plugins" } }, get_lazy_options())
end

return { setup = setup }
