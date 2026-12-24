# Relay UI Library Reference

Quick reference for every skin key, token, animation option and window chrome control.

## Loading

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/sickletone/relay-bro/main/Library.lua"))()
```

Built-in skins: `"Default"` (classic Linoria) and `"Modern"` (clean modern style). Only these two skins ship with the library.

```lua
Library:ApplySkin("Modern")
Library:SetSkin("Default")
Library:GetSkin() -- active skin name
Library:GetSkin(Name) -- stored skin table
```

## Inheriting and merging skins

Register a new skin that inherits another skin and overrides only the keys you list. Nested tables such as `TabIcons`, `GroupboxIcons`, `SidebarSections` and `Roles` deep merge. List tables such as `{ "star", "★" }` are replaced.

```lua
Library:RegisterSkin("My Modern", {
    Extends = "Modern",
    AccentColor = Color3.fromRGB(120, 200, 255),
    ToggleStyle = "Checkbox",
    TabIcons = { Main = { "star", "★" } },
    Tokens = { Padding = 10 },
})

Library:ApplySkin("My Modern")
```

- `Extends` accepts a skin name or a skin table. `Base` is an alias.
- The base skin is never changed. Overrides apply to a copy.
- `Library:MergeSkins(Base, Overrides)` returns a merged table without registering or applying it.
- `Library:ApplySkin(NameOrTable, Overrides)` applies a merged copy inline. The stored skin stays untouched.
- `Library:SetSkin(NameOrTable, Overrides)` is an alias for `ApplySkin`.
- `Library:RefreshStyles()` re-applies the active skin and tokens to every open window and component.

## Skin key validation

Unknown keys print one warning per skin name and key.

```lua
local Unknown = Library:ValidateSkin("My Skin", { BogusKey = true }) -- returns { "BogusKey" }
local Keys = Library:GetSkinKeys() -- sorted list of every valid key
Library.WarnUnknownSkinKeys = false -- silence warnings
```

## Tokens

Tokens override spacing, height, title size and easing without editing a skin. Applying a skin resets tokens to that skin's `Tokens` table (or an empty table when the skin has none). Tokens stay active until you reset them or apply another skin.

| Token | Type | Range | Effect |
| --- | --- | --- | --- |
| `Padding` | number | 0 to 32 | Groupbox padding |
| `Gap` | number | 0 to 32 | Groupbox gap (0 joins groupboxes) |
| `ControlHeight` | number | 8 to 64 | Button and input height |
| `TitleSize` | number | 6 to 32 | Groupbox title text size |
| `AnimationStyle` | string or easing enum | - | Default easing style for tweens |

```lua
Library:SetTokens({ Padding = 12, ControlHeight = 32, AnimationStyle = "Back" })
Library:GetToken("Padding", 4)
Library:GetTokens()
Library:ResetTokens()
```

Pass `false` for a key to clear only that token. The same table works in `SetCustomization({ Tokens = { ... } })` and as a skin `Tokens` key.

## Animation control

- `Animations` (boolean): turns animations on or off for the skin.
- `AnimationSpeed` (number): scales every duration. Higher is faster. `GetAnimationDuration(Base, Owner)` divides the base duration by the speed.
- `AnimationStyle` (string or easing enum): easing style used by window, tab, notification, dropdown, toggle and hover tweens.

Every component Info table accepts these optional keys:

- `Animations` (boolean): enable or disable animation for this component.
- `AnimationSpeed` (number): speed override for this component.
- `AnimationStyle` (string or easing enum): easing override for this component.
- `Animation = { Enabled, Speed, Style }`: same values in one table.

Every component handle has:

```lua
Component:SetAnimation({ Enabled = true, Speed = 2, Style = "Linear" })
Component:GetAnimation() -- { Enabled, Speed, Style }
Component:SetAnimation(2) -- sets speed only
```

A component setting wins over skin and token values. `nil` falls back to the skin.

## Per-window chrome options

Override chrome, sidebar, profile, header or search keys for one window only:

```lua
Window:SetChromeOptions({
    TopBarHeight = 36,
    BrandText = "My Menu",
    BrandPosition = "TopLeft",
    ShowTitle = false,
})

Window:GetChromeOptions()
Window:ResetChromeOptions()
```

Overrides stay until `ResetChromeOptions()` or until the window is destroyed. They survive `ApplySkin` calls and unknown keys print a warning.

## Skin keys

"Default" and "Modern" columns show built-in values. `nil` means the skin does not set the key and the code fallback applies.

### Palette

| Key | Type | Default | Modern |
| --- | --- | --- | --- |
| `FontColor` | Color3 | 255, 255, 255 | 238, 242, 248 |
| `MainColor` | Color3 | 28, 28, 28 | 31, 35, 44 |
| `BackgroundColor` | Color3 | 20, 20, 20 | 15, 17, 22 |
| `AccentColor` | Color3 | 255, 167, 217 | 77, 141, 255 |
| `OutlineColor` | Color3 | 50, 50, 50 | 42, 46, 56 |
| `RiskColor` | Color3 | 255, 50, 50 | 255, 92, 110 |
| `WindowColor`, `TabBarColor`, `SidebarColor`, `SidebarDividerColor`, `GroupboxColor`, `PanelColor`, `TabButtonColor`, `TabHoverColor`, `TabActiveColor`, `SidebarActiveColor` | Color3, role name or function | `Roles` table | `Roles` table |

Role keys accept a Color3, a color name such as `"FontColor"`, or a function of `Library` colors. `Roles` (or `ColorRoles`) sets several at once and keeps them in sync with theme changes.

### Style and layout

| Key | Type | Default | Modern |
| --- | --- | --- | --- |
| `Font` | font name or enum | GothamBold | GothamMedium |
| `FontSize` | number | 14 | 12 |
| `CornerRadius` | number or UDim | 3 | 6 |
| `WindowCornerRadius` | number | nil | 10 |
| `GroupboxCornerRadius` | number | nil | 8 |
| `Outlines` | boolean | true | true |
| `PanelAccent` | boolean | false | false |
| `TextOutlines` | boolean | false | nil |
| `UseBlur`, `BlurSize` | boolean, number | false, 15 | nil |
| `ScrollBarThickness`, `DropdownScrollBarThickness`, `TabScrollBarThickness`, `SubTabScrollBarThickness`, `TabBoxScrollBarThickness` | number | 4, 14, 3, 2, 3 | nil |
| `TabLayout` (`TabStyle`, `TabPosition` aliases) | string | Left | LeftSidebar |
| `TabSidebarWidth` | number | 110 | 126 |
| `TabPadding` | number | 0 | 2 |
| `TabButtonStyle` | Default, Pill, Flat | Default | Pill |
| `WindowTransparency` | number | 0 | nil |
| `ApplyToWindows` | boolean | true | nil |
| `SidebarTabCornerRadius` | number | nil | 6 |
| `SidebarTabHeight` | number | nil | 28 |
| `Animations` | boolean | nil (off) | true |
| `AnimationSpeed` | number | nil | 1 |
| `AnimationStyle` | string or easing enum | Quint | Quint |
| `WireframeDrag` | boolean | nil | false |
| `Tokens` | table | nil | nil |

### Chrome

| Key | Type | Default | Modern |
| --- | --- | --- | --- |
| `TopBarHeight` | number | 25 | 44 |
| `TopBarDivider` | boolean | nil | true |
| `ShowTitle` | boolean | true | false |
| `ShowMapName` | boolean | true | false |
| `BrandTitle` | boolean | nil | true |
| `BrandText` | string | nil | nil |
| `BrandIcon` | icon name | nil | nil |
| `BrandFallback` | string | nil | nil |
| `BrandPosition` | TopLeft, Sidebar | nil (TopLeft) | Sidebar |
| `BrandColor`, `BrandIconColor` | color or role | nil | FontColor |
| `BrandFont` | font name | nil | GothamBold |
| `BrandSize` | number | 15 | 14 |
| `BrandIconSize` | number | nil | nil |
| `TopBrandInset` | number | 14 | nil |

### Sidebar and profile

| Key | Type | Default | Modern |
| --- | --- | --- | --- |
| `SidebarFlush` | boolean | false | true |
| `SidebarDivider` | boolean | false | true |
| `SidebarInset` | number | 4 | 6 |
| `SidebarBrandHeight` | number | 38 | 44 |
| `SidebarBrandInset` | number | 12 | 14 |
| `SidebarSearchInset` | number | 10 | nil |
| `SidebarSections` | table | nil | MAIN, UTILITY, SYSTEM |
| `SidebarProfile` | boolean | nil | true |
| `SidebarProfileHeight` | number | nil | 44 |
| `SidebarProfileInset` | number | nil | nil |
| `ProfileDisplayName` | string | nil | nil |
| `ProfileUsername` | string | nil | nil |
| `ProfileAvatar` | string or asset id | nil | nil |
| `ProfileNameFont` | font name | nil | GothamBold |
| `ProfileBadge` | boolean | nil | nil |
| `ProfileBadgeIcon` | icon name | nil | nil |
| `ProfileBadgeColor` | color or role | nil | nil |

### Header and search

| Key | Type | Default | Modern |
| --- | --- | --- | --- |
| `ActiveTabHeader` | TopBar, Content | nil | TopBar |
| `ActiveTabHeaderUppercase` | boolean | false | true |
| `ActiveTabHeaderAlign` | Center, Left | Center | Left |
| `ActiveTabHeaderInset` | number | 14 | 12 |
| `ActiveTabHeaderFont` | font name | nil | GothamBold |
| `ActiveTabHeaderColor` | color or role | nil | FontColor |
| `ActiveTabHeaderIconColor` | color or role | nil | muted FontColor |
| `SearchPosition` | TopBar, Sidebar | nil | TopBar |
| `SearchPlaceholder` | string | nil | Search |
| `SearchBackgroundColor` | color or role | nil | GroupboxColor |
| `TopSearchWidth` | number | 150 | 112 |
| `TopSearchHeight` | number | 24 | 26 |
| `TopSearchRight` | number | 14 | 12 |
| `TopSearchCornerRadius` | number | nil | 8 |
| `ContentHeaderInset` | number | 8 | nil |
| `ContentHeaderHeight` | number | 26 | nil |
| `ContentHeaderCornerRadius` | number | 7 | nil |

### Icons and labels

| Key | Type | Default | Modern |
| --- | --- | --- | --- |
| `TabIcons` | map of `Name = { Icon, Fallback }` | nil | common map |
| `GroupboxIcons` | map of `Name = { Icon, Fallback }` | nil | common map |
| `TabUppercase` | boolean | false | false |
| `GroupboxUppercase` | boolean | false | true |
| `GroupboxAccent` | Top, Header, Divider, AccentFade, None | Top | Divider |
| `GroupboxPadding` | number | 4 | 8 |
| `GroupboxGap` | number | 8 | 0 |
| `GroupboxTitleSize` | number | nil (FontSize) | 12 |
| `GroupboxTitleFont` | font name | nil | GothamBold |
| `GroupboxIconColor` | color or role | nil | muted FontColor |

Both icon maps fall back to the `__default` entry for unmatched names.

### Controls and widgets

| Key | Type | Default | Modern |
| --- | --- | --- | --- |
| `ComponentStyle` | Default, Modern | nil (Default) | Modern |
| `ToggleStyle` | Default, Checkbox, Switch | Default | Switch |
| `ToggleCornerRadius` | number | nil | 4 |
| `ToggleOffColor`, `ToggleKnobColor`, `ToggleKnobOnColor` | color, role or function | nil | set |
| `CheckmarkColor` | color or role | nil | nil |
| `DropdownStyle` | Default, Inline | nil | Inline |
| `SliderStyle` | Default, Slim | Default | Slim |
| `SliderTrackHeight` | number | nil | 3 |
| `SliderTrackColor` | color, role or function | nil | set |
| `SliderKnob` | boolean | nil | true |
| `SliderKnobColor` | color or role | nil | FontColor |
| `SliderKnobSize` | number | nil | 8 |
| `SliderValueBadge` | boolean | nil | true |
| `SliderValueBadgeColor`, `SliderValueColor` | color, role or function | nil | set |
| `ButtonCornerRadius` | number | nil | 5 |
| `InputCornerRadius` | number | nil | 5 |
| `KeyPickerCornerRadius` | number | nil | 4 |
| `KeyPickerFont` | font name | nil | nil |
| `ColorSwatchSize` | number | nil | 15 |
| `WatermarkStyle` | Default, Modern | nil (Default) | Modern |
| `KeybindStyle` | Default, Modern | nil (Default) | Modern |
| `NotificationStyle` | Default, Modern | nil (Default) | Modern |

### Tab colors

| Key | Type | Default | Modern |
| --- | --- | --- | --- |
| `TabIndicator` | boolean | true | true |
| `TabIndicatorSide` | Top, Bottom | Top | nil |
| `TabTextActiveColor` | color or role | nil | FontColor |
| `TabTextInactiveColor` | color, role or function | nil | muted FontColor |
| `TabIconActiveColor` | color or role | nil | AccentColor |
| `TabIconInactiveColor` | color, role or function | nil | muted FontColor |

### Callbacks and metadata

| Key | Type | Notes |
| --- | --- | --- |
| `OnApply` | function(Skin, Library, Name) | Runs after a skin is applied |
| `OnWindow` | function(Window, Skin) | Runs for each window |
| `OnTab` | function(Tab, Skin) | Runs for each tab |
| `OnGroupbox` | function(Groupbox, Skin) | Runs for each groupbox |
| `OnComponent` | function(Component, Skin) | Runs for each component |
| `ResetColors` | boolean | Clears saved role colors before applying |
| `Name` | string | Optional label |
| `Extends`, `Base` | string or table | Base skin to inherit in `RegisterSkin` |

## Reorderable dropdown

A collapsible option list with up and down arrows. Click the header to expand or collapse it. Arrows turn off at the top and bottom of each list.

```lua
local Order = Groupbox:AddReorderableDropdown("Priority", {
    Text = "Options",
    Icon = "list",
    IconFallback = "≡",
    Expanded = true,
    Options = {
        "Option 1",
        { Value = "option2", Label = "Option 2", Icon = "star", IconFallback = "★", Indicator = Color3.fromRGB(120, 200, 255) },
        { Value = "option3", Label = "Option 3", Badge = "NEW" },
    },
    Callback = function(Order, Component)
        print(Order)
    end,
})

Order:OnReordered(function(Order)
    print("New order:", table.concat(Order, ", "))
end)
```

Info keys:

| Key | Type | Notes |
| --- | --- | --- |
| `Options` (`Values` alias) | table | Plain values or option tables. Section entries `{ Name, Options }` work here too. |
| `Sections` | table | List of `{ Name, Values }` or `{ Name, Options }` groups. |
| `Text` (`Title` alias) | string | Header label. Default `"Options"`. |
| `Icon`, `IconFallback`, `IconColor`, `IconSize` | icon keys | Header icon. Uses the icon library. |
| `Tooltip` | string | Header tooltip. |
| `Expanded` (`DefaultExpanded`, `Open` aliases) | boolean | Start expanded. Default `false`. |
| `Default` (`Order` alias) | table | Starting order as a list of option values. |
| `MaxVisibleOptions` | number | Rows shown before scrolling. Default `8`. |
| `MaxHeight` | number | Body height limit in pixels. Overrides `MaxVisibleOptions`. |
| `Callback` | function | Runs on reorder with `(Order, Component)`. |
| `BlankSize` | number | Space below the component. Default `5`. |
| `Animations`, `AnimationSpeed`, `AnimationStyle`, `Animation` | animation keys | Same as every component. |

Option keys:

| Key | Type | Notes |
| --- | --- | --- |
| `Value` | any | Returned in the order list. Defaults to the label. |
| `Label` (`Text`, `Name` aliases) | string | Shown text. Defaults to `tostring(Value)`. |
| `Icon`, `IconFallback`, `IconColor` | icon keys | Icon at the start of the row. |
| `Indicator` | Color3, string or table | Color3 draws a dot. A string draws a badge. A table accepts `Text`, `Icon`, `IconFallback`, `Color`, `BackgroundColor`, `TextColor`, `IconColor`, `CornerRadius` and `Size`. |
| `Badge` | string | Shortcut for `Indicator = { Text = Badge }`. |
| `IndicatorColor` | Color3 | Draws a dot when `Indicator` is not set. |
| `Tooltip` | string | Row tooltip. |

Sections:

```lua
Groupbox:AddReorderableDropdown("Sections", {
    Text = "Sections",
    Sections = {
        { Name = "Priority", Values = { "Aimbot", "Silent aim", "Triggerbot" } },
        { Name = "Extras", Values = { "FOV circle", "Snapline", "Boxes" } },
    },
})
```

- Up and down moves stay inside each section. The first option in a section cannot move up and the last cannot move down.
- Each instance keeps its own order, sections and expanded state.
- Clicking an arrow reorders and fires `Callback` and `OnReordered` with the new flat order list.

Methods:

| Method | Result |
| --- | --- |
| `GetOrder()` | List of option values in current order. |
| `GetValue()` | Same as `GetOrder()`. |
| `GetOptions()` | List of option info tables: `Value`, `Label`, `Icon`, `IconFallback`, `IconColor`, `Indicator`, `Badge`, `Tooltip`, `Section`. |
| `GetSections()` | List of `{ Name, Values, Options }` groups in display order. |
| `SetOrder(Order, Silent)` | Reorder options within their sections. Unknown values stay in place. No callback when `Silent` is true. |
| `SetValue(Order)` | Same as `SetOrder(Order)`. |
| `MoveUp(Value)` / `MoveDown(Value)` | Move one step. Returns `true` when moved. |
| `Move(Value, Delta, Silent)` | Move by several steps. Returns `true` when moved. |
| `SetOptions(Options, Sections)` | Replace all options and sections. Rows rebuild. |
| `SetSections(Sections)` | Replace options with section groups. |
| `OnReordered(Func)` (`OnChanged` alias) | Store the reorder callback and call it now with the order list. |
| `Expand(Instant)`, `Open(Instant)` | Expand the list. |
| `Collapse(Instant)`, `Close(Instant)` | Collapse the list. |
| `Toggle(Instant)`, `ToggleExpanded(Instant)` | Flip the expanded state. |
| `SetExpanded(Bool, Instant)` | Set the expanded state. |
| `IsExpanded()` | Expanded boolean. |

Handles: `Frame`, `Header`, `HeaderOuter`, `HeaderInner`, `HeaderLabel`, `Label`, `Chevron`, `Body`. Internal rows are in `Component.Sections[i].Options[j]` with `Row`, `RowInner`, `LabelObject`, `IconObject`, `IndicatorObject`, `ArrowUp`, `ArrowDown`, `ArrowUpIcon` and `ArrowDownIcon`.

## Component API

Every component handle has:

- Visibility: `SetVisible(Bool)`, `Show()`, `Hide()`, `ToggleVisible()`
- Enabled: `SetEnabled(Bool)`
- Text: `SetText(Text)`, `GetText()`
- Value: `GetValue()`, `SetValue(Value)`, `OnChanged(Func)`, `Refresh()`
- Colors: `SetColor(Color3)`, `GetColor()`, `SetAccentColor(Color3)`, `SetTextColor(Color3)`, `SetCornerRadius(Radius)`, `SetTransparency(Value)`
- Layout: `SetPosition(X, Y)`, `GetPosition()`, `SetSize(UDim2 or Height)`, `GetSize()`
- Icons: `SetIcon(Name, Fallback)`, `GetIcon()`, `SetIconColor(Color3)`, `RemoveIcon()`
- Animation: `SetAnimation(Config)`, `GetAnimation()`
- Events: `OnHover(Func)`, `OnLeave(Func)`
- Theme: `SetTheme({ BackgroundColor, TextColor, AccentColor, Font, FontSize })`
- Other: `SetProperty(Name, Value)`, `GetProperty(Name)`, `Destroy()`

Info tables accept `Visible`, `Disabled`, `BackgroundColor`, `TextColor`, `AccentColor`, `Transparency`, `CornerRadius`, `Size`, `TextSize`, `Font`, `OnHover`, `OnLeave`, `Icon`, `IconFallback`, `IconColor`, `IconSize`, `Animations`, `AnimationSpeed`, `AnimationStyle` and `Animation`.

## Window API

- Chrome: `ApplyChrome()`, `SetChromeOptions(Table)`, `GetChromeOptions()`, `ResetChromeOptions()`
- Tabs: `SetTabLayout(Style)`, `SetTabStyle(Style)`, `GetTabLayout()`, `SetTabSidebarWidth(Width)`, `GetTabSidebarWidth()`, `SetTabButtonStyle(Style)`, `GetTabButtonStyle()`, `SetTabPadding(Padding)`, `GetTabPadding()`, `SetTabFilter(Text)`, `GetTabFilter()`
- General: `SetVisible(Bool)`, `SetTitle(Title)`, `SetWindowTitle(Title)`, `SetPosition(X, Y)`, `SetSize(Width, Height)`, `SetTransparency(Value)`, `SetLocked(Bool)`, `SetDraggable(Bool)`, `SetResizable(Bool)`, `SetCornerRadius(Radius)`, `SetPinned(Bool)`
- Handles: `Window.Chrome.*`, `Window.Frame`, `Outer`, `Inner`, `TitleLabel`, `MapNameLabel`, `ResizeGrip`, `TabBar`, `TabBarInner`, `TabArea`, `TabListLayout`, `TabContainer`, `MainSection`, `MainSectionInner`

## Hooks

```lua
Library:AddStyleHook(function(Object, Kind, Extra) end) -- Kind: "Window", "Tab", "Groupbox", "Component"
Library:RemoveStyleHook(Hook)
```

See `Example.lua` for a full working menu with every feature enabled.
