return {
    "esmuellert/codediff.nvim",
    dependencies = { "MunifTanjim/nui.nvim" },
    cmd = "CodeDiff",
    opts = {
        diff = {
            conflict_result_position = "center",
        },
        explorer = {
            position = "bottom", -- "left" or "bottom"
            view_mode = "tree", -- "list" or "tree"
        }
    }
}
