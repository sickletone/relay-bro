local repo = "https://raw.githubusercontent.com/sickletone/relay-bro/main/"
local ImGui = loadstring(game:HttpGet(repo .. "ImGui-Style/ImGui.lua"))()

local Window = ImGui:CreateWindow({
	Title = "ImGui fork",
	Size = UDim2.fromOffset(420, 420),
	Position = UDim2.fromOffset(80, 80),
})
Window:Center()

local Demos = Window:CreateTab({ Name = "Demos" })
local ConsoleTab = Window:CreateTab({ Name = "Console" })
Window:ShowTab(Demos)

local TableSection = Demos:CollapsingHeader({ Title = "Table", Open = true })
local Table = TableSection:Table({
	RowBackground = true,
	Border = true,
	RowsFill = false,
	Size = UDim2.fromScale(1, 0),
})

for RowIndex = 1, 3 do
	local Row = Table:CreateRow()
	for ColumnIndex = 1, 3 do
		Row:CreateColumn():Label({ Text = `Row {RowIndex} / Column {ColumnIndex}` })
	end
end

local Inputs = Demos:CollapsingHeader({ Title = "Inputs" })
Inputs:InputText({ Label = "Name", PlaceHolder = "Type here" })
Inputs:Checkbox({ Label = "Enabled", Value = true })
Inputs:RadioButton({ Label = "Option", Value = true })

local Choices = Demos:CollapsingHeader({ Title = "Choices" })
Choices:Combo({
	Label = "Vehicle",
	Selected = "Car",
	Items = { "Car", "Bus", "Train", "Plane" },
	Callback = print,
})

local SliderSection = Demos:CollapsingHeader({ Title = "Sliders" })
SliderSection:Slider({
	Label = "Value",
	Value = 8,
	MinValue = 1,
	MaxValue = 32,
	Callback = print,
})
SliderSection:ProgressSlider({
	Label = "Progress",
	Value = 8,
	MinValue = 1,
	MaxValue = 32,
})

SliderSection:ProgressBar({
	Label = "Loading",
	Percentage = 45,
})

local Keybinds = Demos:CollapsingHeader({ Title = "Keybinds" })
local Toggle = Keybinds:Checkbox({ Label = "Feature", Value = true })
Keybinds:Keybind({
	Label = "Toggle feature",
	Value = Enum.KeyCode.Q,
	Callback = function()
		Toggle:Toggle()
	end,
})
Keybinds:Keybind({
	Label = "Toggle window",
	Value = Enum.KeyCode.RightShift,
	Callback = function()
		Window:SetVisible(not Window.Visible)
	end,
})

local ModalSection = Demos:CollapsingHeader({ Title = "Modal" })
ModalSection:Button({
	Text = "Open modal",
	Callback = function()
		local Modal = ImGui:CreateModal({ Title = "ImGui fork", AutoSize = "Y" })
		Modal:Label({
			Text = "Modern, organized and minimal.\nThe same ImGui API, with flat panels and quiet borders.",
			TextWrapped = true,
		})
		Modal:Separator()
		Modal:Button({
			Text = "Close",
			Callback = Modal.Close,
		})
	end,
})

local Console = ConsoleTab:Console({
	Text = "Fork log",
	ReadOnly = true,
	Fill = true,
	Enabled = true,
	AutoScroll = true,
	MaxLines = 50,
})

local ConsoleRow = ConsoleTab:Row()
ConsoleRow:Button({ Text = "Clear", Callback = Console.Clear })
ConsoleRow:Button({
	Text = "Add line",
	Callback = function()
		Console:AppendText(`[{DateTime.now():FormatLocalTime("h:mm:ss A", "en-us")}] ImGui fork`)
	end,
})
ConsoleRow:Fill()

local Watermark = ImGui:CreateWindow({
	Position = UDim2.fromOffset(10, 10),
	AutoSize = "XY",
	TabsBar = false,
	NoSelectEffect = true,
	NoResize = true,
	NoDrag = true,
	NoTitleBar = true,
	CornerRadius = UDim.new(0, 2),
	Border = true,
	BorderThickness = 1,
	BackgroundTransparency = 0.15,
}):CreateTab({ Visible = true })

local Stats = Watermark:Row({ Spacing = 10 })
Stats:Label({ Text = "ImGui fork", TextColor3 = Color3.fromRGB(91, 156, 255) })
local FPS = Stats:Label()
local Time = Watermark:Label()

local Frames, Elapsed = 0, 0
game:GetService("RunService").Heartbeat:Connect(function(DeltaTime)
	Frames += 1
	Elapsed += DeltaTime
	if Elapsed >= 0.25 then
		FPS.Text = `FPS: {math.round(Frames / Elapsed)}`
		Time.Text = DateTime.now():FormatLocalTime("dddd h:mm:ss A", "en-us")
		Frames, Elapsed = 0, 0
	end
end)
