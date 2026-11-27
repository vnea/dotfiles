return {
    "jake-stewart/multicursor.nvim",
    branch = "1.0",
    event = "BufEnter",
    config = function()
        local mc = require("multicursor-nvim")

        mc.setup()

        local set = vim.keymap.set

        -- Add or skip cursor above/below the main cursor.
        set({ "n", "x" }, "<C-up>", function() mc.lineAddCursor(-1) end)
        set({ "n", "x" }, "<C-down>", function() mc.lineAddCursor(1) end)
        -- In firenvim (browser), Hammerspoon/Karabiner remap Ctrl+Up/Down to Cmd+Up/Down
        if vim.g.started_by_firenvim then
            set({ "n", "x" }, "<D-up>", function() mc.lineAddCursor(-1) end)
            set({ "n", "x" }, "<D-down>", function() mc.lineAddCursor(1) end)
        end
        -- set({ "n", "x" }, "<leader><up>", function() mc.lineSkipCursor(-1) end)
        -- set({ "n", "x" }, "<leader><down>", function() mc.lineSkipCursor(1) end)

        -- Add or skip adding a new cursor by matching word/selection
        set({ "n", "x" }, "☁" --[[ <Cmd-j> ]], function() mc.matchAddCursor(1) end) -- Does not work on Kitty
        set({ "n", "x" }, "<leader>j", function() mc.matchAddCursor(1) end)
        set({ "n", "x" }, "<leader>k", function() mc.matchSkipCursor(1) end)
        -- set({ "n", "x" }, "<leader>N", function() mc.matchAddCursor(-1) end)
        -- set({ "n", "x" }, "<leader>S", function() mc.matchSkipCursor(-1) end)

        -- In normal/visual mode, press `mwap` will create a cursor in every match of
        -- the word captured by `iw` (or visually selected range) inside the bigger
        -- range specified by `ap`. Useful to replace a word inside a function, e.g. mwif.
        -- set({ "n", "x" }, "mw", function()
            -- mc.operator({ motion = "iw", visual = true })
            -- Or you can pass a pattern, press `mwi{` will select every \w,
            -- basically every char in a `{ a, b, c, d }`.
            -- mc.operator({ pattern = [[\<\w]] })
        -- end)

        -- Press `mWi"ap` will create a cursor in every match of string captured by `i"` inside range `ap`.
        -- set("n", "mW", mc.operator)

        -- Add all matches in the document
        set({ "n", "x" }, "☂" --[[ <Cmd-S-j> ]], mc.matchAllAddCursors) -- Does not work on Kitty
        set({ "n", "x" }, "<leader>J", mc.matchAllAddCursors)

        -- You can also add cursors with any motion you prefer:
        -- set("n", "<right>", function()
        --     mc.addCursor("w")
        -- end)
        -- set("n", "<leader><right>", function()
        --     mc.skipCursor("w")
        -- end)

        -- Rotate the main cursor.
        -- set({ "n", "x" }, "<left>", mc.nextCursor)
        -- set({ "n", "x" }, "<right>", mc.prevCursor)

        -- Delete the main cursor.
        -- set({ "n", "x" }, "<leader>x", mc.deleteCursor)

        -- Add and remove cursors with control + left click.
        set("n", "<C-leftmouse>", mc.handleMouse)
        set("n", "<C-leftdrag>", mc.handleMouseDrag)
        set("n", "<C-leftrelease>", mc.handleMouseRelease)

        -- Easy way to add and remove cursors using the main cursor.
        -- set({ "n", "x" }, "<c-b>", mc.toggleCursor)

        -- Clone every cursor and disable the originals.
        -- set({ "n", "x" }, "<leader><c-q>", mc.duplicateCursors)

        set("n", "<esc>", function()
            if not mc.cursorsEnabled() then
                mc.enableCursors()
            elseif mc.hasCursors() then
                mc.clearCursors()
            else
                -- Default <esc> handler.
            end
        end)

        -- bring back cursors if you accidentally clear them
        set("n", "<leader>gv", mc.restoreCursors)

        -- Align cursor columns.
        -- set("n", "<leader>a", mc.alignCursors)

        -- Split visual selections by regex.
        -- set("x", "S", mc.splitCursors)

        -- Append/insert for each line of visual selections.
        set("x", "I", mc.insertVisual)
        set("x", "A", mc.appendVisual)

        -- -- match new cursors within visual selections by regex.
        -- set("x", "M", mc.matchCursors)

        -- Rotate visual selection contents.
        -- set("x", "<leader>t", function() mc.transposeCursors(1) end)
        -- set("x", "<leader>T", function() mc.transposeCursors(-1) end)

        -- Jumplist support
        -- set({ "x", "n" }, "<c-i>", mc.jumpForward)
        -- set({ "x", "n" }, "<c-o>", mc.jumpBackward)

        -- Customize how cursors look.
        local hl = vim.api.nvim_set_hl
        hl(0, "MultiCursorCursor", { link = "Cursor" })
        hl(0, "MultiCursorVisual", { link = "Visual" })
        hl(0, "MultiCursorSign", { link = "SignColumn" })
        hl(0, "MultiCursorMatchPreview", { link = "Search" })
        hl(0, "MultiCursorDisabledCursor", { link = "Visual" })
        hl(0, "MultiCursorDisabledVisual", { link = "Visual" })
        hl(0, "MultiCursorDisabledSign", { link = "SignColumn" })
    end
}
