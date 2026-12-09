-- :checkhealth tools - every tool the config calls has its program
local M = {}

function M.check()
    local h = vim.health
    local res = require("tools").check()

    h.start("Programs the config calls")
    for _, m in ipairs(res.missing) do
        h.error(
            m[1] .. " is missing (" .. m[2] .. ")",
            "Add it to its language file in shared/ or remove the setting"
        )
    end
    for _, o in ipairs(res.ok) do
        h.ok(o[1] .. " (" .. o[2] .. ")")
    end
    for _, s in ipairs(res.skipped) do
        h.info(s[1] .. " not expected here (" .. s[2] .. "; " .. s[3] .. ")")
    end
end

return M
