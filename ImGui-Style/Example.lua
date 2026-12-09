local repo = "https://raw.githubusercontent.com/sickletone/relay-bro/main/"

-- Load the standalone ImGui-styled library. Do not load the root Library.lua too.
local Library = loadstring(game:HttpGet(repo .. "ImGui-Style/Library.lua"))()
local ImGuiStyle = loadstring(game:HttpGet(repo .. "ImGui-Style/Style.lua"))()

ImGuiStyle:SetLibrary(Library)
ImGuiStyle:SetTheme({
	BackgroundColor = Color3.fromRGB(15, 17, 21),
	MainColor = Color3.fromRGB(23, 26, 32),
	AccentColor = Color3.fromRGB(91, 156, 255),
	OutlineColor = Color3.fromRGB(43, 48, 58),
	FontColor = Color3.fromRGB(238, 241, 246),
	PanelTransparency = 0.04,
	CornerRadius = UDim.new(0, 2),
	FontSize = 13,
	ScrollBarThickness = 6,
	TextOutlines = false,
})

local Window = Library:CreateWindow({
	Title = "ImGui style",
	Center = true,
	AutoShow = true,
	TabPadding = 4,
	MenuFadeTime = 0.12,
})

local Main = Window:AddTab("Main")
local Components = Window:AddTab("Components")
local Settings = Window:AddTab("Settings")

local Features = Main:AddLeftGroupbox("Features")
Features:AddToggle("ImGuiExampleToggle", {
	Text = "Example feature",
	Default = true,
})
Features:AddSlider("ImGuiExampleSlider", {
	Text = "Example slider",
	Default = 50,
	Min = 0,
	Max = 100,
	Rounding = 0,
})
Features:AddInput("ImGuiExampleInput", {
	Text = "Input",
	Default = "Modern, organized and minimal",
})
Features:AddButton({
	Text = "Show notification",
	Func = function()
		Library:Notify("ImGui style example")
	end,
})

Main:AddRightGroupbox("Information"):AddLabel(
	"A compact ImGui-inspired style for this library.\nFlat panels, small corners and quiet controls.",
	true
)

local Inputs = Components:AddLeftGroupbox("Inputs")
Inputs:AddDropdown("ImGuiExampleDropdown", {
	Text = "Dropdown",
	Values = { "One", "Two", "Three" },
	Default = 1,
})
Inputs:AddCurve("ImGuiExampleCurve", {
	Text = "Curve",
	Min = 0,
	Max = 100,
	Rounding = 0,
	Points = 7,
	Height = 120,
	Default = { 10, 18, 32, 48, 62, 78, 90 },
})

local Display = Components:AddRightGroupbox("Display")
Display:AddLabel("Color"):AddColorPicker("ImGuiExampleColor", {
	Default = Color3.fromRGB(91, 156, 255),
	Title = "Accent color",
})
Display:AddLabel("Keybind"):AddKeyPicker("ImGuiExampleKey", {
	Default = "F",
	Text = "Example keybind",
	Mode = "Toggle",
})

local Style = Settings:AddLeftGroupbox("Style")
Style:AddButton({
	Text = "Apply ImGui style",
	Func = function()
		ImGuiStyle:Apply()
	end,
})
Style:AddButton({
	Text = "Compact density",
	Func = function()
		ImGuiStyle:SetDensity("Compact")
	end,
})
Style:AddButton({
	Text = "Normal density",
	Func = function()
		ImGuiStyle:SetDensity("Normal")
	end,
})

ImGuiStyle:ApplyToTab(Settings)
ImGuiStyle:Apply()
