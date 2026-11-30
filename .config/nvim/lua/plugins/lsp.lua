-- Language servers. The servers themselves come from Nix
-- (nix/shared/packages.nix); this file only configures and enables them.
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
                    local tb = require("telescope.builtin")

                    -- back from a definition: <C-t>
                    map("gd", tb.lsp_definitions, "[G]oto [D]efinition")
                    map("gr", tb.lsp_references, "[G]oto [R]eferences")
                    map(
                        "gI",
                        tb.lsp_implementations,
                        "[G]oto [I]mplementation"
                    )
                    map(
                        "<leader>D",
                        tb.lsp_type_definitions,
                        "Type [D]efinition"
                    )
                    map(
                        "<leader>ds",
                        tb.lsp_document_symbols,
                        "[D]ocument [S]ymbols"
                    )
                    map(
                        "<leader>ws",
                        tb.lsp_dynamic_workspace_symbols,
                        "[W]orkspace [S]ymbols"
                    )
                    map("<leader>rn", vim.lsp.buf.rename, "[R]e[n]ame")
                    map(
                        "<leader>ca",
                        vim.lsp.buf.code_action,
                        "[C]ode [A]ction",
                        { "n", "x" }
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
                        map("<leader>th", function()
                            vim.lsp.inlay_hint.enable(
                                not vim.lsp.inlay_hint.is_enabled({
                                    bufnr = event.buf,
                                })
                            )
                        end, "[T]oggle Inlay [H]ints")
                    end
                end,
            })

            -- Tell the servers what blink.cmp can do on top of Neovim
            local capabilities = vim.lsp.protocol.make_client_capabilities()
            capabilities =
                require("blink.cmp").get_lsp_capabilities(capabilities)

            -- Server name (as in `:help lspconfig-all`) = extra settings.
            -- Java (jdtls) is started by nvim-java, not from here.
            local servers = {
                pyright = {},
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
        end,
    },
}
