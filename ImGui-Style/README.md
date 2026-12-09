# ImGui-Style

A standalone ImGui-inspired build of this UI library. It keeps the existing API but uses a modern, organized and minimal look.

This folder also includes a fork of [RiseBlox/Depthso-Roblox-ImGui](https://github.com/RiseBlox/Depthso-Roblox-ImGui) under its MIT license.

## Standalone library

Load `ImGui-Style/Library.lua` directly. Do not load the root `Library.lua` at the same time.

```lua
local repo = "https://raw.githubusercontent.com/sickletone/relay-bro/main/"

local Library = loadstring(game:HttpGet(repo .. "ImGui-Style/Library.lua"))()

local Window = Library:CreateWindow({
    Title = "ImGui style",
    Center = true,
    AutoShow = true,
})

local Tab = Window:AddTab("Main")
local Group = Tab:AddLeftGroupbox("Features")
Group:AddToggle("Example", { Text = "Example toggle" })
```

The standalone library has a flat dark palette, a muted blue accent, 2 px corners, 13 px text and 6 px scrollbars.

## Optional style addon

`Style.lua` adds live accent, density and reapply helpers.

```lua
local ImGuiStyle = loadstring(game:HttpGet(repo .. "ImGui-Style/Style.lua"))()
ImGuiStyle:SetLibrary(Library)
ImGuiStyle:Apply()
```

## ImGui fork

`ImGui.lua` is a modified copy of the RiseBlox ImGui source. It adds `ImGui.ModernStyle` and applies flat minimal panels, quiet borders and small corners to new windows. Every control made after the window is styled in the same way. Set `ModernStyle = false` in a control or window config to keep its own look. The original MIT license is in `LICENSE-ImGui.txt`.

The upstream library uses a prefab ScreenGui. On executors it downloads that prefab with its own `UIAssetId`.

## Files

- `Library.lua`: standalone ImGui-styled fork of our UI library.
- `Style.lua`: optional live style controls for `Library.lua`.
- `ImGui.lua`: modified fork of the RiseBlox ImGui source.
- `ImGui-Example.lua`: runnable example for the forked ImGui source.
- `Example.lua`: example for the standalone library.
- `LICENSE-ImGui.txt`: upstream MIT license.

## Performance

The ImGui library build starts with blur and the custom cursor off. Both add work while the menu is open. Set `Library.UseBlur = true` or `Library.UseCustomCursor = true` only if you need them.

Keep console `MaxLines` low. Do not rebuild large tables every frame.
