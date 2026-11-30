-- Line length as in PEP 8, the one place the Lua config reads it from.
-- Formatters with their own config file repeat the code width there:
-- .stylua.toml (stylua), flake.nix (nixfmt for `nix fmt`) and
-- nix/shared/home.nix (ruff).
return {
    code = 79, -- formatters on save, the marker sits in the next column
    comment = 72, -- comments in code, wrapped while typing
    text = 79, -- markdown and plain text, wrapped while typing
    commit = 72, -- commit messages (git convention)
}
