-- Project root of the current buffer, found the way LazyVim does it
-- (lazyvim/util/root.lua): the language server's workspace folder that holds
-- the file, else the nearest folder with .git, else Neovim's working
-- directory. Telescope searches and the git keys use it, so they follow the
-- file in the current window wherever Neovim was started.
local M = {}

-- Folder the buffer stands for: the oil folder, the current file's folder,
-- or Neovim's working directory for other buffers
function M.start_dir()
    if vim.bo.filetype == "oil" then
        local ok, oil = pcall(require, "oil")
        local dir = ok and oil.get_current_dir() or nil
        if dir then
            return dir
        end
    end
    local name = vim.api.nvim_buf_get_name(0)
    if vim.bo.buftype == "" and name ~= "" then
        local dir = vim.fn.fnamemodify(name, ":p:h")
        if vim.fn.isdirectory(dir) == 1 then
            return dir
        end
    end
    return vim.fn.getcwd()
end

-- Deepest workspace folder of an attached language server that holds path
local function lsp_root(path)
    local best
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
        local folders = client.workspace_folders or {}
        if #folders == 0 and client.root_dir then
            folders = { { name = client.root_dir } }
        end
        for _, ws in ipairs(folders) do
            local dir = ws.name or vim.uri_to_fname(ws.uri)
            dir = vim.fs.normalize(dir)
            if
                (path == dir or path:sub(1, #dir + 1) == dir .. "/")
                and (not best or #dir > #best)
            then
                best = dir
            end
        end
    end
    return best
end

function M.get()
    local name = vim.api.nvim_buf_get_name(0)
    if vim.bo.buftype == "" and name ~= "" then
        local root = lsp_root(vim.fs.normalize(vim.fn.fnamemodify(name, ":p")))
        if root then
            return root
        end
    end
    local git = vim.fs.find(".git", { upward = true, path = M.start_dir() })[1]
    return git and vim.fs.dirname(git) or vim.fn.getcwd()
end

return M
