--!strict
local wm = omniwm

local apps = {
    { key = "Comma", bundleId = "com.brave.Browser", workspace = 1 },
    { key = "Period", bundleId = "net.kovidgoyal.kitty", workspace = 2 },
    { key = "Slash", bundleId = "com.jetbrains.intellij.ce", workspace = 3 },
    { key = "K", bundleId = "com.tinyspeck.slackmacgap", workspace = 4 },
    { key = "I", bundleId = "com.microsoft.teams2", workspace = 7 },
    { key = "O", bundleId = "org.pgadmin.pgadmin4", workspace = 8 },
    { key = "P", bundleId = "com.microsoft.Outlook", workspace = 9 },
}

for _, app in apps do
    wm.rule { bundleId = app.bundleId, assignToWorkspace = tostring(app.workspace) }
end

wm.rule { bundleId = "com.tinyspeck.slackmacgap", layout = "tile" }

for _, app in apps do
    wm.keymap.set("Option+" .. app.key, function(ctx)
        local floatingWindowId = nil
        for _, window in ctx.windows or {} do
            if window.bundleId == app.bundleId and not window.minimized then
                if not window.floating then
                    wm.dispatch("window", "focus", window.id)
                    return
                end
                floatingWindowId = floatingWindowId or window.id
            end
        end
        if floatingWindowId then
            wm.dispatch("window", "focus", floatingWindowId)
            return
        end
        wm.openApp(app.bundleId)
    end, { reads = { "windows" }, label = "Launch or focus " .. app.bundleId })
end

wm.keymap.set("Option+L", wm.act.launch({ "/usr/bin/open", "-R", "/Users/victornea/Desktop" }))

wm.keymap.set("Option+Tab", wm.cmd.switchWorkspace("back-and-forth"))
wm.keymap.set("Option+F", wm.cmd.toggleNativeFullscreen())
wm.keymap.set("F6", wm.act.launch({ "/Applications/kitty.app/Contents/MacOS/kitten", "quick-access-terminal" }))

local function focusedColumnIsTabbed(ctx): boolean
    local placement = ctx.placement
    if not placement or not placement.column then
        return false
    end
    for _, workspace in ctx.workspaces or {} do
        if workspace.name == placement.workspace and workspace.columns then
            local column = workspace.columns[placement.column]
            return column ~= nil and column.mode == "tabbed"
        end
    end
    return false
end

local TABBED_WORKSPACES_KEY = "accordion.workspaces"

local function isTabbedWorkspace(name: string): boolean
    local tabbedWorkspaces = wm.store.get(TABBED_WORKSPACES_KEY) or {}
    return tabbedWorkspaces[name] == true
end

local function setTabbedWorkspace(name: string, tabbed: boolean)
    local tabbedWorkspaces = wm.store.get(TABBED_WORKSPACES_KEY) or {}
    tabbedWorkspaces[name] = if tabbed then true else nil
    wm.store.set(TABBED_WORKSPACES_KEY, tabbedWorkspaces)
end

local function currentWorkspace(lookups)
    for _, workspace in lookups.workspaces or {} do
        if workspace.current then
            return workspace
        end
    end
    return nil
end

local function tiledWindowsInLayoutOrder(lookups, workspaceName: string)
    local tiled = {}
    for _, window in lookups.windows or {} do
        if window.workspace == workspaceName
            and not window.floating
            and not window.minimized
            and not window.scratchpad
            and not window.appHidden
        then
            table.insert(tiled, window)
        end
    end
    table.sort(tiled, function(a, b)
        if (a.column or 0) ~= (b.column or 0) then
            return (a.column or 0) < (b.column or 0)
        end
        return (a.columnPosition or 0) < (b.columnPosition or 0)
    end)
    return tiled
end

local function keepCurrentWorkspaceAsOneFullWidthTabbedColumn(lookups)
    local workspace = currentWorkspace(lookups)
    if not workspace or workspace.layout ~= "niri" or not isTabbedWorkspace(workspace.name) then
        return
    end
    local tiled = tiledWindowsInLayoutOrder(lookups, workspace.name)
    if #tiled == 0 then
        return
    end
    local ids = {}
    local columnIndexes = {}
    for _, window in tiled do
        table.insert(ids, window.id)
        columnIndexes[window.column or 0] = true
    end
    local columnCount = 0
    for _ in columnIndexes do
        columnCount += 1
    end
    if columnCount > 1 then
        wm.dispatch("window", "gather", ids)
        return
    end
    local column = workspace.columns and workspace.columns[tiled[1].column or 1]
    if column and column.mode ~= "tabbed" then
        local anchorId = workspace.focusedWindow or ids[1]
        wm.dispatch("window", "toggle-column-tabbed", anchorId)
        wm.dispatch("window", "set-container-primary-span", anchorId, "100%")
    end
end

local function stackWorkspaceAsTabs(ctx)
    local workspace = currentWorkspace(ctx)
    if not workspace then
        return
    end
    setTabbedWorkspace(workspace.name, true)
    keepCurrentWorkspaceAsOneFullWidthTabbedColumn(ctx)
end

local function splitFocusedColumnIntoTiles(ctx)
    local workspace = currentWorkspace(ctx)
    if workspace then
        setTabbedWorkspace(workspace.name, false)
    end
    local placement = ctx.placement
    if not ctx.windowId or not placement or not placement.column then
        return
    end
    if focusedColumnIsTabbed(ctx) then
        wm.dispatch("window", "toggle-column-tabbed", ctx.windowId)
    end
    for index, id in placement.members do
        if index > 1 then
            wm.dispatch("window", "place-in-own-column", id, placement.column + index - 1)
        end
    end
    wm.dispatch(wm.cmd.balanceSizes())
end

local function focusedTabIndex(ctx): (number?, number)
    local placement = ctx.placement
    if not placement or not placement.column or not focusedColumnIsTabbed(ctx) then
        return nil, 0
    end
    return table.find(placement.members, ctx.windowId), #placement.members
end

local function focusPreviousTabOrLeft(ctx)
    local index = focusedTabIndex(ctx)
    if index and index > 1 then
        wm.dispatch(wm.cmd.focus("up"))
    else
        wm.dispatch(wm.cmd.focus("left"))
    end
end

local function focusNextTabOrRight(ctx)
    local index, count = focusedTabIndex(ctx)
    if index and index < count then
        wm.dispatch(wm.cmd.focus("down"))
    else
        wm.dispatch(wm.cmd.focus("right"))
    end
end

local layoutReads = { "windows", "placement", "workspaces", "columns", "details" }

local tabbedLayoutReads = { reads = { "windows", "workspaces", "columns", "details" } }

wm.on("layout.changed", keepCurrentWorkspaceAsOneFullWidthTabbedColumn, tabbedLayoutReads)
wm.on("workspace.active", keepCurrentWorkspaceAsOneFullWidthTabbedColumn, tabbedLayoutReads)

local WORKSPACES_TABBED_AT_STARTUP = { ["4"] = true }

wm.timer({ afterSeconds = 1 }, function(ctx)
    wm.store.set(TABBED_WORKSPACES_KEY, WORKSPACES_TABBED_AT_STARTUP)
    keepCurrentWorkspaceAsOneFullWidthTabbedColumn(ctx)
end, tabbedLayoutReads)

local service = wm.keymap.mode("service", { oneShot = true })
wm.keymap.set("Option+A", service)
wm.keymap.set("T", splitFocusedColumnIntoTiles, { reads = layoutReads, mode = "service" })
wm.keymap.set("Q", stackWorkspaceAsTabs, { reads = layoutReads, mode = "service" })
wm.keymap.set(
    "Period",
    wm.act.launch({ "/Applications/kitty.app/Contents/MacOS/kitten", "quick-access-terminal" }),
    { mode = "service" }
)

wm.keymap.set("Left Arrow", focusPreviousTabOrLeft, { reads = layoutReads, mode = "service" })
wm.keymap.set("Right Arrow", focusNextTabOrRight, { reads = layoutReads, mode = "service" })
wm.keymap.set("Down Arrow", wm.cmd.focus("down"), { mode = "service" })
wm.keymap.set("Up Arrow", wm.cmd.focus("up"), { mode = "service" })

local directions = {
    { key = "Left Arrow", direction = "left" },
    { key = "Down Arrow", direction = "down" },
    { key = "Up Arrow", direction = "up" },
    { key = "Right Arrow", direction = "right" },
}
for _, d in directions do
    wm.keymap.set("Option+" .. d.key, wm.cmd.move(d.direction), { mode = "service" })
end

local resize = wm.keymap.mode("resize")
wm.keymap.set("Option+R", resize)
wm.keymap.set("Left Arrow", wm.cmd.setContainerPrimarySpan("-5%"), { mode = "resize", repeatWhileHeld = true })
wm.keymap.set("Right Arrow", wm.cmd.setContainerPrimarySpan("+5%"), { mode = "resize", repeatWhileHeld = true })

local function moveFocusedWindowToWorkspace(targetWorkspace: number)
    return function(ctx)
        local placement = ctx.placement
        local sharesColumn = placement ~= nil and placement.column ~= nil and #placement.members > 1
        if ctx.windowId and sharesColumn and not isTabbedWorkspace(tostring(targetWorkspace)) then
            wm.dispatch("window", "place-in-own-column", ctx.windowId, placement.columns + 1)
        end
        wm.dispatch(wm.cmd.moveToWorkspace(targetWorkspace))
    end
end

local moveToWorkspaceKeys = { "Comma", "Period", "Slash", "K", "L", "Semicolon", "I", "O", "P" }
for workspace, key in moveToWorkspaceKeys do
    wm.keymap.set("Option+Shift+" .. key, moveFocusedWindowToWorkspace(workspace), { reads = { "placement" } })
end
