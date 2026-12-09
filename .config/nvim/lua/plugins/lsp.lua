-- Language servers. The servers themselves come from Nix (the language
-- files in shared/); this file only configures and enables them.
-- https://github.com/neovim/nvim-lspconfig
-- https://github.com/folke/lazydev.nvim
-- https://github.com/saghen/blink.cmp (completion capabilities)

return {
    {
        -- Lua LSP knows the Neovim API and the plugins when editing this
        -- config (vim.uv types come with Neovim itself)
        "folke/lazydev.nvim",
        ft = "lua",
        opts = {},
    },
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            -- LSP progress in the corner
            { "j-hui/fidget.nvim", opts = {} },
            "saghen/blink.cmp",
        },
        config = function()
            -- Buffer-local keys and highlights, set when a server attaches
            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup(
                    "lsp-attach",
                    { clear = true }
                ),
                callback = function(event)
                    local map = function(keys, func, desc, mode)
                        mode = mode or "n"
                        vim.keymap.set(
                            mode,
                            keys,
                            func,
                            { buffer = event.buf, desc = "LSP: " .. desc }
                        )
                    end
                    -- Neovim's own LSP keys (grr gri grt gO grn gra) are
                    -- kept; the list ones open in Telescope with a
                    -- preview instead of the quickfix list. grn (rename)
                    -- and gra (code action) stay as Neovim sets them.
                    local tb = require("telescope.builtin")
                    -- back from a definition: <C-t>
                    map("gd", tb.lsp_definitions, "[G]oto [D]efinition")
                    map("grr", tb.lsp_references, "References")
                    map("gri", tb.lsp_implementations, "Implementations")
                    map("grt", tb.lsp_type_definitions, "Type definition")
                    map("gO", tb.lsp_document_symbols, "Document symbols")
                    map(
                        "<leader>ws",
                        tb.lsp_dynamic_workspace_symbols,
                        "[W]orkspace [S]ymbols"
                    )
                    -- declaration, not definition (e.g. a C header)
                    map("gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")

                    -- Highlight other uses of the word under the cursor
                    -- while it rests; clear them when the cursor moves
                    local client =
                        vim.lsp.get_client_by_id(event.data.client_id)
                    if
                        client
                        and client:supports_method(
                            vim.lsp.protocol.Methods.textDocument_documentHighlight
                        )
                    then
                        local highlight_augroup = vim.api.nvim_create_augroup(
                            "lsp-highlight",
                            { clear = false }
                        )
                        vim.api.nvim_create_autocmd(
                            { "CursorHold", "CursorHoldI" },
                            {
                                buffer = event.buf,
                                group = highlight_augroup,
                                callback = vim.lsp.buf.document_highlight,
                            }
                        )
                        vim.api.nvim_create_autocmd(
                            { "CursorMoved", "CursorMovedI" },
                            {
                                buffer = event.buf,
                                group = highlight_augroup,
                                callback = vim.lsp.buf.clear_references,
                            }
                        )
                        vim.api.nvim_create_autocmd("LspDetach", {
                            group = vim.api.nvim_create_augroup(
                                "lsp-detach",
                                { clear = true }
                            ),
                            callback = function(event2)
                                vim.lsp.buf.clear_references()
                                vim.api.nvim_clear_autocmds({
                                    group = "lsp-highlight",
                                    buffer = event2.buf,
                                })
                            end,
                        })
                    end

                    -- Toggle inlay hints where the server supports them
                    if
                        client
                        and client:supports_method(
                            vim.lsp.protocol.Methods.textDocument_inlayHint
                        )
                    then
                        map("<leader>uh", function()
                            vim.lsp.inlay_hint.enable(
                                not vim.lsp.inlay_hint.is_enabled({
                                    bufnr = event.buf,
                                })
                            )
                        end, "Toggle inlay [h]ints")
                    end
                end,
            })

            -- Tell the servers what blink.cmp can do on top of Neovim
            local capabilities = vim.lsp.protocol.make_client_capabilities()
            capabilities =
                require("blink.cmp").get_lsp_capabilities(capabilities)

            -- Server name (as in `:help lspconfig-all`) = extra settings.
            -- Java (jdtls) is started by nvim-jdtls (jdtls.lua), not here.
            local servers = {
                -- Python: use the project's .venv (uv, python -m venv) when
                -- there is one in the project root, so imports from its
                -- packages resolve without activating it first
                pyright = {
                    -- lspconfig's markers plus .venv, so a folder with just
                    -- a .venv (no pyproject.toml) is a project too; without
                    -- a root pyright ignores the pythonPath set below
                    root_markers = {
                        "pyrightconfig.json",
                        "pyproject.toml",
                        "setup.py",
                        "setup.cfg",
                        "requirements.txt",
                        "Pipfile",
                        ".venv",
                        ".git",
                    },
                    before_init = function(_, config)
                        -- nearest .venv above the file being opened, so it
                        -- is found even when the project has no marker
                        -- file and the server root is a folder higher up
                        local file = vim.api.nvim_buf_get_name(0)
                        local venv = vim.fs.find(".venv", {
                            upward = true,
                            type = "directory",
                            path = vim.fs.dirname(file),
                        })[1]
                        local python = venv and venv .. "/bin/python"
                        if python and vim.uv.fs_stat(python) then
                            config.settings = vim.tbl_deep_extend(
                                "force",
                                config.settings or {},
                                { python = { pythonPath = python } }
                            )
                        end
                    end,
                },
                -- TypeScript and JavaScript, settings as in LazyVim
                -- (lang.typescript): the project's own TypeScript from
                -- node_modules when there is one, imports follow moved
                -- files, inlay hints for <leader>uh
                vtsls = {
                    settings = {
                        complete_function_calls = true,
                        vtsls = {
                            autoUseWorkspaceTsdk = true,
                            enableMoveToFileCodeAction = true,
                            experimental = {
                                maxInlayHintLength = 30,
                                completion = {
                                    enableServerSideFuzzyMatch = true,
                                },
                            },
                        },
                        typescript = {
                            -- memory cap of the TypeScript server in MB
                            -- (VS Code default 3072); a project of 12k
                            -- files needs about 4.2 GB and crashed at the
                            -- default
                            tsserver = { maxTsServerMemory = 8192 },
                            updateImportsOnFileMove = { enabled = "always" },
                            suggest = { completeFunctionCalls = true },
                            inlayHints = {
                                enumMemberValues = { enabled = true },
                                functionLikeReturnTypes = { enabled = true },
                                parameterNames = { enabled = "literals" },
                                parameterTypes = { enabled = true },
                                propertyDeclarationTypes = { enabled = true },
                                variableTypes = { enabled = false },
                            },
                        },
                    },
                },
                -- ESLint: the project's rules as diagnostics, and its
                -- autofixes on save before Prettier (conform.lua); starts
                -- only where the project has an ESLint config. "auto" finds
                -- the config of each package in a monorepo.
                eslint = {
                    settings = {
                        workingDirectories = { mode = "auto" },
                    },
                },
                -- Swift (also C/C++/Objective-C through its built-in clangd);
                -- starts only where sourcekit-lsp is on PATH (Xcode on the
                -- Mac), elsewhere nvim skips it quietly
                sourcekit = {},
                -- XML: pom.xml, testng.xml (tags and validation from the XSD)
                lemminx = {},
                nixd = {
                    settings = {
                        nixd = {
                            formatting = {
                                command = {
                                    "nixfmt",
                                    "--width="
                                        .. require("core.line_length").code,
                                },
                            },
                        },
                    },
                },
                lua_ls = {
                    cmd = { "lua-language-server" },
                    settings = {
                        Lua = {
                            -- no prompts about third-party libraries
                            workspace = { checkThirdParty = false },
                            completion = { callSnippet = "Replace" },
                            -- noisy for plugin option tables
                            diagnostics = { disable = { "missing-fields" } },
                        },
                    },
                },
            }
            -- the same settings for JavaScript files (as LazyVim does)
            servers.vtsls.settings.javascript =
                servers.vtsls.settings.typescript

            for server_name, server_config in pairs(servers) do
                local server = server_config or {}
                server.capabilities = vim.tbl_deep_extend(
                    "force",
                    {},
                    capabilities,
                    server.capabilities or {}
                )

                vim.lsp.config(server_name, server)
                vim.lsp.enable(server_name)
            end

            -- Linked editing: renaming an XML/HTML tag renames its pair
            -- (<scope> and </scope>) through the server (lemminx), built
            -- into Neovim 0.12; on for every server that supports it
            vim.lsp.linked_editing_range.enable(true)
        end,
    },
}
