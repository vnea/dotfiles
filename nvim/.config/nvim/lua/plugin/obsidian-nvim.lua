return {
    "obsidian-nvim/obsidian.nvim",
    version = "*",
    cond = function()
        return string.find(vim.fn.getcwd(), "Obsidian Vault") ~= nil
    end,
    opts = {
        legacy_commands = false,
        workspaces = {
            {
                name = "personal",
                path = "~/Documents/Obsidian Vault",
            },
        },
    },
}
