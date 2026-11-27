return {
    "saghen/blink.cmp",
    dependencies = "rafamadriz/friendly-snippets",
    version = "1.*",
    opts = {
        -- In firenvim (browser), Hammerspoon/Karabiner remap Ctrl+Y to Cmd+Shift+Z and Ctrl+N to Cmd+N
        keymap = vim.g.started_by_firenvim and {
            preset = "default",
            ["<D-Z>"] = { "select_and_accept" },
            ["<D-S-z>"] = { "select_and_accept" },
            ["<D-n>"] = { "select_next", "fallback_to_mappings" },
        } or { preset = "default" },
        sources = {
            providers = {
                path = {
                    opts = {
                        show_hidden_files_by_default = true,
                    },
                },
            },
        },
    },
    opts_extend = {
        "sources.default",
    },
}
