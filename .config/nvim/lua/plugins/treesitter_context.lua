-- Keeps the current class and method signature pinned at the top of the
-- window while scrolling through a long method.
-- https://github.com/nvim-treesitter/nvim-treesitter-context
return {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
        -- at most 3 pinned lines, so deep nesting does not eat the screen;
        -- the innermost scopes are kept
        max_lines = 3,
        trim_scope = "outer",
    },
}
