require("core.autocommands")
require("core.keymaps")
require("core.options")
require("plugin_manager.lazy").setup()
-- warn at start when a configured tool has no program (:checkhealth tools)
require("tools").warn_on_start()

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=4 sts=4 sw=4 et
