# ClickGUI-Style

A standalone ClickGUI-styled build of the same UI library, plus an optional live style addon.

## Usage

Load the library in this folder directly:

```lua
local Library = loadstring(game:HttpGet(repo .. "ClickGui-Style/Library.lua"))()

local Window = Library:CreateWindow({ Title = "Menu", AutoShow = true })
local Tab = Window:AddTab("Main")
local Group = Tab:AddLeftGroupbox("Features")
Group:AddToggle("Example", { Text = "Example toggle" })
```

This `Library.lua` has the ClickGUI palette, 2 px corners, 13 px text, 6 px scrollbars and blur already set. Do not load the root `Library.lua` at the same time.

## Optional live style addon

```lua
local ClickGUI = loadstring(game:HttpGet(repo .. "ClickGui-Style/Theme.lua"))()
ClickGUI:SetLibrary(Library)
ClickGUI:Apply()
```

Load the library in `ClickGui-Style/Library.lua` first. `Theme.lua` adds live accent, density and reapply controls.

## Theme table

`ClickGUI.Theme` holds these values:

| Key | Default | Effect |
| --- | --- | --- |
| `BackgroundColor` | dark blue-black | Window and panel background |
| `MainColor` | near-black | Main panel color |
| `AccentColor` | green | Accent fills, indicators, sliders |
| `OutlineColor` | dark grey | Borders |
| `FontColor` | off-white | Text |
| `RiskColor` | red | Risky labels |
| `PanelTransparency` | `0.06` | Background transparency for matching panels |
| `CornerRadius` | `UDim.new(0, 2)` | Radius for square corners |
| `FontSize` | `13` | Base text size |
| `ScrollBarThickness` | `6` | Scrollbar width |
| `TextOutlines` | `false` | Keeps or removes label outlines |

Use `ClickGUI:SetTheme({ ... })` before `Apply`. Use `ClickGUI:GetTheme()` to inspect the current table.

## Helpers

- `ClickGUI:SetAccent(Color3 or hex)` changes the accent and updates the registry.
- `ClickGUI:SetDensity("Compact")` sets 12 px text and 5 px scrollbars. `"Normal"` sets 14 px and 10 px.
- `ClickGUI:ApplyToTab(tab, "Left" or "Right")` adds a live style section with an accent picker and apply buttons.

## Style behavior

`Apply` sets the palette through the library color fields, updates every registered element, makes matching panels slightly transparent, sets square corners from `CornerRadius`, changes scrollbar width, and removes text outlines when `TextOutlines` is false. Circular corners, such as color picker handles, are left alone.

Call `Apply` after `Library:CreateWindow` and after later UI changes if those elements need the panel transparency and corners. Calling it before window creation is also safe and sets the palette for new elements.
