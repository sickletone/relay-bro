local repo = "https://raw.githubusercontent.com/sickletone/relay-bro/main/"

-- This is the standalone ClickGUI-styled library. Load this instead of the root Library.lua.
local Library = loadstring(game:HttpGet(repo .. "ClickGui-Style/Library.lua"))()
local ClickGUI = loadstring(game:HttpGet(repo .. "ClickGui-Style/Theme.lua"))()

-- The style is built into this Library.lua. Theme.lua adds optional live controls.
ClickGUI:SetLibrary(Library)

-- Override any style value before Apply. Every field is optional.
ClickGUI:SetTheme({
	AccentColor = Color3.fromRGB(96, 226, 150),
	PanelTransparency = 0.08,
	CornerRadius = UDim.new(0, 2),
	FontSize = 13,
	TextOutlines = false,
})

-- Apply once before the window so new elements use the palette and corners.
ClickGUI:Apply()

local Window = Library:CreateWindow({
	Title = "ClickGUI style example",
	Center = true,
	AutoShow = true,
	TabPadding = 6,
	MenuFadeTime = 0.15,
})

local Main = Window:AddTab("Main")
local Settings = Window:AddTab("Settings")

local Features = Main:AddLeftGroupbox("Features")
Features:AddToggle("ExampleToggle", {
	Text = "Example feature",
	Default = true,
	Callback = function(Value)
		print("[cb] Example feature:", Value)
	end,
})
Features:AddSlider("ExampleSlider", {
	Text = "Example slider",
	Default = 50,
	Min = 0,
	Max = 100,
	Rounding = 0,
})
Features:AddButton({
	Text = "Example action",
	Func = function()
		Library:Notify("ClickGUI style example")
	end,
})

local Look = Main:AddRightGroupbox("Style")
Look:AddButton({
	Text = "apply style again",
	Func = function()
		ClickGUI:Apply()
	end,
})
Look:AddButton({
	Text = "set green accent",
	Func = function()
		ClickGUI:SetAccent(Color3.fromRGB(96, 226, 150))
	end,
})
Look:AddButton({
	Text = "toggle compact density",
	Func = function()
		ClickGUI:SetDensity("Compact")
	end,
})

-- Add live controls for the style. Remove this line for a clean settings tab.
ClickGUI:ApplyToTab(Settings)

-- Apply after the window exists so panels and corners get the full style.
ClickGUI:Apply()
