local ClickGUI = {}

ClickGUI.Library = nil
ClickGUI.Groupbox = nil

ClickGUI.Theme = {
	Name = 'ClickGUI',
	BackgroundColor = Color3.fromRGB(8, 9, 12),
	MainColor = Color3.fromRGB(14, 16, 20),
	AccentColor = Color3.fromRGB(96, 226, 150),
	OutlineColor = Color3.fromRGB(33, 37, 44),
	FontColor = Color3.fromRGB(242, 246, 242),
	RiskColor = Color3.fromRGB(255, 82, 92),
	PanelTransparency = 0.06,
	CornerRadius = UDim.new(0, 2),
	FontSize = 13,
	ScrollBarThickness = 6,
	TextOutlines = false,
}

local function ColorEquals(A, B)
	return math.abs(A.R - B.R) < 0.002
		and math.abs(A.G - B.G) < 0.002
		and math.abs(A.B - B.B) < 0.002
end

function ClickGUI:SetLibrary(Library)
	assert(Library and type(Library) == 'table', 'ClickGUI:SetLibrary needs the library table.')
	self.Library = Library
	self.Theme.AccentColor = Library.AccentColor or self.Theme.AccentColor
	self.Theme.MainColor = Library.MainColor or self.Theme.MainColor
	self.Theme.BackgroundColor = Library.BackgroundColor or self.Theme.BackgroundColor
	self.Theme.OutlineColor = Library.OutlineColor or self.Theme.OutlineColor
	self.Theme.FontColor = Library.FontColor or self.Theme.FontColor
	self.Theme.RiskColor = Library.RiskColor or self.Theme.RiskColor
	return self
end

function ClickGUI:SetTheme(Theme)
	assert(type(Theme) == 'table', 'ClickGUI:SetTheme needs a table.')
	for Key, Value in next, Theme do
		if self.Theme[Key] ~= nil then
			self.Theme[Key] = Value
		end
	end
	return self
end

function ClickGUI:GetTheme()
	return self.Theme
end

function ClickGUI:SetAccent(Color)
	if type(Color) == 'string' then
		local Success, Result = pcall(Color3.fromHex, Color)
		if not Success then
			return self
		end
		Color = Result
	end
	if typeof(Color) ~= 'Color3' then
		return self
	end
	self.Theme.AccentColor = Color
	if self.Library then
		self.Library.AccentColor = Color
		self.Library.AccentColorDark = self.Library:GetDarkerColor(Color)
		self.Library:UpdateColorsUsingRegistry()
	end
	return self
end

function ClickGUI:SetDensity(Density)
	local Compact = Density == 'Compact' or Density == true
	self.Theme.FontSize = Compact and 12 or 14
	self.Theme.ScrollBarThickness = Compact and 5 or 10
	if self.Library then
		self.Library:SetFontSize(self.Theme.FontSize)
		self.Library.ScrollBarThickness = self.Theme.ScrollBarThickness
		for _, Object in next, self.Library.ScreenGui:GetDescendants() do
			if Object:IsA('ScrollingFrame') then
				Object.ScrollBarThickness = self.Theme.ScrollBarThickness
			end
		end
	end
	return self
end

function ClickGUI:ApplyPanelStyle(OldBackground, OldMain)
	local Library = self.Library
	local Theme = self.Theme
	local PanelTransparency = math.clamp(tonumber(Theme.PanelTransparency) or 0, 0, 1)

	for _, Object in next, Library.ScreenGui:GetDescendants() do
		if Object:IsA('GuiObject') and Object.BackgroundTransparency <= 0.02 then
			local Color = Object.BackgroundColor3
			if ColorEquals(Color, OldBackground) then
				Object.BackgroundColor3 = Theme.BackgroundColor
				Object.BackgroundTransparency = PanelTransparency
			elseif ColorEquals(Color, OldMain) then
				Object.BackgroundColor3 = Theme.MainColor
				Object.BackgroundTransparency = math.min(PanelTransparency + 0.04, 1)
			end
		end
	end
end

function ClickGUI:ApplyCorners()
	local Radius = self.Theme.CornerRadius
	if typeof(Radius) ~= 'UDim' then
		Radius = UDim.new(0, 2)
	end

	for _, Object in next, self.Library.ScreenGui:GetDescendants() do
		if Object:IsA('UICorner') and Object.CornerRadius.Scale == 0 then
			Object.CornerRadius = Radius
		end
	end
end

function ClickGUI:ApplyTextStyle()
	local Theme = self.Theme
	if Theme.TextOutlines then
		return
	end

	for _, Object in next, self.Library.ScreenGui:GetDescendants() do
		if Object:IsA('TextLabel') or Object:IsA('TextBox') or Object:IsA('TextButton') then
			Object.TextStrokeTransparency = 1
			for _, Child in next, Object:GetChildren() do
				if Child:IsA('UIStroke') and Child.Name ~= 'ControllerFocus' then
					Child.Enabled = false
				end
			end
		end
	end
end

function ClickGUI:ApplyScrollBars()
	local Thickness = math.max(1, math.floor(tonumber(self.Theme.ScrollBarThickness) or 6))
	self.Library.ScrollBarThickness = Thickness

	for _, Object in next, self.Library.ScreenGui:GetDescendants() do
		if Object:IsA('ScrollingFrame') then
			Object.ScrollBarThickness = Thickness
		end
	end
end

function ClickGUI:Apply()
	assert(self.Library, 'ClickGUI:SetLibrary must be called before Apply.')
	local Library = self.Library
	local Theme = self.Theme
	local OldBackground = Library.BackgroundColor
	local OldMain = Library.MainColor

	self:ApplyPanelStyle(OldBackground, OldMain)

	Library.BackgroundColor = Theme.BackgroundColor
	Library.MainColor = Theme.MainColor
	Library.AccentColor = Theme.AccentColor
	Library.OutlineColor = Theme.OutlineColor
	Library.FontColor = Theme.FontColor
	Library.RiskColor = Theme.RiskColor
	Library.CornerRadius = Theme.CornerRadius
	Library.AccentColorDark = Library:GetDarkerColor(Theme.AccentColor)
	Library:UpdateColorsUsingRegistry()

	if Theme.FontSize then
		Library:SetFontSize(Theme.FontSize)
	end

	self:ApplyCorners()
	self:ApplyScrollBars()
	self:ApplyTextStyle()

	return self
end

function ClickGUI:ApplyToTab(Tab, Side)
	assert(self.Library, 'ClickGUI:SetLibrary must be called before ApplyToTab.')
	if self.Groupbox then
		return self.Groupbox
	end

	local Name = 'ClickGUI style'
	if Side == 'Right' then
		self.Groupbox = Tab:AddRightGroupbox(Name)
	else
		self.Groupbox = Tab:AddLeftGroupbox(Name)
	end

	self.Groupbox:AddLabel('Accent'):AddColorPicker('ClickGuiStyle_Accent', {
		Default = self.Theme.AccentColor,
		Callback = function(Color)
			self:SetAccent(Color)
		end,
	})
	self.Groupbox:AddButton({
		Text = 'apply ClickGUI style',
		Func = function()
			self:Apply()
		end,
	})
	self.Groupbox:AddButton({
		Text = 'compact density',
		Func = function()
			self:SetDensity('Compact')
		end,
	})

	return self.Groupbox
end

return ClickGUI
