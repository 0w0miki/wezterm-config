local wezterm = require('wezterm')
local util = require('utils')
local config = {}

local HYPER_KEY
local SPACE_LKEY -- The key to the left of the spacebar
local CTRL_CMD_KEY = 'CTRL'

if util:isMac() then
    HYPER_KEY = 'CMD|OPT|SHIFT|CTRL'
    SPACE_LKEY = 'CMD'
    CTRL_CMD_KEY = 'CMD'
elseif util:isWindows() then
    HYPER_KEY = 'WIN|ALT|SHIFT|CTRL'
    SPACE_LKEY = 'ALT'
elseif util:isLinux() then
    HYPER_KEY = 'SUPER|ALT|SHIFT|CTRL'
    SPACE_LKEY = 'ALT'
end

local key_binding = {
    keys = {
        {
            key = 'd', mods = SPACE_LKEY,
            action = wezterm.action.SplitPane {
                direction = 'Right',
                size = { Percent = 50 },
            }
        },
        {
            key = 'd', mods = SPACE_LKEY .. '|SHIFT',
            action = wezterm.action.SplitPane {
                direction = 'Down',
                size = { Percent = 50 },
            }
        },
        -- {
        --     key = 'p', mods = 'CMD|SHIFT',
        --     action = wezterm.action.ShowLauncherArgs { flags = 'LAUNCH_MENU_ITEMS|WORKSPACES' }
        -- },
        {
            key = 't', mods = SPACE_LKEY .. '|SHIFT',
            action = wezterm.action.ShowLauncherArgs { flags = 'TABS' }
        },
        {
            key = 'w', mods = SPACE_LKEY,
            action = wezterm.action.CloseCurrentPane { confirm = true },
        },
        {
            key = 'w', mods = SPACE_LKEY .. '|SHIFT',
            action = wezterm.action.CloseCurrentTab { confirm = true },
        },
        {
            key = 'p', mods = SPACE_LKEY .. '|SHIFT',
            action = wezterm.action.PaneSelect
        },
        {
            key = 'LeftArrow', mods = HYPER_KEY,
            action = wezterm.action.ActivatePaneDirection 'Left',
        },
        {
            key = 'RightArrow', mods = HYPER_KEY,
            action = wezterm.action.ActivatePaneDirection 'Right',
        },
        {
            key = 'UpArrow', mods = HYPER_KEY,
            action = wezterm.action.ActivatePaneDirection 'Up',
        },
        {
            key = 'DownArrow', mods = HYPER_KEY,
            action = wezterm.action.ActivatePaneDirection 'Down',
        },
        {
            key = 'h', mods = HYPER_KEY,
            action = wezterm.action.ActivatePaneDirection 'Left',
        },
        {
            key = 'l', mods = HYPER_KEY,
            action = wezterm.action.ActivatePaneDirection 'Right',
        },
        {
            key = 'k', mods = HYPER_KEY,
            action = wezterm.action.ActivatePaneDirection 'Up',
        },
        {
            key = 'j', mods = HYPER_KEY,
            action = wezterm.action.ActivatePaneDirection 'Down',
        },
        {
            key = '{', mods = HYPER_KEY,
            action = wezterm.action.ActivatePaneDirection "Prev"
        },
        {
            key = '}', mods = HYPER_KEY,
            action = wezterm.action.ActivatePaneDirection "Next"
        },
        {
            key = 'h', mods = 'SHIFT|ALT|CTRL',
            action = wezterm.action.AdjustPaneSize { 'Left', 1 }
        },
        {
            key = 'l', mods = 'SHIFT|ALT|CTRL',
            action = wezterm.action.AdjustPaneSize { 'Right', 1 }
        },
        {
            key = 'k', mods = 'SHIFT|ALT|CTRL',
            action = wezterm.action.AdjustPaneSize { 'Up', 1 }
        },
        {
            key = 'j', mods = 'SHIFT|ALT|CTRL',
            action = wezterm.action.AdjustPaneSize { 'Down', 1 }
        },
        {
            -- search for things that look like git hashes
            key = 'H', mods = 'SHIFT|CTRL',
            action = wezterm.action.Search { Regex = '[a-f0-9]{6,}' },
        },
        {
            key = 'Space', mods = SPACE_LKEY .. '|SHIFT',
            action = wezterm.action.QuickSelect,
        },
        {
            key = '`', mods = 'CTRL',
            action = wezterm.action.SwitchWorkspaceRelative(1),
        },
    },
}

if util:isMac() then
    -- These are for Mac specific, as it does not move cursor to begining or end
    table.insert(key_binding.keys, {
        key = 'LeftArrow', mods = 'OPT',
        action = wezterm.action.SendKey { key = 'b', mods = 'OPT' },
    })
    table.insert(key_binding.keys, {
        key = 'RightArrow', mods = 'OPT',
        action = wezterm.action.SendKey { key = 'f', mods = 'OPT' },
    })
end

local key_tables = {
    key_tables = {}
}

-- Search
local search_mode = {
    { key = 'F3', mods = 'NONE', action = wezterm.action.CopyMode 'NextMatch' },
    { key = 'F3', mods = 'SHIFT', action = wezterm.action.CopyMode 'PriorMatch' },
    { key = 'Enter', mods = 'NONE', action = wezterm.action.CopyMode 'NextMatch' },
    { key = 'Enter', mods = 'SHIFT', action = wezterm.action.CopyMode 'PriorMatch' },
}
if wezterm.gui then
    local default_search_key = wezterm.gui.default_key_tables().search_mode
    search_mode = util:mergeArray(default_search_key, search_mode)
    key_tables["key_tables"]["search_mode"] = search_mode
end

local mouse_binding = {
    mouse_bindings = {
        -- Change the default click behavior so that it only selects
        -- text and doesn't open hyperlinks
        {
            event = { Up = { streak = 1, button = 'Left' } }, mods = 'NONE',
            action = wezterm.action.CompleteSelection 'ClipboardAndPrimarySelection',
        },
        -- and make CTRL-Click open hyperlinks
        {
            event = { Up = { streak = 1, button = 'Left' } }, mods = CTRL_CMD_KEY,
            action = wezterm.action.OpenLinkAtMouseCursor,
        },
        -- Disable the 'Down' event of CTRL-Click to avoid weird program behaviors
        {
            event = { Down = { streak = 1, button = 'Left' } }, mods = CTRL_CMD_KEY,
            action = wezterm.action.Nop,
        },
        {
            event = { Up = { streak = 1, button = 'Right' } }, mods = 'NONE',
            action = wezterm.action.PasteFrom 'Clipboard',
        }
    }
}

key_binding = util:mergeTable(config, key_binding)
key_binding = util:mergeTable(config, key_tables)
key_binding = util:mergeTable(config, mouse_binding)

return key_binding