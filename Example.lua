local repo = "https://raw.githubusercontent.com/sickletone/relay-bro/main/"

local Library      = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager  = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Options = getgenv().Options
local Toggles = getgenv().Toggles

Library.AccentColor = Color3.fromRGB(255, 167, 217) -- Default accent color
Library.AccentColorDark = Library:GetDarkerColor(Library.AccentColor)

Library.ShowToggleFrameInKeybinds = true -- Make toggle keybinds work inside the keybinds UI (aka adds a toggle to the UI). Good for mobile users (Default value = true)
Library.ShowCustomCursor = true -- Toggles the Linoria cursor globaly (Default value = true)
Library.NotifySide = "Left" -- Changes the side of the notifications globaly (Left, Right) (Default value = Left)

-- Style defaults. All of these can be changed at any time.
-- Library.Outlines = true -- Set to false to remove borders and thick outline frames from every component.
-- Library.PanelAccent = false -- Set to true to show the top accent stripe on panels, sections, modals and floating windows by default.
-- Library:SetOutlinesEnabled(false) -- Same as setting Library.Outlines through the helper.
-- Library:SetCustomization({ Outlines = false, PanelAccent = true, CornerRadius = 4, FontSize = 13, TextOutlines = false })
-- Corner radius: Library:SetCornerRadius(6) or SetCustomization({ CornerRadius = 6 }) changes every window, panel, groupbox, component, watermark and overlay. Library:GetCornerRadius() reads it.
-- Every window, panel, section, modal, groupbox, tabbox and overlay widget also has SetCornerRadius(Radius) and GetCornerRadius() for one item.
-- Every window has SetTitle, SetSize, SetPosition, SetResizable, SetDraggable, SetLocked, SetPinned, SetTransparency and SetCornerRadius.
-- Panels, sections, mini windows and floating windows have SetTitle, SetIcon, SetIconColor, RemoveIcon, SetAccent, SetCornerRadius, SetSize, SetPosition, SetCollapsed and SetTransparency.
-- Modals have SetTitle, SetMessage, SetWidth, SetAccent, SetIcon, SetIconColor, RemoveIcon and SetCornerRadius.
-- Window tab layouts: TabLayout = "Left", "Center", "Right", "Below" (centered), "BelowLeft", "BelowRight", "LeftSidebar" or "RightSidebar" (Default Left).
-- TabSidebarWidth sets the sidebar width in pixels (Default 110). TabStyle and TabPosition are aliases for TabLayout.
-- Tab button styles: TabButtonStyle = "Default", "Pill" or "Flat". Library:SetTabButtonStyle(Style) changes all windows.
-- Window:SetTabLayout(Style), SetTabStyle(Style), GetTabLayout(), SetTabSidebarWidth(Width), GetTabSidebarWidth(), SetTabButtonStyle(Style), GetTabButtonStyle(), SetTabPadding(Padding), GetTabPadding().
-- Built-in skins: "Default" and "Modern". Use Library:ApplySkin(Name), Library:RegisterSkin(Name, Skin), Library:GetSkin() and Library:SetSkin(NameOrTable).
-- Skin inheritance: Library:RegisterSkin("My Modern", { Extends = "Modern", AccentColor = Color3.fromRGB(120, 200, 255), TabIcons = { Main = { "star", "★" } } }) copies "Modern" and deep merges the keys you list. Extends also accepts a skin table, and Base works as an alias.
-- Inline overrides: Library:ApplySkin("Modern", { AccentColor = Color3.fromRGB(120, 200, 255) }) applies a merged copy and leaves the stored Modern skin untouched. Library:SetSkin(Name, Overrides) is the same. Library:MergeSkins(Base, Overrides) returns a merged table without applying it.
-- Skin validation: unknown keys print a warning once. Library:ValidateSkin(Name, Skin) returns a list of unknown keys. Library:GetSkinKeys() returns every valid key. Set Library.WarnUnknownSkinKeys = false to silence warnings.
-- Tokens: Library:SetTokens({ Padding = 8, Gap = 4, ControlHeight = 28, TitleSize = 12, AnimationStyle = "Quint" }). Padding sets groupbox padding, Gap sets groupbox gap, ControlHeight sets button and input height, TitleSize sets groupbox title size, and AnimationStyle sets the default tween easing. A skin can include a Tokens table. Applying a skin resets tokens to that skin. Library:GetToken(Name, Default), Library:GetTokens(), Library:ResetTokens().
-- Animation: AnimationStyle sets the easing style for the whole UI and AnimationSpeed scales every duration. Every component accepts Animations, AnimationSpeed and AnimationStyle in its Info table, and has SetAnimation({ Enabled, Speed, Style }) and GetAnimation().
-- Library:RefreshStyles() re-applies the active skin, tokens and per-window chrome options to every window and component.
-- Skins restyle the whole UI: FontColor, MainColor, BackgroundColor, AccentColor, OutlineColor, RiskColor, WindowColor, TabBarColor, SidebarColor, SidebarDividerColor, GroupboxColor, PanelColor, TabButtonColor, TabHoverColor, TabActiveColor, SidebarActiveColor. Roles can be Color3 values or functions of Library colors, so theme changes also update the skin.
-- Skin style keys: Font, FontSize, CornerRadius, WindowCornerRadius, Outlines, PanelAccent, Gradients, TabLayout, TabSidebarWidth, TabPadding, TabButtonStyle, SidebarTabCornerRadius, WindowTransparency, ApplyToWindows.
-- Skin chrome keys: TopBarHeight, TopBarDivider, ShowTitle, ShowMapName, BrandText, BrandTitle (true shows the window title as the brand text), BrandIcon, BrandFallback, BrandPosition ("TopLeft" or "Sidebar"), BrandColor, BrandIconColor, BrandSize, BrandIconSize, BrandFont, TopBrandInset.
-- Skin sidebar keys: SidebarFlush, SidebarColor, SidebarDivider, SidebarDividerColor, SidebarInset, SidebarBrandHeight, SidebarBrandInset, SidebarSearchInset, SidebarTabHeight, SidebarSections ({ MAIN = { "Combat", "Visuals" } }).
-- Skin profile keys: SidebarProfile, SidebarProfileHeight, SidebarProfileInset, ProfileDisplayName, ProfileUsername, ProfileAvatar, ProfileNameFont, ProfileBadge, ProfileBadgeIcon, ProfileBadgeColor.
-- Skin header keys: ActiveTabHeader ("TopBar" or "Content"), ActiveTabHeaderUppercase, ActiveTabHeaderAlign ("Center" or "Left"), ActiveTabHeaderInset, ActiveTabHeaderFont, ActiveTabHeaderColor, ActiveTabHeaderIconColor, SearchPosition ("TopBar" or "Sidebar"), SearchPlaceholder, SearchBackgroundColor, TopSearchWidth, TopSearchHeight, TopSearchRight, TopSearchCornerRadius, ContentHeaderInset, ContentHeaderHeight, ContentHeaderCornerRadius.
-- Skin icon and label keys: TabIcons ({ Combat = { "crosshair", "◎" } }), GroupboxIcons, TabUppercase, GroupboxUppercase, GroupboxAccent ("Top", "Header", "Divider", "AccentFade" or "None"), GroupboxPadding, GroupboxGap, GroupboxCornerRadius, GroupboxTitleSize, GroupboxTitleFont, GroupboxIconColor. Unmatched tabs and groupboxes use the __default entry of TabIcons and GroupboxIcons.
-- Skin control keys: ToggleStyle ("Default", "Checkbox" or "Switch"), ToggleCornerRadius, ToggleOffColor, ToggleKnobColor, ToggleKnobOnColor, CheckmarkColor, DropdownStyle ("Default" or "Inline"), SliderStyle ("Default" or "Slim"), SliderTrackHeight, SliderTrackColor, SliderKnob, SliderKnobColor, SliderKnobSize, SliderValueBadge, SliderValueBadgeColor, SliderValueColor, Animations, AnimationSpeed, AnimationStyle, WireframeDrag, ComponentStyle, ButtonCornerRadius, InputCornerRadius, KeyPickerCornerRadius, ColorSwatchSize, WatermarkStyle, KeybindStyle, NotificationStyle.
-- Reorderable dropdown: LeftGroupBox:AddReorderableDropdown("MyOrder", { Text = "Options", Icon = "list", IconFallback = "≡", Options = { "A", "B", { Value = "C", Label = "Charlie", Indicator = "NEW" } }, Expanded = true }). See the Components tab demo and REFERENCE.md for all option keys and methods.
-- Skin tab color keys: TabIndicator, TabIndicatorSide ("Top" or "Bottom"), TabTextActiveColor, TabTextInactiveColor, TabIconActiveColor, TabIconInactiveColor.
-- Window chrome handles: Window.Chrome.TopBrand, TopBrandIcon, TopBrandLabel, SidebarHeader, SidebarBrand, SidebarBrandIcon, SidebarBrandLabel, SidebarSearch, SidebarSearchInput, SidebarProfile, SidebarProfileDivider, SidebarProfileAvatar, SidebarProfileImage, SidebarProfileName, SidebarProfileBadge, SidebarProfileTag, TopSearch, TopSearchInput, TopTabHeader, TopTabHeaderIcon, TopTabHeaderLabel, ContentHeader, ContentHeaderIcon, ContentHeaderLabel, HeaderDivider.
-- Window search filter: Window:SetTabFilter(Text), Window:GetTabFilter(). The search matches tab names, groupbox titles and control labels, opens the first matching tab, filters groupboxes in that tab, and keeps all tabs visible when nothing matches. Clearing the search restores the previous tab. Window chrome refresh: Window:ApplyChrome().
-- Per-window chrome: Window:SetChromeOptions({ TopBarHeight = 36, BrandText = "My Menu", BrandPosition = "TopLeft" }) overrides any chrome, sidebar, profile, header or search key for one window only. Window:GetChromeOptions() reads the overrides and Window:ResetChromeOptions() restores the skin values. Overrides stay until you reset them or destroy the window.
-- Skin callbacks: OnApply(Skin, Library, Name), OnWindow(Window, Skin), OnTab(Tab, Skin), OnGroupbox(Groupbox, Skin), OnComponent(Component, Skin).
-- Custom hooks: Library:AddStyleHook(function(Object, Kind, Extra) end) and Library:RemoveStyleHook(Hook). Kind is "Window", "Tab", "Groupbox" or "Component".
-- Example: Library:ApplySkin({ MainColor = Color3.fromRGB(20, 20, 20), BackgroundColor = Color3.fromRGB(12, 12, 12), AccentColor = Color3.fromRGB(120, 200, 255), CornerRadius = 8, Outlines = false, TabLayout = "LeftSidebar", TabButtonStyle = "Pill", WindowColor = Color3.fromRGB(16, 16, 16), GroupboxColor = Color3.fromRGB(24, 24, 24) })
-- Window handles for custom styling: Frame (or Outer), Inner, TitleLabel, MapNameLabel, ResizeGrip, TabBar, TabBarInner, TabArea, TabListLayout, TabContainer, MainSection, MainSectionInner.
-- Tab handles: Frame, Button, Label, Indicator, Blocker, LeftSide, RightSide, MiddleSide, SubTabBar, SubTabButtons. Groupbox handles: Frame, Outer, Inner, Label, Container.
--
-- Every component has universal methods for script developers:
-- Visible: SetVisible(Bool), Show(), Hide(), ToggleVisible()
-- Enabled: SetEnabled(Bool)
-- Text: SetText(Text), GetText()
-- Value: GetValue(), SetValue(Value), OnChanged(Func), Refresh()
-- Colors: SetColor(Color3), GetColor(), SetAccentColor(Color3), SetTextColor(Color3), SetCornerRadius(Radius), SetTransparency(Value)
-- Layout: SetPosition(X, Y), GetPosition(), SetSize(UDim2 or Height), GetSize()
-- Icons: SetIcon(Name, Fallback), GetIcon(), SetIconColor(Color3), RemoveIcon()
-- Animation: SetAnimation({ Enabled, Speed, Style }), GetAnimation()
-- Events: OnHover(Func), OnLeave(Func)
-- Theme: SetTheme({ BackgroundColor, TextColor, AccentColor, Font, FontSize })
-- Other: SetProperty(Name, Value), GetProperty(Name), Destroy()
--
-- Component Info tables also accept these optional keys:
-- Visible, Disabled, BackgroundColor, TextColor, AccentColor, Transparency, CornerRadius, Size, TextSize, Font, OnHover, OnLeave
-- Icon, IconFallback, IconColor, IconSize
-- Animations, AnimationSpeed, AnimationStyle

-- ICONS FOR EVERYTHING
-- Icons use the Molto provider. An icon name comes from the provider, and the fallback is text used when the icon module cannot load.
-- Set the provider once before creating UI:
-- Library:SetIconProvider("lucide")
--
-- Plain Roblox instances can get an icon too:
-- local Icon = Library:CreateIcon("moon", { Parent = someFrame }, "☾")
-- local Icon = Library:AddIcon(someFrame, "moon", { Fallback = "☾", Color = Color3.fromRGB(255, 255, 255), Size = 14, Side = "Left" })
-- Library:SetIcon(Icon, "star", "★")
-- Library:SetIconColor(Icon, Color3.fromRGB(255, 167, 217))
-- Library:RemoveIcon(Icon)
-- AddIcon options: Fallback, Color, Size (number or UDim2), TextSize, Side ("Left" or "Right"), AnchorPoint, Position, ZIndex, Visible, Parent, Name.
-- You can also pass a component handle to Library:AddIcon(Component, "star", { Fallback = "★" }).
--
-- Windows, tabs, sub tabs, tabbox tabs, groupboxes, modals, panels, sections, mini windows, floating windows, indicators and widgets accept icons.
-- local Window = Library:CreateWindow({ Title = "Menu", Icon = "house", IconFallback = "⌂", IconColor = Color3.fromRGB(255, 255, 255) })
-- Window:SetIcon("settings", "⚙")
-- Window:SetIconColor(Color3.fromRGB(255, 167, 217))
-- Window:RemoveIcon()
-- local Tab = Window:AddTab("Main", "folder", "▸") -- Name, Icon, IconFallback
-- local Tab = Window:AddTab({ Name = "Main", Icon = "folder", IconFallback = "▸" })
-- Tab:SetIcon("star", "★")
-- local SubTab = Tab:AddSubTab("General", "layers", "▤")
-- local Groupbox = Tab:AddLeftGroupbox("Group", "box", "▣") -- AddRightGroupbox and AddMiddleGroupbox also accept Icon, IconFallback
-- local Groupbox = Tab:AddGroupbox({ Side = 1, Name = "Group", Icon = "box", IconFallback = "▣", IconColor = Color3.fromRGB(255, 255, 255) })
-- Groupbox:SetIcon("wrench", "⚒")
-- Groupbox:SetIconColor(Color3.fromRGB(255, 167, 217))
-- Groupbox:RemoveIcon()
-- local Tabbox = Tab:AddRightTabbox({ Name = "Options" })
-- local BoxTab = Tabbox:AddTab("General", "list", "≡")
-- local Modal = Library:CreateModal({ Title = "Confirm", Icon = "triangle-alert", IconFallback = "⚠" })
-- Modal:SetIcon("info", "ⓘ")
-- local Section = Library:CreateSection({ Title = "Section", Icon = "move", IconFallback = "⠿", IconColor = Color3.fromRGB(255, 255, 255) })
-- Section:SetIcon("star", "★")
-- local Panel = Library:CreateFloatingWindow({ Title = "Panel", Icon = "sliders-vertical", IconFallback = "≡" })
-- Panel:SetIcon("settings", "⚙")
--
-- Every component accepts Icon, IconFallback, IconColor and IconSize in its Info table.
-- Every component handle has SetIcon(Name, Fallback), GetIcon(), SetIconColor(Color3) and RemoveIcon().
-- If you call SetIcon on a component that already has an icon, the icon name changes. RemoveIcon removes it and restores the label position.
-- LeftGroupBox:AddButton({ Text = "Play", Icon = "play", IconFallback = "▶", IconColor = Color3.fromRGB(255, 255, 255), Func = function() end })
-- LeftGroupBox:AddToggle("MyToggle", { Text = "Enabled", Icon = "check", IconFallback = "✓", IconSize = 13 })
-- LeftGroupBox:AddSlider("MySlider", { Text = "Volume", Icon = "volume-2", IconFallback = "♪", Default = 50, Min = 0, Max = 100, Rounding = 0 })
-- LeftGroupBox:AddDropdown("MyDropdown", { Text = "Mode", Icon = "list", IconFallback = "≡", Values = { "A", "B" }, Default = "A" })
-- LeftGroupBox:AddReorderableDropdown("MyOrder", { Text = "Options", Expanded = true, Options = { "A", "B", { Value = "C", Label = "Charlie", Icon = "star", IconFallback = "★", Indicator = "NEW" } } })
-- LeftGroupBox:AddInput("MyInput", { Text = "Name", Icon = "user", IconFallback = "👤" })
-- Labels, segmented controls, radio controls, range sliders, progress bars, text areas, key-value lists, tables, badges and images accept the same keys and methods.
-- Toggle:AddKeyPicker("Keys", { Text = "Bind", Default = "F", Icon = "keyboard", IconFallback = "⌨" })
-- Toggle:AddColorPicker("Color", { Default = Color3.fromRGB(255, 167, 217), Icon = "palette", IconFallback = "◉" })
-- Context menu items already accept Icon and IconFallback in each item table.
--
-- Change or remove an icon after creation:
-- local Button = LeftGroupBox:AddButton({ Text = "Mute", Func = function() end })
-- Button:SetIcon("volume-x", "✕")
-- Button:SetIconColor(Color3.fromRGB(255, 167, 217))
-- Button:RemoveIcon()

-- Notification options. Change these before you create the window.
Library:SetNotifyConfig({
	Enabled = true,
	Alignment = "Left", -- Left, Center, Right
	Vertical = "Top", -- Top, Bottom
	PositionX = 8,
	PositionY = 42,
	MinWidth = 120,
	MaxWidth = 420,
	Transparency = 0,
	-- Width is automatic by default. Set Width = 280 to force a fixed width.
})

local Window = Library:CreateWindow({
	-- Set Center to true if you want the menu to appear in the center
	-- Set AutoShow to true if you want the menu to appear when it is created
	-- Set Resizable to true if you want to have in-game resizable Window
	-- Set ShowCustomCursor to false if you don't want to use the Linoria cursor
	-- Set UnlockMouseWhileOpen to false if you don't want to unlock the mouse when the UI is toggled
	-- NotifySide = Changes the side of the notifications (Left, Right) (Default value = Left)
	-- Position and Size are also valid options here
	-- but you do not need to define them unless you are changing them :)

	Title = "Example menu",
	Center = true,
	AutoShow = true,
	Resizable = true,
	ShowCustomCursor = false,
	UnlockMouseWhileOpen = true,
	NotifySide = "Left",
	TabPadding = 8,
	MenuFadeTime = 0.2,
	-- TabLayout = "LeftSidebar", -- Left, Center, Right, Below, BelowLeft, BelowRight, LeftSidebar, RightSidebar
	-- TabSidebarWidth = 110, -- Width in pixels for sidebar layouts
	-- TabButtonStyle = "Pill", -- Default, Pill, Flat
})

-- CALLBACK NOTE:
-- Passing in callback functions via the initial element parameters (i.e. Callback = function(Value)...) works
-- HOWEVER, using Toggles/Options.INDEX:OnChanged(function(Value) ... ) is the RECOMMENDED way to do this.
-- I strongly recommend decoupling UI code from logic code. i.e. Create your UI elements FIRST, and THEN setup :OnChanged functions later.

-- You do not have to set your tabs & groups up this way, just a prefrence.
local Tabs = {
	-- Creates a new tab titled Main
	Main = Window:AddTab("Main"),
	-- Creates a new tab titled Components
	Components = Window:AddTab("Components"),
	["UI Settings"] = Window:AddTab("UI Settings"),
}

-- Real sub tabs: a second tab row below the main tab row.
local SubTabsTab = Window:AddTab("Sub Tabs")
local GeneralSubTab = SubTabsTab:AddSubTab("General")
local VisualsSubTab = SubTabsTab:AddSubTab("Visuals")

GeneralSubTab:AddLeftGroupbox("General"):AddToggle("GeneralSubToggle", {
	Text = "General sub tab toggle",
	Default = false,
})
VisualsSubTab:AddLeftGroupbox("Visuals"):AddLabel("Content inside the Visuals sub tab")
VisualsSubTab:AddRightGroupbox("Visuals options"):AddSlider("SubTabSlider", {
	Text = "Sub tab slider",
	Default = 50,
	Min = 0,
	Max = 100,
	Rounding = 0,
})

-- Groupbox and Tabbox inherit the same functions
-- except Tabboxes you have to call the functions on a tab (Tabbox:AddTab(name))
local LeftGroupBox = Tabs.Main:AddLeftGroupbox("Groupbox")

-- We can also get our Main tab via the following code:
-- local LeftGroupBox = Window.Tabs.Main:AddLeftGroupbox("Groupbox")

-- Tabboxes can be placed on the left or right side.
-- Nested tab boxes use AddSubTabbox inside a tab.
local LeftTabBox = Tabs.Main:AddLeftTabbox("Left tab box")

local LeftTab1 = LeftTabBox:AddTab("Tab 1")
LeftTab1:AddLabel("Content inside the left tab box")
LeftTab1:AddToggle("LeftTabToggle", { Text = "Left tab toggle" })

local SubTabs = LeftTab1:AddSubTabbox("Nested tab box")
local SubTabA = SubTabs:AddTab("Sub Tab A")
SubTabA:AddLabel("Content inside a sub tab")
SubTabA:AddToggle("SubTabToggle", { Text = "Sub tab toggle" })
local SubTabB = SubTabs:AddTab("Sub Tab B")
SubTabB:AddLabel("More content inside a sub tab")

local LeftTab2 = LeftTabBox:AddTab("Tab 2")
LeftTab2:AddLabel("Content inside the second left tab")

-- Groupbox:AddToggle / AddCheckbox / AddToggleSwitch
-- The three controls take the same options. Only the control look changes.
-- Arguments: Index, Options
LeftGroupBox:AddToggle("MyToggle", {
	Text = "This is a toggle",
	Tooltip = "This is a tooltip", -- Information shown when you hover over the toggle
	DisabledTooltip = "I am disabled!", -- Information shown when you hover over the toggle while it's disabled

	Default = true, -- Default value (true / false)
	Disabled = false, -- Will disable the toggle (true / false)
	Visible = true, -- Will make the toggle invisible (true / false)
	Risky = false, -- Makes the text red (the color can be changed using Library.RiskColor) (Default value = false)

	Callback = function(Value)
		print("[cb] MyToggle changed to:", Value)
	end
}):AddColorPicker("ColorPicker1", {
	Default = Color3.new(1, 0, 0),
	Title = "Some color1", -- Optional. Allows you to have a custom color picker title (when you open it)
	Transparency = 0, -- Sets the starting transparency for this color picker

	Callback = function(Value, Transparency)
		print("[cb] Color changed!", Value, "| Transparency changed to:", Transparency)
	end
}):AddColorPicker("ColorPicker2", {
	Default = Color3.new(0, 1, 0),
	Title = "Some color2",
	Transparency = 0,

	Callback = function(Value, Transparency)
		print("[cb] Color changed!", Value, "| Transparency changed to:", Transparency)
	end
}):AddColorPicker("ColorPicker3", {
	Default = Color3.new(0, 0, 1),
	Title = "Some color3",
	Transparency = 0,

	Callback = function(Value, Transparency)
		print("[cb] Color changed!", Value, "| Transparency changed to:", Transparency)
	end
})

-- Toggle switch style
LeftGroupBox:AddToggleSwitch("MyToggleSwitch", {
	Text = "This is a toggle switch",
	Default = true,
	Tooltip = "A sliding switch",
	Callback = function(Value)
		print("[cb] My toggle switch changed to:", Value)
	end,
})

-- Checkbox style
LeftGroupBox:AddCheckbox("MyCheckbox", {
	Text = "This is a checkbox",
	Default = false,
	Tooltip = "A checkbox with a check mark",
	Callback = function(Value)
		print("[cb] My checkbox changed to:", Value)
	end,
})


-- Fetching a toggle object for later use:
-- Toggles.MyToggle.Value

-- Toggles is a table added to getgenv() by the library
-- You index Toggles with the specified index, in this case it is "MyToggle"
-- To get the state of the toggle you do toggle.Value

-- Calls the passed function when the toggle is updated
Toggles.MyToggle:OnChanged(function()
	-- here we get our toggle object & then get its value
	print("MyToggle changed to:", Toggles.MyToggle.Value)
end)

-- This should print to the console: "My toggle state changed! New value: false"
Toggles.MyToggle:SetValue(false)

-- 1/15/23
-- Deprecated old way of creating buttons in favor of using a table
-- Added DoubleClick button functionality

--[[
	Groupbox:AddButton
	Arguments: {
		Text = string,
		Func = function,
		DoubleClick = boolean
		Tooltip = string,
	}

	You can call :AddButton on a button to add a SubButton!
]]

local MyButton = LeftGroupBox:AddButton({
	Text = "Button",
	Func = function()
		print("You clicked a button!")
		Library:Notify("This is a notification")
	end,
	DoubleClick = false,

	Tooltip = "This is the main button",
	DisabledTooltip = "I am disabled!", -- Information shown when you hover over the button while it's disabled

	Disabled = false, -- Will disable the button (true / false)
	Visible = true -- Will make the button invisible (true / false)
})

local MyButton2 = MyButton:AddButton({
	Text = "Sub button",
	Func = function()
		print("You clicked a sub button!")
		Library:Notify("This is a notification with sound", nil, 4590657391)
	end,
	DoubleClick = true, -- You will have to click this button twice to trigger the callback
	Tooltip = "This is the sub button (double click me!)"
})

local MyDisabledButton = LeftGroupBox:AddButton({
	Text = "Disabled Button",
	Func = function()
		print("You somehow clicked a disabled button!")
	end,
	DoubleClick = false,
	Tooltip = "This is a disabled button",
	DisabledTooltip = "I am disabled!", -- Information shown when you hover over the button while it's disabled
	Disabled = true
})

-- A small gear button and popup next to a feature.
-- The popup supports every groupbox control and scrolls when it is tall.
local PopupButton = LeftGroupBox:AddButton({
	Text = "Button with popup",
	Func = function()
		print("Popup button clicked")
	end,
	Popup = {
		Title = "Button popup",
		Icon = "settings",
		Builder = function(Popup)
			Popup:AddLabel("Small popup controls")
			Popup:AddToggle("PopupToggle", { Text = "Popup toggle", Default = false })
			Popup:AddSlider("PopupSlider", {
				Text = "Popup slider",
				Default = 25,
				Min = 0,
				Max = 100,
				Rounding = 0,
			})
			Popup:AddCheckbox("PopupCheckbox", { Text = "Popup checkbox", Default = true })
			Popup:AddToggleSwitch("PopupSwitch", { Text = "Popup toggle switch", Default = true })
			Popup:AddDropdown("PopupDropdown", {
				Text = "Popup dropdown",
				Values = { "One", "Two", "Three" },
				Default = 1,
			})
			Popup:AddInput("PopupInput", { Text = "Popup input", Placeholder = "Type here" })
			Popup:AddLabel("Popup keybind"):AddKeyPicker("PopupKeyPicker", { Default = "None", Text = "Popup key" })
			Popup:AddLabel("Popup color"):AddColorPicker("PopupColor", {
				Default = Color3.new(1, 0, 0),
				Title = "Popup color",
			})
			Popup:AddDivider()
			Popup:AddButton({
				Text = "Popup button",
				Func = function()
					print("Popup button clicked")
				end,
			})
		end,
	},
})

-- Mini window (floating window)
-- A mini window stays open while you use its controls, including color pickers.
local MiniWindow = Library:CreateMiniWindow({
	Title = "Mini window",
	Position = UDim2.fromOffset(730, 80),
	Size = UDim2.fromOffset(210, 60),
	Visible = false,
})

MiniWindow:AddLabel("Floating mini window")
MiniWindow:AddToggle("MiniWindowToggle", {
	Text = "Mini window toggle",
	Default = true,
})
MiniWindow:AddSegmented("MiniWindowMode", {
	Text = "Mode",
	Values = { "Fast", "Safe" },
	Default = "Fast",
})
MiniWindow:AddLabel("Mini window color"):AddColorPicker("MiniWindowColor", {
	Default = Color3.fromRGB(255, 167, 217),
	Title = "Mini window color",
})

LeftGroupBox:AddButton({
	Text = "Toggle mini window",
	Func = function()
		MiniWindow:Toggle()
	end,
	Tooltip = "Shows or hides the floating mini window",
})

-- Indicators and labels
-- These widgets sit on the screen. Show, hide, move, and restyle them from any script.
-- All on-screen widgets in this example start hidden. Only the Mobile Buttons and the Watermark are on by default.

-- A static indicator pinned to the top right corner. It stays forever once shown.
local ReadyIndicator = Library:CreateIndicator({
	Shape = "Pill",
	Text = "Ready",
	Anchor = "TopRight",
	Offset = Vector2.new(-12, 12),
	Duration = 0, -- 0 or nil means it stays on screen forever
	Enter = "SlideDown",
	Exit = "SlideUp",
	Visible = false,
})

-- A floating indicator. Drag it anywhere on the screen.
local FloatingIndicator = Library:CreateFloatingIndicator({
	Shape = "Pill",
	Text = "Floating indicator",
	Position = UDim2.fromOffset(720, 120),
	Icon = "move",
	Visible = false,
	OnClick = function(Indicator)
		Indicator:SetText("Clicked!")
	end,
})

-- A static label pinned to the bottom left corner.
local StaticLabel = Library:CreateStaticLabel({
	Text = "Static label",
	Anchor = "BottomLeft",
	Offset = Vector2.new(12, -12),
	Accent = false,
	Visible = false,
})

-- A floating label. Drag it anywhere. Title and Value are optional.
local FloatingLabel = Library:CreateFloatingLabel({
	Title = "FPS",
	Text = "60",
	Value = "stable",
	Position = UDim2.fromOffset(720, 160),
	AccentSide = "Left",
	Visible = false,
})

-- Custom buttons can be added to a label. They run a callback when tapped.
FloatingLabel:AddButton({
	Text = "Reset",
	Func = function()
		FloatingLabel:SetText("60")
		FloatingLabel:SetValue("stable")
	end,
})

-- An indicator that shows for 2 seconds. Use Show(Text) to bring it back.
local SavedIndicator = Library:CreateIndicator({
	Shape = "Pill",
	Text = "Saved!",
	Anchor = "Bottom",
	Offset = Vector2.new(0, -14),
	Duration = 2,
	Enter = "SlideUp",
	Exit = "SlideDown",
	Visible = false,
})

-- An on-screen button that opens the mini window.
local ScreenButton = Library:CreateOnScreenButton({
	Text = "Mini window",
	Icon = "app-window",
	Position = UDim2.fromOffset(720, 210),
	Visible = false,
	OnClick = function()
		MiniWindow:Toggle()
	end,
})

-- An on-screen button with an on and off state.
local ToggleButton = Library:CreateOnScreenButton({
	Text = "Auto",
	Position = UDim2.fromOffset(720, 248),
	ToggleMode = true,
	Active = false,
	Visible = false,
	OnToggle = function(Active)
		print("[cb] On-screen button toggled:", Active)
	end,
})

LeftGroupBox:AddButton({
	Text = "Show timed indicator",
	Func = function()
		SavedIndicator:Show("Saved!")
	end,
	Tooltip = "Shows a pill indicator that hides after 2 seconds",
})

--[[
	NOTE: You can chain the button methods!
	EXAMPLE:

	LeftGroupBox:AddButton({ Text = "Kill all", Func = Functions.KillAll, Tooltip = "This will kill everyone in the game!" })
		:AddButton({ Text = "Kick all", Func = Functions.KickAll, Tooltip = "This will kick everyone in the game!" })
]]


-- Groupbox:AddLabel
-- Arguments: Text, DoesWrap, Idx
-- Arguments: Idx, Options
LeftGroupBox:AddLabel("This is a label")
LeftGroupBox:AddLabel("This is a label\n\nwhich wraps its text!", true)
LeftGroupBox:AddLabel("This is a label exposed to Labels", true, "TestLabel")
LeftGroupBox:AddLabel("SecondTestLabel", {
	Text = "This is a label made with table options and an index",
	DoesWrap = true -- Defaults to false
})

LeftGroupBox:AddLabel("SecondTestLabel", {
	Text = "This is a label that doesn\"t wrap it\"s own text",
	DoesWrap = false -- Defaults to false
})

-- Labels is a table inside Library that is added to getgenv()
-- You index Library.Labels with the specified index, in this case it is "SecondTestLabel" & "TestLabel"
-- To set the text of the label you do label:SetText

-- Library.Labels.TestLabel:SetText("first changed!")
-- Library.Labels.SecondTestLabel:SetText("second changed!")


-- Groupbox:AddDivider
-- Arguments: None
LeftGroupBox:AddDivider()

--[[
	Groupbox:AddSlider
	Arguments: Idx, SliderOptions

	SliderOptions: {
		Text = string,
		Default = number,
		Min = number,
		Max = number,
		Suffix = string,
		Rounding = number,
		Compact = boolean,
		HideMax = boolean,
	}

	Text, Default, Min, Max, Rounding must be specified.
	Suffix is optional.
	Rounding is the number of decimal places for precision.

	Compact will hide the title label of the Slider

	HideMax will only display the value instead of the value & max value of the slider
	Compact will do the same thing

	Double click a slider value to type a new value.
]]
LeftGroupBox:AddSlider("MySlider", {
	Text = "This is my slider!",
	Default = 0,
	Min = 0,
	Max = 5,
	Rounding = 1,
	Compact = false,

	Callback = function(Value)
		print("[cb] MySlider was changed! New value:", Value)
	end,

	Tooltip = "I am a slider!", -- Information shown when you hover over the slider
	DisabledTooltip = "I am disabled!", -- Information shown when you hover over the slider while it's disabled

	Disabled = false, -- Will disable the slider (true / false)
	Visible = true, -- Will make the slider invisible (true / false)
})

-- Options is a table added to getgenv() by the library
-- You index Options with the specified index, in this case it is "MySlider"
-- To get the value of the slider you do slider.Value

local Number = Options.MySlider.Value
Options.MySlider:OnChanged(function()
	print("MySlider was changed! New value:", Options.MySlider.Value)
end)

-- This should print to the console: "MySlider was changed! New value: 3"
Options.MySlider:SetValue(3)

LeftGroupBox:AddSlider("MySlider2", {
	Text = "This is my custom display slider!",
	Default = 0,
	Min = 0,
	Max = 5,
	Rounding = 1,
	Compact = false,

	FormatDisplayValue = function(slider, value)
		if value == slider.Max then return "Everything" end
		if value == slider.Min then return "Nothing" end
		-- If you return nil, the default formatting will be applied
	end,

	Tooltip = "I am a slider!", -- Information shown when you hover over the slider
	DisabledTooltip = "I am disabled!", -- Information shown when you hover over the slider while it's disabled

	Disabled = false, -- Will disable the slider (true / false)
	Visible = true, -- Will make the slider invisible (true / false)
})

-- Groupbox:AddSubSlider
-- Shows two sliders side by side (Orientation = "Horizontal") or stacked ("Vertical")
LeftGroupBox:AddSubSlider("MySubSlider", {
	Orientation = "Horizontal",
	Sliders = {
		{ Text = "Left value", Default = 25, Min = 0, Max = 100, Rounding = 0 },
		{ Text = "Right value", Default = 75, Min = 0, Max = 100, Rounding = 0 },
	},

	Callback = function(Value)
		print("[cb] Sub slider changed", Value)
	end,
})

-- Vertical sub-slider
LeftGroupBox:AddSubSlider("MyVerticalSubSlider", {
	Orientation = "Vertical",
	Sliders = {
		{ Text = "Top value", Default = 25, Min = 0, Max = 100, Rounding = 0 },
		{ Text = "Bottom value", Default = 75, Min = 0, Max = 100, Rounding = 0 },
	},

	Callback = function(Value)
		print("[cb] Vertical sub slider changed", Value)
	end,
})

-- Groupbox:AddCurve
-- Drag the points to adjust the curve. Double click a slider to type a value.
LeftGroupBox:AddCurve("MyCurve", {
	Text = "This is a curve",
	Min = 0,
	Max = 100,
	Rounding = 0,
	Points = 9,
	Height = 150,
	Default = { 0, 8, 32, 38, 66, 72, 82, 98, 98 },

	Callback = function(Value)
		print("[cb] Curve changed:", table.concat(Value, ", "))
	end,
})

-- Groupbox:AddInput
-- Arguments: Idx, Info
LeftGroupBox:AddInput("MyTextbox", {
	Default = "My textbox!",
	Numeric = false, -- true / false, only allows numbers
	Finished = false, -- true / false, only calls callback when you press enter
	ClearTextOnFocus = true, -- true / false, if false the text will not clear when textbox focused
		
	Text = "This is a textbox",
	Tooltip = "This is a tooltip", -- Information shown when you hover over the textbox

	Placeholder = "Placeholder text", -- placeholder text when the box is empty
	-- MaxLength is also an option which is the max length of the text

	Callback = function(Value)
		print("[cb] Text updated. New text:", Value)
	end
})

Options.MyTextbox:OnChanged(function()
	print("Text updated. New text:", Options.MyTextbox.Value)
end)

-- Groupbox:AddDropdown
-- Arguments: Idx, Info

local DropdownGroupBox = Tabs.Main:AddRightGroupbox("Dropdowns")

DropdownGroupBox:AddDropdown("MyDropdown", {
	Values = { "This", "is", "a", "dropdown" },
	Default = 1, -- number index of the value / string
	Multi = false, -- true / false, allows multiple choices to be selected

	Text = "A dropdown",
	Tooltip = "This is a tooltip", -- Information shown when you hover over the dropdown
	DisabledTooltip = "I am disabled!", -- Information shown when you hover over the dropdown while it's disabled

	Searchable = false, -- true / false, makes the dropdown searchable (great for a long list of values)

	Callback = function(Value)
		print("[cb] Dropdown got changed. New value:", Value)
	end,

	Disabled = false, -- Will disable the dropdown (true / false)
	Visible = true, -- Will make the dropdown invisible (true / false)
})

Options.MyDropdown:OnChanged(function()
	print("Dropdown got changed. New value:", Options.MyDropdown.Value)
end)

Options.MyDropdown:SetValue("This")

DropdownGroupBox:AddDropdown("MySearchableDropdown", {
	Values = { "This", "is", "a", "searchable", "dropdown" },
	Default = 1, -- number index of the value / string
	Multi = false, -- true / false, allows multiple choices to be selected

	Text = "A searchable dropdown",
	Tooltip = "This is a tooltip", -- Information shown when you hover over the dropdown
	DisabledTooltip = "I am disabled!", -- Information shown when you hover over the dropdown while it's disabled

	Searchable = true, -- true / false, makes the dropdown searchable (great for a long list of values)

	Callback = function(Value)
		print("[cb] Dropdown got changed. New value:", Value)
	end,

	Disabled = false, -- Will disable the dropdown (true / false)
	Visible = true, -- Will make the dropdown invisible (true / false)
})

DropdownGroupBox:AddDropdown("MyDisplayFormattedDropdown", {
	Values = { "This", "is", "a", "formatted", "dropdown" },
	Default = 1, -- number index of the value / string
	Multi = false, -- true / false, allows multiple choices to be selected

	Text = "A display formatted dropdown",
	Tooltip = "This is a tooltip", -- Information shown when you hover over the dropdown
	DisabledTooltip = "I am disabled!", -- Information shown when you hover over the dropdown while it's disabled

	FormatDisplayValue = function(Value) -- You can change the display value for any values. The value will be still same, only the UI changes.
		if Value == "formatted" then
			return "display formatted" -- formatted -> display formatted but in Options.MyDisplayFormattedDropdown.Value it will still return formatted if its selected.
		end;

		return Value
	end,

	Searchable = false, -- true / false, makes the dropdown searchable (great for a long list of values)

	Callback = function(Value)
		print("[cb] Display formatted dropdown got changed. New value:", Value)
	end,

	Disabled = false, -- Will disable the dropdown (true / false)
	Visible = true, -- Will make the dropdown invisible (true / false)
})

-- Multi dropdowns
DropdownGroupBox:AddDropdown("MyMultiDropdown", {
	-- Default is the numeric index (e.g. "This" would be 1 since it if first in the values list)
	-- Default also accepts a string as well

	-- Set more than one value with an array or a map, e.g. { "This", "is" }

	Values = { "This", "is", "a", "dropdown" },
	Default = 1,
	Multi = true, -- true / false, allows multiple choices to be selected

	Text = "A multi dropdown",
	Tooltip = "This is a tooltip", -- Information shown when you hover over the dropdown

	Callback = function(Value)
		print("[cb] Multi dropdown got changed:")
		for key, value in next, Options.MyMultiDropdown.Value do
			print(key, value) -- should print something like This, true
		end
	end
})

Options.MyMultiDropdown:SetValue({ "This", "is" })

-- Dropdown sections + search + multi select
DropdownGroupBox:AddDropdown("MySectionDropdown", {
	Text = "A sectioned dropdown",
	Searchable = true,
	Multi = true,
	Sections = {
		{ Name = "First section", Values = { "Alpha", "Bravo", "Charlie" } },
		{ Name = "Second section", Values = { "Delta", "Echo", "Foxtrot" } },
	},
	Default = 1,

	Callback = function(Value)
		print("[cb] Sectioned dropdown changed:")
		for key, enabled in next, Value do
			print(key, enabled)
		end
	end,
})

DropdownGroupBox:AddDropdown("MyDisabledDropdown", {
    Values = { "This", "is", "a", "dropdown" },
    Default = 1, -- number index of the value / string
    Multi = false, -- true / false, allows multiple choices to be selected

    Text = "A disabled dropdown",
    Tooltip = "This is a tooltip", -- Information shown when you hover over the dropdown
    DisabledTooltip = "I am disabled!", -- Information shown when you hover over the dropdown while it's disabled

    Callback = function(Value)
        print("[cb] Disabled dropdown got changed. New value:", Value)
    end,

    Disabled = true, -- Will disable the dropdown (true / false)
    Visible = true, -- Will make the dropdown invisible (true / false)
})

DropdownGroupBox:AddDropdown("MyDisabledValueDropdown", {
    Values = { "This", "is", "a", "dropdown", "with", "disabled", "value" },
    DisabledValues = { "disabled" }, -- Disabled Values that are unclickable
    Default = 1, -- number index of the value / string
    Multi = false, -- true / false, allows multiple choices to be selected

    Text = "A dropdown with disabled value",
    Tooltip = "This is a tooltip", -- Information shown when you hover over the dropdown
    DisabledTooltip = "I am disabled!", -- Information shown when you hover over the dropdown while it's disabled

    Callback = function(Value)
        print("[cb] Dropdown with disabled value got changed. New value:", Value)
    end,

    Disabled = false, -- Will disable the dropdown (true / false)
    Visible = true, -- Will make the dropdown invisible (true / false)
})

DropdownGroupBox:AddDropdown("MyVeryLongDropdown", {
	Values = { "This", "is", "a", "very", "long", "dropdown", "with", "a", "lot", "of", "values", "but", "you", "can", "see", "more", "than", "8", "values" },
	Default = 1, -- number index of the value / string
	Multi = false, -- true / false, allows multiple choices to be selected

	MaxVisibleDropdownItems = 12, -- Default: 8, allows you to change the size of the dropdown list

	Text = "A very long dropdown",
	Tooltip = "This is a tooltip", -- Information shown when you hover over the dropdown
	DisabledTooltip = "I am disabled!", -- Information shown when you hover over the dropdown while it's disabled

	Searchable = false, -- true / false, makes the dropdown searchable (great for a long list of values)

	Callback = function(Value)
		print("[cb] Very long dropdown got changed. New value:", Value)
	end,

	Disabled = false, -- Will disable the dropdown (true / false)
	Visible = true, -- Will make the dropdown invisible (true / false)
})

DropdownGroupBox:AddDropdown("MyPlayerDropdown", {
	SpecialType = "Player",
	ExcludeLocalPlayer = true, -- true / false, excludes the localplayer from the Player type
	Text = "A player dropdown",
	Tooltip = "This is a tooltip", -- Information shown when you hover over the dropdown

	Callback = function(Value)
		print("[cb] Player dropdown got changed:", Value)
	end
})

DropdownGroupBox:AddDropdown("MyTeamDropdown", {
	SpecialType = "Team",
	Text = "A team dropdown",
	Tooltip = "This is a tooltip", -- Information shown when you hover over the dropdown

	Callback = function(Value)
		print("[cb] Team dropdown got changed:", Value)
	end
})

-- Label:AddColorPicker
-- Arguments: Idx, Info

-- You can also ColorPicker & KeyPicker to a Toggle as well

LeftGroupBox:AddLabel("Color"):AddColorPicker("ColorPicker", {
	Default = Color3.new(0, 1, 0), -- Bright green
	Title = "Some color", -- Optional. Allows you to have a custom color picker title (when you open it)
	Transparency = 0, -- Optional. Sets the starting transparency for the color picker
	AllowGradient = false, -- Optional. Hides the Solid and Gradient buttons for a normal color picker

	Callback = function(Value, Transparency)
		print("[cb] Color changed!", Value, "| Transparency:", Transparency)
	end
})

Options.ColorPicker:OnChanged(function()
	print("Color changed!", Options.ColorPicker.Value)
	print("Transparency changed!", Options.ColorPicker.Transparency)
end)

Options.ColorPicker:SetValueRGB(Color3.fromRGB(0, 255, 140))

-- ColorPicker modes
-- Every color picker has Solid and Gradient mode buttons.
-- Solid mode picks one color. Gradient mode picks a color for each stop.
-- Click a stop to edit its color with the wheel, or use + stop and - stop.
-- GetMode returns "Solid" or "Gradient". SetMode switches the mode.
-- Pass Mode = "Gradient" in the info table to open in Gradient mode.
-- Pass AllowGradient = false in the info table to hide the gradient controls.
-- GetGradient returns a ColorSequence.
-- GetGradientStops returns { { Position = 0, Color = Color3 } }.
-- SetGradient accepts a ColorSequence and SetGradientStops accepts a stop table.

LeftGroupBox:AddLabel("Gradient"):AddColorPicker("GradientPicker", {
	Default = Color3.fromRGB(255, 167, 217),
	Title = "Gradient picker",
	Mode = "Gradient",

	Callback = function(Value, Transparency)
		print("[cb] Gradient stop color:", Value, "| Transparency:", Transparency)
	end,
})

Options.GradientPicker:SetGradient(ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 167, 217)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
}))

Options.GradientPicker:OnGradientChanged(function(Sequence)
	print("[cb] Gradient changed:", Sequence)
end)

-- Gradient theme colors
-- Theme color pickers apply their gradient to the UI when you switch them to Gradient mode.
-- You can also set a theme gradient from code. Pass nil to return to the solid color.
-- Library:SetThemeGradient("AccentColor", ColorSequence.new({
-- 	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 167, 217)),
-- 	ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 170, 255)),
-- }))
-- Library:SetThemeGradient("AccentColor", nil)

-- Label:AddKeyPicker
-- Arguments: Idx, Info

LeftGroupBox:AddLabel("Keybind"):AddKeyPicker("KeyPicker", {
	-- SyncToggleState only works with toggles.
	-- It allows you to make a keybind which has its state synced with its parent toggle

	-- Example: Keybind which you use to toggle flyhack, etc.
	-- Changing the toggle disables the keybind state and toggling the keybind switches the toggle state

	Default = "MB2", -- String as the name of the keybind (MB1, MB2 for mouse buttons)
	SyncToggleState = false,

	-- You can define custom Modes but I have never had a use for it.
	Mode = "Toggle", -- Modes: Always, Toggle, Hold, None, Press (example down below)

	Text = "Auto lockpick safes", -- Text to display in the keybind menu
	NoUI = false, -- Set to true if you want to hide from the Keybind menu,

	-- Occurs when the keybind is clicked, Value is `true`/`false`
	Callback = function(Value)
		print("[cb] Keybind clicked!", Value)
	end,

	-- Occurs when the keybind itself is changed, `NewKey` is a KeyCode Enum OR a UserInputType Enum, `NewModifiers` is a table with KeyCode Enum(s) or nil
	ChangedCallback = function(NewKey, NewModifiers)
		print("[cb] Keybind changed!", NewKey, table.unpack(NewModifiers or {}))
	end,
})

-- OnClick is only fired when you press the keybind and the mode is Toggle
-- Otherwise, you will have to use Keybind:GetState()
Options.KeyPicker:OnClick(function()
	print("Keybind clicked!", Options.KeyPicker:GetState())
end)

Options.KeyPicker:OnChanged(function()
	print("Keybind changed!", Options.KeyPicker.Value, table.unpack(Options.KeyPicker.Modifiers or {}))
end)

task.spawn(function()
	while task.wait(1) do
		if Library.Unloaded or not Options.KeyPicker then break end

		-- example for checking if a keybind is being pressed
		local state = Options.KeyPicker:GetState()
		if state then
			print("KeyPicker is being held down")
		end
	end
end)

Options.KeyPicker:SetValue({ "MB2", "Hold" }) -- Sets keybind to MB2, mode to Hold

-- Label:KeyPicker (Press Mode)

local KeybindNumber = 0

LeftGroupBox:AddLabel("Press Keybind"):AddKeyPicker("KeyPicker2", {
	-- Example: Press Keybind which you use to run a callback when the key was pressed.

	Default = "X", -- String as the name of the keybind (MB1, MB2 for mouse buttons)

	Mode = "Press",
	WaitForCallback = false, -- Locks the keybind during the execution of Callback and OnChanged.

	Text = "Increase Number", -- Text to display in the keybind menu

	-- Occurs when the keybind is clicked, Value is always `true` for Press keybind.
	Callback = function()
		KeybindNumber = KeybindNumber + 1
		print("[cb] Keybind clicked! Number increased to:", KeybindNumber)
	end
})

-- Groupbox:AddDropdown
-- (Label:AddDropdown is not supported in this fork)
LeftGroupBox:AddDropdown("MyDropdown2", {
	Text = "Compact Dropdown",
	Values = { "Addon", "Dropdown" },
	Default = 1, -- number index of the value / string
	Multi = false, -- true / false, allows multiple choices to be selected

	-- Text is usually required for Groupbox dropdowns --
	Tooltip = "This is a tooltip", -- Information shown when you hover over the dropdown
	DisabledTooltip = "I am disabled!", -- Information shown when you hover over the dropdown while it's disabled

	Searchable = false, -- true / false, makes the dropdown searchable (great for a long list of values)

	Callback = function(Value)
		print("[cb] Dropdown got changed. New value:", Value)
	end,

	Disabled = false, -- Will disable the dropdown (true / false)
	Visible = true, -- Will make the dropdown invisible (true / false)
})

-- Long text label to demonstrate UI scrolling behaviour.
local LeftGroupBox2 = Tabs.Main:AddLeftGroupbox("Groupbox #2");
LeftGroupBox2:AddLabel("Oh no...\nThis label spans multiple lines!\n\nWe\'re gonna run out of UI space...\nJust kidding! Scroll down!\n\n\nHello from below!", true)

local TabBox = Tabs.Main:AddRightTabbox() -- Add Tabbox on right side

-- Anything we can do in a Groupbox, we can do in a Tabbox tab (AddToggle, AddSlider, AddLabel, etc etc...)
local Tab1 = TabBox:AddTab("Tab 1")
Tab1:AddToggle("Tab1Toggle", { Text = "Tab1 Toggle" });

local Tab2 = TabBox:AddTab("Tab 2")
Tab2:AddToggle("Tab2Toggle", { Text = "Tab2 Toggle" });

-- Dependency boxes let us control the visibility of UI elements depending on another UI elements state.
-- e.g. we have a "Feature Enabled" toggle, and we only want to show that features sliders, dropdowns etc when it's enabled!
-- Dependency box example:
local RightGroupbox = Tabs.Main:AddRightGroupbox("Groupbox #3");
RightGroupbox:AddToggle("PopupFeature", {
	Text = "Feature with popup",
	Default = false,
	Popup = {
		Title = "Feature options",
		Icon = "settings",
		Builder = function(Popup)
			Popup:AddLabel("Popup attached to this toggle")
			Popup:AddSlider("PopupFeatureSlider", {
				Text = "Popup value",
				Default = 10,
				Min = 0,
				Max = 50,
				Rounding = 0,
			})
		end,
	},
})
RightGroupbox:AddToggle("ControlToggle", { Text = "Dependency box toggle" });

local Depbox = RightGroupbox:AddDependencyBox();
Depbox:AddToggle("DepboxToggle", { Text = "Sub-dependency box toggle" });

-- We can also nest dependency boxes!
-- When we do this, our SupDepbox automatically relies on the visiblity of the Depbox - on top of whatever additional dependencies we set
local SubDepbox = Depbox:AddDependencyBox();
SubDepbox:AddSlider("DepboxSlider", { Text = "Slider", Default = 50, Min = 0, Max = 100, Rounding = 0 });
SubDepbox:AddDropdown("DepboxDropdown", { Text = "Dropdown", Default = 1, Values = {"a", "b", "c"} });

local SecretDepbox = SubDepbox:AddDependencyBox();
SecretDepbox:AddLabel("You found a seĉret!")

Depbox:SetupDependencies({
	{ Toggles.ControlToggle, true } -- We can also pass `false` if we only want our features to show when the toggle is off!
});

SubDepbox:SetupDependencies({
	{ Toggles.DepboxToggle, true }
});

SecretDepbox:SetupDependencies({
	{ Options.DepboxDropdown, "ĉ"} -- In the case of dropdowns, it will automatically check if the specified dropdown value is selected
})

-- Library functions
-- Sets the watermark visibility
Library:SetWatermarkVisibility(true)

-- Structured watermark: title, version badge, user, verified badge, live clock and date.
-- Default shows the classic text: Title | FPS | Ping | players (like 1/20), with an animated player count.
-- Modern shows the structured badges. Add ShowFPS = true, ShowPing = true or ShowPlayers = true to show those there too.
-- Pass ShowFPS = false, ShowPing = false or ShowPlayers = false to hide them on Default.
Library:SetWatermark("Example menu", {
	Version = "1.0.0",
	User = game:GetService("Players").LocalPlayer.Name,
	Verified = true,
	ShowClock = true,
	ShowDate = true,
})

local WatermarkConnection = nil

local ControllerConnection

Library:OnUnload(function()
	if WatermarkConnection then
		WatermarkConnection:Disconnect()
	end

	if ControllerConnection then
		ControllerConnection:Disconnect()
		ControllerConnection = nil
	end

	print("Unloaded!")
	Library.Unloaded = true
end)

-- UI Settings (original layout: left Menu, left Themes, right configuration)
local SettingsTab = Tabs["UI Settings"]
local MenuGroup = SettingsTab:AddLeftGroupbox("Menu")

MenuGroup:AddToggle("KeybindMenuOpen", { Default = Library.KeybindFrame.Visible, Text = "Open Keybind Menu", Callback = function(value) Library.KeybindFrame.Visible = value end })
MenuGroup:AddToggle("ShowCustomCursor", { Text = "Custom Cursor", Default = Library.ShowCustomCursor ~= false, Callback = function(Value) Library.ShowCustomCursor = Value end })
local WatermarkToggle = MenuGroup:AddToggle("Watermark", {
	Text = (Library.Watermark and Library.Watermark.Visible) and "Hide Watermark" or "Show Watermark",
	Default = (Library.Watermark and Library.Watermark.Visible) or false,
	Callback = function(Value)
		Library:SetWatermarkVisibility(Value)
	end,
})
Library.WatermarkToggle = WatermarkToggle
MenuGroup:AddToggle("NotificationSound", {
	Text = "Notification sound",
	Default = Library.NotificationSoundEnabled ~= false,
	Tooltip = "Plays a quiet sound when a notification appears",
	Callback = function(Value)
		Library:SetNotificationSound(Value)
	end,
})

local NotificationSoundBox = MenuGroup:AddDependencyBox()
NotificationSoundBox:AddSlider("NotificationSoundVolume", {
	Text = "Notification volume",
	Default = Library.NotificationSoundVolume,
	Min = 0,
	Max = 1,
	Rounding = 2,
	Callback = function(Value)
		Library:SetNotificationSoundVolume(Value)
	end,
})
NotificationSoundBox:SetupDependencies({
	{ Toggles.NotificationSound, true }
})
MenuGroup:AddDivider()
MenuGroup:AddLabel("Menu bind"):AddKeyPicker("MenuKeybind", { Default = "RightShift", NoUI = true, Text = "Menu keybind" })
MenuGroup:AddButton("Unload", function()
	Library:ShowWarning({
		Title = "Unload UI",
		Text = "Do you wish to proceed? The UI will unload and the menu will close.",
		ConfirmText = "Unload",
		CancelText = "Cancel",
		OnConfirm = function()
			Library:Unload()
		end,
	})
end)

Library.ToggleKeybind = Options.MenuKeybind -- Allows you to have a custom keybind for the menu

-- Controller support
-- The controller group only appears when a gamepad is connected.
-- D-pad or left stick moves the focus. A selects. B closes opened frames. Y changes a key picker mode.
local ControllerGroup
local function BuildControllerGroup()
	if ControllerGroup or not Library:IsControllerConnected() then
		return
	end

	ControllerGroup = SettingsTab:AddLeftGroupbox("Controller")
	ControllerGroup:AddLabel("Use D-pad or left stick to move, A to select, B to close, Y to change a key mode.")
	ControllerGroup:AddLabel("Controller menu key"):AddKeyPicker("ControllerMenuKey", {
		Default = Library.ControllerMenuKey,
		NoUI = true,
		Text = "Controller menu key",
	})
	Options.ControllerMenuKey:OnChanged(function()
		Library.ControllerMenuKey = Options.ControllerMenuKey.Value
	end)
	ControllerGroup:AddLabel("Controller bind demo"):AddKeyPicker("ControllerBindDemo", {
		Default = "ButtonX",
		Text = "Controller bind demo",
		Callback = function(Value)
			print("[cb] Controller bind clicked!", Value)
		end,
	})
end

BuildControllerGroup()
ControllerConnection = game:GetService("UserInputService").GamepadConnected:Connect(BuildControllerGroup)

local LoadGroup = SettingsTab:AddLeftGroupbox("Load")
local AutoLoadSource = [[loadstring(game:HttpGet("]] .. repo .. [[Example.lua"))()]]
Library.AutoLoadSource = AutoLoadSource

LoadGroup:AddToggle("SilentLoad", {
	Text = "Silent Load",
	Default = Library.SilentLoad,
	Tooltip = "Hides the menu on load and suppresses notifications",
	Callback = function(Value)
		Library:SetSilentLoad(Value)
	end,
})

LoadGroup:AddToggle("AutoLoad", {
	Text = "Auto Load",
	Default = Library.AutoLoad,
	Tooltip = "Queues this example after a teleport or server hop when the executor supports queue_on_teleport",
	Callback = function(Value)
		Library:SetAutoLoad(Value, AutoLoadSource)
	end,
})

-- Mobile controls only appear on touch devices without a mouse.
if Library.IsTouchDevice then
	local MobileGroup = SettingsTab:AddLeftGroupbox("Mobile")

	MobileGroup:AddToggle("MobileLocked", {
		Text = "Lock / Unlock",
		Default = Library.MobileConfig.Locked,
		Callback = function(Value)
			Library:SetMobileLocked(Value)
		end,
	})

	MobileGroup:AddToggle("MobileInvisible", {
		Text = "Invisible",
		Default = Library.MobileConfig.Invisible,
		Callback = function(Value)
			Library:SetMobileInvisible(Value)
		end,
	})

	MobileGroup:AddSlider("MobileWidth", {
		Text = "Button width",
		Default = Library.MobileConfig.Width,
		Min = 24,
		Max = 200,
		Rounding = 0,
		Callback = function(Value)
			Library:SetMobileButtonSize(Value, nil)
		end,
	})

	MobileGroup:AddSlider("MobileHeight", {
		Text = "Button height",
		Default = Library.MobileConfig.Height,
		Min = 16,
		Max = 120,
		Rounding = 0,
		Callback = function(Value)
			Library:SetMobileButtonSize(nil, Value)
		end,
	})

	MobileGroup:AddSlider("MobileTransparency", {
		Text = "Transparency",
		Default = Library.MobileConfig.Transparency,
		Min = 0,
		Max = 1,
		Rounding = 2,
		Callback = function(Value)
			Library:SetMobileTransparency(Value)
		end,
	})

	MobileGroup:AddDropdown("MobileClickMode", {
		Text = "Toggle mode",
		Values = { "Once", "Twice", "Hold" },
		Default = Library.MobileConfig.ClickMode,
		Callback = function(Value)
			Library:SetMobileClickMode(Value)
		end,
	})

	local HoldBox = MobileGroup:AddDependencyBox()
	HoldBox:AddDropdown("MobileHoldTime", {
		Text = "Hold time",
		Values = { "0.1", "0.25", "0.5", "0.75", "1", "1.5", "2" },
		Default = tostring(Library.MobileConfig.HoldTime),
		Callback = function(Value)
			Library:SetMobileHoldTime(tonumber(Value))
		end,
	})
	HoldBox:SetupDependencies({
		{ Options.MobileClickMode, "Hold" }
	})
end

-- Components tab
-- New components, floating sections, modal dialogs, context menus and floating windows.
-- All of them use the same library style and theme system.
local ComponentsTab = Tabs.Components
local CompLeft = ComponentsTab:AddLeftGroupbox("Components")
local CompRight = ComponentsTab:AddRightGroupbox("More components")

CompLeft:AddDropdown("TabLayout", {
	Text = "Tab layout",
	Values = { "Left", "Center", "Right", "Below", "BelowLeft", "BelowRight", "LeftSidebar", "RightSidebar" },
	Default = Window:GetTabLayout(),
	Callback = function(Value)
		Window:SetTabLayout(Value)
	end,
})
CompLeft:AddSlider("TabSidebarWidth", {
	Text = "Sidebar width",
	Default = Window:GetTabSidebarWidth(),
	Min = 64,
	Max = 260,
	Rounding = 0,
	Suffix = "px",
	Callback = function(Value)
		Window:SetTabSidebarWidth(Value)
	end,
})
CompLeft:AddDropdown("TabButtonStyle", {
	Text = "Tab button style",
	Values = { "Default", "Pill", "Flat" },
	Default = Window:GetTabButtonStyle(),
	Callback = function(Value)
		Window:SetTabButtonStyle(Value)
	end,
})
CompLeft:AddDropdown("Skin", {
	Text = "Skin",
	Values = { "Default", "Modern" },
	Default = Library:GetSkin() or "Default",
	Callback = function(Value)
		Library:ApplySkin(Value)
		if ThemeManager and ThemeManager.SyncFromLibrary then
			ThemeManager:SyncFromLibrary()
		end
		if Options.TabLayout then Options.TabLayout:SetValue(Window:GetTabLayout()) end
		if Options.TabSidebarWidth then Options.TabSidebarWidth:SetValue(Window:GetTabSidebarWidth()) end
		if Options.TabButtonStyle then Options.TabButtonStyle:SetValue(Window:GetTabButtonStyle()) end
		if Options.CornerRadius then Options.CornerRadius:SetValue(Library:GetCornerRadius().Offset) end
	end,
})
CompLeft:AddSlider("CornerRadius", {
	Text = "Corner radius",
	Default = Library:GetCornerRadius().Offset,
	Min = 0,
	Max = 24,
	Rounding = 0,
	Suffix = "px",
	Callback = function(Value)
		Library:SetCornerRadius(Value)
	end,
})

CompLeft:AddSegmented("DemoSegmented", {
	Text = "Segmented control",
	Values = { "Low", "Medium", "High" },
	Default = "Medium",
	Callback = function(Value)
		print("[cb] Segmented:", Value)
	end,
})

CompLeft:AddSegmented("DemoMultiSegmented", {
	Text = "Multi select",
	Values = { "A", "B", "C" },
	Default = { "A" },
	Multi = true,
})

CompLeft:AddRadio("DemoRadio", {
	Text = "Quality",
	Values = { "Performance", "Balanced", "Quality" },
	Default = "Balanced",
})

CompLeft:AddRangeSlider("DemoRange", {
	Text = "Range slider",
	Min = 0,
	Max = 100,
	Rounding = 0,
	Default = { 25, 75 },
	Suffix = "%",
})

CompLeft:AddProgress("DemoProgress", {
	Text = "Progress",
	Default = 40,
	Min = 0,
	Max = 100,
})

CompLeft:AddTextArea("DemoTextArea", {
	Text = "Notes",
	Placeholder = "Write something...",
	Default = "",
	Height = 60,
})

CompRight:AddKeyValue("DemoKeyValue", {
	Text = "Key values",
	Rows = {
		{ Label = "Player", Value = "Tester" },
		{ Label = "Status", Value = "Ready" },
	},
})

CompRight:AddTable("DemoTable", {
	Text = "Players",
	Columns = { "Name", "Score" },
	Rows = { { "Alice", 10 }, { "Bob", 20 } },
	MaxHeight = 100,
})

CompRight:AddBadge("DemoBadge", {
	Text = "Status",
	Badge = "New",
})

CompRight:AddImage("DemoImage", {
	Text = "Image",
	Image = "rbxasset://textures/ui/GuiImagePlaceholder.png",
	Height = 80,
	Caption = "Image component",
})

-- Reorderable dropdown: a collapsible options list. Click the header to expand or collapse it.
-- Each option has an up arrow and a down arrow. Arrows are disabled at the top and bottom of the list.
-- Options accept plain values or tables: { Value, Label, Icon, IconFallback, IconColor, Indicator, Badge, Tooltip }.
-- Label (or Text / Name) sets the shown text. Value is the value returned in the order list. The label is the value when Value is omitted.
-- Indicator accepts a Color3 (dot), a string (badge text) or a table: { Text, Icon, IconFallback, Color, BackgroundColor, TextColor, IconColor, CornerRadius, Size }.
-- Badge is a shortcut for Indicator = { Text = Badge }. IndicatorColor adds a dot when Indicator is not set.
-- Sections group options under section titles: Sections = { { Name = "First", Values = { ... } } } or Options entries like { Name = "First", Options = { ... } }.
-- Up and down moves stay inside each section. A section uses the same arrow rules as a flat list.
-- Info keys: Options (or Values), Sections, Text (or Title), Icon, IconFallback, IconColor, IconSize, Tooltip, Expanded (or DefaultExpanded / Open), Default (or Order) for the starting order, MaxVisibleOptions (default 8) or MaxHeight, BlankSize, Callback(Order, Component).
-- Component methods: GetOrder(), GetOptions(), GetSections(), SetOrder(Order), MoveUp(Value), MoveDown(Value), Move(Value, Delta), SetOptions(Options, Sections), SetSections(Sections).
-- Callback and order methods: OnReordered(Func) (alias OnChanged), GetValue(), SetValue(Order). Callback gets the current order list and the component.
-- Expand methods: Expand(Instant), Collapse(Instant), Toggle(), ToggleExpanded(Instant), SetExpanded(Bool, Instant), IsExpanded(), Open(Instant), Close(Instant).
-- Reorder, expand and collapse animations follow the skin, tokens and the component animation config (SetAnimation / GetAnimation).
-- Each instance keeps its own order, sections and expanded state.
CompRight:AddReorderableDropdown("DemoReorder", {
	Text = "Options",
	Icon = "list",
	IconFallback = "≡",
	Expanded = true,
	Options = {
		{ Value = "speed", Label = "Speed", Icon = "star", IconFallback = "★", Indicator = { Text = "High", BackgroundColor = Color3.fromRGB(255, 120, 120) } },
		{ Value = "range", Label = "Range", Indicator = Color3.fromRGB(120, 200, 255) },
		{ Value = "stealth", Label = "Stealth", Badge = "NEW" },
		{ Value = "team", Label = "Team only", Tooltip = "Only targets the enemy team", Indicator = { Icon = "users", IconFallback = "◍" } },
	},
	Callback = function(Order, Component)
		print("[cb] Reorderable order:", table.concat(Order, ", "))
	end,
})

Options.DemoReorder:OnReordered(function(Order)
	print("[cb] Reorderable changed:", table.concat(Order, ", "))
end)

CompRight:AddReorderableDropdown("DemoSectionedReorder", {
	Text = "Sections",
	Options = {
		{ Name = "Priority", Values = { "Aimbot", "Silent aim", "Triggerbot" } },
		{ Name = "Extras", Values = { "FOV circle", "Snapline", "Boxes" } },
	},
	MaxVisibleOptions = 6,
})

Options.DemoSectionedReorder:MoveUp("Snapline")
print("Current reorderable order:", table.concat(Options.DemoSectionedReorder:GetOrder(), ", "))

-- Movable and connectable sections (floating groupbox-style panels).
-- Drag a section by its title bar. Drag a connected section to move the whole group.
-- Drop a section near another one to snap and connect them automatically.
local SectionA = ComponentsTab:AddSection("Section A", {
	Position = UDim2.fromOffset(120, 140),
	Width = 220,
	Visible = false,
	Icon = "move",
	IconFallback = "⠿",
})
SectionA:AddLabel("Movable section")
SectionA:AddToggle("SectionAToggle", {
	Text = "Section toggle",
	Default = true,
})
SectionA:AddSlider("SectionASlider", {
	Text = "Section slider",
	Default = 50,
	Min = 0,
	Max = 100,
	Rounding = 0,
})

local SectionB = Library:CreateSection({
	Title = "Section B",
	Position = UDim2.fromOffset(430, 140),
	Width = 220,
	Visible = false,
	Icon = "settings",
	IconFallback = "⚙",
})
SectionB:AddSegmented("SectionBMode", {
	Text = "Mode",
	Values = { "One", "Two" },
	Default = "One",
})
SectionB:AddProgress("SectionBProgress", {
	Text = "Status",
	Default = 70,
})
SectionA:Connect(SectionB, { Snap = false })

local SectionsButton = CompLeft:AddButton({
	Text = "Show / hide sections",
	Func = function()
		if SectionA.Visible then
			SectionA:Hide()
			SectionB:Hide()
		else
			SectionA:Show()
			SectionB:Show()
		end
	end,
	Tooltip = "Toggles the floating sections",
})

CompLeft:AddButton({
	Text = "Connect / disconnect sections",
	Func = function()
		if SectionA:IsConnected(SectionB) then
			SectionA:Disconnect(SectionB)
			Library:Notify("Sections disconnected", 2)
		else
			SectionA:Connect(SectionB)
			Library:Notify("Sections connected", 2)
		end
	end,
})

local FloatingWindowDemo = Library:CreateFloatingWindow({
	Title = "Floating window",
	Position = UDim2.fromOffset(140, 170),
	Width = 240,
	Visible = false,
	Builder = function(Panel)
		Panel:AddLabel("Floating window content")
		Panel:AddToggle("FloatingDemoToggle", {
			Text = "Floating toggle",
			Default = false,
		})
		Panel:AddSegmented("FloatingDemoSeg", {
			Text = "Mode",
			Values = { "A", "B" },
			Default = "A",
		})
	end,
})

CompLeft:AddButton({
	Text = "Show / hide floating window",
	Func = function()
		FloatingWindowDemo:Toggle()
	end,
})

CompLeft:AddButton({
	Text = "Toggle outlines for every component",
	Tooltip = "Removes or restores borders and thick outline frames",
	Func = function()
		Library:SetOutlinesEnabled(not Library.Outlines)
		Library:Notify(Library.Outlines and "Outlines on" or "Outlines off", 2)
	end,
})

CompLeft:AddButton({
	Text = "Toggle floating window accent stripe",
	Tooltip = "Shows or hides the top accent stripe on the floating window",
	Func = function()
		FloatingWindowDemo:SetAccent(FloatingWindowDemo.AccentThickness == 0)
		Library:Notify(FloatingWindowDemo.AccentThickness > 0 and "Accent on" or "Accent off", 2)
	end,
})

local StyleDemoButton = CompLeft:AddButton({
	Text = "Style me with the component API",
	Tooltip = "Calls SetColor, SetCornerRadius and SetText on this button",
	Func = function()
		StyleDemoButton:SetColor(Color3.fromRGB(45, 45, 60))
		StyleDemoButton:SetCornerRadius(8)
		StyleDemoButton:SetText("Custom styled!")
	end,
})
-- Other methods you can call on any component handle, for example StyleDemoButton:
-- StyleDemoButton:SetVisible(false)
-- StyleDemoButton:SetEnabled(false)
-- StyleDemoButton:SetTextColor(Color3.fromRGB(255, 255, 255))
-- StyleDemoButton:SetTransparency(0.1)
-- StyleDemoButton:SetTheme({ BackgroundColor = Color3.fromRGB(30, 30, 40), TextColor = Color3.fromRGB(255, 255, 255), FontSize = 14 })
-- StyleDemoButton:OnHover(function(Component) end)
-- StyleDemoButton:OnLeave(function(Component) end)
-- StyleDemoButton:Destroy()

local StyleDemoSlider = CompLeft:AddSlider("StyleDemoSlider", {
	Text = "Custom accent slider",
	Default = 50,
	Min = 0,
	Max = 100,
	Rounding = 0,
})
-- Slider fill uses the accent target, so SetAccentColor changes the fill color.
StyleDemoSlider:SetAccentColor(Color3.fromRGB(255, 167, 217))
-- StyleDemoSlider:SetColor(Color3.fromRGB(28, 28, 36)) -- Changes the control background color.
-- StyleDemoSlider:SetText("New title") -- Changes the title label.
-- Info keys also work when creating the component:
-- CompLeft:AddSlider("OtherSlider", { Text = "Other", Default = 25, Min = 0, Max = 100, AccentColor = Color3.fromRGB(120, 200, 255), BackgroundColor = Color3.fromRGB(25, 25, 32), CornerRadius = 5 })

CompLeft:AddButton({
	Text = "Open modal",
	Func = function()
		Library:CreateModal({
			Title = "Confirm action",
			Text = "This modal dialog follows the library style and theme.",
			ConfirmText = "Confirm",
			CancelText = "Cancel",
			OnConfirm = function()
				Library:Notify("Confirmed!", 2)
			end,
			OnCancel = function()
				Library:Notify("Cancelled", 2)
			end,
			Builder = function(Modal)
				Modal:AddToggle("ModalDemoToggle", {
					Text = "Modal toggle",
					Default = true,
				})
				Modal:AddSlider("ModalDemoSlider", {
					Text = "Modal slider",
					Default = 50,
					Min = 0,
					Max = 100,
					Rounding = 0,
				})
			end,
		})
	end,
})

CompLeft:AddButton({
	Text = "Open context menu",
	Func = function()
		Library:CreateContextMenu({
			Title = "Actions",
			Position = UDim2.fromOffset(360, 240),
			Items = {
				{ Text = "Copy", Shortcut = "Ctrl+C", Icon = "copy", IconFallback = "⧉", Callback = function()
					Library:Notify("Copied", 2)
				end },
				{ Text = "Duplicate", Callback = function()
					Library:Notify("Duplicated", 2)
				end },
				{ Separator = true },
				{ Text = "Delete", Risk = true, Callback = function()
					Library:Notify("Deleted", 2)
				end },
			},
		})
	end,
})

-- Addons:
-- SaveManager (Allows you to have a configuration system)
-- ThemeManager (Allows you to have a menu theme system)

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)

-- Ignore keys that are used by ThemeManager.
-- (we dont want configs to save themes, do we?)
SaveManager:IgnoreThemeSettings()

-- Adds our MenuKeybind to the ignore list
-- (do you want each config to have a different menu key? probably not.)
SaveManager:SetIgnoreIndexes({ "MenuKeybind", "ControllerMenuKey" })

-- use case for doing it this way:
-- a script hub could have themes in a global folder
-- and game configs in a separate folder per game
ThemeManager:SetFolder("MyScriptHub")
SaveManager:SetFolder("MyScriptHub/specific-game")

-- Builds the theme and font menu on the left side
ThemeManager:ApplyToTab(SettingsTab)

-- Builds our config menu on the right side of our tab
SaveManager:BuildConfigSection(SettingsTab)

-- You can use the SaveManager:LoadAutoloadConfig() to load a config
-- which has been marked to be one that auto loads!
SaveManager:LoadAutoloadConfig()
