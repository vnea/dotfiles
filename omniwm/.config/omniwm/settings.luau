--!strict
local settings: OmniWMSettings = {
    general = { defaultLayoutType = "niri", updateChecksEnabled = false, },
    gaps = { size = 8 },
    borders = {
        enabled = true,
        width = 2,
        color = { red = 0.5, green = 0.5, blue = 0.5, alpha = 0.6 },
    },
    hotkeys = {},
    focus = {
        followsMouse = false,
    },
    workspaceBar = { enabled = false },
    mouseWarp = {
        enabled = false,
    },
    statusBar = {
        showWorkspaceName = false,
        enabled = false,
    },
    shellPermissions = {
        services = {
            weather = false,
            lyrics = false,
        },
    },
    overview = {
        enabled = false,
    },
    windowSwitcher = {
        enabled = false,
    },
    gestures = {
        scrollEnabled = false,
    },
    launcher = {
        terminal = "kitty",
    },
    quakeTerminal = {
        provider = "kitty",
    },
}
return settings
