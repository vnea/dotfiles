return {
    "glacambre/firenvim",
    build = ":call firenvim#install(0)",
    config = function()
        vim.g.firenvim_config = {
            localSettings = {
                [".*"] = {
                    takeover = "never",
              }
            }
        }

        -- No terminal emulator to handle copy/paste: Hammerspoon/Karabiner turn
        -- Ctrl(+Shift)+C/V into Cmd(+Shift)+C/V in the browser, so map those here
        if vim.g.started_by_firenvim then
            for _, lhs in ipairs({ "<D-c>", "<D-C>", "<D-S-c>" }) do
                vim.keymap.set("x", lhs, '"+y', { desc = "Copy to clipboard" })
            end
            for _, lhs in ipairs({ "<D-v>", "<D-V>", "<D-S-v>" }) do
                vim.keymap.set({ "n", "x" }, lhs, '"+P', { desc = "Paste from clipboard" })
                vim.keymap.set({ "i", "c" }, lhs, "<C-r>+", { desc = "Paste from clipboard" })
            end
        end
    end,
}
