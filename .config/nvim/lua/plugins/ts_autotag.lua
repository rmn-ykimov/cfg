-- Close and rename XML/HTML tags while typing: <dependency> gets its
-- </dependency>, renaming one tag renames its pair. Uses the treesitter
-- parsers (xml, html) from treesitter.lua. As in LazyVim and AstroNvim.
-- https://github.com/windwp/nvim-ts-autotag
return {
    "windwp/nvim-ts-autotag",
    event = { "BufReadPre", "BufNewFile" },
    opts = {},
}
