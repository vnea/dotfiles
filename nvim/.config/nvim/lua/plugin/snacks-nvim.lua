return {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    ---@type snacks.Config
    opts = {
        bigfile = { enabled = true },
        dashboard = { enabled = true },
        -- explorer = { enabled = true },
        image = {
            enabled = true,
        },
        indent = { enabled = false },
        input = { enabled = true },
        -- lazygit = { enabled = true },
        picker = {
            enabled = true,
            matcher = {
                frecency = true,
            },
            formatters = {
                file = {
                    truncate = 200,
                },
            },
            layout = {
                preview = "main",
                layout = {
                    box = "vertical",
                    backdrop = false,
                    width = 0,
                    height = 0.3,
                    position = "top",
                    border = "top",
                    title = " {title} {live} {flags}",
                    title_pos = "center",
                    { win = "input", height = 1, border = "bottom" },
                    {
                        box = "horizontal",
                        { win = "list",    border = "none" },
                        { win = "preview", title = "{preview}", width = 0.6, border = "left" },
                    },
                },
            },
            win = {
                input = {
                    keys = {
                        ["<Esc>"] = { "close", mode = { "n", "i" } },
                    },
                },
            },
        },
        -- notifier = { enabled = true },
        -- quickfile = { enabled = true },
        -- scope = { enabled = true },
        -- scroll = { enabled = true },
        statuscolumn = { enabled = true },
        -- words = { enabled = true },
    },
    ---@module "snacks"
    ---@diagnostic disable-next-line: missing-fields
    keys = {
        -- ======================
        -- Module: picker
        -- ======================

        -- Top Pickers & Explorer
        {
            "<C-n>",
            function()
                if string.find(vim.fn.getcwd(), "Obsidian Vault") ~= nil then
                    vim.cmd("Obsidian quick_switch")
                else
                    Snacks.picker.files({
                        finder = "files",
                        format = "file",
                        show_empty = true,
                        hidden = true,
                        ignored = true,
                        follow = true,
                        supports_live = true,
                        exclude = {
                            ".git/",
                            ".idea/",
                            ".vscode/",
                            "node_modules/",
                            ".venv",
                            ".terraform",
                        },
                    })
                end
            end,
            desc = "File Picker",
        },
        {
            "<leader>rc",
            function()
                Snacks.picker.command_history({
                    layout = {
                        preview = false,
                        layout = {
                            box = "horizontal",
                            width = 0.8,
                            min_width = 120,
                            height = 0.8,
                            {
                                box = "vertical",
                                border = true,
                                title = "{title} {live} {flags}",
                                { win = "input", height = 1,     border = "bottom" },
                                { win = "list",  border = "none" },
                            },
                            { win = "preview", title = "{preview}", border = true, width = 0.5 },
                        },
                    }
                })
            end,
            desc = "Command History"
        },
        ---@diagnostic disable-next-line: assign-type-mismatch
        { "☀", --[[ <C-S-l>, check Alacritty conf ]] function() Snacks.picker.buffers({ layout = { preview = false } }) end, desc = "Buffers" },

        -- Git
        { "<leader>gl", function() Snacks.picker.git_log() end, desc = "Git Log" },
        { "<leader>gL", function() Snacks.picker.git_log_line() end, desc = "Git Log Line" },
        { "<leader>gs", function() Snacks.picker.git_status() end, desc = "Git Status" },

        -- Search
        { "<leader>H", function() Snacks.picker.help() end, desc = "Help Pages" },
    },
}
