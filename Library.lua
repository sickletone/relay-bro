local InputService = game:GetService('UserInputService');
local TextService = game:GetService('TextService');
local CoreGui = game:GetService('CoreGui');
local Teams = game:GetService('Teams');
local Players = game:GetService('Players');
local RunService = game:GetService('RunService')
local TweenService = game:GetService('TweenService');
local Lighting = game:GetService('Lighting');
local SoundService = game:GetService('SoundService');
local RenderStepped = RunService.RenderStepped;
local LocalPlayer = Players.LocalPlayer;
local Mouse = LocalPlayer:GetMouse();

local ProtectGui = protectgui or (syn and syn.protect_gui) or (function() end);

local ScreenGui = Instance.new('ScreenGui');
ProtectGui(ScreenGui);
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global;
ScreenGui.Parent = CoreGui;

local Toggles = {};
local Options = {};

getgenv().Toggles = Toggles;
getgenv().Options = Options;

local function CountGuiChildren(Object)
    local Count = 0
    for _, Child in next, Object:GetChildren() do
        if Child:IsA('GuiObject') then
            Count = Count + 1
        end
    end
    return Count
end

local Library = {
    Registry = {};
    RegistryMap = {};

    HudRegistry = {};

    FontColor = Color3.fromRGB(255, 255, 255);
    MainColor = Color3.fromRGB(28, 28, 28);
    BackgroundColor = Color3.fromRGB(20, 20, 20);
    AccentColor = Color3.fromRGB(255, 167, 217);
    OutlineColor = Color3.fromRGB(50, 50, 50);
    RiskColor = Color3.fromRGB(255, 50, 50),

    Black = Color3.new(0, 0, 0);

    Font = (function()
        local Success, Font = pcall(function() return Enum.Font.GothamBold end)
        if Success and Font then return Font end
        return Enum.Font.Gotham
    end)(),
    FontName = 'GothamBold',
    FontSize = 14,

    Outlines = true;
    PanelAccent = false;

    CornerRadius = UDim.new(0, 3),
    ScrollBarThickness = 4,
    DropdownScrollBarThickness = 14,
    TabScrollBarThickness = 3,
    SubTabScrollBarThickness = 2,
    TabBoxScrollBarThickness = 3,

    IsMobile = InputService.TouchEnabled,
    IsTouchDevice = InputService.TouchEnabled and not InputService.MouseEnabled,
    MobileConfig = {
        Locked = false;
        Width = 88;
        Height = 30;
        Transparency = 0;
        Invisible = false;
        ClickMode = 'Once';
        HoldTime = 0.5;
        Positions = {};
    };

    SilentLoad = false;
    AutoLoad = false;
    AutoLoadSource = '';
    NotificationsSuppressed = false;
    TextOutlines = false;
    Locked = false;

    Focusables = {},
    TabButtonList = {},
    Controller = {
        Enabled = true;
        Focused = nil;
        Picking = false;
        NavCooldown = 0;
    },
    ControllerMenuKey = 'ButtonStart',

    OpenedFrames = {};
    Popups = {};
    Warnings = {};
    DependencyBoxes = {};
    CustomGuis = {};
    Themes = {};
    Theme = nil;
    ThemeGradients = {};
    ThemeGradientObjects = {};
    Skins = {};
    ActiveSkin = 'Default';
    ActiveSkinConfig = nil;
    SkinColors = {};
    SkinRoles = nil;
    SkinDefaults = nil;
    KnownSkinKeys = nil;
    WarnUnknownSkinKeys = true;
    WarnedSkinKeys = {};
    Tokens = {};
    StyleHooks = {};
    ComponentHandles = {};
    WindowDefaults = {
        TabLayout = 'Left';
        TabSidebarWidth = 110;
        TabPadding = 0;
        TabButtonStyle = 'Default';
    };
    TabButtonStyle = 'Default';
    TabHoverColor = nil;
    TabActiveColor = nil;
    SidebarActiveColor = nil;
    WindowColor = nil;
    TabBarColor = nil;
    GroupboxColor = nil;
    PanelColor = nil;
    TabButtonColor = nil;
    PickerBlockers = {};
    Windows = {};
    Components = {};
    Sections = {};
    Modals = {};
    PanelGuis = {};
    Labels = {};
    NextPanelOrder = 10;

    Signals = {};
    ScreenGui = ScreenGui;

    Toggled = false;
    WireframeDrag = true;
    UseBlur = false;
    BlurSize = 15;
    ShowCustomCursor = true;

    KeybindMode = 'All';

    NotificationSoundEnabled = true;
    NotificationSoundId = 'rbxassetid://131390520971848';
    NotificationSoundVolume = 0.25;
    Sounds = {};
    Timers = {};
    UnloadCallbacks = {};
    WindowSize = nil;

    NotifyConfig = {
        Enabled = true;
        Alignment = 'Left';
        Vertical = 'Top';
        BarSide   = 'Left';
        PositionX = 0;
        PositionY = 40;
        MinWidth = 120;
        MaxWidth = 420;
        Transparency = 0;
    };

    Icons = {
        Provider = 'lucide';
        Source = 'https://molto.pages.dev/source.lua';
        AutoLoad = true;
        Module = nil;
        Loaded = false;
    };
};

Library.KeyPickerList = {};

Library.BlurEffect = Instance.new("BlurEffect")
Library.BlurEffect.Name = "LinoriaBlur"
Library.BlurEffect.Size = 0
Library.BlurEffect.Enabled = false
pcall(function() Library.BlurEffect.Parent = Lighting end)

Library.PopupGui = Instance.new('ScreenGui')
Library.PopupGui.Name = 'LinoriaPopups'
Library.PopupGui.DisplayOrder = 2000
Library.PopupGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
ProtectGui(Library.PopupGui)
Library.PopupGui.Parent = CoreGui

Library.ConnectGui = Instance.new('ScreenGui')
Library.ConnectGui.Name = 'LinoriaConnections'
Library.ConnectGui.DisplayOrder = 5
Library.ConnectGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
ProtectGui(Library.ConnectGui)
Library.ConnectGui.Parent = CoreGui

function Library:GetStyleRoots()
    local Roots = {}
    for _, Root in next, { Library.ScreenGui, Library.PopupGui, Library.MobileGui, Library.ConnectGui } do
        if Root and Root.Parent then
            table.insert(Roots, Root)
        end
    end
    for _, PanelGui in next, Library.PanelGuis or {} do
        if PanelGui and PanelGui.Parent then
            table.insert(Roots, PanelGui)
        end
    end
    return Roots
end

function Library:UpdateBlur()
    if Library.Unloaded or not Library.BlurEffect then
        return
    end

    if Library.UseBlur then
        if Library.Toggled then
            Library.BlurEffect.Enabled = true
            TweenService:Create(Library.BlurEffect, TweenInfo.new(0.2, Enum.EasingStyle.Linear), {Size = Library.BlurSize}):Play()
        end
    else
        local tween = TweenService:Create(Library.BlurEffect, TweenInfo.new(0.2, Enum.EasingStyle.Linear), {Size = 0})
        tween:Play()
    
        task.delay(0.2, function()
            if Library.Unloaded or not Library.BlurEffect then
                return
            end
            if not Library.UseBlur then
                Library.BlurEffect.Enabled = false
            end
        end)
    end
end

function Library:SetFontSize(Size)
    Library.FontSize = Size
    local function ApplyFontSize(Root)
        for _, descendant in pairs(Root:GetDescendants()) do
            if descendant:IsA("TextLabel") or descendant:IsA("TextBox") or descendant:IsA("TextButton") then
                local offset = descendant:GetAttribute("FontSizeOffset")
                if offset then
                    descendant.TextSize = Size + offset
                end
            end
        end
    end
    for _, Root in next, Library:GetStyleRoots() do
        ApplyFontSize(Root)
    end

    for _, Entry in next, Library.TabButtonList do
        if Entry.Button and Entry.Button.Parent then
            if Entry.Tab and Entry.Tab.ResizeButton then
                Entry.Tab.ResizeButton()
            else
                local Width = Library:GetTextBounds(Entry.Name, Library.Font, Size + 2)
                Entry.Button.Size = UDim2.new(0, Width + 8 + 4, 1, 0)
            end
        end
    end
end

local function ResolveFont(Font)
    if typeof(Font) == 'EnumItem' then
        return Font
    end

    if type(Font) == 'string' then
        local Success, Resolved = pcall(function() return Enum.Font[Font] end)
        if Success and Resolved then
            return Resolved
        end
    end

    return Enum.Font.Gotham
end

function Library:AddCorner(Object, Radius)
    if not Object or not Object:IsA('GuiObject') then
        return
    end
    if Object:FindFirstChildOfClass('UICorner') then
        return
    end

    local Width, Height = Object.Size.X.Offset, Object.Size.Y.Offset
    if (Width > 0 and Width <= 3) or (Height > 0 and Height <= 3) then
        return
    end

    local Corner = Instance.new('UICorner')
    Corner.CornerRadius = Radius or Library.CornerRadius or UDim.new(0, 3)
    Corner.Parent = Object
end

function Library:SetCorner(Object, Radius)
    if not Object or not Object:IsA('GuiObject') then
        return
    end

    local NewRadius = Radius
    if typeof(NewRadius) ~= 'UDim' then
        if tonumber(NewRadius) then
            NewRadius = UDim.new(0, tonumber(NewRadius))
        else
            NewRadius = Library.CornerRadius or UDim.new(0, 3)
        end
    end

    local Corner = Object:FindFirstChildOfClass('UICorner')
    if not Corner then
        Corner = Instance.new('UICorner')
        Corner.Parent = Object
    end
    Corner.CornerRadius = NewRadius
    if NewRadius == (Library.CornerRadius or UDim.new(0, 3)) then
        Object:SetAttribute('LibraryCorner', nil)
    else
        Object:SetAttribute('LibraryCorner', NewRadius)
    end
    return Corner
end

function Library:RefreshTabButtons()
    for _, Window in next, Library.Windows or {} do
        for _, Tab in next, Window.Tabs or {} do
            if Tab.ResizeButton then
                Tab.ResizeButton()
            end
        end
    end
end

function Library:SetCornerRadius(Radius)
    if typeof(Radius) == 'UDim' then
        Library.CornerRadius = Radius
    elseif tonumber(Radius) then
        Library.CornerRadius = UDim.new(0, tonumber(Radius))
    else
        return Library
    end
    Library:UpdateCorners()
    if Library.RefreshGroupboxJoins then
        Library:RefreshGroupboxJoins()
    end
    Library:RefreshTabButtons()
    return Library
end

function Library:GetCornerRadius()
    return Library.CornerRadius
end

function Library:SetFont(Font)
    local NewFont = ResolveFont(Font)
    Library.Font = NewFont
    Library.FontName = NewFont.Name

    for _, Root in next, Library:GetStyleRoots() do
        for _, Descendant in next, Root:GetDescendants() do
            if Descendant:IsA('TextLabel') or Descendant:IsA('TextBox') or Descendant:IsA('TextButton') then
                if not Descendant:GetAttribute('LibraryIcon') then
                    Descendant.Font = NewFont
                end
            end
        end
    end

    for _, Entry in next, Library.TabButtonList do
        if Entry.Button and Entry.Button.Parent then
            if Entry.Tab and Entry.Tab.ResizeButton then
                Entry.Tab.ResizeButton()
            else
                local Width = Library:GetTextBounds(Entry.Name, NewFont, Library.FontSize + 2)
                Entry.Button.Size = UDim2.new(0, Width + 8 + 4, 1, 0)
            end
        end
    end

    if Library.Watermark and Library.WatermarkText and Library.WatermarkText.Text ~= '' then
        if Library.FitWatermark then
            Library:FitWatermark()
        else
            local Text = Library.WatermarkText.Text
            local X, Y = Library:GetTextBounds(Text, NewFont, Library.FontSize)
            Library.Watermark.Size = UDim2.new(0, X + 15, 0, (Y * 1.5) + 3)
        end
    end

    if Library.RefreshKeybinds then
        Library:RefreshKeybinds()
    end
end

function Library:UpdateCorners()
    for _, Root in next, Library:GetStyleRoots() do
        for _, Descendant in next, Root:GetDescendants() do
            local Corner = Descendant:FindFirstChildOfClass('UICorner')
            local OverlayPanel = Descendant:GetAttribute('OverlayPanelCorner') and not Descendant:GetAttribute('LibraryShapeCorner')
            if Corner and (not Descendant:GetAttribute('OverlayCorner') or OverlayPanel) then
                if Descendant:GetAttribute('NoCorner') then
                    Corner.CornerRadius = UDim.new(0, 0)
                else
                    local Fixed = Descendant:GetAttribute('LibraryCorner')
                    Corner.CornerRadius = typeof(Fixed) == 'UDim' and Fixed or (Library.CornerRadius or UDim.new(0, 3))
                end
            end
        end
    end
end

function Library:UpdateScrollBars()
    for _, Root in next, Library:GetStyleRoots() do
        for _, Descendant in next, Root:GetDescendants() do
            if Descendant:IsA('ScrollingFrame') then
                if Descendant:GetAttribute('DropdownScroll') then
                    Descendant.ScrollBarThickness = Library.DropdownScrollBarThickness
                elseif Descendant:GetAttribute('TabScroll') then
                    Descendant.ScrollBarThickness = Library.TabScrollBarThickness
                elseif Descendant:GetAttribute('SubTabScroll') then
                    Descendant.ScrollBarThickness = Library.SubTabScrollBarThickness
                elseif Descendant:GetAttribute('TabBoxScroll') then
                    Descendant.ScrollBarThickness = Library.TabBoxScrollBarThickness
                else
                    Descendant.ScrollBarThickness = Library.ScrollBarThickness
                end
            end
        end
    end
end

function Library:MarkOutlinePair(Outer, Inner)
    if not Outer or not Inner then
        return
    end
    Outer:SetAttribute('LibraryOutlineFrame', true)
    Inner:SetAttribute('LibraryOutlineInset', true)
    Inner:SetAttribute('LibraryOutlinePosition', Inner.Position)
    Inner:SetAttribute('LibraryOutlineSize', Inner.Size)
    if Library.Outlines == false then
        Outer.BackgroundTransparency = 1
        Inner.Position = UDim2.fromOffset(0, 0)
        Inner.Size = UDim2.new(1, 0, 1, 0)
    end
end

function Library:UpdateOutlines()
    local Show = Library.Outlines ~= false
    for _, Root in next, Library:GetStyleRoots() do
        for _, Descendant in next, Root:GetDescendants() do
            if Descendant:IsA('GuiObject') then
                if not Show then
                    if Descendant.BorderSizePixel > 0 then
                        Descendant:SetAttribute('LibraryBorderSize', Descendant.BorderSizePixel)
                        Descendant.BorderSizePixel = 0
                    end
                else
                    local Stored = Descendant:GetAttribute('LibraryBorderSize')
                    if Stored then
                        if Descendant:GetAttribute('LibraryTabNoBorder') then
                            Descendant.BorderSizePixel = 0
                        else
                            Descendant.BorderSizePixel = Stored
                        end
                        Descendant:SetAttribute('LibraryBorderSize', nil)
                    end
                end
                if Descendant:GetAttribute('LibraryOutlineFrame') then
                    Descendant.BackgroundTransparency = Show and 0 or 1
                end
                if Descendant:GetAttribute('LibraryOutlineInset') then
                    local Pos = Descendant:GetAttribute('LibraryOutlinePosition')
                    local Size = Descendant:GetAttribute('LibraryOutlineSize')
                    if Show and typeof(Pos) == 'UDim2' and typeof(Size) == 'UDim2' then
                        Descendant.Position = Pos
                        Descendant.Size = Size
                    elseif not Show then
                        Descendant.Position = UDim2.fromOffset(0, 0)
                        Descendant.Size = UDim2.new(1, 0, 1, 0)
                    end
                end
            end
        end
    end
end

function Library:SetOutlinesEnabled(Enabled)
    Library.Outlines = Enabled ~= false
    Library:UpdateOutlines()
end

function Library:BeginConfigLoad()
    Library.LoadingConfig = true
end

function Library:EndConfigLoad()
    Library.LoadingConfig = nil
    Library:UpdateScrollBars()
    Library:UpdateDependencyBoxes()
end

local RoleColorAliases = {
    WindowColor = 'MainColor';
    TabBarColor = 'BackgroundColor';
    GroupboxColor = 'BackgroundColor';
    PanelColor = 'BackgroundColor';
    TabButtonColor = 'BackgroundColor';
}

local RoleColorKeys = { 'WindowColor', 'TabBarColor', 'SidebarColor', 'SidebarDividerColor', 'GroupboxColor', 'PanelColor', 'TabButtonColor', 'TabHoverColor', 'TabActiveColor', 'SidebarActiveColor' }

RoleColorAliases.SidebarColor = 'BackgroundColor'
RoleColorAliases.SidebarDividerColor = 'OutlineColor'

local function GetRoleColor(Role)
    local Alias = RoleColorAliases[Role]
    if Alias and not (Library.SkinColors and Library.SkinColors[Role]) then
        return Library[Alias]
    end
    return Library[Role] or (Alias and Library[Alias]) or Library.BackgroundColor
end

function Library:GetTabHoverColor()
    return Library.TabHoverColor or Library.BackgroundColor:Lerp(Library.MainColor, 0.55)
end

function Library:GetSidebarActiveColor()
    return Library.SidebarActiveColor or Library.TabActiveColor or Library.AccentColor:Lerp(Library.BackgroundColor, 0.62)
end

function Library:GetTabActiveColor(Sidebar)
    if Sidebar then
        return Library:GetSidebarActiveColor()
    end
    return Library.TabActiveColor or Library.MainColor
end

local function NormalizeIconKey(Key)
    return tostring(Key or ''):gsub('[%s_%-]', ''):lower()
end

local function ResolveSkinColor(Value, Default)
    if type(Value) == 'function' then
        Value = Value()
    end
    if type(Value) == 'string' then
        Value = Library[Value]
    end
    if typeof(Value) == 'Color3' then
        return Value
    end
    return Default
end

local function WarnLibrary(Message)
    if type(warn) == 'function' then
        pcall(warn, '[Library] ' .. tostring(Message))
    end
end

function Library:GetSkinOption(Key, Default)
    local Skin = Library.ActiveSkinConfig
    if type(Skin) == 'table' and Skin[Key] ~= nil then
        return Skin[Key]
    end
    if type(Library.SkinDefaults) == 'table' and Library.SkinDefaults[Key] ~= nil then
        return Library.SkinDefaults[Key]
    end
    return Default
end

local TokenNumberLimits = {
    Padding = { 0, 32 };
    Gap = { 0, 32 };
    ControlHeight = { 8, 64 };
    TitleSize = { 6, 32 };
}

function Library:ResolveEasingStyle(Style)
    if typeof(Style) == 'EnumItem' then
        return Style
    end
    if type(Style) == 'table' and type(Style.Name) == 'string' then
        return Style
    end
    if type(Style) == 'string' then
        local Success, Resolved = pcall(function() return Enum.EasingStyle[Style] end)
        if Success and Resolved then
            return Resolved
        end
    end
    return nil
end

function Library:GetToken(Name, Default)
    local Tokens = Library.Tokens
    if type(Tokens) == 'table' and Tokens[Name] ~= nil then
        return Tokens[Name]
    end
    return Default
end

function Library:GetTokens()
    local Copy = {}
    for Key, Value in next, Library.Tokens or {} do
        Copy[Key] = Value
    end
    return Copy
end

function Library:MergeTokens(Config)
    if type(Config) ~= 'table' then
        return false
    end
    Library.Tokens = Library.Tokens or {}
    local Changed = false
    for Key, Value in next, Config do
        if TokenNumberLimits[Key] then
            if Value == false or Value == nil then
                if Library.Tokens[Key] ~= nil then
                    Library.Tokens[Key] = nil
                    Changed = true
                end
            else
                local Number = tonumber(Value)
                if Number then
                    local Limit = TokenNumberLimits[Key]
                    Number = math.clamp(Number, Limit[1], Limit[2])
                    if Library.Tokens[Key] ~= Number then
                        Library.Tokens[Key] = Number
                        Changed = true
                    end
                end
            end
        elseif Key == 'AnimationStyle' then
            if Value == false or Value == nil then
                if Library.Tokens.AnimationStyle ~= nil then
                    Library.Tokens.AnimationStyle = nil
                    Changed = true
                end
            else
                local Style = Library:ResolveEasingStyle(Value)
                if Style and Library.Tokens.AnimationStyle ~= Style then
                    Library.Tokens.AnimationStyle = Style
                    Changed = true
                end
            end
        end
    end
    return Changed
end

function Library:SetTokens(Config)
    local Changed = Library:MergeTokens(Config)
    if Changed and not Library.ApplyingSkin and Library.ApplyTokenStyles then
        Library:ApplyTokenStyles()
    end
    return Library
end

function Library:ResetTokens()
    local HadTokens = next(Library.Tokens or {}) ~= nil
    Library.Tokens = {}
    if HadTokens and not Library.ApplyingSkin and Library.ApplyTokenStyles then
        Library:ApplyTokenStyles()
    end
    return Library
end

function Library:AnimationsEnabled(Owner)
    if type(Owner) == 'table' and type(Owner.AnimationConfig) == 'table' and type(Owner.AnimationConfig.Enabled) == 'boolean' then
        return Owner.AnimationConfig.Enabled
    end
    return Library:GetSkinOption('Animations', false) == true
end

function Library:GetAnimationSpeed(Owner)
    if type(Owner) == 'table' and type(Owner.AnimationConfig) == 'table' then
        local Speed = tonumber(Owner.AnimationConfig.Speed)
        if Speed and Speed > 0 then
            return Speed
        end
    end
    local Speed = tonumber(Library:GetSkinOption('AnimationSpeed', 1)) or 1
    if Speed <= 0 then
        Speed = 1
    end
    return Speed
end

function Library:GetAnimationDuration(Base, Owner)
    return math.max((tonumber(Base) or 0.2) / Library:GetAnimationSpeed(Owner), 0.01)
end

function Library:GetAnimationStyle(Owner, Default)
    local Style = nil
    if type(Owner) == 'table' and type(Owner.AnimationConfig) == 'table' then
        Style = Owner.AnimationConfig.Style
    end
    if Style == nil then
        Style = Library:GetToken('AnimationStyle') or Library:GetSkinOption('AnimationStyle')
    end
    return Library:ResolveEasingStyle(Style) or Default or Enum.EasingStyle.Quint
end

function Library:Tween(Object, Duration, Properties, Style, Direction)
    if not Object then
        return nil
    end
    local Info = TweenInfo.new(
        tonumber(Duration) or 0.2,
        Style or Library:GetAnimationStyle(),
        Direction or Enum.EasingDirection.Out
    )
    local Tween = TweenService:Create(Object, Info, Properties)
    if Tween then
        pcall(function() Tween:Play() end)
    end
    return Tween
end

function Library:GetSkinIcon(MapKey, Name)
    local Map = Library:GetSkinOption(MapKey)
    if type(Map) ~= 'table' or Name == nil then
        return nil, nil
    end
    local Entry = Map[Name]
    if Entry == nil then
        local Target = NormalizeIconKey(Name)
        for Key, Value in next, Map do
            if Key ~= '__default' and NormalizeIconKey(Key) == Target then
                Entry = Value
                break
            end
        end
    end
    if Entry == nil then
        Entry = Map['__default']
    end
    if type(Entry) == 'string' then
        return Entry, nil
    elseif type(Entry) == 'table' then
        return Entry[1] or Entry.Icon, Entry[2] or Entry.Fallback
    end
    return nil, nil
end

function Library:GetSidebarSection(Name)
    local Sections = Library:GetSkinOption('SidebarSections')
    if type(Sections) ~= 'table' or Name == nil then
        return nil
    end
    local Target = NormalizeIconKey(Name)
    for SectionName, Names in next, Sections do
        if type(Names) == 'table' then
            for _, TabName in next, Names do
                if TabName == Name or NormalizeIconKey(TabName) == Target then
                    return SectionName
                end
            end
        end
    end
    return nil
end

local function GetGroupboxDividerColor()
    return Library.FontColor:Lerp(Library.BackgroundColor, 0.86)
end

function Library:ApplyGroupboxStyle(Groupbox)
    if type(Groupbox) ~= 'table' then
        return
    end
    local Accent = Library:GetSkinOption('GroupboxAccent', 'Top') or 'Top'
    local Uppercase = Library:GetSkinOption('GroupboxUppercase', false) == true
    local Padding = tonumber(Library:GetToken('Padding')) or tonumber(Library:GetSkinOption('GroupboxPadding', 4)) or 4
    Padding = math.clamp(Padding, 0, 24)
    local TitleSize = tonumber(Library:GetToken('TitleSize')) or tonumber(Library:GetSkinOption('GroupboxTitleSize')) or Library.FontSize
    local HeaderHeight = 20
    if Accent == 'Divider' then
        HeaderHeight = 26
    elseif Accent == 'Header' or Accent == 'AccentFade' then
        HeaderHeight = 24
    end
    Groupbox.HeaderHeight = HeaderHeight
    Groupbox.GroupboxAccent = Accent
    Groupbox.GroupboxPadding = Padding
    Groupbox.Uppercase = Uppercase
    local Highlight = Groupbox.Highlight
    if Highlight then
        local Data = Library.RegistryMap[Highlight]
        local Gradient = Highlight:FindFirstChild('AccentFadeGradient')
        if Gradient then
            Gradient:Destroy()
        end
        if Accent == 'Top' then
            Highlight.Visible = true
            Highlight.Position = UDim2.new(0, 0, 0, 0)
            Highlight.Size = UDim2.new(1, 0, 0, 2)
            Highlight.BackgroundColor3 = Library.AccentColor
            if Data then Data.Properties.BackgroundColor3 = 'AccentColor' end
        elseif Accent == 'Header' then
            Highlight.Visible = true
            Highlight.Position = UDim2.new(0, 0, 0, 21)
            Highlight.Size = UDim2.new(1, 0, 0, 1)
            Highlight.BackgroundColor3 = Library.AccentColor
            if Data then Data.Properties.BackgroundColor3 = 'AccentColor' end
        elseif Accent == 'Divider' then
            Highlight.Visible = true
            Highlight.Position = UDim2.new(0, 0, 0, 25)
            Highlight.Size = UDim2.new(1, 0, 0, 1)
            Highlight.BackgroundColor3 = GetGroupboxDividerColor()
            if Data then Data.Properties.BackgroundColor3 = GetGroupboxDividerColor end
        elseif Accent == 'AccentFade' then
            Highlight.Visible = true
            Highlight.Position = UDim2.new(0, 0, 0, 21)
            Highlight.Size = UDim2.new(1, 0, 0, 1)
            Highlight.BackgroundColor3 = Color3.new(1, 1, 1)
            if Data then
                Data.Properties.BackgroundColor3 = function()
                    return Color3.new(1, 1, 1)
                end
            end
            Library:Create('UIGradient', {
                Name = 'AccentFadeGradient';
                Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Library.AccentColor);
                    ColorSequenceKeypoint.new(0.12, Library.AccentColor);
                    ColorSequenceKeypoint.new(0.55, GetGroupboxDividerColor());
                    ColorSequenceKeypoint.new(1, GetGroupboxDividerColor());
                });
                Rotation = 0;
                Parent = Highlight;
            })
        else
            Highlight.Visible = false
            Highlight.BackgroundColor3 = Library.AccentColor
            if Data then Data.Properties.BackgroundColor3 = 'AccentColor' end
        end
    end
    local IconOffset = 0
    if Groupbox.IconObject then
        IconOffset = 19
        Groupbox.IconObject.Position = UDim2.new(0, Padding, 0, math.floor(HeaderHeight / 2))
        local IconColorOpt = Library:GetSkinOption('GroupboxIconColor')
        if IconColorOpt ~= nil then
            local IconData = Library.RegistryMap[Groupbox.IconObject]
            if IconData then
                IconData.Properties.TextColor3 = function()
                    return ResolveSkinColor(Library:GetSkinOption('GroupboxIconColor'), Library.FontColor)
                end
            end
            Groupbox.IconObject.TextColor3 = ResolveSkinColor(IconColorOpt, Library.FontColor)
        end
    end
    local Label = Groupbox.Label
    if Label then
        local Name = tostring(Groupbox.Name or '')
        if Uppercase then
            Name = Name:upper()
        end
        if Label.Text ~= Name then
            Label.Text = Name
        end
        if Label.TextSize ~= TitleSize then
            Label.TextSize = TitleSize
        end
        local TitleFontName = Library:GetSkinOption('GroupboxTitleFont')
        Label.Font = type(TitleFontName) == 'string' and ResolveFont(TitleFontName) or Library.Font
        if Accent == 'Top' then
            Label.Position = UDim2.new(0, Padding + IconOffset, 0, 2)
            Label.Size = UDim2.new(1, -(Padding * 2 + IconOffset), 0, 18)
        else
            Label.TextXAlignment = Enum.TextXAlignment.Left
            Label.TextYAlignment = Enum.TextYAlignment.Center
            Label.Position = UDim2.new(0, Padding + IconOffset, 0, 0)
            Label.Size = UDim2.new(1, -(Padding * 2 + IconOffset), 0, HeaderHeight)
        end
    end
    local Container = Groupbox.Container
    if Container then
        Container.Position = UDim2.new(0, Padding, 0, HeaderHeight)
        Container.Size = UDim2.new(1, -Padding * 2, 1, -HeaderHeight)
    end
    local Radius = tonumber(Library:GetSkinOption('GroupboxCornerRadius'))
    local Outer, Inner = Groupbox.Outer, Groupbox.Inner
    if Outer then
        Library:SetCorner(Outer, Radius and UDim.new(0, Radius) or Library.CornerRadius)
    end
    if Inner then
        Library:SetCorner(Inner, Radius and UDim.new(0, Radius) or Library.CornerRadius)
    end
    return Groupbox
end

local function GetGroupboxColumnCards(Side)
    local Cards = {}
    if not Side or not Side.Visible then
        return Cards
    end
    for _, Object in next, Side:GetChildren() do
        if Object:IsA('GuiObject') and Object.Visible then
            table.insert(Cards, Object)
        end
    end
    return Cards
end

local function ApplyGroupboxCornerMask(Object, Radius, TopLeft, TopRight, BottomRight, BottomLeft)
    if not Object or not Object:IsA('GuiObject') then
        return
    end
    local Corner = Object:FindFirstChildOfClass('UICorner')
    if not Corner then
        return
    end
    local Full = UDim.new(0, Radius or 0)
    local None = UDim.new(0, 0)
    Corner.CornerRadius = Full
    Corner.TopLeftRadius = TopLeft and Full or None
    Corner.TopRightRadius = TopRight and Full or None
    Corner.BottomRightRadius = BottomRight and Full or None
    Corner.BottomLeftRadius = BottomLeft and Full or None
end

function Library:ApplyGroupboxJoin(Sides)
    if type(Sides) ~= 'table' then
        return
    end
    local Left, Right, Middle = Sides[1], Sides[2], Sides[3]
    local Gap = tonumber(Library:GetToken('Gap')) or tonumber(Library:GetSkinOption('GroupboxGap', 8))
    if Gap == nil then
        Gap = 8
    end
    local Join = Gap <= 0
    local Three = Middle ~= nil and Middle.Visible == true
    if Join then
        if Three then
            if Left then
                Left.Position = UDim2.new(0, 7, 0, 7)
                Left.Size = UDim2.new(1 / 3, -7, 1, -14)
            end
            if Middle then
                Middle.Position = UDim2.new(1 / 3, 0, 0, 7)
                Middle.Size = UDim2.new(1 / 3, 0, 1, -14)
            end
            if Right then
                Right.Position = UDim2.new(2 / 3, 0, 0, 7)
                Right.Size = UDim2.new(1 / 3, -7, 1, -14)
            end
        else
            if Left then
                Left.Position = UDim2.new(0, 7, 0, 7)
                Left.Size = UDim2.new(0.5, -7, 1, -14)
            end
            if Right then
                Right.Position = UDim2.new(0.5, 0, 0, 7)
                Right.Size = UDim2.new(0.5, -7, 1, -14)
            end
        end
    else
        if Three then
            if Left then
                Left.Position = UDim2.new(0, 7, 0, 7)
                Left.Size = UDim2.new(1 / 3, -10, 1, -14)
            end
            if Middle then
                Middle.Position = UDim2.new(1 / 3, 3, 0, 7)
                Middle.Size = UDim2.new(1 / 3, -10, 1, -14)
            end
            if Right then
                Right.Position = UDim2.new(2 / 3, 1, 0, 7)
                Right.Size = UDim2.new(1 / 3, -10, 1, -14)
            end
        else
            if Left then
                Left.Position = UDim2.new(0, 7, 0, 7)
                Left.Size = UDim2.new(0.5, -10, 1, -14)
            end
            if Right then
                Right.Position = UDim2.new(0.5, 5, 0, 7)
                Right.Size = UDim2.new(0.5, -10, 1, -14)
            end
        end
    end
    for _, Side in next, { Left, Right, Middle } do
        if Side then
            local Layout = Side:FindFirstChildOfClass('UIListLayout')
            if Layout then
                Layout.Padding = UDim.new(0, math.max(0, Gap))
            end
        end
    end
    local Radius = tonumber(Library:GetSkinOption('GroupboxCornerRadius'))
    if Radius == nil then
        local Corner = Library.CornerRadius
        Radius = typeof(Corner) == 'UDim' and Corner.Offset or tonumber(Corner) or 0
    end
    local Columns = {}
    local function AddColumn(Side)
        local Cards = GetGroupboxColumnCards(Side)
        if #Cards > 0 then
            table.insert(Columns, { Side = Side; Cards = Cards })
        end
    end
    if Three then
        AddColumn(Left)
        AddColumn(Middle)
        AddColumn(Right)
    else
        AddColumn(Left)
        AddColumn(Right)
    end
    for ColumnIndex, Column in next, Columns do
        local LeftFlat = Join and ColumnIndex > 1
        local RightFlat = Join and ColumnIndex < #Columns
        for CardIndex, Card in next, Column.Cards do
            local TopFlat = Join and CardIndex > 1
            local BottomFlat = Join and CardIndex < #Column.Cards
            local TopLeft = not (TopFlat or LeftFlat)
            local TopRight = not (TopFlat or RightFlat)
            local BottomRight = not (BottomFlat or RightFlat)
            local BottomLeft = not (BottomFlat or LeftFlat)
            ApplyGroupboxCornerMask(Card, Radius, TopLeft, TopRight, BottomRight, BottomLeft)
            for _, Child in next, Card:GetChildren() do
                if Child:IsA('GuiObject') and Child:FindFirstChildOfClass('UICorner') then
                    ApplyGroupboxCornerMask(Child, Radius, TopLeft, TopRight, BottomRight, BottomLeft)
                end
            end
        end
    end
    return Sides
end

function Library:RefreshGroupboxJoins()
    for _, Window in next, Library.Windows or {} do
        for _, Tab in next, Window.Tabs or {} do
            if Tab.Sides then
                Library:ApplyGroupboxJoin(Tab.Sides)
            end
            for _, SubTab in next, Tab.SubTabs or {} do
                if SubTab.Sides then
                    Library:ApplyGroupboxJoin(SubTab.Sides)
                end
            end
        end
    end
end

function Library:UpdateGroupboxSkin(Groupbox)
    if type(Groupbox) ~= 'table' then
        return
    end
    if Groupbox.Name == nil then
        Groupbox.Name = tostring(Groupbox.Label and Groupbox.Label.Text or '')
    else
        Groupbox.Name = tostring(Groupbox.Name)
    end
    if not Groupbox.CustomIcon and Groupbox.SetIcon then
        local Icon, Fallback = Library:GetSkinIcon('GroupboxIcons', Groupbox.Name)
        if Icon then
            Groupbox.SkinIcon = true
            Groupbox:SetIcon(Icon, Fallback)
        elseif Groupbox.SkinIcon then
            Groupbox.SkinIcon = nil
            Groupbox:SetIcon(nil)
        end
    end
    Library:ApplyGroupboxStyle(Groupbox)
    if Groupbox.Resize then
        Groupbox:Resize()
    end
    return Groupbox
end

local function NormalizeTabLayout(Layout)
    if type(Layout) ~= 'string' then
        return nil
    end
    local Key = Layout:gsub('[%s_%-]', ''):lower()
    if Key == 'left' or Key == 'topleft' or Key == 'top' then
        return 'Left'
    elseif Key == 'center' or Key == 'centre' or Key == 'middle' or Key == 'topcenter' or Key == 'topcentre' then
        return 'Center'
    elseif Key == 'right' or Key == 'topright' then
        return 'Right'
    elseif Key == 'belowleft' or Key == 'bottomleft' then
        return 'BelowLeft'
    elseif Key == 'belowright' or Key == 'bottomright' then
        return 'BelowRight'
    elseif Key == 'below' or Key == 'belowcenter' or Key == 'belowcentre' or Key == 'bottom' or Key == 'bottomcenter' or Key == 'bottomcentre' then
        return 'Below'
    elseif Key == 'leftsidebar' or Key == 'sidebarleft' or Key == 'leftside' or Key == 'sidebar' then
        return 'LeftSidebar'
    elseif Key == 'rightsidebar' or Key == 'sidebarright' or Key == 'rightside' then
        return 'RightSidebar'
    end
    return nil
end

local function NormalizeTabButtonStyle(Style)
    if type(Style) ~= 'string' then
        return nil
    end
    local Key = Style:gsub('[%s_%-]', ''):lower()
    if Key == 'default' or Key == 'classic' or Key == 'square' then
        return 'Default'
    elseif Key == 'pill' or Key == 'rounded' or Key == 'modern' or Key == 'chip' then
        return 'Pill'
    elseif Key == 'flat' or Key == 'underline' or Key == 'minimal' then
        return 'Flat'
    end
    return nil
end

function Library:ApplySkinRoleColors()
    local Roles = Library.SkinRoles
    if type(Roles) ~= 'table' then
        return
    end
    Library.SkinColors = Library.SkinColors or {}
    for Key, Color in next, Roles do
        if type(Color) == 'function' then
            local Success, Resolved = pcall(Color, Library)
            Color = Success and Resolved or nil
        elseif typeof(Color) == 'string' then
            Color = Library[Color]
        end
        if typeof(Color) == 'Color3' then
            Library.SkinColors[Key] = Color
            Library[Key] = Color
        end
    end
end

function Library:SetCustomization(Config)
    if type(Config) ~= 'table' then
        return
    end

    for _, Key in next, { 'FontColor', 'MainColor', 'BackgroundColor', 'AccentColor', 'OutlineColor', 'RiskColor' } do
        if typeof(Config[Key]) == 'Color3' then
            Library[Key] = Config[Key]
            if Library.ThemeGradients then
                Library.ThemeGradients[Key] = nil
            end
        end
    end

    if type(Config.Gradients) == 'table' and Library.ThemeGradients then
        for Key, Sequence in next, Config.Gradients do
            if typeof(Sequence) == 'ColorSequence' then
                Library.ThemeGradients[Key] = Sequence
            elseif Sequence == false then
                Library.ThemeGradients[Key] = nil
            end
        end
    end

    Library.SkinColors = Library.SkinColors or {}
    for _, Key in next, RoleColorKeys do
        if typeof(Config[Key]) == 'Color3' then
            Library.SkinColors[Key] = Config[Key]
            Library[Key] = Config[Key]
            if Library.ThemeGradients then
                Library.ThemeGradients[Key] = nil
            end
        elseif Config[Key] == false then
            Library.SkinColors[Key] = nil
            Library[Key] = nil
            if Library.ThemeGradients then
                Library.ThemeGradients[Key] = nil
            end
        end
    end

    if Config.Font ~= nil then
        Library:SetFont(Config.Font)
    end

    if tonumber(Config.FontSize) then
        Library:SetFontSize(tonumber(Config.FontSize))
    end

    if typeof(Config.CornerRadius) == 'UDim' then
        Library.CornerRadius = Config.CornerRadius
    elseif tonumber(Config.CornerRadius) then
        Library.CornerRadius = UDim.new(0, tonumber(Config.CornerRadius))
    end

    if tonumber(Config.ScrollBarThickness) then
        Library.ScrollBarThickness = tonumber(Config.ScrollBarThickness)
    end

    if tonumber(Config.DropdownScrollBarThickness) then
        Library.DropdownScrollBarThickness = tonumber(Config.DropdownScrollBarThickness)
    end

    if tonumber(Config.TabScrollBarThickness) then
        Library.TabScrollBarThickness = tonumber(Config.TabScrollBarThickness)
    end

    if tonumber(Config.SubTabScrollBarThickness) then
        Library.SubTabScrollBarThickness = tonumber(Config.SubTabScrollBarThickness)
    end

    if tonumber(Config.TabBoxScrollBarThickness) then
        Library.TabBoxScrollBarThickness = tonumber(Config.TabBoxScrollBarThickness)
    end

    if type(Config.UseBlur) == 'boolean' then
        Library.UseBlur = Config.UseBlur
    end

    if tonumber(Config.BlurSize) then
        Library.BlurSize = tonumber(Config.BlurSize)
    end

    if type(Config.ShowCustomCursor) == 'boolean' then
        Library.ShowCustomCursor = Config.ShowCustomCursor
    end

    if type(Config.TextOutlines) == 'boolean' then
        Library.TextOutlines = Config.TextOutlines
    end

    if type(Config.Outlines) == 'boolean' then
        Library.Outlines = Config.Outlines
    end

    if type(Config.PanelAccent) == 'boolean' then
        Library.PanelAccent = Config.PanelAccent
    end

    if type(Config.NotifyConfig) == 'table' then
        for Key, Value in next, Config.NotifyConfig do
            Library.NotifyConfig[Key] = Value
        end
    end

    if type(Config.Overlay) == 'table' and type(Library.OverlayConfig) == 'table' then
        for Key, Value in next, Config.Overlay do
            Library.OverlayConfig[Key] = Value
        end
    end

    if type(Config.WindowSize) == 'table' and tonumber(Config.WindowSize.Width) and tonumber(Config.WindowSize.Height) then
        Library.WindowSize = {
            Width = tonumber(Config.WindowSize.Width);
            Height = tonumber(Config.WindowSize.Height);
        }
        Library:SetWindowSize(Config.WindowSize.Width, Config.WindowSize.Height)
    end

    if Library.GetDarkerColor then
        Library.AccentColorDark = Library:GetDarkerColor(Library.AccentColor)
    end

    local TokensChanged = false
    if type(Config.Tokens) == 'table' then
        TokensChanged = Library:MergeTokens(Config.Tokens)
    end

    Library:UpdateColorsUsingRegistry()
    Library:UpdateOutlines()
    Library:UpdateCorners()
    if Config.CornerRadius ~= nil then
        Library:RefreshTabButtons()
    end
    Library:UpdateScrollBars()
    Library:UpdateBlur()

    if TokensChanged and not Library.ApplyingSkin and Library.ApplyTokenStyles then
        Library:ApplyTokenStyles()
    end
end

local function ToThemeColor(Value)
    if typeof(Value) == 'Color3' then
        return Value
    end
    if type(Value) == 'string' then
        local Success, Color = pcall(Color3.fromHex, Value)
        if Success and Color then
            return Color
        end
    end
end

function Library:RegisterTheme(Name, Theme)
    if type(Name) ~= 'string' or type(Theme) ~= 'table' then
        return
    end

    local Data = {}
    local Gradients = nil

    if type(Theme.Gradients) == 'table' then
        Gradients = {}
        for Key, Value in next, Theme.Gradients do
            if typeof(Value) == 'ColorSequence' then
                Gradients[Key] = Value
            end
        end
    end

    for Key, Value in next, Theme do
        if Key ~= 'Gradients' then
            if typeof(Value) == 'ColorSequence' then
                Gradients = Gradients or {}
                Gradients[Key] = Value
                local First = Value.Keypoints[1]
                Data[Key] = First and First.Value or Color3.new(1, 1, 1)
            else
                local Color = ToThemeColor(Value)
                if Color then
                    Data[Key] = Color
                elseif Key == 'Font' or Key == 'FontSize' or Key == 'CornerRadius' or Key == 'Overlay' then
                    Data[Key] = Value
                end
            end
        end
    end

    if Gradients then
        Data.Gradients = Gradients
    end

    Library.Themes[Name] = Data
    return Data
end

function Library:GetTheme(Name)
    if Name ~= nil then
        return Library.Themes[Name]
    end
    return Library.Theme
end

function Library:SetTheme(Name)
    local Theme = Name
    if type(Name) == 'string' then
        Theme = Library.Themes[Name]
        if not Theme then
            return false
        end
        Library.Theme = Name
    elseif type(Name) == 'table' then
        Library.Theme = 'Custom'
    else
        return false
    end

    Library:SetCustomization(Theme)
    return true
end

function Library:AddStyleHook(Func)
    if type(Func) == 'function' then
        Library.StyleHooks = Library.StyleHooks or {}
        table.insert(Library.StyleHooks, Func)
    end
    return Func
end

function Library:RemoveStyleHook(Func)
    for Index = #(Library.StyleHooks or {}), 1, -1 do
        if Library.StyleHooks[Index] == Func then
            table.remove(Library.StyleHooks, Index)
        end
    end
end

function Library:RunStyleHooks(Object, Kind, Extra)
    for _, Hook in next, Library.StyleHooks or {} do
        Library:SafeCallback(Hook, Object, Kind, Extra)
    end
    local Skin = Library.ActiveSkinConfig
    if type(Skin) == 'table' then
        local Handler = nil
        if Kind == 'Window' then
            Handler = Skin.OnWindow
        elseif Kind == 'Component' then
            Handler = Skin.OnComponent
        elseif Kind == 'Tab' then
            Handler = Skin.OnTab
        elseif Kind == 'Groupbox' then
            Handler = Skin.OnGroupbox
        end
        if type(Handler) == 'function' then
            Library:SafeCallback(Handler, Object, Skin)
        end
    end
    return Object
end

local ExtraSkinKeys = {
    AnimationStyle = true;
    KeyPickerFont = true;
    SidebarProfileInset = true;
    ProfileBadgeIcon = true;
    BrandIconSize = true;
    BrandFallback = true;
    BrandIcon = true;
    BrandText = true;
    ProfileAvatar = true;
    ProfileDisplayName = true;
    ProfileUsername = true;
    ProfileBadge = true;
    ProfileBadgeColor = true;
    CheckmarkColor = true;
    TabIndicatorSide = true;
    OnApply = true;
    OnWindow = true;
    OnTab = true;
    OnGroupbox = true;
    OnComponent = true;
    ApplyToWindows = true;
    WindowTransparency = true;
    ResetColors = true;
    Name = true;
    Roles = true;
    ColorRoles = true;
    Extends = true;
    Base = true;
    Tokens = true;
    TabLayout = true;
    TabStyle = true;
    TabPosition = true;
    TabSidebarWidth = true;
    TabPadding = true;
    TabButtonStyle = true;
    Gradients = true;
    WindowColor = true;
    TabBarColor = true;
    SidebarColor = true;
    SidebarDividerColor = true;
    GroupboxColor = true;
    PanelColor = true;
    TabButtonColor = true;
    TabHoverColor = true;
    TabActiveColor = true;
    SidebarActiveColor = true;
}

local function DeepCopySkin(Value)
    if type(Value) ~= 'table' then
        return Value
    end
    local Copy = {}
    for Key, Item in next, Value do
        Copy[Key] = DeepCopySkin(Item)
    end
    return Copy
end

local function IsListTable(Value)
    if type(Value) ~= 'table' then
        return false
    end
    local Count = 0
    for Key in next, Value do
        if type(Key) ~= 'number' then
            return false
        end
        Count = Count + 1
    end
    return Count > 0
end

local function MergeSkinTables(Base, Overrides)
    local Result = DeepCopySkin(Base or {})
    for Key, Value in next, Overrides or {} do
        local Current = Result[Key]
        if type(Value) == 'table' and type(Current) == 'table' and not IsListTable(Value) and not IsListTable(Current) then
            Result[Key] = MergeSkinTables(Current, Value)
        else
            Result[Key] = DeepCopySkin(Value)
        end
    end
    return Result
end

function Library:MergeSkins(Base, Overrides)
    local BaseSkin = Base
    if type(Base) == 'string' then
        BaseSkin = Library.Skins and Library.Skins[Base]
    end
    if type(BaseSkin) ~= 'table' then
        return nil
    end
    local Merged = MergeSkinTables(BaseSkin, type(Overrides) == 'table' and Overrides or {})
    Merged.Extends = nil
    Merged.Base = nil
    return Merged
end

function Library:GetSkinKeys()
    local Keys = {}
    for Key in next, Library.KnownSkinKeys or {} do
        table.insert(Keys, Key)
    end
    table.sort(Keys)
    return Keys
end

function Library:ValidateSkin(Name, Skin)
    local Unknown = {}
    if type(Skin) ~= 'table' then
        return Unknown
    end
    local Known = Library.KnownSkinKeys
    if type(Known) ~= 'table' then
        return Unknown
    end
    local Label = tostring(Name or 'Custom')
    Library.WarnedSkinKeys = Library.WarnedSkinKeys or {}
    Library.WarnedSkinKeys[Label] = Library.WarnedSkinKeys[Label] or {}
    for Key in next, Skin do
        if type(Key) == 'string' and not Known[Key] then
            table.insert(Unknown, Key)
            if Library.WarnUnknownSkinKeys ~= false and not Library.WarnedSkinKeys[Label][Key] then
                Library.WarnedSkinKeys[Label][Key] = true
                WarnLibrary(string.format('Unknown skin key "%s" in skin "%s". Use Library:GetSkinKeys() to see valid keys.', Key, Label))
            end
        end
    end
    return Unknown
end

function Library:RegisterSkin(Name, Skin)
    if type(Name) ~= 'string' or type(Skin) ~= 'table' then
        return nil
    end
    Library.Skins = Library.Skins or {}
    local Data = Skin
    local BaseRef = Skin.Extends or Skin.Base
    if BaseRef ~= nil then
        local BaseSkin = type(BaseRef) == 'string' and Library.Skins[BaseRef] or BaseRef
        if type(BaseSkin) ~= 'table' then
            WarnLibrary(string.format('Unknown base skin for "%s".', Name))
            return nil
        end
        local Overrides = {}
        for Key, Value in next, Skin do
            if Key ~= 'Extends' and Key ~= 'Base' then
                Overrides[Key] = Value
            end
        end
        Data = MergeSkinTables(BaseSkin, Overrides)
        Data.Extends = nil
        Data.Base = nil
    end
    Library:ValidateSkin(Name, Data)
    Library.Skins[Name] = Data
    return Data
end

function Library:GetSkin(Name)
    if Name ~= nil then
        return Library.Skins and Library.Skins[Name]
    end
    return Library.ActiveSkin
end

function Library:ApplySkin(SkinOrName, Overrides)
    local Skin = SkinOrName
    local Name = 'Custom'
    if type(SkinOrName) == 'string' then
        Skin = Library.Skins and Library.Skins[SkinOrName]
        if type(Skin) ~= 'table' then
            return false
        end
        Name = SkinOrName
    elseif type(SkinOrName) ~= 'table' then
        return false
    end

    if type(Overrides) == 'table' then
        Library:ValidateSkin(Name, Overrides)
        Skin = MergeSkinTables(Skin, Overrides)
    else
        Library:ValidateSkin(Name, Skin)
    end

    Library.ActiveSkin = Name
    Library.ActiveSkinConfig = Skin
    Library.ApplyingSkin = true
    local DefinesPalette = false
    for _, Key in next, { 'FontColor', 'MainColor', 'BackgroundColor', 'AccentColor', 'OutlineColor', 'RiskColor' } do
        if Skin[Key] ~= nil then
            DefinesPalette = true
            break
        end
    end
    if not DefinesPalette then
        for _, Key in next, RoleColorKeys do
            if Skin[Key] ~= nil then
                DefinesPalette = true
                break
            end
        end
    end
    if DefinesPalette or Skin.ResetColors == true or Skin.Roles ~= nil then
        Library.SkinColors = {}
        for _, Key in next, RoleColorKeys do
            Library[Key] = nil
        end
    end
    Library.SkinRoles = Skin.Roles or Skin.ColorRoles

    local SkipKeys = {
        OnApply = true; OnWindow = true; OnComponent = true; OnTab = true; OnGroupbox = true;
        TabLayout = true; TabStyle = true; TabPosition = true; TabSidebarWidth = true;
        TabPadding = true; TabButtonStyle = true; ApplyToWindows = true; WindowTransparency = true;
        ResetColors = true; Name = true; Roles = true; ColorRoles = true;
        Tokens = true; Extends = true; Base = true;
    }
    local Config = {}
    for Key, Value in next, Skin do
        if not SkipKeys[Key] then
            Config[Key] = Value
        end
    end
    if not Library.RefreshingStyles then
        Library.Tokens = {}
        if type(Skin.Tokens) == 'table' then
            Library:MergeTokens(Skin.Tokens)
        end
    end
    Library:SetCustomization(Config)

    Library.WindowDefaults = Library.WindowDefaults or {}
    local Layout = NormalizeTabLayout(Skin.TabLayout or Skin.TabStyle or Skin.TabPosition)
    if Layout then
        Library.WindowDefaults.TabLayout = Layout
    end
    if tonumber(Skin.TabSidebarWidth) then
        Library.WindowDefaults.TabSidebarWidth = math.clamp(tonumber(Skin.TabSidebarWidth), 64, 260)
    end
    if tonumber(Skin.TabPadding) then
        Library.WindowDefaults.TabPadding = math.max(tonumber(Skin.TabPadding), 0)
    end
    local ButtonStyle = NormalizeTabButtonStyle(Skin.TabButtonStyle)
    if ButtonStyle then
        Library.TabButtonStyle = ButtonStyle
        Library.WindowDefaults.TabButtonStyle = ButtonStyle
    end

    if Skin.ApplyToWindows ~= false then
        for _, Window in next, Library.Windows or {} do
            if Window.SetTabLayout and Layout then
                Window:SetTabLayout(Layout)
            end
            if Window.SetTabSidebarWidth and tonumber(Skin.TabSidebarWidth) then
                Window:SetTabSidebarWidth(Skin.TabSidebarWidth)
            end
            if Window.SetTabPadding and tonumber(Skin.TabPadding) then
                Window:SetTabPadding(Skin.TabPadding)
            end
            if Window.SetTabButtonStyle and ButtonStyle then
                Window:SetTabButtonStyle(ButtonStyle)
            end
            if Window.SetTransparency and tonumber(Skin.WindowTransparency) then
                Window:SetTransparency(Skin.WindowTransparency)
            end
            Library:RunStyleHooks(Window, 'Window', { Skin = Skin; Name = Name; Apply = true })
            for _, Tab in next, Window.Tabs or {} do
                if not Tab.CustomIcon and Tab.SetIcon then
                    local TabIcon, TabIconFallback = Library:GetSkinIcon('TabIcons', Tab.Name)
                    if TabIcon then
                        Tab.SkinIcon = true
                        Tab.IconFallback = TabIconFallback
                        Tab:SetIcon(TabIcon, TabIconFallback)
                    elseif Tab.SkinIcon then
                        Tab.SkinIcon = nil
                        Tab:SetIcon(nil)
                    end
                end
                Library:RunStyleHooks(Tab, 'Tab', { Skin = Skin; Name = Name; Apply = true })
                for _, Groupbox in next, Tab.Groupboxes or {} do
                    Library:UpdateGroupboxSkin(Groupbox)
                    Library:RunStyleHooks(Groupbox, 'Groupbox', { Skin = Skin; Name = Name; Apply = true })
                end
                for _, SubTab in next, Tab.SubTabs or {} do
                    for _, Groupbox in next, SubTab.Groupboxes or {} do
                        Library:UpdateGroupboxSkin(Groupbox)
                        Library:RunStyleHooks(Groupbox, 'Groupbox', { Skin = Skin; Name = Name; Apply = true })
                    end
                end
            end
            if Window.ApplyChrome then
                Window:ApplyChrome()
            end
            if tonumber(Skin.WindowCornerRadius) then
                Window:SetCornerRadius(tonumber(Skin.WindowCornerRadius))
                Window.SkinCorner = true
            elseif Window.SkinCorner then
                Window.SkinCorner = false
                Window:SetCornerRadius(nil)
            end
        end
        for _, Component in next, Library.ComponentHandles or {} do
            if Component and not Component.Destroyed then
                if type(Component.ApplySkinStyle) == 'function' then
                    Library:SafeCallback(Component.ApplySkinStyle, Component, Skin)
                end
                Library:RunStyleHooks(Component, 'Component', { Skin = Skin; Name = Name; Apply = true })
            end
        end
    end

    for _, Window in next, Library.Windows or {} do
        for _, Tab in next, Window.Tabs or {} do
            for _, Groupbox in next, Tab.Groupboxes or {} do
                if Groupbox.Resize then
                    Groupbox:Resize()
                end
            end
            for _, SubTab in next, Tab.SubTabs or {} do
                for _, Groupbox in next, SubTab.Groupboxes or {} do
                    if Groupbox.Resize then
                        Groupbox:Resize()
                    end
                end
            end
        end
    end

    Library:UpdateColorsUsingRegistry()
    Library:UpdateOutlines()
    Library:UpdateCorners()
    if Library.RefreshGroupboxJoins then
        Library:RefreshGroupboxJoins()
    end
    if Library.ApplySystemWidgetStyles then
        Library:ApplySystemWidgetStyles()
    end
    if Library.RefreshKeybinds then
        Library:RefreshKeybinds()
    end
    if Library.RefreshMobileButtons then
        Library:RefreshMobileButtons()
    end
    Library:UpdateScrollBars()
    Library:UpdateBlur()

    Library.ApplyingSkin = false
    if type(Skin.OnApply) == 'function' then
        Library:SafeCallback(Skin.OnApply, Skin, Library, Name)
    end
    return true
end

function Library:ApplyTokenStyles()
    for _, Window in next, Library.Windows or {} do
        for _, Tab in next, Window.Tabs or {} do
            for _, Groupbox in next, Tab.Groupboxes or {} do
                if Library.UpdateGroupboxSkin then
                    Library:UpdateGroupboxSkin(Groupbox)
                end
                if Groupbox.Resize then
                    Groupbox:Resize()
                end
            end
            for _, SubTab in next, Tab.SubTabs or {} do
                for _, Groupbox in next, SubTab.Groupboxes or {} do
                    if Library.UpdateGroupboxSkin then
                        Library:UpdateGroupboxSkin(Groupbox)
                    end
                    if Groupbox.Resize then
                        Groupbox:Resize()
                    end
                end
            end
        end
    end
    for _, Component in next, Library.ComponentHandles or {} do
        if Component and not Component.Destroyed and type(Component.ApplySkinStyle) == 'function' then
            Library:SafeCallback(Component.ApplySkinStyle, Component, Library.ActiveSkinConfig)
        end
    end
    if Library.RefreshGroupboxJoins then
        Library:RefreshGroupboxJoins()
    end
end

function Library:RefreshStyles()
    local Skin = Library.ActiveSkinConfig
    if type(Skin) ~= 'table' then
        return false
    end
    local Name = Library.ActiveSkin
    Library.RefreshingStyles = true
    Library:ApplySkin(Skin)
    Library.RefreshingStyles = nil
    Library.ActiveSkin = Name
    return true
end

function Library:SetSkin(Skin, Overrides)
    return Library:ApplySkin(Skin, Overrides)
end

function Library:SetTabLayout(Style)
    local NewLayout = NormalizeTabLayout(Style)
    if not NewLayout then
        return Library
    end
    Library.WindowDefaults = Library.WindowDefaults or {}
    Library.WindowDefaults.TabLayout = NewLayout
    for _, Window in next, Library.Windows or {} do
        if Window.SetTabLayout then
            Window:SetTabLayout(NewLayout)
        end
    end
    return Library
end

function Library:SetTabSidebarWidth(Width)
    local NewWidth = tonumber(Width)
    if not NewWidth then
        return Library
    end
    NewWidth = math.clamp(NewWidth, 64, 260)
    Library.WindowDefaults = Library.WindowDefaults or {}
    Library.WindowDefaults.TabSidebarWidth = NewWidth
    for _, Window in next, Library.Windows or {} do
        if Window.SetTabSidebarWidth then
            Window:SetTabSidebarWidth(NewWidth)
        end
    end
    return Library
end

function Library:SetTabPadding(Padding)
    local NewPadding = tonumber(Padding)
    if not NewPadding then
        return Library
    end
    NewPadding = math.max(NewPadding, 0)
    Library.WindowDefaults = Library.WindowDefaults or {}
    Library.WindowDefaults.TabPadding = NewPadding
    for _, Window in next, Library.Windows or {} do
        if Window.SetTabPadding then
            Window:SetTabPadding(NewPadding)
        end
    end
    return Library
end

function Library:SetTabButtonStyle(Style)
    local NewStyle = NormalizeTabButtonStyle(Style) or 'Default'
    Library.TabButtonStyle = NewStyle
    Library.WindowDefaults = Library.WindowDefaults or {}
    Library.WindowDefaults.TabButtonStyle = NewStyle
    for _, Window in next, Library.Windows or {} do
        if Window.SetTabButtonStyle then
            Window:SetTabButtonStyle(NewStyle)
        end
    end
    return Library
end

Library.SkinDefaults = {
    FontColor = Library.FontColor;
    MainColor = Library.MainColor;
    BackgroundColor = Library.BackgroundColor;
    AccentColor = Library.AccentColor;
    OutlineColor = Library.OutlineColor;
    RiskColor = Library.RiskColor;
    Font = Library.FontName;
    FontSize = Library.FontSize;
    CornerRadius = 3;
    Outlines = true;
    PanelAccent = false;
    TextOutlines = false;
    UseBlur = false;
    BlurSize = 15;
    ScrollBarThickness = 4;
    DropdownScrollBarThickness = 14;
    TabScrollBarThickness = 3;
    SubTabScrollBarThickness = 2;
    TabBoxScrollBarThickness = 3;
    TabLayout = 'Left';
    TabSidebarWidth = 110;
    TabPadding = 0;
    TabButtonStyle = 'Default';
    AnimationStyle = 'Quint';
    WindowTransparency = 0;
    TopBarHeight = 25;
    ShowTitle = true;
    ShowMapName = true;
    TabIndicator = true;
    TabIndicatorSide = 'Top';
    TabUppercase = false;
    GroupboxUppercase = false;
    GroupboxAccent = 'Top';
    GroupboxPadding = 4;
    GroupboxGap = 8;
    ActiveTabHeaderUppercase = false;
    ActiveTabHeaderAlign = 'Center';
    ActiveTabHeaderInset = 14;
    BrandSize = 15;
    TopBrandInset = 14;
    SidebarFlush = false;
    SidebarDivider = false;
    SidebarInset = 4;
    SidebarBrandHeight = 38;
    SidebarBrandInset = 12;
    SidebarSearchInset = 10;
    TopSearchWidth = 150;
    TopSearchHeight = 24;
    TopSearchRight = 14;
    ContentHeaderInset = 8;
    ContentHeaderHeight = 26;
    ContentHeaderCornerRadius = 7;
    ToggleStyle = 'Default';
    SliderStyle = 'Default';
}

Library:RegisterSkin('Default', Library.SkinDefaults)

local CommonTabIcons = {
    Main = { 'house', '⌂' };
    Home = { 'house', '⌂' };
    Combat = { 'crosshair', '◎' };
    Ragebot = { 'flame', '▲' };
    ['Silent Aim'] = { 'crosshair', '◎' };
    ['Anti Aim'] = { 'shield', '◇' };
    FOV = { 'circle-dot', '○' };
    Triggerbot = { 'mouse-pointer', '➤' };
    Aimbot = { 'crosshair', '◎' };
    Visuals = { 'eye', '◉' };
    ESP = { 'eye', '◉' };
    World = { 'globe', '◎' };
    Misc = { 'sliders-horizontal', '≡' };
    Skins = { 'palette', '◈' };
    Spoofer = { 'ghost', '◌' };
    Settings = { 'settings', '⚙' };
    Configs = { 'save', '▣' };
    Components = { 'layout-grid', '▦' };
    ['UI Settings'] = { 'sliders-horizontal', '≡' };
    ['Sub Tabs'] = { 'list', '☰' };
    Players = { 'users', '◍' };
    Player = { 'user', '◍' };
    Movement = { 'move', '✥' };
    Render = { 'monitor', '▣' };
    Lighting = { 'sun', '☀' };
    Exploits = { 'terminal', '>_' };
    Waypoints = { 'map-pin', '⌖' };
    Keybinds = { 'keyboard', '⌨' };
    Themes = { 'palette', '◈' };
    Other = { 'box', '▣' };
    Teleport = { 'map-pin', '⌖' };
    Fun = { 'sparkles', '✦' };
    Scripts = { 'code', '>_' };
    Profile = { 'user', '◍' };
    General = { 'settings', '⚙' };
    ['__default'] = { 'layout-grid', '▦' };
}

local CommonGroupboxIcons = {
    Groupbox = { 'box', '▣' };
    ['Groupbox #2'] = { 'box', '▣' };
    ['Groupbox #3'] = { 'box', '▣' };
    Dropdowns = { 'list', '≡' };
    Components = { 'layout-grid', '▦' };
    ['More components'] = { 'boxes', '▦' };
    Menu = { 'menu', '☰' };
    Controller = { 'gamepad-2', '⊕' };
    Load = { 'download', '⇩' };
    Mobile = { 'smartphone', '▯' };
    Aimbot = { 'crosshair', '◎' };
    Ragebot = { 'flame', '▲' };
    Triggerbot = { 'mouse-pointer', '➤' };
    ['Silent Aim'] = { 'crosshair', '◎' };
    ['Anti Aim'] = { 'shield', '◇' };
    FOV = { 'circle-dot', '○' };
    Visuals = { 'eye', '◉' };
    ['Visuals options'] = { 'eye', '◉' };
    Combat = { 'crosshair', '◎' };
    Misc = { 'sliders-horizontal', '≡' };
    World = { 'globe', '◎' };
    Players = { 'users', '◍' };
    Player = { 'user', '◍' };
    Profile = { 'user', '◍' };
    Movement = { 'move', '✥' };
    Lighting = { 'sun', '☀' };
    Render = { 'monitor', '▣' };
    Exploits = { 'terminal', '>_' };
    Scripts = { 'code', '>_' };
    Waypoints = { 'map-pin', '⌖' };
    Configs = { 'save', '▣' };
    Configuration = { 'save', '▣' };
    Settings = { 'settings', '⚙' };
    Keybinds = { 'keyboard', '⌨' };
    Themes = { 'palette', '◈' };
    Spoofer = { 'ghost', '◌' };
    Skins = { 'palette', '◈' };
    ['UI Settings'] = { 'sliders-horizontal', '≡' };
    ['Sub Tabs'] = { 'list', '☰' };
    General = { 'settings', '⚙' };
    ['__default'] = { 'box', '▣' };
}

Library:RegisterSkin('Modern', {
    Font = 'GothamMedium';
    FontColor = Color3.fromRGB(238, 242, 248);
    MainColor = Color3.fromRGB(31, 35, 44);
    BackgroundColor = Color3.fromRGB(15, 17, 22);
    AccentColor = Color3.fromRGB(77, 141, 255);
    OutlineColor = Color3.fromRGB(42, 46, 56);
    RiskColor = Color3.fromRGB(255, 92, 110);
    Animations = true;
    AnimationSpeed = 1;
    AnimationStyle = 'Quint';
    WireframeDrag = false;
    ComponentStyle = 'Modern';
    ButtonCornerRadius = 5;
    InputCornerRadius = 5;
    KeyPickerCornerRadius = 4;
    ColorSwatchSize = 15;
    WatermarkStyle = 'Modern';
    KeybindStyle = 'Modern';
    NotificationStyle = 'Modern';
    Roles = {
        WindowColor = function() return Library.BackgroundColor:Lerp(Color3.new(0, 0, 0), 0.2) end;
        SidebarColor = function() return Library.BackgroundColor end;
        SidebarDividerColor = function() return Library.OutlineColor:Lerp(Library.BackgroundColor, 0.35) end;
        TabBarColor = function() return Library.BackgroundColor end;
        GroupboxColor = function() return Library.BackgroundColor:Lerp(Library.MainColor, 0.32) end;
        PanelColor = function() return Library.BackgroundColor:Lerp(Color3.new(0, 0, 0), 0.2) end;
        TabButtonColor = function() return Library.BackgroundColor end;
        TabHoverColor = function() return Library.BackgroundColor:Lerp(Library.FontColor, 0.05) end;
        SidebarActiveColor = function() return Library.BackgroundColor:Lerp(Library.FontColor, 0.1) end;
    };
    FontSize = 12;
    CornerRadius = 6;
    GroupboxCornerRadius = 8;
    WindowCornerRadius = 10;
    Outlines = true;
    PanelAccent = false;
    TabLayout = 'LeftSidebar';
    TabSidebarWidth = 126;
    TabPadding = 2;
    TabButtonStyle = 'Pill';
    TabIndicator = true;
    SidebarTabCornerRadius = 6;
    SidebarTabHeight = 28;
    SidebarFlush = true;
    SidebarDivider = true;
    SidebarInset = 6;
    SidebarBrandHeight = 44;
    SidebarBrandInset = 14;
    SidebarProfile = true;
    SidebarProfileHeight = 44;
    ProfileNameFont = 'GothamBold';
    TopBarHeight = 44;
    TopBarDivider = true;
    ShowTitle = false;
    ShowMapName = false;
    BrandPosition = 'Sidebar';
    BrandTitle = true;
    BrandColor = 'FontColor';
    BrandIconColor = 'FontColor';
    BrandSize = 14;
    BrandFont = 'GothamBold';
    ActiveTabHeader = 'TopBar';
    ActiveTabHeaderAlign = 'Left';
    ActiveTabHeaderInset = 12;
    ActiveTabHeaderUppercase = true;
    ActiveTabHeaderFont = 'GothamBold';
    ActiveTabHeaderColor = 'FontColor';
    ActiveTabHeaderIconColor = function() return Library.FontColor:Lerp(Library.BackgroundColor, 0.05) end;
    SearchPosition = 'TopBar';
    SearchPlaceholder = 'Search';
    SearchBackgroundColor = 'GroupboxColor';
    TopSearchWidth = 112;
    TopSearchHeight = 26;
    TopSearchRight = 12;
    TopSearchCornerRadius = 8;
    SidebarSections = {
        MAIN = { 'Combat', 'Visuals', 'World', 'Main' };
        UTILITY = { 'Misc', 'Skins', 'Spoofer', 'Components', 'Sub Tabs', 'Keybinds' };
        SYSTEM = { 'Settings', 'Configs', 'UI Settings', 'Themes', 'Players', 'Player', 'Movement', 'Render', 'Lighting', 'Exploits', 'Waypoints', 'ESP', 'General', 'Other', 'Teleport', 'Fun' };
    };
    TabIcons = CommonTabIcons;
    GroupboxIcons = CommonGroupboxIcons;
    TabTextActiveColor = 'FontColor';
    TabTextInactiveColor = function() return Library.FontColor:Lerp(Library.BackgroundColor, 0.42) end;
    TabIconActiveColor = 'AccentColor';
    TabIconInactiveColor = function() return Library.FontColor:Lerp(Library.BackgroundColor, 0.55) end;
    TabUppercase = false;
    GroupboxUppercase = true;
    GroupboxAccent = 'Divider';
    GroupboxPadding = 8;
    GroupboxGap = 0;
    GroupboxTitleSize = 12;
    GroupboxTitleFont = 'GothamBold';
    GroupboxIconColor = function() return Library.FontColor:Lerp(Library.BackgroundColor, 0.08) end;
    DropdownStyle = 'Inline';
    ToggleStyle = 'Switch';
    ToggleCornerRadius = 4;
    ToggleOffColor = function() return Library.BackgroundColor:Lerp(Library.FontColor, 0.13) end;
    ToggleKnobColor = function() return Library.FontColor:Lerp(Library.BackgroundColor, 0.6) end;
    ToggleKnobOnColor = 'FontColor';
    SliderStyle = 'Slim';
    SliderTrackHeight = 3;
    SliderTrackColor = function() return Library.BackgroundColor:Lerp(Library.FontColor, 0.13) end;
    SliderKnob = true;
    SliderKnobColor = 'FontColor';
    SliderKnobSize = 8;
    SliderValueBadge = true;
    SliderValueBadgeColor = function() return Library.BackgroundColor:Lerp(Library.FontColor, 0.11) end;
    SliderValueColor = 'FontColor';
})

do
    local Known = {}
    for _, SkinName in next, { 'Default', 'Modern' } do
        local Skin = Library.Skins[SkinName]
        if type(Skin) == 'table' then
            for Key in next, Skin do
                if type(Key) == 'string' then
                    Known[Key] = true
                end
            end
        end
    end
    for Key in next, ExtraSkinKeys do
        Known[Key] = true
    end
    Library.KnownSkinKeys = Known
end

function Library:CreateCustomGui(Config)
    Config = Config or {}

    local Frame = Library:Create('Frame', {
        Name = Config.Name or 'CustomGui';
        AnchorPoint = Config.AnchorPoint or Vector2.zero;
        BackgroundColor3 = Config.BackgroundColor3 or Library.MainColor;
        BackgroundTransparency = Config.BackgroundTransparency or 0;
        BorderColor3 = Config.BorderColor3 or Library.OutlineColor;
        BorderMode = Enum.BorderMode.Inset;
        BorderSizePixel = 0;
        Position = Config.Position or UDim2.fromOffset(100, 100);
        Size = Config.Size or UDim2.fromOffset(220, 120);
        Visible = Config.Visible ~= false;
        ZIndex = Config.ZIndex or 1;
        Parent = Config.Parent or Library.PopupGui or ScreenGui;
    })

    local RegistryProperties = {}
    if not Config.BackgroundColor3 then
        RegistryProperties.BackgroundColor3 = 'MainColor'
    end
    if not Config.BorderColor3 then
        RegistryProperties.BorderColor3 = 'OutlineColor'
    end
    if next(RegistryProperties) then
        Library:AddToRegistry(Frame, RegistryProperties)
    end

    if Config.Draggable then
        Library:MakeDraggable(Frame, Config.DragHeight or 20)
    end

    Library.CustomGuis[Frame.Name] = Frame

    return Frame
end

function Library:GetCustomGui(Name)
    return Library.CustomGuis and Library.CustomGuis[Name] or nil
end

function Library:IsGamepadInput(Input)
    return Input and Input.UserInputType and Input.UserInputType.Name:match('^Gamepad') ~= nil
end

function Library:IsBindableGamepadKey(Key)
    return type(Key) == 'string' and (Key:match('^Button') ~= nil or Key:match('^DPad') ~= nil)
end

function Library:IsControllerConnected()
    local Success, Gamepads = pcall(function() return InputService:GetConnectedGamepads() end)
    if Success and type(Gamepads) == 'table' and #Gamepads > 0 then
        return true
    end

    local LastInput = InputService:GetLastInputType()
    return typeof(LastInput) == 'EnumItem' and LastInput.Name:match('^Gamepad') ~= nil
end

function Library:GetGamepadState()
    local Success, Gamepads = pcall(function() return InputService:GetConnectedGamepads() end)
    if Success and Gamepads and #Gamepads > 0 then
        return InputService:GetGamepadState(Gamepads[1])
    end

    for Index = 1, 8 do
        local InputType = Enum.UserInputType['Gamepad' .. Index]
        if InputType then
            local State = InputService:GetGamepadState(InputType)
            if State and State.Connected then
                return State
            end
        end
    end
end

function Library:IsBindPressed(Key)
    if Key == 'None' or not Key then
        return false
    end
    if Key == 'MB1' then
        return InputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
    elseif Key == 'MB2' then
        return InputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    elseif Key == 'Touch' then
        return true
    end

    local Success, KeyCode = pcall(function() return Enum.KeyCode[Key] end)
    if not Success or not KeyCode then
        return false
    end

    if Library:IsBindableGamepadKey(Key) then
        local State = Library:GetGamepadState()
        local Input = State and State[KeyCode]
        return Input ~= nil and Input.UserInputState == Enum.UserInputState.Begin
    end

    return InputService:IsKeyDown(KeyCode)
end

function Library:GetInputKeyName(Input)
    if not Input then
        return nil
    end

    if Input.UserInputType == Enum.UserInputType.MouseButton1 then
        return 'MB1'
    elseif Input.UserInputType == Enum.UserInputType.MouseButton2 then
        return 'MB2'
    elseif Input.UserInputType == Enum.UserInputType.Touch then
        return 'Touch'
    elseif Input.UserInputType == Enum.UserInputType.Keyboard then
        return Input.KeyCode and Input.KeyCode.Name or nil
    elseif Library:IsGamepadInput(Input) then
        local Name = Input.KeyCode and Input.KeyCode.Name
        if Library:IsBindableGamepadKey(Name) then
            return Name
        end
    end
end

function Library:MatchesInput(Key, Input)
    if not Key or Key == 'None' then
        return false
    end

    local KeyName = Library:GetInputKeyName(Input)
    return KeyName ~= nil and KeyName == Key
end

function Library:IsObjectVisible(Object)
    local Current = Object
    while Current and Current ~= ScreenGui and Current ~= Library.PopupGui and Current ~= Library.MobileGui do
        if Current:IsA('GuiObject') and not Current.Visible then
            return false
        end
        Current = Current.Parent
    end
    return Current == ScreenGui or Current == Library.PopupGui or Current == Library.MobileGui
end

function Library:AddFocusable(Object, Callbacks)
    if not Object then
        return
    end
    table.insert(Library.Focusables, {
        Object = Object;
        Callbacks = Callbacks or {};
    })
end

function Library:RemoveFocusable(Object)
    for Index = #Library.Focusables, 1, -1 do
        if Library.Focusables[Index].Object == Object then
            table.remove(Library.Focusables, Index)
        end
    end

    if Library.Controller.Focused == Object then
        Library.Controller.Focused = nil
    end
end

function Library:SetControllerFocus(Object)
    if Library.Controller.Focused == Object then
        return
    end

    local Stroke = Library.ControllerFocusStroke
    Library.Controller.Focused = Object

    if Object then
        if not Stroke then
            Stroke = Instance.new('UIStroke')
            Stroke.Name = 'ControllerFocus'
            Stroke.Thickness = 1
            Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            Library.ControllerFocusStroke = Stroke
            Library:AddToRegistry(Stroke, { Color = 'AccentColor' })
        end
        Stroke.Color = Library.AccentColor
        Stroke.Parent = Object
        Library:AddCorner(Object)

        local Parent = Object.Parent
        while Parent and not Parent:IsA('ScrollingFrame') do
            Parent = Parent.Parent
        end
        if Parent and Parent:IsA('ScrollingFrame') then
            Library:ScrollIntoView(Parent, Object)
        end
    elseif Stroke then
        Stroke.Parent = nil
    end
end

function Library:GetFocusableList()
    local List = {}
    for _, Entry in next, Library.Focusables do
        if Entry.Object and Entry.Object.Parent and Library:IsObjectVisible(Entry.Object) then
            table.insert(List, Entry)
        end
    end

    table.sort(List, function(A, B)
        local APos, BPos = A.Object.AbsolutePosition, B.Object.AbsolutePosition
        if math.abs(APos.Y - BPos.Y) > 4 then
            return APos.Y < BPos.Y
        end
        return APos.X < BPos.X
    end)

    return List
end

function Library:MoveControllerFocus(Direction)
    local List = Library:GetFocusableList()
    if #List == 0 then
        return
    end

    local Current = Library.Controller.Focused
    local Index = nil
    for Position, Entry in next, List do
        if Entry.Object == Current then
            Index = Position
            break
        end
    end

    if not Index then
        Index = 1
    elseif Direction == 'Up' or Direction == 'Left' then
        Index = Index - 1
    else
        Index = Index + 1
    end

    Index = math.clamp(Index, 1, #List)
    Library:SetControllerFocus(List[Index].Object)
end

function Library:ActivateControllerFocus()
    local Focused = Library.Controller.Focused
    if not Focused then
        Library:MoveControllerFocus('Down')
        return
    end

    for _, Entry in next, Library.Focusables do
        if Entry.Object == Focused and Entry.Callbacks.Activate then
            Entry.Callbacks.Activate()
            return
        end
    end
end

function Library:SecondaryControllerFocus()
    local Focused = Library.Controller.Focused
    if not Focused then
        return
    end

    for _, Entry in next, Library.Focusables do
        if Entry.Object == Focused and Entry.Callbacks.Secondary then
            Entry.Callbacks.Secondary()
            return
        end
    end
end

function Library:AdjustControllerFocus(Direction)
    local Focused = Library.Controller.Focused
    if not Focused then
        Library:MoveControllerFocus(Direction)
        return
    end

    for _, Entry in next, Library.Focusables do
        if Entry.Object == Focused then
            if Entry.Callbacks.Adjust then
                Entry.Callbacks.Adjust(Direction)
            else
                Library:MoveControllerFocus(Direction)
            end
            return
        end
    end
end

function Library:CloseOpenedFrames()
    for Frame in next, Library.OpenedFrames do
        pcall(function() Frame.Visible = false end)
    end
    Library.OpenedFrames = {}

    for _, Blocker in next, Library.PickerBlockers or {} do
        if Blocker then
            pcall(function() Blocker.Visible = false end)
        end
    end

    for _, Popup in next, Library.Popups or {} do
        pcall(function() Popup:Hide() end)
    end
end

task.spawn(function()
    while ScreenGui.Parent do
        local Delta = RunService.Heartbeat:Wait()

        if Library.Toggled and Library.Controller.Enabled and not Library.Controller.Picking and not InputService:GetFocusedTextBox() then
            Library.Controller.NavCooldown = math.max(0, Library.Controller.NavCooldown - Delta)

            if Library.Controller.NavCooldown == 0 then
                local State = Library:GetGamepadState()
                if State then
                    local Direction = nil
                    local Thumbstick = State.Thumbstick1
                    local StickX = Thumbstick and Thumbstick.Position.X or 0
                    local StickY = Thumbstick and Thumbstick.Position.Y or 0

                    if State.ButtonDPadUp or StickY > 0.65 then
                        Direction = 'Up'
                    elseif State.ButtonDPadDown or StickY < -0.65 then
                        Direction = 'Down'
                    elseif State.ButtonDPadLeft or StickX < -0.65 then
                        Direction = 'Left'
                    elseif State.ButtonDPadRight or StickX > 0.65 then
                        Direction = 'Right'
                    end

                    if Direction then
                        Library:AdjustControllerFocus(Direction)
                        Library.Controller.NavCooldown = 0.18
                    end
                end
            end
        end
    end
end)

task.spawn(function()
    while ScreenGui.Parent do
        RunService.Heartbeat:Wait()
        if not Library.Toggled and Library.Controller.Focused then
            Library:SetControllerFocus(nil)
        end
    end
end)

local RainbowStep = 0
local Hue = 0

table.insert(Library.Signals, RenderStepped:Connect(function(Delta)
    RainbowStep = RainbowStep + Delta

    if RainbowStep >= (1 / 60) then
        RainbowStep = 0

        Hue = Hue + (1 / 400);
        if Hue > 1 then
            Hue = 0;
        end;

        Library.CurrentRainbowHue = Hue;
        Library.CurrentRainbowColor = Color3.fromHSV(Hue, 0.8, 1);
    end
end))

local function GetPlayersString()
    local PlayerList = Players:GetPlayers();
    for i = 1, #PlayerList do
        PlayerList[i] = PlayerList[i].Name;
    end;
    table.sort(PlayerList, function(str1, str2) return str1 < str2 end);

    return PlayerList;
end;

local function GetTeamsString()
    local TeamList = Teams:GetTeams();
    for i = 1, #TeamList do
        TeamList[i] = TeamList[i].Name;
    end;
    table.sort(TeamList, function(str1, str2) return str1 < str2 end);
    
    return TeamList;
end;

function Library:SafeCallback(f, ...)
    if (not f) then
        return;
    end;
    if not Library.NotifyOnError then
        return f(...);
    end;

    local success, event = pcall(f, ...);
    if not success then
        local _, i = event:find(":%d+: ");
        if not i then
            return Library:Notify(event);
        end;
        return Library:Notify(event:sub(i + 1), 3);
    end;
end;

function Library:AttemptSave()
    if Library.LoadingConfig then
        return
    end

    if Library.SaveManager then
        Library.SaveManager:Save();
    end;
end

function Library:Delay(Seconds, Callback)
    if Library.Unloaded then
        return
    end

    local Timer
    Timer = task.delay(Seconds, function()
        Library.Timers[Timer] = nil
        if Library.Unloaded then
            return
        end
        Callback()
    end)
    Library.Timers[Timer] = true

    return Timer
end;

function Library:IsTapInput(Input)
    return Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch
end

function Library:GetScrollingParent(Object)
    local Parent = Object
    while Parent do
        if Parent:IsA('ScrollingFrame') then
            return Parent
        end
        Parent = Parent.Parent
    end
end

function Library:WatchScroll(Frame)
    if not Frame or not Frame:IsA('ScrollingFrame') or Frame:GetAttribute('ScrollWatched') then
        return
    end

    Frame:SetAttribute('ScrollWatched', true)
    Library:TrackedConnect(Frame:GetPropertyChangedSignal('CanvasPosition'), function()
        Library.LastScrollTime = tick()
    end)
end

function Library:IsScrollRecent(Tolerance)
    return (tick() - (Library.LastScrollTime or 0)) < (Tolerance or 0.2)
end

function Library:ScrollIntoView(Frame, Object)
    if not Frame or not Object or not Frame.Visible or not Frame.Parent then
        return
    end

    local Horizontal = Frame.ScrollingDirection == Enum.ScrollingDirection.X
    local Canvas = Horizontal and Frame.CanvasPosition.X or Frame.CanvasPosition.Y
    local ViewSize = Horizontal and Frame.AbsoluteSize.X or Frame.AbsoluteSize.Y
    local Pos = Horizontal and (Object.AbsolutePosition.X - Frame.AbsolutePosition.X) or (Object.AbsolutePosition.Y - Frame.AbsolutePosition.Y)
    local Length = Horizontal and Object.AbsoluteSize.X or Object.AbsoluteSize.Y
    local Offset = Pos + Canvas
    local NewCanvas

    if Offset < Canvas then
        NewCanvas = math.max(Offset - 4, 0)
    elseif Offset + Length > Canvas + ViewSize then
        NewCanvas = Offset + Length - ViewSize + 4
    else
        return
    end

    if Horizontal then
        Frame.CanvasPosition = Vector2.new(NewCanvas, Frame.CanvasPosition.Y)
    else
        Frame.CanvasPosition = Vector2.new(Frame.CanvasPosition.X, NewCanvas)
    end
end

function Library:SetScrollLocked(Object, Locked)
    local Frame = Library:GetScrollingParent(Object)
    while Frame do
        Frame.ScrollingEnabled = not Locked
        Frame = Library:GetScrollingParent(Frame.Parent)
    end
end

function Library:LockScrollWhileHeld(Object)
    local Active = false

    local function Release()
        if not Active then
            return
        end
        Active = false
        Library:SetScrollLocked(Object, false)
    end

    Object.InputBegan:Connect(function(Input)
        if not Library:IsTapInput(Input) then
            return
        end

        Active = true
        Library:SetScrollLocked(Object, true)

        local Connection
        Connection = Input.Changed:Connect(function()
            if Input.UserInputState == Enum.UserInputState.End then
                Connection:Disconnect()
                Release()
            end
        end)
        task.delay(10, Release)
    end)

    Library:OnUnload(Release)
end

function Library:ConnectTap(Object, Callback)
    Object.InputBegan:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 then
            Callback(Input)
            return
        end
        if Input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        local Scrolling = Library:GetScrollingParent(Object)
        local StartPosition = Input.Position
        local StartCanvas = Scrolling and Scrolling.CanvasPosition or Vector2.zero
        local Moved = false

        local Connection
        Connection = Input.Changed:Connect(function()
            if (Input.Position - StartPosition).Magnitude > 8 then
                Moved = true
            end

            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end
            Connection:Disconnect()

            if Moved then
                return
            end
            if Scrolling and (Scrolling.CanvasPosition - StartCanvas).Magnitude > 2 then
                return
            end
            if Library:IsScrollRecent() then
                return
            end

            Callback(Input)
        end)
    end)
end

function Library:MakeWheelScrollable(Frame)
    if not Frame or Frame:GetAttribute('WheelScroll') then
        return
    end

    Frame:SetAttribute('WheelScroll', true)
    local SmoothTarget = nil
    local SmoothTween = nil
    local IdleToken = 0
    Library:TrackedConnect(InputService.InputChanged, function(Input)
        if Input.UserInputType ~= Enum.UserInputType.MouseWheel then
            return
        end
        if not Frame.Visible or not Frame.Parent then
            return
        end
        if not Library:IsMouseOverFrame(Frame) then
            return
        end

        local Smooth = Library.AnimationsEnabled()
        if Frame.ScrollingDirection == Enum.ScrollingDirection.Y then
            local MaxY = math.max(Frame.AbsoluteCanvasSize.Y - Frame.AbsoluteSize.Y, 0)
            if MaxY <= 0 then
                return
            end
            local BaseY = Smooth and SmoothTarget and SmoothTarget.Y or Frame.CanvasPosition.Y
            local Y = math.clamp(BaseY - Input.Position.Y * 24, 0, MaxY)
            if Smooth then
                SmoothTarget = Vector2.new(Frame.CanvasPosition.X, Y)
                if SmoothTween then
                    pcall(function() SmoothTween:Cancel() end)
                end
                SmoothTween = Library:Tween(Frame, Library:GetAnimationDuration(0.16), { CanvasPosition = SmoothTarget }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                IdleToken = IdleToken + 1
                local Token = IdleToken
                task.delay(Library:GetAnimationDuration(0.16) + 0.06, function()
                    if IdleToken == Token then
                        SmoothTarget = nil
                        SmoothTween = nil
                    end
                end)
            else
                Frame.CanvasPosition = Vector2.new(Frame.CanvasPosition.X, Y)
            end
        else
            local Max = math.max(Frame.AbsoluteCanvasSize.X - Frame.AbsoluteSize.X, 0)
            if Max <= 0 then
                return
            end
            local BaseX = Smooth and SmoothTarget and SmoothTarget.X or Frame.CanvasPosition.X
            local X = math.clamp(BaseX - Input.Position.Y * 24, 0, Max)
            if Smooth then
                SmoothTarget = Vector2.new(X, Frame.CanvasPosition.Y)
                if SmoothTween then
                    pcall(function() SmoothTween:Cancel() end)
                end
                SmoothTween = Library:Tween(Frame, Library:GetAnimationDuration(0.16), { CanvasPosition = SmoothTarget }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                IdleToken = IdleToken + 1
                local Token = IdleToken
                task.delay(Library:GetAnimationDuration(0.16) + 0.06, function()
                    if IdleToken == Token then
                        SmoothTarget = nil
                        SmoothTween = nil
                    end
                end)
            else
                Frame.CanvasPosition = Vector2.new(X, Frame.CanvasPosition.Y)
            end
        end
    end)
end

function Library:CreateTabBoxBar(Parent)
    local Bar = Library:Create('ScrollingFrame', {
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 0, 0, 1);
        Size = UDim2.new(1, 0, 0, 18);
        CanvasSize = UDim2.new(0, 0, 0, 0);
        CanvasPosition = Vector2.new(0, 0);
        ScrollingDirection = Enum.ScrollingDirection.X;
        ElasticBehavior = Enum.ElasticBehavior.Never;
        TopImage = '';
        BottomImage = '';
        ScrollBarThickness = Library.TabBoxScrollBarThickness;
        ScrollBarImageColor3 = Library.AccentColor;
        ZIndex = 5;
        Parent = Parent;
    });
    Bar:SetAttribute('TabBoxScroll', true)
    Library:AddToRegistry(Bar, {
        ScrollBarImageColor3 = 'AccentColor';
    })
    Library:MakeWheelScrollable(Bar)

    local Layout = Library:Create('UIListLayout', {
        FillDirection = Enum.FillDirection.Horizontal;
        HorizontalAlignment = Enum.HorizontalAlignment.Left;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Parent = Bar;
    })

    local List = { Bar = Bar; Layout = Layout; Buttons = {}; Labels = {}; Widths = {} }

    function List:LayoutButtons()
        local Count = #self.Buttons
        if Count == 0 then
            Bar.CanvasSize = UDim2.new(0, 0, 0, 0)
            return
        end

        local Available = Bar.AbsoluteSize.X
        local Total = 0

        for Index = 1, Count do
            local Text = self.Labels[Index].Text or ''
            local IconWidth = self.Buttons[Index]:GetAttribute('LibraryTabIcon') and 15 or 0
            local Width = math.max(Library:GetTextBounds(Text, Library.Font, Library.FontSize) + 10 + IconWidth, 34)
            self.Widths[Index] = Width
            Total = Total + Width
        end

        --Share the full width when every label fits, otherwise scroll the bar.
        local Scrolling = Available <= 0 or Total > Available - 1

        for Index = 1, Count do
            local Width = Scrolling and self.Widths[Index] or math.max((Available - 1) / Count, 0)
            self.Buttons[Index].Size = UDim2.new(0, Width, 1, -1)
        end

        if Scrolling then
            Bar.CanvasSize = UDim2.new(0, Total, 0, 0)
        else
            Bar.CanvasSize = UDim2.new(0, 0, 0, 0)
            Bar.CanvasPosition = Vector2.new(0, Bar.CanvasPosition.Y)
        end
    end

    Library:TrackedConnect(Bar:GetPropertyChangedSignal('AbsoluteSize'), function()
        List:LayoutButtons()
    end)

    return List, Bar
end

function Library:Create(Class, Properties)
    local _Instance = Class;
    if type(Class) == 'string' then
        _Instance = Instance.new(Class);
    end;
    for Property, Value in next, Properties do
        _Instance[Property] = Value;
    end;

    if Library.Outlines == false and _Instance:IsA('GuiObject') and (_Instance.BorderSizePixel or 0) > 0 then
        _Instance:SetAttribute('LibraryBorderSize', _Instance.BorderSizePixel)
        _Instance.BorderSizePixel = 0
    end

    if _Instance:IsA("TextLabel") or _Instance:IsA("TextBox") or _Instance:IsA("TextButton") then
        if Properties.Font == nil then
            _Instance.Font = Library.Font
        end

        if Properties.TextSize then
            _Instance:SetAttribute("FontSizeOffset", Properties.TextSize - Library.FontSize)
        else
            _Instance:SetAttribute("FontSizeOffset", 0)
        end
    end

    Library:AddCorner(_Instance)

    if _Instance:IsA('ScrollingFrame') then
        Library:WatchScroll(_Instance)
    end

    return _Instance;
end;

function Library:LoadIcons(Module, Provider)
    if Module then
        Library.Icons.Module = Module
        Library.Icons.Loaded = true
    elseif not Library.Icons.Loaded then
        local Success, Result = pcall(function()
            return loadstring(game:HttpGet(Library.Icons.Source))()
        end)
        if not Success or not Result then
            return false
        end
        Library.Icons.Module = Result
        Library.Icons.Loaded = true
    end

    if Provider then
        Library.Icons.Provider = Provider
    end

    if Library.Icons.Module then
        pcall(function()
            Library.Icons.Module.SetProvider(Library.Icons.Provider)
        end)
    end

    return Library.Icons.Module ~= nil
end

function Library:SetIconProvider(Provider)
    Library.Icons.Provider = Provider
    if Library.Icons.Module then
        pcall(function()
            Library.Icons.Module.SetProvider(Provider)
        end)
        Library.Icons.Loaded = true
        return true
    end
    return Library:LoadIcons(nil, Provider)
end

function Library:SetIcon(Object, Name, Fallback)
    if not Object or type(Name) ~= 'string' then
        return false
    end

    Object:SetAttribute('LibraryIcon', Name)

    if not Library.Icons.Loaded then
        Library:LoadIcons()
    end

    local Module = Library.Icons.Module
    if Module then
        local Success = pcall(function()
            Module.SetIcon(Object, Name, Library.Icons.Provider)
        end)
        if Success then
            return true
        end
    end

    if Fallback then
        if Object:IsA('TextLabel') or Object:IsA('TextButton') then
            Object.Text = Fallback
        elseif Object:IsA('ImageLabel') or Object:IsA('ImageButton') then
            Object.Image = ''
        end
    end

    return false
end

function Library:CreateIcon(Name, Properties, Fallback)
    local Icon = Library:Create('TextLabel', {
        BackgroundTransparency = 1;
        Size = UDim2.fromOffset(16, 16);
        Text = Fallback or '';
        TextColor3 = Library.FontColor;
        TextSize = 16;
        TextXAlignment = Enum.TextXAlignment.Center;
        TextYAlignment = Enum.TextYAlignment.Center;
        ZIndex = 8;
    })
    Library:AddToRegistry(Icon, { TextColor3 = 'FontColor' });
    Icon:SetAttribute('LibraryIcon', Name);
    Library:Create(Icon, Properties or {});
    task.spawn(function()
        Library:SetIcon(Icon, Name, Fallback)
    end)
    return Icon
end

function Library:SetIconColor(Object, Color)
    if not Object or typeof(Color) ~= 'Color3' then
        return false
    end
    Library:SetRegistryColor(Object, 'TextColor3', Color)
    return true
end

function Library:RemoveIcon(Object)
    if not Object then
        return
    end
    if Library.RegistryMap[Object] then
        Library:RemoveFromRegistry(Object)
    end
    pcall(function()
        Object:Destroy()
    end)
end

function Library:AddIcon(Input, Name, Options)
    if Input == nil or type(Name) ~= 'string' then
        return nil
    end
    if type(Options) == 'string' then
        Options = { Fallback = Options }
    end
    Options = Options or {}
    if type(Input) == 'table' and type(Input.SetIcon) == 'function' then
        Input:SetIcon(Name, Options.Fallback)
        if typeof(Options.Color) == 'Color3' then
            Input:SetIconColor(Options.Color)
        end
        return Input.IconObject, Input
    end
    local SizeValue = Options.Size
    local Size = tonumber(SizeValue) or 16
    local AnchorPoint = Vector2.new(0, 0.5)
    local Position = UDim2.new(0, 5, 0.5, 0)
    if Options.Side == 'Right' or Options.Side == 'Center' then
        AnchorPoint = Vector2.new(1, 0.5)
        Position = UDim2.new(1, -5, 0.5, 0)
    end
    if typeof(Options.AnchorPoint) == 'Vector2' then
        AnchorPoint = Options.AnchorPoint
    end
    if typeof(Options.Position) == 'UDim2' then
        Position = Options.Position
    end
    local Properties = {
        Name = Options.Name or 'Icon';
        BackgroundTransparency = 1;
        AnchorPoint = AnchorPoint;
        Position = Position;
        Size = typeof(SizeValue) == 'UDim2' and SizeValue or UDim2.fromOffset(Size, Size);
        TextSize = tonumber(Options.TextSize) or Size;
        ZIndex = tonumber(Options.ZIndex) or 10;
        Visible = Options.Visible ~= false;
        Parent = Options.Parent or Input;
    }
    local Icon = Library:CreateIcon(Name, Properties, Options.Fallback or Options.IconFallback or '•')
    if typeof(Options.Color) == 'Color3' then
        Library:SetRegistryColor(Icon, 'TextColor3', Options.Color)
    end
    return Icon
end

function Library:AttachHeaderIcon(Target, Host, Label, Config)
    if not Target or not Host then
        return Target
    end
    Config = Config or {}
    if type(Target.SetIcon) ~= 'function' then
        local Size = tonumber(Config.Size) or 14
        local X = tonumber(Config.X) or 4
        local Offset = Size + 2
        local BasePosition = Label and Label.Position
        local BaseSize = Label and Label.Size
        local DefaultFallback = Config.IconFallback or Config.Fallback or '•'

        local function ApplyLayout(Icon, HasIcon)
            if Label and Config.Shift ~= false and BasePosition and BaseSize then
                if HasIcon then
                    Label.Position = UDim2.new(BasePosition.X.Scale, BasePosition.X.Offset + Offset, BasePosition.Y.Scale, BasePosition.Y.Offset)
                    Label.Size = UDim2.new(BaseSize.X.Scale, BaseSize.X.Offset - Offset, BaseSize.Y.Scale, BaseSize.Y.Offset)
                else
                    Label.Position = BasePosition
                    Label.Size = BaseSize
                end
            end
            if Config.OnChange then
                Library:SafeCallback(Config.OnChange, Target, Icon, HasIcon)
            end
        end

        function Target:SetIcon(Name, Fallback)
            if Name == nil or Name == false or Name == '' then
                if self.IconObject then
                    Library:RemoveIcon(self.IconObject)
                    self.IconObject = nil
                end
                self.Icon = nil
                ApplyLayout(nil, false)
                return self
            end
            if type(Name) ~= 'string' then
                return self
            end
            self.Icon = Name
            if not self.IconObject or not self.IconObject.Parent then
                local AnchorPoint = typeof(Config.AnchorPoint) == 'Vector2' and Config.AnchorPoint or Vector2.new(0, 0.5)
                local Position = typeof(Config.Position) == 'UDim2' and Config.Position or UDim2.new(0, X, 0.5, 0)
                local Icon = Library:CreateIcon(Name, {
                    Name = 'Icon';
                    BackgroundTransparency = 1;
                    AnchorPoint = AnchorPoint;
                    Position = Position;
                    Size = UDim2.fromOffset(Size, Size);
                    TextSize = Size;
                    ZIndex = tonumber(Config.ZIndex) or 9;
                    Parent = Host;
                }, Fallback or DefaultFallback)
                Library:AddToRegistry(Icon, { TextColor3 = 'FontColor' })
                if typeof(self.IconColor) == 'Color3' then
                    Library:SetRegistryColor(Icon, 'TextColor3', self.IconColor)
                end
                self.IconObject = Icon
                if Config.OnIcon then
                    Library:SafeCallback(Config.OnIcon, self, Icon)
                end
                ApplyLayout(Icon, true)
            else
                local Icon = self.IconObject
                task.spawn(function()
                    if Icon and Icon.Parent then
                        Library:SetIcon(Icon, Name, Fallback or DefaultFallback)
                    end
                end)
            end
            if self.IconObject then
                self.IconObject.Visible = self.Visible ~= false
            end
            return self
        end

        function Target:GetIcon()
            return self.Icon
        end

        function Target:RemoveIcon()
            return self:SetIcon(nil)
        end

        function Target:SetIconColor(Color)
            if typeof(Color) ~= 'Color3' then
                return self
            end
            self.IconColor = Color
            if self.IconObject then
                Library:SetRegistryColor(self.IconObject, 'TextColor3', Color)
            end
            return self
        end
    end

    if typeof(Config.IconColor) == 'Color3' then
        Target:SetIconColor(Config.IconColor)
    end
    if Config.Icon ~= nil and Config.Icon ~= false and Config.Icon ~= '' then
        Target:SetIcon(Config.Icon, Config.IconFallback or Config.Fallback)
    end
    return Target
end

function Library:SetupGroupboxIcon(Groupbox, BoxOuter, BoxInner, GroupboxLabel, Info)
    Info = Info or {}
    Groupbox.Outer = Groupbox.Outer or BoxOuter
    Groupbox.Inner = Groupbox.Inner or BoxInner
    Groupbox.Frame = Groupbox.Frame or BoxOuter
    Groupbox.Label = Groupbox.Label or GroupboxLabel
    Groupbox.Name = Groupbox.Name or Info.Name
    Groupbox.CustomIcon = Info.Icon ~= nil and Info.Icon ~= false and Info.Icon ~= ''
    if not Groupbox.SetTitle then
        function Groupbox:SetTitle(Title)
            self.Name = tostring(Title or '')
            if Library.UpdateGroupboxSkin then
                Library:UpdateGroupboxSkin(self)
            elseif GroupboxLabel then
                GroupboxLabel.Text = self.Uppercase and self.Name:upper() or self.Name
            end
            return self
        end
    end
    if not Groupbox.GetTitle then
        function Groupbox:GetTitle()
            return self.Name
        end
    end
    Library:AttachHeaderIcon(Groupbox, BoxInner, GroupboxLabel, {
        X = 4;
        Size = 14;
        Shift = true;
        ZIndex = 5;
        Icon = Info.Icon;
        IconFallback = Info.IconFallback;
        IconColor = Info.IconColor;
    })
    return Groupbox
end

function Library:ApplyTextStroke(Inst)
    Inst.TextStrokeTransparency = 1;

    if not Library.TextOutlines then
        return
    end

    Library:Create('UIStroke', {
        Color = Color3.new(0, 0, 0);
        Thickness = 1;
        LineJoinMode = Enum.LineJoinMode.Miter;
        Parent = Inst;
    });
end;

function Library:ApplyGlow(Inst)

end;

function Library:CreateLabel(Properties, IsHud)
    local _Instance = Library:Create('TextLabel', {
        BackgroundTransparency = 1;
        Font = Library.Font;
        TextColor3 = Library.FontColor;
        TextSize = Library.FontSize + 2;
        TextStrokeTransparency = 1;
    });
    Library:ApplyTextStroke(_Instance);

    Library:AddToRegistry(_Instance, {
        TextColor3 = 'FontColor';
    }, IsHud);
    return Library:Create(_Instance, Properties);
end;

function Library:MakeDraggable(Instance, Cutoff, IsWindow)
    Instance.Active = true;
    Instance.InputBegan:Connect(function(Input)
        if Library.Locked or Instance:GetAttribute('LibraryLocked') then
            return
        end

        if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
            local StartPos = Instance.Position
            local DragStart = Input.Position

            if (DragStart.Y - Instance.AbsolutePosition.Y) > (Cutoff or 40) then
                return
            end

            local Dragging = true
            local HasMoved = false
            local Wireframe = nil
            local ChangedConn, EndedConn
            local SkinWireframe = Library.GetSkinOption == nil or Library:GetSkinOption('WireframeDrag', true) ~= false
            local UseWireframe = IsWindow and Library.WireframeDrag and SkinWireframe
            local AnimScale = IsWindow and Instance:FindFirstChildOfClass('UIScale')
            if AnimScale and Library.AnimationsEnabled() then
                Library:Tween(AnimScale, Library:GetAnimationDuration(0.16), { Scale = 1.012 })
            end

            ChangedConn = Library:TrackedConnect(InputService.InputChanged, function(Change)
                if Change.UserInputType == Enum.UserInputType.MouseMovement or Change == Input then
                    local Delta = Change.Position - DragStart
                    
                    if UseWireframe then
                        if not HasMoved and Delta.Magnitude > 2 then
                            HasMoved = true
                            
                            Wireframe = Library:Create("Frame", {
                                Size = Instance.Size,
                                Position = Instance.Position,
                                AnchorPoint = Instance.AnchorPoint,
                                BackgroundTransparency = 1,
                                Active = false,
                                ZIndex = 100000,
                                Parent = ScreenGui
                            })
                         
                            local stroke = Library:Create("UIStroke", {
                                Color = Library.AccentColor,
                                Thickness = 1,
                                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                                Parent = Wireframe
                            })
                        end
                        
                        if HasMoved and Wireframe then
                            Wireframe.Position = UDim2.new(
                                StartPos.X.Scale, StartPos.X.Offset + Delta.X,
                                StartPos.Y.Scale, StartPos.Y.Offset + Delta.Y
                            )
                        end
                    else
                        Instance.Position = UDim2.new(
                            StartPos.X.Scale, StartPos.X.Offset + Delta.X,
                            StartPos.Y.Scale, StartPos.Y.Offset + Delta.Y
                        )
                    end
                end
            end)

            EndedConn = Library:TrackedConnect(InputService.InputEnded, function(EndInput)
                if EndInput == Input or EndInput.UserInputType == Enum.UserInputType.Touch then
                    Dragging = false
                    ChangedConn:Disconnect()
                    EndedConn:Disconnect()
                    
                    if UseWireframe and HasMoved and Wireframe then
                        Instance.Position = Wireframe.Position
                        
                        Wireframe:Destroy()
                        Wireframe = nil
                    end
                    if AnimScale and Library.AnimationsEnabled() then
                        Library:Tween(AnimScale, Library:GetAnimationDuration(0.2), { Scale = 1 })
                    end
                end
            end)
        end
    end)
end;

function Library:AddToolTip(InfoStr, HoverInstance)
    local Modern = Library:GetSkinOption('ComponentStyle', 'Default') == 'Modern'
    local TextSize = Modern and math.max(Library.FontSize - 1, 9) or Library.FontSize
    local X, Y = Library:GetTextBounds(InfoStr, Library.Font, TextSize);
    local PadX = Modern and 7 or 3
    local PadY = Modern and 4 or 1
    local Tooltip = Library:Create('Frame', {
        BackgroundColor3 = Library.MainColor,
        BorderColor3 = Library.OutlineColor,

        Size = UDim2.fromOffset(X + PadX * 2 + 1, Y + PadY * 2 + 1),
        ZIndex = 100,
        Parent = Library.PopupGui or Library.ScreenGui,

        Visible = false,
    })
    if Modern then
        Library:SetCorner(Tooltip, 5)
    end

    local Label = Library:CreateLabel({
        Position = UDim2.fromOffset(PadX, PadY),
        Size = UDim2.fromOffset(X, Y);
        TextSize = TextSize;
        Text = InfoStr,
        TextColor3 = Library.FontColor,
        TextXAlignment = Enum.TextXAlignment.Left;
        ZIndex = Tooltip.ZIndex + 1,

        Parent = Tooltip;
    });
    Library:AddToRegistry(Tooltip, {
        BackgroundColor3 = function()
            if Library:GetSkinOption('ComponentStyle', 'Default') == 'Modern' then
                return GetRoleColor('GroupboxColor')
            end
            return Library.MainColor
        end;
        BorderColor3 = 'OutlineColor';
    });
    Library:AddToRegistry(Label, {
        TextColor3 = 'FontColor',
    });
    local IsHovering = false

    HoverInstance.MouseEnter:Connect(function()
        if Library:MouseIsOverOpenedFrame() then
            return
        end

        IsHovering = true

        Tooltip.Position = UDim2.fromOffset(Mouse.X + 15, Mouse.Y + 12)
        Tooltip.Visible = true

        while IsHovering and Tooltip.Parent do
            RunService.Heartbeat:Wait()
            Tooltip.Position = UDim2.fromOffset(Mouse.X + 15, Mouse.Y + 12)
        end
    end)

    HoverInstance.MouseLeave:Connect(function()
        IsHovering = false
        Tooltip.Visible = false
    end)
end

function Library:OnHighlight(HighlightInstance, Instance, Properties, PropertiesDefault, Owner)
    local function ApplyHighlight(Target)
        local Reg = Library.RegistryMap[Instance];
        local Animated = Library.AnimationsEnabled(Owner)
        local Props = {}
        for Property, ColorIdx in next, Target do
            local Color = Library[ColorIdx] or ColorIdx;
            if Reg and Reg.Properties[Property] then
                Reg.Properties[Property] = ColorIdx;
            end
            if Animated and typeof(Color) == 'Color3' and Property ~= 'ZIndex' then
                Props[Property] = Color
            else
                Instance[Property] = Color;
            end
        end
        if next(Props) then
            Library:Tween(Instance, Library:GetAnimationDuration(0.12, Owner), Props, Library:GetAnimationStyle(Owner))
        end
    end

    HighlightInstance.MouseEnter:Connect(function()
        ApplyHighlight(Properties)
    end)

    HighlightInstance.MouseLeave:Connect(function()
        ApplyHighlight(PropertiesDefault)
    end)
end;

local function TrackTouch(Input)
    if Input.UserInputType ~= Enum.UserInputType.Touch then
        return
    end

    Library.LastTouchPosition = Vector2.new(Input.Position.X, Input.Position.Y)
    Library.LastTouchTime = tick()
end

function Library:GetPointerPoint(Input)
    if Input and Input.UserInputType == Enum.UserInputType.Touch then
        return Vector2.new(Input.Position.X, Input.Position.Y)
    end

    if Library.LastTouchPosition and not InputService.MouseEnabled and (tick() - (Library.LastTouchTime or 0)) < 1 then
        return Library.LastTouchPosition
    end

    return Vector2.new(Mouse.X, Mouse.Y)
end

function Library:IsPointOverFrame(Point, Frame)
    if not Frame or not Frame.Parent then
        return false
    end

    local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize
    return Point.X >= AbsPos.X and Point.X <= AbsPos.X + AbsSize.X
        and Point.Y >= AbsPos.Y and Point.Y <= AbsPos.Y + AbsSize.Y
end

function Library:MouseIsOverOpenedFrame(Input)
    local Point = Library:GetPointerPoint(Input)
    for Frame, _ in next, Library.OpenedFrames do
        if Library:IsPointOverFrame(Point, Frame) then
            return true
        end
    end
end

function Library:IsMouseOverFrame(Frame, Input)
    return Library:IsPointOverFrame(Library:GetPointerPoint(Input), Frame)
end

function Library:UpdateDependencyBoxes()
    if Library.LoadingConfig then
        return
    end

    for _, Depbox in next, Library.DependencyBoxes do
        Depbox:Update();
    end;
end;

function Library:MapValue(Value, MinA, MaxA, MinB, MaxB)
    return (1 - ((Value - MinA) / (MaxA - MinA))) * MinB + ((Value - MinA) / (MaxA - MinA)) * MaxB;
end;

function Library:GetTextBounds(Text, Font, Size, Resolution)
    local Bounds = TextService:GetTextSize(Text, Size, Font, Resolution or Vector2.new(1920, 1080))
    return Bounds.X, Bounds.Y
end;

function Library:GetDarkerColor(Color)
    local H, S, V = Color3.toHSV(Color);
    return Color3.fromHSV(H, S, V / 1.5);
end;

Library.AccentColorDark = Library:GetDarkerColor(Library.AccentColor);

function Library:AddToRegistry(Instance, Properties, IsHud)
    local Idx = #Library.Registry + 1;
    local Data = {
        Instance = Instance;
        Properties = Properties;
        Idx = Idx;
    };

    table.insert(Library.Registry, Data);
    Library.RegistryMap[Instance] = Data;

    if IsHud then
        table.insert(Library.HudRegistry, Data);
    end;
end;

function Library:RemoveFromRegistry(Instance)
    local Data = Library.RegistryMap[Instance];

    if Data then
        for Idx = #Library.Registry, 1, -1 do
            if Library.Registry[Idx] == Data then
                table.remove(Library.Registry, Idx);
            end;
        end;

        for Idx = #Library.HudRegistry, 1, -1 do
            if Library.HudRegistry[Idx] == Data then
                table.remove(Library.HudRegistry, Idx);
            end;
        end;

        Library.RegistryMap[Instance] = nil;
    end;
end;

local GradientableProperties = {
    BackgroundColor3 = true;
    TextColor3 = true;
    ImageColor3 = true;
}

local GradientableStrokeProperties = {
    Color = true;
}

function Library:UpdateColorsUsingRegistry()
    Library.ThemeGradients = Library.ThemeGradients or {}
    Library.ThemeGradientObjects = Library.ThemeGradientObjects or {}
    Library:ApplySkinRoleColors()

    for Idx, Object in next, Library.Registry do
        for Property, ColorIdx in next, Object.Properties do
            local Target = Object.Instance
            local SourceIdx = ColorIdx
            if type(SourceIdx) == 'string' and RoleColorAliases[SourceIdx] then
                if not Library.SkinColors[SourceIdx] then
                    SourceIdx = RoleColorAliases[SourceIdx]
                end
            end
            if type(SourceIdx) == 'string' then
                local Sequence = Library.ThemeGradients[SourceIdx]
                local CanGradient = Target and ((GradientableProperties[Property] and Target:IsA('GuiObject')) or (GradientableStrokeProperties[Property] and Target:IsA('UIStroke')))
                if Sequence and CanGradient then
                    local Entry = Library.ThemeGradientObjects[Target]
                    local Gradient = Entry and Entry.Gradient
                    if not Gradient or not Gradient.Parent then
                        local HasOther = false
                        for _, Child in next, Target:GetChildren() do
                            if Child:IsA('UIGradient') and not Child:GetAttribute('ThemeGradient') then
                                HasOther = true
                                break
                            end
                        end
                        if not HasOther then
                            Gradient = Instance.new('UIGradient')
                            Gradient.Name = 'ThemeGradient'
                            Gradient:SetAttribute('ThemeGradient', true)
                            Gradient.Parent = Target
                        end
                    end
                    if Gradient then
                        Gradient.Color = Sequence
                        Library.ThemeGradientObjects[Target] = { Gradient = Gradient; Property = Property; }
                        Target[Property] = Color3.new(1, 1, 1)
                    else
                        Target[Property] = Library[SourceIdx]
                    end
                else
                    local Entry = Library.ThemeGradientObjects[Target]
                    if Entry and Entry.Property == Property then
                        Library.ThemeGradientObjects[Target] = nil
                        if Entry.Gradient then
                            pcall(function() Entry.Gradient:Destroy() end)
                        end
                    end
                    Target[Property] = Library[SourceIdx]
                end
            elseif type(SourceIdx) == 'function' then
                Object.Instance[Property] = SourceIdx()
            end
        end;
    end;
end

function Library:SetThemeGradient(Field, Sequence)
    Library.ThemeGradients = Library.ThemeGradients or {}
    if typeof(Sequence) == 'ColorSequence' then
        Library.ThemeGradients[Field] = Sequence
    else
        Library.ThemeGradients[Field] = nil
    end
    Library:UpdateColorsUsingRegistry()
end

function Library:GetThemeGradient(Field)
    return Library.ThemeGradients and Library.ThemeGradients[Field]
end

function Library:SetRegistryColor(Instance, Property, Color)
    if not Instance or typeof(Color) ~= 'Color3' then
        return
    end
    local Data = Library.RegistryMap[Instance]
    if not Data then
        Library:AddToRegistry(Instance, {})
        Data = Library.RegistryMap[Instance]
    end
    if not Data then
        return
    end
    Data.Properties[Property] = function()
        return Color
    end
    Instance[Property] = Color
end

function Library:AddComponentAPI(Component, Config)
    Config = Config or {}
    local Info = Config.Info
    local InfoIcon = type(Info) == 'table' and Info.Icon or nil
    local InfoFallback = type(Info) == 'table' and Info.IconFallback or nil
    local InfoColor = type(Info) == 'table' and Info.IconColor or nil
    local InfoSize = type(Info) == 'table' and Info.IconSize or nil
    local Root = Config.Frame or Config.Root or Component.Frame or Component.Outer
    local Label = Config.Label or Component.Label or Component.TextLabel or Component.DisplayLabel
    local Extra = Config.ExtraFrames or {}
    Component.Frame = Component.Frame or Root
    if Label and not Component.Label then
        Component.Label = Label
    end
    if Config.Groupbox then
        Component.Groupbox = Component.Groupbox or Config.Groupbox
    end
    Component.Properties = Component.Properties or {}
    Component.Enabled = Component.Enabled ~= false
    Component.Visible = Component.Visible ~= false
    Component.Destroyed = Component.Destroyed or false
    if Config.Text ~= nil and Component.Text == nil then
        Component.Text = Config.Text
    end
    local DesiredIcon = InfoIcon or Config.Icon or Component.Icon
    local DesiredIconFallback = InfoFallback or Config.IconFallback or Component.IconFallback
    local DesiredIconColor = InfoColor or Config.IconColor or Component.IconColor
    local DesiredIconSize = tonumber(InfoSize or Config.IconSize or Component.IconSize)
    if DesiredIconSize then
        Component.IconSize = DesiredIconSize
    end
    if typeof(DesiredIconColor) == 'Color3' then
        Component.IconColor = DesiredIconColor
    end
    if DesiredIconFallback ~= nil then
        Component.IconFallback = DesiredIconFallback
    end

    local function ApplyAnimationInfo(Target, Data)
        if type(Data) ~= 'table' then
            return
        end
        Target.AnimationConfig = Target.AnimationConfig or {}
        local AnimConfig = Target.AnimationConfig
        local Source = type(Data.Animation) == 'table' and Data.Animation or nil
        if Source then
            if type(Source.Enabled) == 'boolean' then
                AnimConfig.Enabled = Source.Enabled
            elseif type(Source.Animations) == 'boolean' then
                AnimConfig.Enabled = Source.Animations
            end
            local Speed = tonumber(Source.Speed or Source.AnimationSpeed)
            if Speed and Speed > 0 then
                AnimConfig.Speed = Speed
            end
            local Style = Source.Style
            if Style == nil then
                Style = Source.AnimationStyle
            end
            if Style == false then
                AnimConfig.Style = nil
            elseif Style ~= nil then
                local Resolved = Library:ResolveEasingStyle(Style)
                if Resolved then
                    AnimConfig.Style = Resolved
                end
            end
        end
        if type(Data.Animations) == 'boolean' then
            AnimConfig.Enabled = Data.Animations
        end
        local Speed = tonumber(Data.AnimationSpeed)
        if Speed and Speed > 0 then
            AnimConfig.Speed = Speed
        end
        if Data.AnimationStyle ~= nil then
            if Data.AnimationStyle == false then
                AnimConfig.Style = nil
            else
                local Resolved = Library:ResolveEasingStyle(Data.AnimationStyle)
                if Resolved then
                    AnimConfig.Style = Resolved
                end
            end
        end
    end
    ApplyAnimationInfo(Component, Info)

    local function Resize()
        if Component.Groupbox and Component.Groupbox.Resize then
            Component.Groupbox:Resize()
        end
    end

    local function ApplyEnabled()
        local Enabled = Component.Enabled ~= false
        if Root then
            pcall(function() Root.Active = Enabled end)
        end
        if Label then
            pcall(function() Label.TextTransparency = Enabled and 0 or 0.5 end)
        end
        if Config.EnabledHandler then
            Library:SafeCallback(Config.EnabledHandler, Component, Enabled)
        end
    end

    if not Component.SetVisible then
        function Component:SetVisible(Visible)
            Visible = Visible ~= false
            self.Visible = Visible
            if Root then
                Root.Visible = Visible
            end
            for _, Frame in next, Extra do
                if Frame then
                    pcall(function() Frame.Visible = Visible end)
                end
            end
            if self.IconObject then
                self.IconObject.Visible = Visible
            end
            if Config.OnVisibility then
                Library:SafeCallback(Config.OnVisibility, self, Visible)
            end
            Resize()
            return self
        end
    end
    if not Component.Show then
        function Component:Show()
            return self:SetVisible(true)
        end
    end
    if not Component.Hide then
        function Component:Hide()
            return self:SetVisible(false)
        end
    end
    if not Component.ToggleVisible then
        function Component:ToggleVisible()
            return self:SetVisible(not self.Visible)
        end
    end
    if not Component.SetAnimation then
        function Component:SetAnimation(Config)
            if type(Config) == 'number' then
                Config = { Speed = Config }
            end
            if type(Config) ~= 'table' then
                return self
            end
            local Data = {}
            if type(Config.Enabled) == 'boolean' then
                Data.Animations = Config.Enabled
            end
            if type(Config.Animations) == 'boolean' then
                Data.Animations = Config.Animations
            end
            local Speed = Config.Speed
            if Speed == nil then
                Speed = Config.AnimationSpeed
            end
            if Speed ~= nil then
                Data.AnimationSpeed = Speed
            end
            local Style = Config.Style
            if Style == nil then
                Style = Config.AnimationStyle
            end
            if Style ~= nil then
                Data.AnimationStyle = Style
            end
            if type(Config.Animation) == 'table' then
                Data.Animation = Config.Animation
            end
            ApplyAnimationInfo(self, Data)
            return self
        end
    end
    if not Component.GetAnimation then
        function Component:GetAnimation()
            local Source = self.AnimationConfig or {}
            return {
                Enabled = Source.Enabled;
                Speed = Source.Speed;
                Style = Source.Style;
            }
        end
    end
    if not Component.SetEnabled then
        function Component:SetEnabled(Enabled)
            self.Enabled = Enabled ~= false
            self.Disabled = not self.Enabled
            ApplyEnabled()
            return self
        end
    end
    if not Component.SetText then
        function Component:SetText(Text)
            Text = tostring(Text)
            self.Text = Text
            if Config.SetText then
                Library:SafeCallback(Config.SetText, self, Text)
            elseif Label then
                Label.Text = Text
            end
            return self
        end
    end
    if not Component.GetText then
        function Component:GetText()
            if self.Text ~= nil then
                return self.Text
            end
            if Label then
                return Label.Text
            end
            return ''
        end
    end
    if not Component.GetValue then
        function Component:GetValue()
            return self.Value
        end
    end
    if not Component.SetValue then
        function Component:SetValue(Value)
            self.Value = Value
            if self.Refresh then
                self:Refresh()
            end
            Library:SafeCallback(self.Callback, Value)
            Library:SafeCallback(self.Changed, Value)
            return self
        end
    end
    if not Component.OnChanged then
        function Component:OnChanged(Func)
            self.Changed = Func
            if type(Func) == 'function' then
                Func(self.Value)
            end
            return self
        end
    end
    if not Component.Refresh then
        function Component:Refresh()
            if Config.Refresh then
                Library:SafeCallback(Config.Refresh, self)
            end
            if type(self.Display) == 'function' then
                pcall(self.Display, self)
            elseif type(self.Update) == 'function' then
                pcall(self.Update, self)
            end
            return self
        end
    end
    if not Component.SetColor then
        function Component:SetColor(Color)
            if typeof(Color) ~= 'Color3' then
                return self
            end
            self.MainColor = Color
            if Config.SetColor then
                Library:SafeCallback(Config.SetColor, self, Color)
            else
                local Target = Config.ColorTarget or Root
                if Target then
                    Library:SetRegistryColor(Target, 'BackgroundColor3', Color)
                end
            end
            return self
        end
    end
    if not Component.GetColor then
        function Component:GetColor()
            local Target = Config.ColorTarget or Root
            return self.MainColor or (Target and Target.BackgroundColor3)
        end
    end
    if not Component.SetAccentColor then
        function Component:SetAccentColor(Color)
            if typeof(Color) ~= 'Color3' then
                return self
            end
            self.AccentColor = Color
            if Config.SetAccentColor then
                Library:SafeCallback(Config.SetAccentColor, self, Color)
            elseif Config.AccentTarget then
                Library:SetRegistryColor(Config.AccentTarget, 'BackgroundColor3', Color)
            end
            return self
        end
    end
    if not Component.SetTextColor then
        function Component:SetTextColor(Color)
            if typeof(Color) ~= 'Color3' then
                return self
            end
            self.TextColor = Color
            if Config.SetTextColor then
                Library:SafeCallback(Config.SetTextColor, self, Color)
            elseif Label then
                Library:SetRegistryColor(Label, 'TextColor3', Color)
            end
            return self
        end
    end
    if not Component.SetCornerRadius then
        function Component:SetCornerRadius(Radius)
            self.CornerRadius = Radius
            local Target = Config.CornerTarget or Config.ColorTarget or Root
            if Target then
                Library:SetCorner(Target, Radius)
            end
            if Config.SetCornerRadius then
                Library:SafeCallback(Config.SetCornerRadius, self, Radius)
            end
            return self
        end
    end
    if not Component.SetTransparency then
        function Component:SetTransparency(Value)
            Value = math.clamp(tonumber(Value) or 0, 0, 1)
            self.Transparency = Value
            local Target = Config.TransparencyTarget or Config.ColorTarget or Root
            if Target then
                pcall(function() Target.BackgroundTransparency = Value end)
            end
            if Config.SetTransparency then
                Library:SafeCallback(Config.SetTransparency, self, Value)
            end
            return self
        end
    end
    if not Component.SetPosition then
        function Component:SetPosition(X, Y)
            if not Root then
                return self
            end
            if typeof(X) == 'UDim2' then
                Root.Position = X
            elseif tonumber(X) and tonumber(Y) then
                Root.Position = UDim2.fromOffset(tonumber(X), tonumber(Y))
            end
            return self
        end
    end
    if not Component.GetPosition then
        function Component:GetPosition()
            if Root then
                return Root.Position.X.Offset, Root.Position.Y.Offset
            end
            return 0, 0
        end
    end
    if not Component.SetSize then
        function Component:SetSize(Size)
            if not Root then
                return self
            end
            if typeof(Size) == 'UDim2' then
                Root.Size = Size
            elseif tonumber(Size) then
                local Old = Root.Size
                Root.Size = UDim2.new(Old.X.Scale, Old.X.Offset, 0, tonumber(Size))
            end
            self.Size = Root.Size
            if Config.SetSize then
                Library:SafeCallback(Config.SetSize, self, Size)
            end
            Resize()
            return self
        end
    end
    if not Component.GetSize then
        function Component:GetSize()
            return Root and Root.Size
        end
    end
    if not Component.OnHover then
        function Component:OnHover(Func)
            self.HoverCallback = Func
            if not self.HoverConnection and Root then
                local Success, Connection = pcall(function()
                    return Root.MouseEnter:Connect(function()
                        if self.Enabled ~= false and self.HoverCallback then
                            Library:SafeCallback(self.HoverCallback, self)
                        end
                    end)
                end)
                if Success then
                    self.HoverConnection = Connection
                end
            end
            return self
        end
    end
    if not Component.OnLeave then
        function Component:OnLeave(Func)
            self.LeaveCallback = Func
            if not self.LeaveConnection and Root then
                local Success, Connection = pcall(function()
                    return Root.MouseLeave:Connect(function()
                        if self.LeaveCallback then
                            Library:SafeCallback(self.LeaveCallback, self)
                        end
                    end)
                end)
                if Success then
                    self.LeaveConnection = Connection
                end
            end
            return self
        end
    end
    if not Component.SetTheme then
        function Component:SetTheme(Theme)
            if type(Theme) ~= 'table' then
                return self
            end
            self.Theme = Theme
            if typeof(Theme.BackgroundColor) == 'Color3' then
                self:SetColor(Theme.BackgroundColor)
            elseif typeof(Theme.MainColor) == 'Color3' then
                self:SetColor(Theme.MainColor)
            end
            if typeof(Theme.TextColor) == 'Color3' then
                self:SetTextColor(Theme.TextColor)
            elseif typeof(Theme.FontColor) == 'Color3' then
                self:SetTextColor(Theme.FontColor)
            end
            if typeof(Theme.AccentColor) == 'Color3' then
                self:SetAccentColor(Theme.AccentColor)
            end
            if Label then
                if tonumber(Theme.FontSize) then
                    Label.TextSize = tonumber(Theme.FontSize)
                end
                if Theme.Font ~= nil then
                    pcall(function() Label.Font = ResolveFont(Theme.Font) end)
                end
            end
            return self
        end
    end
    local function GetIconParent()
        if Config.IconParent ~= nil then
            if type(Config.IconParent) == 'function' then
                local Success, Parent = pcall(Config.IconParent, Component)
                if Success and Parent then
                    return Parent
                end
            elseif Config.IconParent then
                return Config.IconParent
            end
        end
        if Component.IconParent then
            return Component.IconParent
        end
        if Label then
            return Label
        end
        return Root
    end

    local function ApplyDefaultIconLayout(Icon)
        if not Icon then
            return
        end
        if Label and Icon.Parent == Label then
            Icon.AnchorPoint = Vector2.new(1, 0.5)
            Icon.Position = UDim2.new(1, -1, 0.5, 0)
        else
            Icon.AnchorPoint = Vector2.new(0, 0.5)
            Icon.Position = UDim2.new(0, 3, 0.5, 0)
        end
    end

    local function ApplyIconState(Icon, HasIcon)
        if Config.OnIcon then
            Library:SafeCallback(Config.OnIcon, Component, Icon, HasIcon)
        end
    end

    if not Component.SetIcon then
        function Component:SetIcon(IconName, Fallback)
            if IconName == nil or IconName == false or IconName == '' then
                return self:RemoveIcon()
            end
            if type(IconName) ~= 'string' then
                return self
            end
            local StoredFallback = Fallback or self.IconFallback or Config.IconFallback or '•'
            local Icon = self.IconObject
            if not Icon or not Icon.Parent then
                local Parent = GetIconParent()
                if not Parent then
                    return self
                end
                local Size = tonumber(self.IconSize or Config.IconSize) or (Config.Label and 12 or 14)
                Icon = Library:CreateIcon(IconName, {
                    Name = 'Icon';
                    BackgroundTransparency = 1;
                    AnchorPoint = Vector2.new(1, 0.5);
                    Position = UDim2.new(1, -1, 0.5, 0);
                    Size = UDim2.fromOffset(Size, Size);
                    TextSize = Size;
                    ZIndex = tonumber(Config.IconZIndex) or ((Label and Label.ZIndex or 7) + 2);
                    Parent = Parent;
                }, StoredFallback)
                Library:AddToRegistry(Icon, { TextColor3 = 'FontColor' })
                if typeof(self.IconColor) == 'Color3' then
                    Library:SetRegistryColor(Icon, 'TextColor3', self.IconColor)
                end
                self.IconObject = Icon
                self.Icon = IconName
                self.IconFallback = StoredFallback
                ApplyDefaultIconLayout(Icon)
                ApplyIconState(Icon, true)
                Icon.Visible = self.Visible ~= false
            else
                self.Icon = IconName
                self.IconFallback = StoredFallback
                task.spawn(function()
                    if self.IconObject and self.IconObject.Parent then
                        Library:SetIcon(self.IconObject, IconName, StoredFallback)
                    end
                end)
            end
            Resize()
            return self
        end
    end
    if not Component.GetIcon then
        function Component:GetIcon()
            return self.Icon
        end
    end
    if not Component.RemoveIcon then
        function Component:RemoveIcon()
            if self.IconObject then
                Library:RemoveIcon(self.IconObject)
                self.IconObject = nil
            end
            self.Icon = nil
            ApplyIconState(nil, false)
            Resize()
            return self
        end
    end
    if not Component.SetIconColor then
        function Component:SetIconColor(Color)
            if typeof(Color) ~= 'Color3' then
                return self
            end
            self.IconColor = Color
            if self.IconObject then
                Library:SetRegistryColor(self.IconObject, 'TextColor3', Color)
            end
            return self
        end
    end

    function Component:SetProperty(Property, Value)
        local Method = self['Set' .. tostring(Property)]
        if type(Method) == 'function' and Method ~= self.SetProperty then
            Method(self, Value)
        else
            if Root then
                pcall(function() Root[Property] = Value end)
            end
            if Label then
                pcall(function() Label[Property] = Value end)
            end
            self.Properties[Property] = Value
        end
        return self
    end
    function Component:GetProperty(Property)
        if self.Properties[Property] ~= nil then
            return self.Properties[Property]
        end
        local Method = self['Get' .. tostring(Property)]
        if type(Method) == 'function' and Method ~= self.GetProperty then
            return Method(self)
        end
        if Root then
            local Success, Value = pcall(function() return Root[Property] end)
            if Success then
                return Value
            end
        end
        return self[Property]
    end
    if not Component.Destroy then
        function Component:Destroy()
            if self.Destroyed then
                return self
            end
            self.Destroyed = true
            if Config.OnDestroy then
                Library:SafeCallback(Config.OnDestroy, self)
            end
            local Frames = {}
            if Root then
                table.insert(Frames, Root)
            end
            if self.IconObject then
                table.insert(Frames, self.IconObject)
            end
            for _, Frame in next, Extra do
                if Frame then
                    table.insert(Frames, Frame)
                end
            end
            for _, Frame in next, Config.DestroyFrames or {} do
                if Frame then
                    table.insert(Frames, Frame)
                end
            end
            for _, Frame in next, Frames do
                for _, Descendant in next, Frame:GetDescendants() do
                    Library:RemoveFromRegistry(Descendant)
                end
                Library:RemoveFromRegistry(Frame)
                pcall(function() Frame:Destroy() end)
            end
            for Key, Value in next, Options do
                if Value == self then
                    Options[Key] = nil
                end
            end
            for Key, Value in next, Toggles do
                if Value == self then
                    Toggles[Key] = nil
                end
            end
            Resize()
            return self
        end
    end

    if Component.Enabled == false then
        ApplyEnabled()
    end

    if type(Info) == 'table' then
        if Info.Visible == false then Component:SetVisible(false) end
        if Info.Disabled == true then Component:SetEnabled(false) end
        if typeof(Info.BackgroundColor) == 'Color3' then Component:SetColor(Info.BackgroundColor) end
        if typeof(Info.TextColor) == 'Color3' then Component:SetTextColor(Info.TextColor) end
        if typeof(Info.AccentColor) == 'Color3' then Component:SetAccentColor(Info.AccentColor) end
        if tonumber(Info.Transparency) then Component:SetTransparency(tonumber(Info.Transparency)) end
        if Info.CornerRadius ~= nil then Component:SetCornerRadius(Info.CornerRadius) end
        if typeof(Info.Size) == 'UDim2' then Component:SetSize(Info.Size) end
        if Label then
            if tonumber(Info.TextSize) then Label.TextSize = tonumber(Info.TextSize) end
            if Info.Font ~= nil then pcall(function() Label.Font = ResolveFont(Info.Font) end) end
        end
        if type(Info.OnHover) == 'function' then Component:OnHover(Info.OnHover) end
        if type(Info.OnLeave) == 'function' then Component:OnLeave(Info.OnLeave) end
    end

    if DesiredIcon ~= nil and DesiredIcon ~= false and DesiredIcon ~= '' then
        Component:SetIcon(DesiredIcon, DesiredIconFallback)
    end

    if type(Config.OnSkin) == 'function' and not Component.ApplySkinStyle then
        function Component:ApplySkinStyle(Skin)
            Library:SafeCallback(Config.OnSkin, self, Skin or Library.ActiveSkinConfig)
            return self
        end
    end

    if not Component.Destroyed then
        Library.ComponentHandles = Library.ComponentHandles or {}
        table.insert(Library.ComponentHandles, Component)
    end
    if type(Component.ApplySkinStyle) == 'function' then
        Library:SafeCallback(Component.ApplySkinStyle, Component, Library.ActiveSkinConfig)
    end
    Library:RunStyleHooks(Component, 'Component', { Info = Info })

    return Component
end;

function Library:GiveSignal(Signal)
    table.insert(Library.Signals, Signal)
end

function Library:TrackedConnect(Signal, Callback)
    for Index = #Library.Signals, 1, -1 do
        if not Library.Signals[Index].Connected then
            table.remove(Library.Signals, Index)
        end
    end

    local Connection = Signal:Connect(Callback)
    table.insert(Library.Signals, Connection)
    return Connection
end

Library:TrackedConnect(InputService.InputBegan, TrackTouch)
Library:TrackedConnect(InputService.InputChanged, TrackTouch)

function Library:Unload()
    if Library.Unloaded then
        return
    end

    Library.Unloaded = true
    Library.Toggled = false
    Library.ShowCustomCursor = false
    Library.UseCustomCursor = false
    Library.Controller.Focused = nil
    Library.Controller.Picking = false
    Library.Controller.NavCooldown = 0

    local Callbacks = Library.UnloadCallbacks or {}
    Library.UnloadCallbacks = {}

    if type(Library.OnUnload) == 'function' then
        table.insert(Callbacks, Library.OnUnload)
    end
    Library.OnUnload = nil

    for _, Callback in next, Callbacks do
        pcall(Callback)
    end

    for Timer in next, Library.Timers or {} do
        pcall(task.cancel, Timer)
    end
    Library.Timers = {}

    for _, Sound in next, Library.Sounds or {} do
        pcall(function()
            Sound:Stop()
            Sound:Destroy()
        end)
    end
    Library.Sounds = {}

    pcall(function()
        InputService.MouseIconEnabled = true
    end)

    for Idx = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Idx)
        pcall(function()
            Connection:Disconnect()
        end)
    end
    Library.Signals = {}

    for _, Popup in next, Library.Popups or {} do
        pcall(function()
            Popup:Hide()
        end)
    end

    local OpenWarnings = {}
    for Index, Warning in next, Library.Warnings or {} do
        OpenWarnings[Index] = Warning
    end
    for _, Warning in next, OpenWarnings do
        pcall(Warning.Close)
    end
    Library.Warnings = {}

    if Library.BlurEffect then
        Library.BlurEffect.Enabled = false
        Library.BlurEffect.Size = 0
        Library.BlurEffect:Destroy()
        Library.BlurEffect = nil
    end

    for Widget in next, Library.Overlays or {} do
        pcall(Widget.Destroy, Widget)
    end

    local Sections = {}
    for Section in next, Library.Sections or {} do
        table.insert(Sections, Section)
    end
    for _, Section in next, Sections do
        pcall(Section.Destroy, Section)
    end
    Library.Sections = {}

    local Modals = {}
    for Modal in next, Library.Modals or {} do
        table.insert(Modals, Modal)
    end
    for _, Modal in next, Modals do
        pcall(Modal.Destroy, Modal)
    end
    Library.Modals = {}

    for _, PanelGui in next, Library.PanelGuis or {} do
        pcall(function()
            PanelGui:Destroy()
        end)
    end
    Library.PanelGuis = {}
    if Library.ConnectGui then
        Library.ConnectGui:Destroy()
        Library.ConnectGui = nil
    end

    if Library.MobileGui then
        Library.MobileGui:Destroy()
        Library.MobileGui = nil
    end
    if Library.PopupGui then
        Library.PopupGui:Destroy()
        Library.PopupGui = nil
    end
    ScreenGui:Destroy()

    Library.ScreenGui = nil
    Library.MainFrame = nil
    Library.WindowSize = nil
    Library.SaveManager = nil
    Library.Watermark = nil
    Library.WatermarkText = nil
    Library.KeybindFrame = nil
    Library.KeybindContainer = nil
    Library.NotificationArea = nil
    Library.NotifLayout = nil
    Library.UpdateNotifAlignment = nil
    Library.RefreshKeybinds = nil
    Library.ApplyMobileVisuals = nil
    Library.MobileButtons = {}
    Library.MobileLockButton = nil
    Library.MobileConfig.Positions = {}
    Library.TabButtonList = {}
    Library.Focusables = {}
    Library.Popups = {}
    Library.OpenedFrames = {}
    Library.Warnings = {}
    Library.DependencyBoxes = {}
    Library.CustomGuis = {}
    Library.Overlays = {}
    Library.Windows = {}
    Library.Components = {}
    Library.Themes = {}
    Library.Theme = nil
    Library.ThemeGradients = {}
    Library.ThemeGradientObjects = {}
    Library.PickerBlockers = {}
    Library.Labels = {}
    Library.Registry = {}
    Library.RegistryMap = {}
    Library.HudRegistry = {}
    Library.KeyPickerList = {}
    Library.CurrentRainbowColor = nil
    Library.CurrentRainbowHue = nil
    Library.ToggleKeybind = nil
    Library.Icons.Module = nil
    Library.Icons.Loaded = false

    for Key in next, Toggles do
        Toggles[Key] = nil
    end
    for Key in next, Options do
        Options[Key] = nil
    end

    if getgenv().Library == Library then
        getgenv().Library = nil
    end
    if getgenv().Options == Options then
        getgenv().Options = nil
    end
    if getgenv().Toggles == Toggles then
        getgenv().Toggles = nil
    end
end

function Library:OnUnload(Callback)
    if type(Callback) ~= 'function' then
        return
    end

    table.insert(Library.UnloadCallbacks, Callback)
end

Library:GiveSignal(ScreenGui.DescendantRemoving:Connect(function(Instance)
    if Library.RegistryMap[Instance] then
        Library:RemoveFromRegistry(Instance);
    end;
end))

local BaseAddons = {};
do
    local Funcs = {};

    function Funcs:AddColorPicker(Idx, Info)
        local OwnerAddon = self
        local ToggleLabel = self.TextLabel;
        local AddonParent = self.AddonHolder or ToggleLabel;
        assert(Info.Default, 'AddColorPicker: Missing default value.');

        local AllowGradient = Info.AllowGradient ~= false;

        local ColorPicker = {
            Value = Info.Default;
            Transparency = Info.Transparency or 0;
            Type = 'ColorPicker';
            HasTransparency = true;
            Mode = (Info.Mode == 'Gradient' and AllowGradient) and 'Gradient' or 'Solid';
            Title = type(Info.Title) == 'string' and Info.Title or 'Color picker',
            Callback = Info.Callback or function(Color) end;
        };

        function ColorPicker:SetHSVFromRGB(Color)
            local H, S, V = Color3.toHSV(Color);
            ColorPicker.Hue = H;
            ColorPicker.Sat = S;
            ColorPicker.Vib = V;
        end;

        ColorPicker:SetHSVFromRGB(ColorPicker.Value);
        local DisplayFrame = Library:Create('Frame', {
            BackgroundColor3 = ColorPicker.Value;
            BorderColor3 = Library:GetDarkerColor(ColorPicker.Value);
            BorderMode = Enum.BorderMode.Inset;
            Size = UDim2.new(0, 28, 0, 14);
            ZIndex = 6;
            Parent = AddonParent;
        });
        if self.RefreshAddonLayout then
            self:RefreshAddonLayout()
        end
        local CheckerFrame = Library:Create('ImageLabel', {
            BorderSizePixel = 0;
            Size = UDim2.new(0, 27, 0, 13);
            ZIndex = 5;
            Image = 'http://www.roblox.com/asset/?id=12977615774';
            Visible = true;
            Parent = DisplayFrame;
        });
        local DisplayGradient = Library:Create('UIGradient', {
            Enabled = false;
            Parent = DisplayFrame;
        });

        local PickerFrameOuter = Library:Create('Frame', {
            Name = 'Color';
            Active = true;
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderColor3 = Color3.new(0, 0, 0);
            Position = UDim2.fromOffset(DisplayFrame.AbsolutePosition.X, DisplayFrame.AbsolutePosition.Y + 18),
            Size = UDim2.fromOffset(230, (AllowGradient and 304 or 287) + ((Info.Mode == 'Gradient' and AllowGradient) and 58 or 0));
            Visible = false;
            ZIndex = 15;
            Parent = Library.PopupGui or ScreenGui,
        });
        local BaseScale = Library.IsMobile and 0.78 or 1
        local PickerScale = Library:Create('UIScale', {
            Scale = BaseScale;
            Parent = PickerFrameOuter;
        });

        local function GetPickerArea()
            local Origin, BottomInset = Vector2.zero, Vector2.zero
            local Gui = PickerFrameOuter.Parent

            if Gui and Gui:IsA('ScreenGui') and not Gui.IgnoreGuiInset then
                local Success, TopLeft, BottomRight = pcall(function()
                    return game:GetService('GuiService'):GetGuiInset()
                end)

                if Success and typeof(TopLeft) == 'Vector2' then
                    Origin = TopLeft
                    if typeof(BottomRight) == 'Vector2' then
                        BottomInset = BottomRight
                    end
                end
            elseif Gui and not Gui:IsA('ScreenGui') then
                Origin = Gui.AbsolutePosition
            end

            return Origin, BottomInset
        end

        local function GetPickerBounds()
            local Origin, BottomInset = GetPickerArea()
            local Camera = workspace.CurrentCamera
            local Viewport = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
            local Margin = 4

            return Vector2.new(Origin.X + Margin, Origin.Y + Margin),
                Vector2.new(Viewport.X - BottomInset.X - Margin, Viewport.Y - BottomInset.Y - Margin)
        end

        local function UpdatePickerPosition()
            if not PickerFrameOuter.Visible then
                return
            end

            local Min, Max = GetPickerBounds()
            local Origin = GetPickerArea()
            local SizeX, SizeY = PickerFrameOuter.Size.X.Offset, PickerFrameOuter.Size.Y.Offset
            local FitScale = math.min(BaseScale, (Max.X - Min.X) / SizeX, (Max.Y - Min.Y) / SizeY)
            FitScale = math.clamp(FitScale, 0.05, BaseScale)

            if math.abs(PickerScale.Scale - FitScale) > 0.001 then
                PickerScale.Scale = FitScale
            end

            local Width, Height = SizeX * FitScale, SizeY * FitScale
            local AnchorPos, AnchorSize = DisplayFrame.AbsolutePosition, DisplayFrame.AbsoluteSize
            local X = AnchorPos.X
            local Y = AnchorPos.Y + AnchorSize.Y + 4
            local MaxX = math.max(Min.X, Max.X - Width)
            local MaxY = math.max(Min.Y, Max.Y - Height)

            if Y > MaxY then
                local Above = AnchorPos.Y - Height - 4
                if Above >= Min.Y then
                    Y = Above
                end
            end

            PickerFrameOuter.Position = UDim2.fromOffset(
                math.clamp(X, Min.X, MaxX) - Origin.X,
                math.clamp(Y, Min.Y, MaxY) - Origin.Y
            )
        end

        local function ClampPickerToScreen()
            local AbsPos, AbsSize = PickerFrameOuter.AbsolutePosition, PickerFrameOuter.AbsoluteSize
            local SizeX = PickerFrameOuter.Size.X.Offset

            if AbsSize.X <= 0 or SizeX <= 0 or PickerScale.Scale <= 0 then
                return
            end

            local Min, Max = GetPickerBounds()
            local ParentScale = AbsSize.X / SizeX / PickerScale.Scale
            local OffsetX, OffsetY = 0, 0

            if AbsPos.X + AbsSize.X > Max.X then
                OffsetX = (Max.X - (AbsPos.X + AbsSize.X)) / ParentScale
            end
            if AbsPos.X < Min.X then
                OffsetX = (Min.X - AbsPos.X) / ParentScale
            end
            if AbsPos.Y + AbsSize.Y > Max.Y then
                OffsetY = (Max.Y - (AbsPos.Y + AbsSize.Y)) / ParentScale
            end
            if AbsPos.Y < Min.Y then
                OffsetY = (Min.Y - AbsPos.Y) / ParentScale
            end

            if OffsetX ~= 0 or OffsetY ~= 0 then
                PickerFrameOuter.Position = UDim2.fromOffset(
                    PickerFrameOuter.Position.X.Offset + OffsetX,
                    PickerFrameOuter.Position.Y.Offset + OffsetY
                )
            end
        end

        DisplayFrame:GetPropertyChangedSignal('AbsolutePosition'):Connect(UpdatePickerPosition)
        DisplayFrame:GetPropertyChangedSignal('AbsoluteSize'):Connect(UpdatePickerPosition)
        if Library.PopupGui then
            Library:TrackedConnect(Library.PopupGui:GetPropertyChangedSignal('AbsoluteSize'), UpdatePickerPosition)
        end
        Library:GiveSignal(RunService.RenderStepped:Connect(function()
            if PickerFrameOuter.Visible then
                UpdatePickerPosition()
                ClampPickerToScreen()
            end
        end))

        local PickerFrameInner = Library:Create('Frame', {
            Active = true;
            BackgroundColor3 = Library.BackgroundColor;
            BorderColor3 = Library.OutlineColor;
            BorderMode = Enum.BorderMode.Inset;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 16;
            Parent = PickerFrameOuter;
        });
        Library:MarkOutlinePair(PickerFrameOuter, PickerFrameInner)
        local PickerInputBlock = Library:Create('TextButton', {
            Name = 'PickerInputBlock';
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            Text = '';
            AutoButtonColor = false;
            Active = true;
            ZIndex = 16;
            Parent = PickerFrameInner;
        });
        PickerInputBlock.InputBegan:Connect(function() end);

        local PickerBlocker = nil
        do
            local BlockerParent = Library.PopupGui or ScreenGui
            if BlockerParent then
                PickerBlocker = Library:Create('TextButton', {
                    Name = 'ColorPickerBlocker';
                    BackgroundTransparency = 1;
                    BorderSizePixel = 0;
                    Size = UDim2.fromScale(1, 1);
                    Position = UDim2.fromOffset(0, 0);
                    Text = '';
                    AutoButtonColor = false;
                    Active = true;
                    Visible = false;
                    ZIndex = 14;
                    Parent = BlockerParent;
                });
                Library.PickerBlockers[PickerFrameOuter] = PickerBlocker
            end
        end
        local Highlight = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 0, 2);
            ZIndex = 17;
            Parent = PickerFrameInner;
        });
        local SolidModeButton = Library:Create('TextButton', {
            BackgroundColor3 = Library.MainColor;
            BorderColor3 = Library.OutlineColor;
            BorderSizePixel = 1;
            Position = UDim2.fromOffset(4, 21);
            Size = UDim2.new(0.5, -6, 0, 16);
            Font = Library.Font;
            Text = 'Solid';
            TextColor3 = Library.FontColor;
            TextSize = Library.FontSize - 2;
            AutoButtonColor = false;
            ZIndex = 17;
            Parent = PickerFrameInner;
        })
        Library:AddToRegistry(SolidModeButton, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
            TextColor3 = 'FontColor';
        })

        local GradientModeButton = Library:Create('TextButton', {
            BackgroundColor3 = Library.MainColor;
            BorderColor3 = Library.OutlineColor;
            BorderSizePixel = 1;
            Position = UDim2.new(0.5, 2, 0, 21);
            Size = UDim2.new(0.5, -6, 0, 16);
            Font = Library.Font;
            Text = 'Gradient';
            TextColor3 = Library.FontColor;
            TextSize = Library.FontSize - 2;
            AutoButtonColor = false;
            ZIndex = 17;
            Parent = PickerFrameInner;
        })
        Library:AddToRegistry(GradientModeButton, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
            TextColor3 = 'FontColor';
        })

        SolidModeButton.InputBegan:Connect(function(Input)
            if Library:IsTapInput(Input) then
                ColorPicker:SetMode('Solid')
            end
        end)

        GradientModeButton.InputBegan:Connect(function(Input)
            if Library:IsTapInput(Input) then
                ColorPicker:SetMode('Gradient')
            end
        end)

        local SatVibMapOuter = Library:Create('Frame', {
            Active = true;
            BorderColor3 = Color3.new(0, 0, 0);
            Position = UDim2.new(0, 4, 0, 42);
            Size = UDim2.new(0, 200, 0, 200);
            ZIndex = 17;
            Parent = PickerFrameInner;
        });
        local SatVibMapInner = Library:Create('Frame', {
            Active = true;
            BackgroundColor3 = Library.BackgroundColor;
            BorderColor3 = Library.OutlineColor;
            BorderMode = Enum.BorderMode.Inset;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 18;
            Parent = SatVibMapOuter;
        });
        local SatVibMap = Library:Create('ImageLabel', {
            Active = true;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 18;
            Image = 'rbxassetid://4155801252';
            Parent = SatVibMapInner;
        });
        local CursorOuter = Library:Create('ImageLabel', {
            AnchorPoint = Vector2.new(0.5, 0.5);
            Size = UDim2.new(0, 6, 0, 6);
            BackgroundTransparency = 1;
            Image = 'http://www.roblox.com/asset/?id=9619665977';
            ImageColor3 = Color3.new(0, 0, 0);
            ZIndex = 19;
            Parent = SatVibMap;
        });
        local CursorInner = Library:Create('ImageLabel', {
            Size = UDim2.new(0, CursorOuter.Size.X.Offset - 2, 0, CursorOuter.Size.Y.Offset - 2);
            Position = UDim2.new(0, 1, 0, 1);
            BackgroundTransparency = 1;
            Image = 'http://www.roblox.com/asset/?id=9619665977';
            ZIndex = 20;
            Parent = CursorOuter;
        })

        local HueSelectorOuter = Library:Create('Frame', {
            Active = true;
            BorderColor3 = Color3.new(0, 0, 0);
            Position = UDim2.new(0, 208, 0, 42);
            Size = UDim2.new(0, 15, 0, 200);
            ZIndex = 17;
            Parent = PickerFrameInner;
        });

        local HueSelectorInner = Library:Create('Frame', {
            Active = true;
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 18;
            Parent = HueSelectorOuter;
        });
        local HueCursor = Library:Create('Frame', { 
            BackgroundColor3 = Color3.new(1, 1, 1);
            AnchorPoint = Vector2.new(0, 0.5);
            BorderColor3 = Color3.new(0, 0, 0);
            Size = UDim2.new(1, 0, 0, 1);
            ZIndex = 18;
            Parent = HueSelectorInner;
        });

        local HueBoxOuter = Library:Create('Frame', {
            BorderColor3 = Color3.new(0, 0, 0);
            Position = UDim2.fromOffset(4, 245),
            Size = UDim2.new(0.5, -6, 0, 20),
            ZIndex = 18,
            Parent = PickerFrameInner;
        });
        local HueBoxInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderColor3 = Library.OutlineColor;
            BorderMode = Enum.BorderMode.Inset;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 18,
            Parent = HueBoxOuter;
        });
        Library:Create('UIGradient', {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 212, 212))
            });
            Rotation = 90;
            Parent = HueBoxInner;
        });

        local HueBox = Library:Create('TextBox', {
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 5, 0, 0);
            Size = UDim2.new(1, -5, 1, 0);
            Font = Library.Font;
            PlaceholderColor3 = Color3.fromRGB(190, 190, 190);
            PlaceholderText = 'Hex color',
            Text = '#FFFFFF',
            TextColor3 = Library.FontColor;
            TextSize = Library.FontSize;
            TextStrokeTransparency = 0;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 20,
            Parent = HueBoxInner;
        });

        Library:ApplyTextStroke(HueBox);

        local RgbBoxBase = Library:Create(HueBoxOuter:Clone(), {
            Position = UDim2.new(0.5, 2, 0, 245),
            Size = UDim2.new(0.5, -6, 0, 20),
            Parent = PickerFrameInner
        });
        local RgbBox = Library:Create(RgbBoxBase.Frame:FindFirstChild('TextBox'), {
            Text = '255, 255, 255',
            PlaceholderText = 'RGB color',
            TextColor3 = Library.FontColor
        });
        local TransparencyBoxOuter, TransparencyBoxInner, TransparencyFill, TransparencyCursor, TransparencyValue;

        local TransparencyLabel = Library:CreateLabel({
            Position = UDim2.fromOffset(5, 265);
            Size = UDim2.new(1, -50, 0, 14);
            Text = 'Transparency';
            TextSize = Library.FontSize - 2;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 19;
            Parent = PickerFrameInner;
        });
        Library:AddToRegistry(TransparencyLabel, { TextColor3 = 'FontColor' });

        TransparencyValue = Library:CreateLabel({
            Position = UDim2.new(1, -45, 0, 265);
            Size = UDim2.fromOffset(40, 14);
            Text = '0%';
            TextSize = Library.FontSize - 2;
            TextXAlignment = Enum.TextXAlignment.Right;
            ZIndex = 19;
            Parent = PickerFrameInner;
        });
        Library:AddToRegistry(TransparencyValue, { TextColor3 = 'FontColor' });

        TransparencyBoxOuter = Library:Create('Frame', {
            Active = true;
            BorderColor3 = Color3.new(0, 0, 0);
            Position = UDim2.fromOffset(4, 283);
            Size = UDim2.new(1, -8, 0, 12);
            ZIndex = 19;
            Parent = PickerFrameInner;
        });
        TransparencyBoxInner = Library:Create('Frame', {
            Active = true;
            BackgroundTransparency = 1;
            BorderColor3 = Library.OutlineColor;
            BorderMode = Enum.BorderMode.Inset;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 20;
            Parent = TransparencyBoxOuter;
        });
        Library:AddToRegistry(TransparencyBoxInner, { BorderColor3 = 'OutlineColor' });

        Library:Create('ImageLabel', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            Image = 'http://www.roblox.com/asset/?id=12978095818';
            ZIndex = 20;
            Parent = TransparencyBoxInner;
        });
        TransparencyFill = Library:Create('Frame', {
            BackgroundColor3 = ColorPicker.Value;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 21;
            Parent = TransparencyBoxInner;
        });
        Library:Create('UIGradient', {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0);
                NumberSequenceKeypoint.new(1, 1);
            });
            Parent = TransparencyFill;
        });
        TransparencyCursor = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            AnchorPoint = Vector2.new(0.5, 0);
            BorderColor3 = Color3.new(0, 0, 0);
            Size = UDim2.new(0, 2, 1, 0);
            ZIndex = 22;
            Parent = TransparencyBoxInner;
        });

        local GradientHeader = Library:CreateLabel({
            Position = UDim2.fromOffset(5, 299);
            Size = UDim2.new(1, -50, 0, 14);
            Text = 'Gradient';
            TextSize = Library.FontSize - 2;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 19;
            Parent = PickerFrameInner;
        })
        Library:AddToRegistry(GradientHeader, { TextColor3 = 'FontColor' })

        local GradientBarOuter = Library:Create('Frame', {
            Active = true;
            BorderColor3 = Color3.new(0, 0, 0);
            Position = UDim2.fromOffset(4, 319);
            Size = UDim2.new(1, -8, 0, 14);
            ZIndex = 19;
            Parent = PickerFrameInner;
        })

        local GradientBar = Library:Create('Frame', {
            Active = true;
            BackgroundTransparency = 1;
            BorderColor3 = Library.OutlineColor;
            BorderMode = Enum.BorderMode.Inset;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 20;
            Parent = GradientBarOuter;
        })
        Library:AddToRegistry(GradientBar, { BorderColor3 = 'OutlineColor' })

        Library:Create('ImageLabel', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            Image = 'http://www.roblox.com/asset/?id=12978095818';
            ZIndex = 20;
            Parent = GradientBar;
        })

        local GradientPreview = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(1, 1, 1);
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 21;
            Parent = GradientBar;
        })
        local GradientPreviewGradient = Library:Create('UIGradient', {
            Parent = GradientPreview;
        })

        ColorPicker.Stops = {
            { Position = 0; Color = ColorPicker.Value };
            { Position = 1; Color = Color3.new(1, 1, 1) };
        }
        ColorPicker.SelectedStop = 1
        local StopMarkers = {}
        local MarkerStops = {}

        local function SortStops()
            table.sort(ColorPicker.Stops, function(A, B)
                return A.Position < B.Position
            end)
        end

        local function GetGradientSequence()
            local Stops = {}
            for _, Stop in next, ColorPicker.Stops do
                table.insert(Stops, {
                    Position = math.clamp(tonumber(Stop.Position) or 0, 0, 1);
                    Color = Stop.Color;
                })
            end
            table.sort(Stops, function(A, B)
                return A.Position < B.Position
            end)

            local Keypoints = {}
            if #Stops == 0 then
                table.insert(Keypoints, ColorSequenceKeypoint.new(0, ColorPicker.Value))
                table.insert(Keypoints, ColorSequenceKeypoint.new(1, ColorPicker.Value))
                return ColorSequence.new(Keypoints)
            end

            if Stops[1].Position > 0 then
                table.insert(Keypoints, ColorSequenceKeypoint.new(0, Stops[1].Color))
            end

            local LastTime = -1
            local LastColor = Stops[1].Color
            for _, Stop in next, Stops do
                local Time = Stop.Position
                if Time <= LastTime then
                    Time = LastTime + 0.0001
                end
                if Time > 0 and Time < 1 and Time > LastTime then
                    table.insert(Keypoints, ColorSequenceKeypoint.new(Time, Stop.Color))
                    LastTime = Time
                    LastColor = Stop.Color
                elseif Time >= 1 and LastTime < 1 then
                    table.insert(Keypoints, ColorSequenceKeypoint.new(1, Stop.Color))
                    LastTime = 1
                    LastColor = Stop.Color
                elseif Time <= 0 and LastTime < 0 then
                    table.insert(Keypoints, ColorSequenceKeypoint.new(0, Stop.Color))
                    LastTime = 0
                    LastColor = Stop.Color
                end
            end

            if LastTime < 1 then
                table.insert(Keypoints, ColorSequenceKeypoint.new(1, LastColor))
            end
            if #Keypoints == 1 then
                table.insert(Keypoints, ColorSequenceKeypoint.new(1, Keypoints[1].Value))
            end

            return ColorSequence.new(Keypoints)
        end

        function ColorPicker:GetGradient()
            return GetGradientSequence()
        end

        function ColorPicker:GetTransparencySequence()
            return NumberSequence.new(ColorPicker.Transparency)
        end

        local UpdateGradient

        local function UpdateStopMarkers()
            for Index, Stop in next, ColorPicker.Stops do
                local Marker = StopMarkers[Index]
                if not Marker then
                    Marker = Library:Create('TextButton', {
                        Name = 'GradientStop';
                        AnchorPoint = Vector2.new(0.5, 0.5);
                        BackgroundColor3 = Library.FontColor;
                        BorderColor3 = Color3.new(0, 0, 0);
                        BorderSizePixel = 1;
                        Position = UDim2.new(Stop.Position, 0, 0.5, 0);
                        Size = UDim2.fromOffset(12, 22);
                        Text = '';
                        AutoButtonColor = false;
                        ZIndex = 24;
                        Parent = GradientBar;
                    })
                    StopMarkers[Index] = Marker

                    Library:LockScrollWhileHeld(Marker)
                    Marker.InputBegan:Connect(function(Input)
                        if not Library:IsTapInput(Input) then
                            return
                        end

                        local ActiveStop = MarkerStops[Marker]
                        if not ActiveStop then
                            return
                        end

                        local StopIndex = table.find(ColorPicker.Stops, ActiveStop)
                        if not StopIndex then
                            return
                        end

                        ColorPicker.SelectedStop = StopIndex
                        ColorPicker:SetHSVFromRGB(ActiveStop.Color)
                        ColorPicker:Display()

                        local function MoveMarker(PosX)
                            local MinX = GradientBar.AbsolutePosition.X
                            local MaxX = MinX + GradientBar.AbsoluteSize.X
                            local NextPos = math.clamp((PosX - MinX) / math.max(MaxX - MinX, 1), 0, 1)
                            local Lower = ColorPicker.Stops[StopIndex - 1] and (ColorPicker.Stops[StopIndex - 1].Position + 0.01) or 0
                            local Upper = ColorPicker.Stops[StopIndex + 1] and (ColorPicker.Stops[StopIndex + 1].Position - 0.01) or 1
                            ActiveStop.Position = math.clamp(NextPos, Lower, math.max(Lower, Upper))
                            UpdateGradient()
                        end

                        MoveMarker(Input.Position.X)

                        local ChangedConnection = Library:TrackedConnect(InputService.InputChanged, function(Change)
                            if Change == Input or Change.UserInputType == Enum.UserInputType.MouseMovement then
                                MoveMarker(Change.Position.X)
                            end
                        end)

                        local EndedConnection
                        EndedConnection = Library:TrackedConnect(InputService.InputEnded, function(EndInput)
                            if EndInput == Input or EndInput.UserInputType == Enum.UserInputType.Touch then
                                ChangedConnection:Disconnect()
                                EndedConnection:Disconnect()
                            end
                        end)
                    end)
                end

                MarkerStops[Marker] = Stop
                Marker.Position = UDim2.new(Stop.Position, 0, 0.5, 0)
                Marker.BackgroundColor3 = (Index == ColorPicker.SelectedStop) and Library.AccentColor or Library.FontColor
            end

            for Index = #ColorPicker.Stops + 1, #StopMarkers do
                local Marker = StopMarkers[Index]
                MarkerStops[Marker] = nil
                Marker:Destroy()
                StopMarkers[Index] = nil
            end
        end

        UpdateGradient = function()
            if #ColorPicker.Stops == 0 then
                return
            end

            local Sequence = GetGradientSequence()
            GradientPreviewGradient.Color = Sequence
            UpdateStopMarkers()

            local ShowGradient = AllowGradient and ColorPicker.Mode == 'Gradient'
            DisplayGradient.Enabled = ShowGradient
            if ShowGradient then
                DisplayGradient.Color = Sequence
            end

            Library:SafeCallback(ColorPicker.GradientChanged, Sequence, ColorPicker.Transparency)
        end

        local AddStopButton = Library:Create('TextButton', {
            BackgroundColor3 = Library.MainColor;
            BorderColor3 = Library.OutlineColor;
            BorderSizePixel = 1;
            Position = UDim2.fromOffset(4, 340);
            Size = UDim2.new(0.5, -6, 0, 16);
            Font = Library.Font;
            Text = '+ stop';
            TextColor3 = Library.FontColor;
            TextSize = Library.FontSize - 2;
            ZIndex = 22;
            Parent = PickerFrameInner;
        })
        Library:AddToRegistry(AddStopButton, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
            TextColor3 = 'FontColor';
        })

        local RemoveStopButton = Library:Create('TextButton', {
            BackgroundColor3 = Library.MainColor;
            BorderColor3 = Library.OutlineColor;
            BorderSizePixel = 1;
            Position = UDim2.new(0.5, 2, 0, 340);
            Size = UDim2.new(0.5, -6, 0, 16);
            Font = Library.Font;
            Text = '- stop';
            TextColor3 = Library.FontColor;
            TextSize = Library.FontSize - 2;
            ZIndex = 22;
            Parent = PickerFrameInner;
        })
        Library:AddToRegistry(RemoveStopButton, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
            TextColor3 = 'FontColor';
        })

        if not AllowGradient then
            SolidModeButton.Visible = false
            GradientModeButton.Visible = false

            for _, Frame in next, {
                SatVibMapOuter, HueSelectorOuter, HueBoxOuter, RgbBoxBase,
                TransparencyLabel, TransparencyValue, TransparencyBoxOuter,
                GradientHeader, GradientBarOuter, AddStopButton, RemoveStopButton
            } do
                Frame.Position = UDim2.fromOffset(Frame.Position.X.Offset, Frame.Position.Y.Offset - 17)
            end
        end

        function ColorPicker:SetGradient(Sequence)
            if typeof(Sequence) ~= 'ColorSequence' then
                return
            end

            ColorPicker.Stops = {}
            for _, Keypoint in next, Sequence.Keypoints do
                table.insert(ColorPicker.Stops, { Position = Keypoint.Time; Color = Keypoint.Value })
            end

            if #ColorPicker.Stops < 2 then
                local Color = Sequence.Keypoints[1] and Sequence.Keypoints[1].Value or Color3.new(1, 1, 1)
                ColorPicker.Stops = {
                    { Position = 0; Color = Color };
                    { Position = 1; Color = Color };
                }
            end

            SortStops()
            ColorPicker.SelectedStop = 1
            ColorPicker:SetMode('Gradient')
        end

        function ColorPicker:GetGradientStops()
            local Stops = {}
            for Index, Stop in next, ColorPicker.Stops do
                Stops[Index] = { Position = Stop.Position; Color = Stop.Color }
            end
            return Stops
        end

        function ColorPicker:SetGradientStops(Stops)
            local NewStops = {}
            for _, Stop in next, Stops or {} do
                if type(Stop) == 'table' and tonumber(Stop.Position) and typeof(Stop.Color) == 'Color3' then
                    table.insert(NewStops, { Position = math.clamp(tonumber(Stop.Position), 0, 1); Color = Stop.Color })
                end
            end

            if #NewStops < 2 then
                return
            end

            ColorPicker.Stops = NewStops
            SortStops()
            ColorPicker.SelectedStop = math.clamp(ColorPicker.SelectedStop, 1, #ColorPicker.Stops)
            ColorPicker:SetHSVFromRGB(ColorPicker.Stops[ColorPicker.SelectedStop].Color)
            ColorPicker:Display(true)
        end

        function ColorPicker:OnGradientChanged(Func)
            ColorPicker.GradientChanged = Func
            Func(GetGradientSequence(), ColorPicker.Transparency)
        end

        AddStopButton.InputBegan:Connect(function(Input)
            if not Library:IsTapInput(Input) then
                return
            end
            if #ColorPicker.Stops >= 8 then
                return
            end

            local SelectedIndex = math.clamp(ColorPicker.SelectedStop, 1, #ColorPicker.Stops)
            local Selected = ColorPicker.Stops[SelectedIndex]
            local NextStop = ColorPicker.Stops[SelectedIndex + 1]
            if NextStop and (NextStop.Position - Selected.Position) <= 0.02 then
                return
            end

            local Upper = NextStop and (NextStop.Position - 0.01) or 1
            local NewPosition = math.clamp((Selected.Position + (NextStop and NextStop.Position or 1)) / 2, Selected.Position + 0.01, Upper)

            if NewPosition <= Selected.Position then
                return
            end

            local NewStop = {
                Position = NewPosition;
                Color = NextStop and Selected.Color:Lerp(NextStop.Color, 0.5) or Selected.Color;
            }
            table.insert(ColorPicker.Stops, NewStop)
            SortStops()
            ColorPicker.SelectedStop = table.find(ColorPicker.Stops, NewStop) or SelectedIndex
            ColorPicker:SetHSVFromRGB(NewStop.Color)
            ColorPicker:Display()
        end)

        RemoveStopButton.InputBegan:Connect(function(Input)
            if not Library:IsTapInput(Input) then
                return
            end
            if #ColorPicker.Stops <= 2 then
                return
            end

            table.remove(ColorPicker.Stops, math.clamp(ColorPicker.SelectedStop, 1, #ColorPicker.Stops))
            ColorPicker.SelectedStop = math.clamp(ColorPicker.SelectedStop, 1, #ColorPicker.Stops)
            ColorPicker:SetHSVFromRGB(ColorPicker.Stops[ColorPicker.SelectedStop].Color)
            ColorPicker:Display()
        end)

        local function UpdateModeButtons()
            local IsGradient = ColorPicker.Mode == 'Gradient'

            SolidModeButton.TextColor3 = IsGradient and Library.FontColor or Library.AccentColor
            Library.RegistryMap[SolidModeButton].Properties.TextColor3 = IsGradient and 'FontColor' or 'AccentColor'
            GradientModeButton.TextColor3 = IsGradient and Library.AccentColor or Library.FontColor
            Library.RegistryMap[GradientModeButton].Properties.TextColor3 = IsGradient and 'AccentColor' or 'FontColor'
        end

        function ColorPicker:GetMode()
            return ColorPicker.Mode
        end

        function ColorPicker:SetMode(Mode)
            if not AllowGradient then
                Mode = 'Solid'
            end

            ColorPicker.Mode = (Mode == 'Gradient') and 'Gradient' or 'Solid'
            local IsGradient = ColorPicker.Mode == 'Gradient'

            GradientHeader.Visible = IsGradient
            GradientBarOuter.Visible = IsGradient
            AddStopButton.Visible = IsGradient
            RemoveStopButton.Visible = IsGradient
            PickerFrameOuter.Size = UDim2.fromOffset(230, (AllowGradient and 304 or 287) + (IsGradient and 58 or 0))

            local Index = 1
            if IsGradient then
                Index = math.clamp(ColorPicker.SelectedStop or 1, 1, #ColorPicker.Stops)
            end

            local Stop = ColorPicker.Stops[Index]
            if Stop then
                ColorPicker:SetHSVFromRGB(Stop.Color)
            end

            UpdateModeButtons()
            ColorPicker:Display()
            UpdatePickerPosition()
            task.defer(UpdatePickerPosition)
        end

        local DisplayLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 0, 14);
            Position = UDim2.fromOffset(5, 5);
            TextXAlignment = Enum.TextXAlignment.Left;
            TextSize = Library.FontSize;
            Text = ColorPicker.Title,
            TextWrapped = false;
            ZIndex = 16;
            Parent = PickerFrameInner;
        });
        local ContextMenu = {}
        do
            ContextMenu.Options = {}
            ContextMenu.Container = Library:Create('Frame', {
                BorderColor3 = Color3.new(),
                ZIndex = 14,
                Visible = false,
                Parent = Library.PopupGui or ScreenGui
            })

            ContextMenu.Inner = Library:Create('Frame', {
                BackgroundColor3 = Library.BackgroundColor;
                BorderColor3 = Library.OutlineColor;
                BorderMode = Enum.BorderMode.Inset;
                Size = UDim2.fromScale(1, 1);
                ZIndex = 15;
                Parent = ContextMenu.Container;
            });
            Library:Create('UIListLayout', {
                Name = 'Layout',
                FillDirection = Enum.FillDirection.Vertical;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Parent = ContextMenu.Inner;
            });
            Library:Create('UIPadding', {
                Name = 'Padding',
                PaddingLeft = UDim.new(0, 4),
                Parent = ContextMenu.Inner,
            });
            local function updateMenuPosition()
                ContextMenu.Container.Position = UDim2.fromOffset(
                    (DisplayFrame.AbsolutePosition.X + DisplayFrame.AbsoluteSize.X) + 4,
                    DisplayFrame.AbsolutePosition.Y + 1
                )
            end

            local function updateMenuSize()
                local menuWidth = 60
                for i, label in next, ContextMenu.Inner:GetChildren() do
                    if label:IsA('TextLabel') then
                        menuWidth = math.max(menuWidth, label.TextBounds.X)
                    end
                end

                ContextMenu.Container.Size = UDim2.fromOffset(
                    menuWidth + 8,
                    ContextMenu.Inner.Layout.AbsoluteContentSize.Y + 4
                )
            end

            DisplayFrame:GetPropertyChangedSignal('AbsolutePosition'):Connect(updateMenuPosition)
            ContextMenu.Inner.Layout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(updateMenuSize)

            task.spawn(updateMenuPosition)
            task.spawn(updateMenuSize)

            Library:AddToRegistry(ContextMenu.Inner, {
                BackgroundColor3 = 'BackgroundColor';
                BorderColor3 = 'OutlineColor';
            });

            function ContextMenu:Show()
                self.Container.Visible = true
            end

            function ContextMenu:Hide()
                self.Container.Visible = false
            end

            function ContextMenu:AddOption(Str, Callback)
                if type(Callback) ~= 'function' then
                    Callback = function() end
                end

                local Button = Library:CreateLabel({
                    Active = false;
                    Size = UDim2.new(1, 0, 0, 15);
                    TextSize = Library.FontSize - 1;
                    Text = Str;
                    ZIndex = 16;
                    Parent = self.Inner;
                    TextXAlignment = Enum.TextXAlignment.Left,
                });
                Library:OnHighlight(Button, Button, 
                    { TextColor3 = 'AccentColor' },
                    { TextColor3 = 'FontColor' },
                    ColorPicker
                );
                Button.InputBegan:Connect(function(Input)
                    if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                        return
                    end

                    Callback()
                end)
            end

            ContextMenu:AddOption('Copy color', function()
                Library.ColorClipboard = ColorPicker.Value
                Library:Notify('Copied color!', 2)
            end)

            ContextMenu:AddOption('Paste color', function()
                if not Library.ColorClipboard then
                    return Library:Notify('You have not copied a color!', 2)
                end
                ColorPicker:SetValueRGB(Library.ColorClipboard)
            end)


            ContextMenu:AddOption('Copy HEX', function()
                pcall(setclipboard, ColorPicker.Value:ToHex())
                Library:Notify('Copied hex code to clipboard!', 2)
            end)

            ContextMenu:AddOption('Copy RGB', function()
                pcall(setclipboard, table.concat({ math.floor(ColorPicker.Value.R * 255), math.floor(ColorPicker.Value.G * 255), math.floor(ColorPicker.Value.B * 255) }, ', '))
                Library:Notify('Copied RGB values to clipboard!', 2)
            end)

        end

        Library:AddToRegistry(PickerFrameInner, { BackgroundColor3 = 'BackgroundColor'; BorderColor3 = 'OutlineColor'; });
        Library:AddToRegistry(Highlight, { BackgroundColor3 = 'AccentColor'; });
        Library:AddToRegistry(SatVibMapInner, { BackgroundColor3 = 'BackgroundColor'; BorderColor3 = 'OutlineColor'; });
        Library:AddToRegistry(HueBoxInner, { BackgroundColor3 = 'MainColor'; BorderColor3 = 'OutlineColor'; });
        Library:AddToRegistry(RgbBoxBase.Frame, { BackgroundColor3 = 'MainColor'; BorderColor3 = 'OutlineColor'; });
        Library:AddToRegistry(RgbBox, { TextColor3 = 'FontColor', });
        Library:AddToRegistry(HueBox, { TextColor3 = 'FontColor', });

        local SequenceTable = {};
        for Hue = 0, 1, 0.1 do
            table.insert(SequenceTable, ColorSequenceKeypoint.new(Hue, Color3.fromHSV(Hue, 1, 1)));
        end;

        local HueSelectorGradient = Library:Create('UIGradient', {
            Color = ColorSequence.new(SequenceTable);
            Rotation = 90;
            Parent = HueSelectorInner;
        });
        HueBox.FocusLost:Connect(function(enter)
            if enter then
                local success, result = pcall(Color3.fromHex, HueBox.Text)
                if success and typeof(result) == 'Color3' then
                    ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color3.toHSV(result)
                end
            end

            ColorPicker:Display()
        end)

        RgbBox.FocusLost:Connect(function(enter)
            if enter then
                local r, g, b = RgbBox.Text:match('(%d+),%s*(%d+),%s*(%d+)')
                if r and g and b then
                    ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color3.toHSV(Color3.fromRGB(r, g, b))
                end
            end

            ColorPicker:Display()
        end)

        function ColorPicker:Display(SkipStopUpdate)
            ColorPicker.Value = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib);
            SatVibMap.BackgroundColor3 = Color3.fromHSV(ColorPicker.Hue, 1, 1);

            local ShowGradient = AllowGradient and ColorPicker.Mode == 'Gradient'

            Library:Create(DisplayFrame, {
                BackgroundColor3 = ShowGradient and Color3.new(1, 1, 1) or ColorPicker.Value;
                BackgroundTransparency = ColorPicker.Transparency;
                BorderColor3 = Library:GetDarkerColor(ColorPicker.Value);
            });
            CheckerFrame.Visible = (not ShowGradient) and ColorPicker.Transparency > 0;
            TransparencyFill.BackgroundColor3 = ColorPicker.Value;
            TransparencyCursor.Position = UDim2.new(ColorPicker.Transparency, 0, 0, 0);
            TransparencyValue.Text = tostring(math.floor(ColorPicker.Transparency * 100 + 0.5)) .. '%';

            CursorOuter.Position = UDim2.new(ColorPicker.Sat, 0, 1 - ColorPicker.Vib, 0);
            HueCursor.Position = UDim2.new(0, 0, ColorPicker.Hue, 0);

            HueBox.Text = '#' .. ColorPicker.Value:ToHex()
            RgbBox.Text = table.concat({ math.floor(ColorPicker.Value.R * 255), math.floor(ColorPicker.Value.G * 255), math.floor(ColorPicker.Value.B * 255) }, ', ')

            if ColorPicker.Stops then
                if not SkipStopUpdate then
                    local Stop
                    if ColorPicker.Mode == 'Gradient' then
                        Stop = ColorPicker.Stops[ColorPicker.SelectedStop]
                    else
                        Stop = ColorPicker.Stops[1]
                    end

                    if Stop then
                        Stop.Color = ColorPicker.Value
                    end
                end

                UpdateGradient()
            end

            Library:SafeCallback(ColorPicker.Callback, ColorPicker.Value, ColorPicker.Transparency);
            Library:SafeCallback(ColorPicker.Changed, ColorPicker.Value);
        end;

        function ColorPicker:OnChanged(Func)
            ColorPicker.Changed = Func;
            Func(ColorPicker.Value)
        end;

        if PickerBlocker then
            PickerBlocker.InputBegan:Connect(function(Input)
                if Library:IsTapInput(Input) then
                    ColorPicker:Hide()
                    ContextMenu:Hide()
                end
            end)
        end

        function ColorPicker:Show()
            for Frame, Val in next, Library.OpenedFrames do
                if Frame.Name == 'Color' then
                    Frame.Visible = false;
                    Library.OpenedFrames[Frame] = nil;
                    local OtherBlocker = Library.PickerBlockers[Frame]
                    if OtherBlocker then
                        OtherBlocker.Visible = false
                    end
                end;
            end;
            for Other, OtherBlocker in next, Library.PickerBlockers do
                if Other ~= PickerFrameOuter and OtherBlocker then
                    OtherBlocker.Visible = false
                end
            end

            PickerFrameOuter.Visible = true;
            Library.OpenedFrames[PickerFrameOuter] = true;
            if PickerBlocker then
                PickerBlocker.Visible = true
            end
            UpdatePickerPosition();
            task.defer(UpdatePickerPosition);
        end;
        function ColorPicker:Hide()
            PickerFrameOuter.Visible = false;
            Library.OpenedFrames[PickerFrameOuter] = nil;
            if PickerBlocker then
                PickerBlocker.Visible = false
            end
        end;
        function ColorPicker:SetValue(HSV, Transparency)
            local Color = Color3.fromHSV(HSV[1], HSV[2], HSV[3]);
            ColorPicker.Transparency = Transparency or 0;
            ColorPicker:SetHSVFromRGB(Color);
            ColorPicker:Display();
        end;

        function ColorPicker:SetValueRGB(Color, Transparency)
            ColorPicker.Transparency = Transparency or 0;
            ColorPicker:SetHSVFromRGB(Color);
            ColorPicker:Display();
        end;

        Library:LockScrollWhileHeld(SatVibMap)
        SatVibMap.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                local function UpdateColor(PosX, PosY)
                    local MinX = SatVibMap.AbsolutePosition.X;
                    local MaxX = MinX + SatVibMap.AbsoluteSize.X;
                    local MouseX = math.clamp(PosX, MinX, MaxX);

                    local MinY = SatVibMap.AbsolutePosition.Y;
                    local MaxY = MinY + SatVibMap.AbsoluteSize.Y;
                    local MouseY = math.clamp(PosY, MinY, MaxY);

                    ColorPicker.Sat = (MouseX - MinX) / (MaxX - MinX);
                    ColorPicker.Vib = 1 - ((MouseY - MinY) / (MaxY - MinY));
                    ColorPicker:Display();
                end

                UpdateColor(Input.Position.X, Input.Position.Y)

                local ChangedConn = Library:TrackedConnect(InputService.InputChanged, function(Change)
                    if Change.UserInputType == Enum.UserInputType.MouseMovement or Change == Input then
                        UpdateColor(Change.Position.X, Change.Position.Y)
                    end
                end)

                local EndedConn
                EndedConn = Library:TrackedConnect(InputService.InputEnded, function(EndInput)
                    if EndInput == Input or EndInput.UserInputType == Enum.UserInputType.Touch then
                        ChangedConn:Disconnect()
                        EndedConn:Disconnect()
                        Library:AttemptSave()
                    end
                end)
            end
        end);
        Library:LockScrollWhileHeld(HueSelectorInner)
        HueSelectorInner.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                local function UpdateHue(PosY)
                    local MinY = HueSelectorInner.AbsolutePosition.Y;
                    local MaxY = MinY + HueSelectorInner.AbsoluteSize.Y;
                    local MouseY = math.clamp(PosY, MinY, MaxY);

                    ColorPicker.Hue = ((MouseY - MinY) / (MaxY - MinY));
                    ColorPicker:Display();
                end

                UpdateHue(Input.Position.Y)

                local ChangedConn = Library:TrackedConnect(InputService.InputChanged, function(Change)
                    if Change.UserInputType == Enum.UserInputType.MouseMovement or Change == Input then
                        UpdateHue(Change.Position.Y)
                    end
                end)

                local EndedConn
                EndedConn = Library:TrackedConnect(InputService.InputEnded, function(EndInput)
                    if EndInput == Input or EndInput.UserInputType == Enum.UserInputType.Touch then
                        ChangedConn:Disconnect()
                        EndedConn:Disconnect()
                        Library:AttemptSave()
                    end
                end)
            end
        end);
        DisplayFrame.InputBegan:Connect(function(Input)
            if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) and not Library:MouseIsOverOpenedFrame(Input) and ColorPicker.Enabled ~= false then
                if PickerFrameOuter.Visible then
                    ColorPicker:Hide()
                else
                    ContextMenu:Hide()
                    ColorPicker:Show()
                end;
            elseif Input.UserInputType == Enum.UserInputType.MouseButton2 and not Library:MouseIsOverOpenedFrame() then
                ContextMenu:Show()
                ColorPicker:Hide()
            end
        end);

        if TransparencyBoxInner then
            Library:LockScrollWhileHeld(TransparencyBoxInner)
            TransparencyBoxInner.InputBegan:Connect(function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    local function UpdateAlpha(PosX)
                        local MinX = TransparencyBoxInner.AbsolutePosition.X;
                        local MaxX = MinX + TransparencyBoxInner.AbsoluteSize.X;
                        local MouseX = math.clamp(PosX, MinX, MaxX);

                        ColorPicker.Transparency = (MouseX - MinX) / (MaxX - MinX);
                        ColorPicker:Display();
                    end

                    UpdateAlpha(Input.Position.X)

                    local ChangedConn = Library:TrackedConnect(InputService.InputChanged, function(Change)
                        if Change.UserInputType == Enum.UserInputType.MouseMovement or Change == Input then
                            UpdateAlpha(Change.Position.X)
                        end
                    end)

                    local EndedConn
                    EndedConn = Library:TrackedConnect(InputService.InputEnded, function(EndInput)
                        if EndInput == Input or EndInput.UserInputType == Enum.UserInputType.Touch then
                            ChangedConn:Disconnect()
                            EndedConn:Disconnect()
                            Library:AttemptSave()
                        end
                    end)
                end
            end);
        end;

        Library:GiveSignal(InputService.InputBegan:Connect(function(Input)
            if Library:IsTapInput(Input) then
                local Point = Library:GetPointerPoint(Input)
                local InsidePicker = Library:IsPointOverFrame(Point, PickerFrameOuter)
                local InsideDisplay = Library:IsPointOverFrame(Point, DisplayFrame)

                if PickerFrameOuter.Visible and not InsidePicker and not InsideDisplay then
                    ColorPicker:Hide()
                end

                if ContextMenu.Container.Visible and not InsidePicker and not Library:IsPointOverFrame(Point, ContextMenu.Container) then
                    ContextMenu:Hide()
                end
            end;

            if Input.UserInputType == Enum.UserInputType.MouseButton2 and ContextMenu.Container.Visible then
                local Point = Library:GetPointerPoint(Input)
                if not Library:IsPointOverFrame(Point, ContextMenu.Container) and not Library:IsPointOverFrame(Point, DisplayFrame) then
                    ContextMenu:Hide()
                end
            end
        end))

        function ColorPicker:GetTransparency()
            return ColorPicker.Transparency;
        end;

        function ColorPicker:OnTransparencyChanged(Func)
            ColorPicker.TransparencyChanged = Func;
            Func(ColorPicker.Transparency);
        end;

        local _OrigDisplay = ColorPicker.Display;
        ColorPicker.Display = function(self, ...)
            _OrigDisplay(self, ...);
            Library:SafeCallback(ColorPicker.TransparencyChanged, ColorPicker.Transparency);
        end;

        ColorPicker.DisplayFrame = DisplayFrame
        ColorPicker.CheckerFrame = CheckerFrame
        ColorPicker.Outer = PickerFrameOuter
        ColorPicker.Label = DisplayLabel
        function ColorPicker:ApplySkinStyle()
            local Modern = Library:GetSkinOption('ComponentStyle', 'Default') == 'Modern'
            local SwatchSize = Modern and math.clamp(tonumber(Library:GetSkinOption('ColorSwatchSize', 15)) or 15, 10, 24) or 0
            if Modern then
                DisplayFrame.Size = UDim2.fromOffset(SwatchSize, SwatchSize)
                CheckerFrame.Position = UDim2.fromOffset(1, 1)
                CheckerFrame.Size = UDim2.new(1, -2, 1, -2)
                Library:SetCorner(DisplayFrame, 4)
            else
                DisplayFrame.Size = UDim2.fromOffset(28, 14)
                CheckerFrame.Position = UDim2.fromOffset(0, 0)
                CheckerFrame.Size = UDim2.new(0, 27, 0, 13)
                Library:SetCorner(DisplayFrame, Library.CornerRadius)
            end
            if OwnerAddon and OwnerAddon.RefreshAddonLayout then
                OwnerAddon:RefreshAddonLayout()
            end
            return ColorPicker
        end
        Library:AddComponentAPI(ColorPicker, {
            Frame = DisplayFrame;
            Label = DisplayLabel;
            ColorTarget = DisplayFrame;
            Info = Info;
            Text = ColorPicker.Title;
            IconParent = AddonParent;
            IconSize = 12;
            OnIcon = function(Self, Icon)
                if Icon then
                    Icon.AnchorPoint = Vector2.new(0, 0)
                    Icon.Position = UDim2.new(0, 0, 0, 1)
                    Icon.Size = UDim2.fromOffset(Self.IconSize or 12, Self.IconSize or 12)
                    Icon.LayoutOrder = -1
                    Icon.ZIndex = 9
                end
                if self.RefreshAddonLayout then
                    self:RefreshAddonLayout()
                end
            end;
            OnVisibility = function(Self, Visible)
                if not Visible then
                    Self:Hide()
                end
            end;
            DestroyFrames = { PickerFrameOuter; ContextMenu.Container; PickerBlocker };
            OnDestroy = function()
                Library.PickerBlockers[PickerFrameOuter] = nil
            end;
        })
        ColorPicker:SetMode(ColorPicker.Mode)
        task.defer(UpdatePickerPosition);

        Options[Idx] = ColorPicker;

        return self;
    end;

    function Funcs:AddColorPickerAlpha(Idx, Info)
        Info = Info or {};
        if Info.Transparency == nil then
            Info.Transparency = 0;
        end;
        return Funcs.AddColorPicker(self, Idx, Info);
    end;

    function Funcs:AddKeyPicker(Idx, Info)
        local ParentObj = self;
        local ToggleLabel = self.TextLabel;
        local AddonParent = self.AddonHolder or ToggleLabel;
        local Container = self.Container;

        assert(Info.Default, 'AddKeyPicker: Missing default value.');

        local KeyPicker = {
            Value = Info.Default;
            Toggled = false;
            Mode = Info.Mode or 'Toggle';
            Type = 'KeyPicker';
            Callback = Info.Callback or function(Value) end;
            ChangedCallback = Info.ChangedCallback or function(New) end;

            SyncToggleState = Info.SyncToggleState or false;
        };
        if KeyPicker.SyncToggleState then
            Info.Modes = { 'Toggle' }
            Info.Mode = 'Toggle'
        end

        local PickOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(0, 0, 0);
            BorderColor3 = Color3.new(0, 0, 0);
            Size = UDim2.new(0, 28, 0, 15);
            ZIndex = 6;
            Parent = AddonParent;
        });
        local PickInner = Library:Create('Frame', {
            BackgroundColor3 = Library.BackgroundColor;
            BorderColor3 = Library.OutlineColor;
            BorderMode = Enum.BorderMode.Inset;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 7;
            Parent = PickOuter;
        });
        Library:AddToRegistry(PickInner, {
            BackgroundColor3 = 'BackgroundColor';
            BorderColor3 = 'OutlineColor';
        });
        local DisplayLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 1, 0);
            TextSize = Library.FontSize - 1;
            Text = Info.Default;
            TextWrapped = false;
            TextTruncate = Enum.TextTruncate.AtEnd;
            ZIndex = 8;
            Parent = PickInner;
        });
        local ModeSelectOuter = Library:Create('Frame', {
            BorderColor3 = Color3.new(0, 0, 0);
            Position = UDim2.fromOffset(ToggleLabel.AbsolutePosition.X + ToggleLabel.AbsoluteSize.X + 4, ToggleLabel.AbsolutePosition.Y + 1);
            Size = UDim2.new(0, 60, 0, 45 + 2);
            Visible = false;
            ZIndex = 14;
            Parent = Library.PopupGui or ScreenGui;
        });
        local PlaceModeMenu
        ToggleLabel:GetPropertyChangedSignal('AbsolutePosition'):Connect(function()
            if ModeSelectOuter.Visible then
                PlaceModeMenu();
            end
        end);
        local ModeSelectInner = Library:Create('Frame', {
            BackgroundColor3 = Library.BackgroundColor;
            BorderColor3 = Library.OutlineColor;
            BorderMode = Enum.BorderMode.Inset;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 15;
            Parent = ModeSelectOuter;
        });
        Library:AddToRegistry(ModeSelectInner, {
            BackgroundColor3 = 'BackgroundColor';
            BorderColor3 = 'OutlineColor';
        });
        Library:Create('UIListLayout', {
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = ModeSelectInner;
        });
        local KeybindEntry = Library:Create('Frame', {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Visible = false,
            ZIndex = 110,
            Parent = Library.KeybindContainer,
        })
        KeybindEntry:SetAttribute('KeybindRow', true)

        local KeyBadge = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor,
            BorderColor3 = Library.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(22, 16),
            Visible = false,
            ZIndex = 111,
            Parent = KeybindEntry,
        })
        Library:AddToRegistry(KeyBadge, {
            BackgroundColor3 = function()
                return Library.BackgroundColor:Lerp(Library.FontColor, 0.1)
            end;
            BorderColor3 = 'OutlineColor';
        }, true)
        local KeyBadgeLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 1, 0),
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 112,
            Parent = KeyBadge,
        }, true)
        Library:AddToRegistry(KeyBadgeLabel, {
            TextColor3 = 'FontColor';
        }, true)

        local ContainerLabel = Library:CreateLabel({
            Position = UDim2.new(0, 2, 0, 0),
            Size = UDim2.new(1, -4, 1, 0),
            TextSize = Library.FontSize - 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 111,
            Parent = KeybindEntry,
        }, true)
        local ModeLabel = Library:CreateLabel({
            Position = UDim2.new(1, -42, 0, 0),
            Size = UDim2.new(0, 42, 1, 0),
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Right,
            Visible = false,
            ZIndex = 111,
            Parent = KeybindEntry,
        }, true)
        Library:AddToRegistry(ModeLabel, {
            TextColor3 = function()
                return Library.FontColor:Lerp(Library.BackgroundColor, 0.4)
            end
        }, true)

        local Modes = Info.Modes or { 'Always', 'Toggle', 'Hold', 'None' };
        local ModeButtons = {};
        ModeSelectOuter.Size = UDim2.new(0, 60, 0, #Modes * 15 + 2);

        for Idx, Mode in next, Modes do
            local ModeButton = {};
            local Label = Library:CreateLabel({
                Active = false;
                Size = UDim2.new(1, 0, 0, 15);
                TextSize = Library.FontSize - 1;
                Text = Mode;
                ZIndex = 16;
                Parent = ModeSelectInner;
            });
            function ModeButton:Select()
                for _, Button in next, ModeButtons do
                    Button:Deselect();
                end;

                KeyPicker.Mode = Mode;

                Label.TextColor3 = Library.AccentColor;
                Library.RegistryMap[Label].Properties.TextColor3 = 'AccentColor';

                if KeyPicker.Update then
                    KeyPicker:Update();
                end

                ModeSelectOuter.Visible = false;
            end;
            function ModeButton:Deselect()
                KeyPicker.Mode = nil;
                Label.TextColor3 = Library.FontColor;
                Library.RegistryMap[Label].Properties.TextColor3 = 'FontColor';
            end;

            Label.InputBegan:Connect(function(Input)
                if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) then
                    ModeButton:Select();
                    Library:AttemptSave();
                end;
            end);
            if Mode == KeyPicker.Mode then
                ModeButton:Select();
            end;

            ModeButtons[Mode] = ModeButton;
        end;

        local function FitPickOuter(Value)
            local KeyText = tostring(Value == 'None' and '...' or Value)
            local KeyWidth = 28
            local TextSize = tonumber(DisplayLabel.TextSize) or math.max(Library.FontSize - 1, 8)
            if #KeyText > 4 then
                local Measured = Library:GetTextBounds(KeyText, DisplayLabel.Font or Library.Font, TextSize)
                local RawWidth = tonumber(Measured) or (#KeyText * TextSize * 0.62)
                KeyWidth = math.clamp(math.ceil(RawWidth) + 9, 28, 76)
            end
            KeyPicker.KeyHeight = KeyPicker.KeyHeight or 15
            PickOuter.Size = UDim2.new(0, KeyWidth, 0, KeyPicker.KeyHeight)
            if ParentObj and ParentObj.RefreshAddonLayout then
                ParentObj:RefreshAddonLayout()
            end
        end

        function KeyPicker:Update()
            FitPickOuter(KeyPicker.Value)
            if Info.NoUI then
                return;
            end;

            local State = KeyPicker:GetState();
            local Modern = Library:GetSkinOption('KeybindStyle', 'Default') == 'Modern'

            local displayKey = (KeyPicker.Value == 'None') and '...' or KeyPicker.Value
            local BadgeWidth = 20
            if Modern then
                KeybindEntry.Size = UDim2.new(1, 0, 0, 22)
                local KeyText = string.upper(tostring(displayKey))
                KeyBadgeLabel.Text = KeyText
                KeyBadgeLabel.Font = ResolveFont('GothamBold')
                local KeyWidth = Library:GetTextBounds(KeyText, KeyBadgeLabel.Font, KeyBadgeLabel.TextSize)
                BadgeWidth = math.clamp(math.ceil(tonumber(KeyWidth) or (#KeyText * 5.6)) + 12, 20, 74)
                KeyBadge.Size = UDim2.fromOffset(BadgeWidth, 16)
                KeyBadge.Visible = true
                ContainerLabel.Text = tostring(Info.Text or '')
                ContainerLabel.Position = UDim2.new(0, BadgeWidth + 7, 0, 0)
                ContainerLabel.Size = UDim2.new(1, -(BadgeWidth + 7 + 42), 1, 0)
                ContainerLabel.TextSize = math.max(Library.FontSize - 2, 9)
                ModeLabel.Text = tostring(KeyPicker.Mode or '')
                ModeLabel.TextSize = math.max(Library.FontSize - 3, 8)
                ModeLabel.Visible = true
            else
                KeybindEntry.Size = UDim2.new(1, 0, 0, 18)
                KeyBadge.Visible = false
                ModeLabel.Visible = false
                ContainerLabel.Text = string.format('[%s] %s (%s)', displayKey, Info.Text, KeyPicker.Mode);
                ContainerLabel.Position = UDim2.new(0, 2, 0, 0)
                ContainerLabel.Size = UDim2.new(1, -4, 1, 0)
                ContainerLabel.TextSize = Library.FontSize - 1
                ModeLabel.TextSize = 10
            end
            local kbMode = Library.KeybindMode or 'All'
            if KeyPicker.Mode == 'None' then
                KeybindEntry.Visible = false
            elseif kbMode == 'Active' then
                KeybindEntry.Visible = State == true
            elseif kbMode == 'Toggled' then
                local parentOn = false
                if ParentObj and ParentObj.Type == 'Toggle' then
                    parentOn = ParentObj.Value == true
                elseif KeyPicker.SyncToggleState and ParentObj then
                    parentOn = ParentObj.Value == true
                else
                    parentOn = true
                end
                KeybindEntry.Visible = parentOn
            else
                KeybindEntry.Visible = true
            end

            if Modern then
                local ActionColor = Library.FontColor:Lerp(Library.BackgroundColor, 0.2)
                ContainerLabel.TextColor3 = ActionColor
                Library.RegistryMap[ContainerLabel].Properties.TextColor3 = function()
                    return Library.FontColor:Lerp(Library.BackgroundColor, 0.2)
                end
            else
                ContainerLabel.TextColor3 = State and Library.AccentColor or Library.FontColor;
                Library.RegistryMap[ContainerLabel].Properties.TextColor3 = State and 'AccentColor' or 'FontColor';
            end

            local RowHeight = Modern and 22 or 18
            local YSize = 0
            local XSize = 0
            local VisibleCount = 0
            local TotalCount = 0

            for _, Frame in next, Library.KeybindContainer:GetChildren() do
                if Frame:IsA('Frame') and Frame:GetAttribute('KeybindRow') then
                    TotalCount = TotalCount + 1
                    if Frame.Visible then
                        VisibleCount = VisibleCount + 1
                        YSize = YSize + RowHeight
                        if Modern then
                            local TextWidth = tonumber(ContainerLabel.TextBounds.X) or 0
                            XSize = math.max(XSize, TextWidth + BadgeWidth + 70)
                        else
                            local LabelChild = Frame:FindFirstChildOfClass('TextLabel')
                            if LabelChild and (LabelChild.TextBounds.X + 20 > XSize) then
                                XSize = LabelChild.TextBounds.X + 20
                            end
                        end
                    end
                end
            end

            if Modern then
                if Library.KeybindEmpty then
                    Library.KeybindEmpty.Visible = VisibleCount == 0
                end
                if Library.KeybindCountLabel then
                    Library.KeybindCountLabel.Text = string.format('[%d / %d]', VisibleCount, TotalCount)
                end
                local RowsHeight = YSize > 0 and YSize or 20
                Library.KeybindFrame.Size = UDim2.new(0, math.max(XSize + 24, 214), 0, RowsHeight + 34)
            else
                if Library.KeybindEmpty then
                    Library.KeybindEmpty.Visible = false
                end
                Library.KeybindFrame.Size = UDim2.new(0, math.max(XSize + 10 + 15, 210), 0, YSize + 23)
            end
        end;
        function KeyPicker:GetState()
            if KeyPicker.Mode == 'None' then
                return false;
            elseif KeyPicker.Mode == 'Always' then
                return true;
            elseif KeyPicker.Mode == 'Hold' then
                return Library:IsBindPressed(KeyPicker.Value);
            else
                return KeyPicker.Toggled;
            end;
        end;

        function KeyPicker:SetValue(Data)
            local Key, Mode
            if type(Data) == 'table' then
                Key = Data[1] or Data.key
                Mode = Data[2] or Data.mode
            else
                Key = Data
            end
            if typeof(Key) == 'EnumItem' then
                Key = Key.Name
            end
            if not Key then
                return
            end
            DisplayLabel.Text = Key;
            KeyPicker.Value = Key;
            if Mode and ModeButtons[Mode] then
                ModeButtons[Mode]:Select();
            end
            KeyPicker:Update();
            Library:SafeCallback(KeyPicker.ChangedCallback, Key)
            Library:SafeCallback(KeyPicker.Changed, Key)
        end;

        function KeyPicker:OnClick(Callback)
            KeyPicker.Clicked = Callback
        end

        function KeyPicker:OnChanged(Callback)
            KeyPicker.Changed = Callback
            Callback(KeyPicker.Value)
        end

        if ParentObj.Addons then
            table.insert(ParentObj.Addons, KeyPicker)
            table.insert(Library.KeyPickerList, KeyPicker)
        end

        function KeyPicker:DoClick()
            if ParentObj.Type == 'Toggle' and KeyPicker.SyncToggleState then
                ParentObj:SetValue(not ParentObj.Value)
            end

            Library:SafeCallback(KeyPicker.Callback, KeyPicker.Toggled)
            Library:SafeCallback(KeyPicker.Clicked, KeyPicker.Toggled)
        end

        local Picking = false;
        local CaptureEvent = nil;

        local function StartPicking()
            if Picking or KeyPicker.Enabled == false then
                return
            end

            ModeSelectOuter.Visible = false;
            Picking = true;
            Library.Controller.Picking = true;

            local Break;
            local Text = '';

            task.delay(10, function()
                if Library.Unloaded then
                    return
                end
                if Picking then
                    Break = true;
                    Picking = false;
                    Library.Controller.Picking = false;
                    DisplayLabel.Text = KeyPicker.Value;
                    if CaptureEvent then
                        CaptureEvent:Disconnect();
                        CaptureEvent = nil;
                    end
                end
            end)

            DisplayLabel.Text = '';

            task.spawn(function()
                while (not Break) do
                    if Text == '...' then
                        Text = '';
                    end

                    Text = Text .. '.';
                    DisplayLabel.Text = Text;

                    task.wait(0.4);
                end
            end);

            task.delay(0.2, function()
                if Library.Unloaded or not Picking then
                    return
                end

                CaptureEvent = Library:TrackedConnect(InputService.InputBegan, function(Input)
                    local Key = Library:GetInputKeyName(Input);
                    if not Key then
                        return;
                    end

                    Break = true;
                    Picking = false;
                    Library.Controller.Picking = false;

                    DisplayLabel.Text = Key;
                    KeyPicker.Value = Key;
                    PickOuter.Size = UDim2.new(0, (#Key > 4) and 44 or 28, 0, 15);
                    Library:SafeCallback(KeyPicker.ChangedCallback, Key)
                    Library:SafeCallback(KeyPicker.Changed, Key)

                    Library:AttemptSave();
                    if CaptureEvent then
                        CaptureEvent:Disconnect();
                        CaptureEvent = nil;
                    end
                end);
            end);
        end

        local function CycleMode()
            local NextMode
            local Found = false

            for _, Mode in next, Modes do
                if Found then
                    NextMode = Mode
                    break
                end
                if Mode == KeyPicker.Mode then
                    Found = true
                end
            end

            if not NextMode then
                NextMode = Modes[1]
            end

            if ModeButtons[NextMode] then
                ModeButtons[NextMode]:Select()
                KeyPicker:Update()
                Library:AttemptSave()
            end
        end

        PlaceModeMenu = function()
            local Camera = workspace.CurrentCamera
            local Viewport = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
            local Margin = 4
            local AbsSize = ModeSelectOuter.AbsoluteSize
            local PickHeight = PickOuter.Size.Y.Offset
            local Scale = 1

            if PickHeight > 0 and PickOuter.AbsoluteSize.Y > 0 then
                Scale = PickOuter.AbsoluteSize.Y / PickHeight
            end

            local Width = (AbsSize.X > 0) and AbsSize.X or (ModeSelectOuter.Size.X.Offset * Scale)
            local Height = (AbsSize.Y > 0) and AbsSize.Y or (ModeSelectOuter.Size.Y.Offset * Scale)
            local AnchorPos, AnchorSize = PickOuter.AbsolutePosition, PickOuter.AbsoluteSize
            local X = AnchorPos.X
            local Y = AnchorPos.Y + AnchorSize.Y + 2

            if Y + Height > Viewport.Y - Margin then
                local Above = AnchorPos.Y - Height - 2
                if Above >= Margin then
                    Y = Above
                end
            end

            X = math.clamp(X, Margin, math.max(Margin, Viewport.X - Width - Margin))
            Y = math.clamp(Y, Margin, math.max(Margin, Viewport.Y - Height - Margin))

            local Current = ModeSelectOuter.AbsolutePosition
            ModeSelectOuter.Position = ModeSelectOuter.Position + UDim2.fromOffset((X - Current.X) / Scale, (Y - Current.Y) / Scale)
        end

        local function ShowModeMenu()
            ModeSelectOuter.Visible = true
            PlaceModeMenu()
            task.defer(PlaceModeMenu)
        end

        PickOuter.InputBegan:Connect(function(Input)
            if Library:MouseIsOverOpenedFrame(Input) then
                return
            end

            if Input.UserInputType == Enum.UserInputType.Touch then
                local Ended = false
                local Showed = false
                local EndedConnection

                task.delay(0.4, function()
                    if not Ended and not Picking then
                        Showed = true
                        ShowModeMenu()
                    end
                end)

                EndedConnection = Library:TrackedConnect(InputService.InputEnded, function(EndInput)
                    if EndInput ~= Input then
                        return
                    end

                    Ended = true
                    EndedConnection:Disconnect()

                    if not Showed and not Picking then
                        StartPicking()
                    end
                end)
            elseif Input.UserInputType == Enum.UserInputType.MouseButton1 then
                StartPicking()
            elseif Input.UserInputType == Enum.UserInputType.MouseButton2 then
                ShowModeMenu()
            end
        end);

        Library:AddFocusable(PickOuter, {
            Activate = function()
                if KeyPicker.Enabled ~= false then
                    StartPicking()
                end
            end;
            Secondary = function()
                if KeyPicker.Enabled ~= false then
                    CycleMode()
                end
            end;
        })

        Library:GiveSignal(InputService.InputBegan:Connect(function(Input)
            if Library:IsWarningOpen() then
                return
            end

            if (not Picking) and KeyPicker.Enabled ~= false then
                if KeyPicker.Mode == 'Toggle' then
                    local Key = KeyPicker.Value;

                    if Key == 'MB1' or Key == 'MB2' or Key == 'Touch' then
                        if Key == 'MB1' and Input.UserInputType == Enum.UserInputType.MouseButton1
                        or Key == 'MB2' and Input.UserInputType == Enum.UserInputType.MouseButton2 
                        or Key == 'Touch' and Input.UserInputType == Enum.UserInputType.Touch then
                            KeyPicker.Toggled = not KeyPicker.Toggled
                            KeyPicker:DoClick()
                        end;
                    elseif Input.UserInputType == Enum.UserInputType.Keyboard or Library:IsGamepadInput(Input) then
                        if Input.KeyCode and Input.KeyCode.Name == Key then
                            KeyPicker.Toggled = not KeyPicker.Toggled;
                            KeyPicker:DoClick()
                        end;
                    end;
                end;

                KeyPicker:Update();
            end;
            if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) and ModeSelectOuter.Visible then
                if not Library:IsPointOverFrame(Library:GetPointerPoint(Input), ModeSelectOuter) then
                    ModeSelectOuter.Visible = false;
                end;
            end;
        end))

        Library:GiveSignal(InputService.InputEnded:Connect(function(Input)
            if (not Picking) then
                KeyPicker:Update();
            end;
        end))

        KeyPicker.Outer = PickOuter
        KeyPicker.Inner = PickInner
        KeyPicker.Label = DisplayLabel
        KeyPicker.KeyHeight = 15
        function KeyPicker:ApplySkinStyle()
            local Modern = Library:GetSkinOption('ComponentStyle', 'Default') == 'Modern'
            KeyPicker.KeyHeight = Modern and 16 or 15
            local Radius = Modern and (tonumber(Library:GetSkinOption('KeyPickerCornerRadius', 4)) or 4) or Library.CornerRadius
            Library:SetCorner(PickOuter, Radius)
            Library:SetCorner(PickInner, Radius)
            Library:SetCorner(ModeSelectOuter, Modern and 5 or Library.CornerRadius)
            Library:SetCorner(ModeSelectInner, Modern and 5 or Library.CornerRadius)
            if Modern then
                DisplayLabel.Font = ResolveFont(Library:GetSkinOption('KeyPickerFont') or 'GothamBold')
                DisplayLabel.TextSize = math.max(Library.FontSize - 3, 8)
            else
                DisplayLabel.Font = Library.Font
                DisplayLabel.TextSize = math.max(Library.FontSize - 1, 8)
            end
            FitPickOuter(KeyPicker.Value)
            if ParentObj and ParentObj.RefreshAddonLayout then
                ParentObj:RefreshAddonLayout()
            end
            return KeyPicker
        end
        Library:AddComponentAPI(KeyPicker, {
            Frame = PickOuter;
            Label = DisplayLabel;
            ColorTarget = PickInner;
            Info = Info;
            IconParent = AddonParent;
            IconSize = 12;
            OnIcon = function(Self, Icon)
                if Icon then
                    Icon.AnchorPoint = Vector2.new(0, 0)
                    Icon.Position = UDim2.new(0, 0, 0, 1)
                    Icon.Size = UDim2.fromOffset(Self.IconSize or 12, Self.IconSize or 12)
                    Icon.LayoutOrder = -1
                    Icon.ZIndex = 9
                end
                if ParentObj and ParentObj.RefreshAddonLayout then
                    ParentObj:RefreshAddonLayout()
                end
            end;
            DestroyFrames = { ModeSelectOuter };
        })

        KeyPicker:Update();
        Options[Idx] = KeyPicker;

        return self;
    end;

    BaseAddons.__index = Funcs;
    BaseAddons.__namecall = function(Table, Key, ...)
        return Funcs[Key](...);
    end;
end;

local BaseGroupbox = {};

do
    local Funcs = {};
    function Funcs:SetCornerRadius(Radius)
        self.CornerRadius = Radius
        for _, Frame in next, { self.Outer, self.Inner, self.Frame } do
            if Frame then
                Library:SetCorner(Frame, Radius)
            end
        end
        return self
    end
    function Funcs:GetCornerRadius()
        return self.CornerRadius
    end
    function Funcs:AddBlank(Size)
        local Groupbox = self;
        local Container = Groupbox.Container;
        Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, Size);
            ZIndex = 1;
            Parent = Container;
        });
    end;

    function Funcs:AddCustomGui(Config)
        Config = Config or {}

        local Groupbox = self;
        local Container = Groupbox.Container;

        local Holder = Library:Create('Frame', {
            Name = Config.Name or 'CustomGui';
            BackgroundColor3 = Config.BackgroundColor3 or Library.MainColor;
            BackgroundTransparency = Config.Transparent and 1 or 0;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 0, Config.Height or 60);
            ZIndex = 5;
            Parent = Container;
        })

        if not Config.BackgroundColor3 then
            Library:AddToRegistry(Holder, { BackgroundColor3 = 'MainColor' })
        end

        if Groupbox.Resize then
            Groupbox:Resize()
        end

        return Holder
    end;

    function Funcs:AddRow(Columns)
        local Groupbox = self
        local Container = Groupbox.Container

        local ColumnsCount = type(Columns) == 'number' and math.max(1, Columns) or 2

        local RowOuter = Library:Create('Frame', {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            ZIndex = 1,
            Parent = Container
        })

        Library:Create('UIListLayout', {
            FillDirection = Enum.FillDirection.Horizontal,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 8),
            Parent = RowOuter
        })

        local Boxes = {}

        for i = 1, ColumnsCount do
            local Box = { Type = 'Groupbox'; ParentGroupbox = Groupbox }

            local BoxContainer = Library:Create('Frame', {
                BackgroundTransparency = 1,
                Size = UDim2.new(1 / ColumnsCount, -((ColumnsCount - 1) * 8) / ColumnsCount, 1, 0),
                ZIndex = 1,
                Parent = RowOuter
            })

            local BoxLayout = Library:Create('UIListLayout', {
                FillDirection = Enum.FillDirection.Vertical,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 4),
                Parent = BoxContainer
            })

            Box.Container = BoxContainer
            setmetatable(Box, BaseGroupbox)

            function Box:Resize()
                local maxHeight = 0
                for _, child in next, RowOuter:GetChildren() do
                    if child:IsA('Frame') then
                        local layout = child:FindFirstChildOfClass('UIListLayout')
                        if layout and layout.AbsoluteContentSize.Y > maxHeight then
                            maxHeight = layout.AbsoluteContentSize.Y
                        end
                    end
                end
                RowOuter.Size = UDim2.new(1, 0, 0, maxHeight)
                if Groupbox.Resize then
                    Groupbox:Resize()
                end
            end

            BoxLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
                Box:Resize()
            end)

            table.insert(Boxes, Box)
        end

        Groupbox:AddBlank(1)
        if Groupbox.Resize then Groupbox:Resize() end

        return unpack(Boxes)
    end;
    function Funcs:AddLabel(Text, DoesWrap, Idx)
        local Label = {}
        local Info = nil

        if type(DoesWrap) == 'table' then
            Info = DoesWrap
            Idx = Idx or Text
            Text = Info.Text ~= nil and Info.Text or tostring(Idx)
            DoesWrap = Info.DoesWrap == true or Info.Wrap == true
        elseif type(DoesWrap) == 'string' and Idx == nil then
            Idx = DoesWrap
            DoesWrap = false
        end

        Text = Text ~= nil and tostring(Text) or ''
        DoesWrap = DoesWrap == true

        local Groupbox = self;
        local Container = Groupbox.Container;

        local Width = math.max(Container.AbsoluteSize.X - 4, 120)
        local TextHeight = 15
        if DoesWrap then
            TextHeight = math.max(select(2, Library:GetTextBounds(Text, Library.Font, Library.FontSize, Vector2.new(Width, math.huge))), 15)
        end

        local TextLabel = Library:CreateLabel({
            Size = UDim2.new(1, -4, 0, TextHeight);
            TextSize = Library.FontSize;
            Text = Text;
            TextWrapped = DoesWrap,
            TextTruncate = Enum.TextTruncate.AtEnd;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 5;
            Parent = Container;
        });
        if not DoesWrap then
            Library:Create('UIListLayout', {
                Padding = UDim.new(0, 4);
                FillDirection = Enum.FillDirection.Horizontal;
                HorizontalAlignment = Enum.HorizontalAlignment.Right;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Parent = TextLabel;
            });
        end

        Label.Type = 'Label'
        Label.TextLabel = TextLabel;
        Label.Container = Container;
        Label.Outer = TextLabel

        local function FitWidth()
            local ParentWidth = Container.AbsoluteSize.X
            if ParentWidth > 0 then
                Width = math.max(ParentWidth - 4, 40)
            end
        end

        function Label:SetText(NewText)
            TextLabel.Text = tostring(NewText)

            if DoesWrap then
                FitWidth()
                local Y = select(2, Library:GetTextBounds(TextLabel.Text, Library.Font, Library.FontSize, Vector2.new(Width, math.huge)))
                TextLabel.Size = UDim2.new(1, -4, 0, math.max(Y, 15))
            end

            if Groupbox.Resize then
                Groupbox:Resize();
            end
            return Label
        end

        function Label:GetText()
            return TextLabel.Text
        end

        function Label:SetVisible(Bool)
            Label.Visible = Bool ~= false
            TextLabel.Visible = Label.Visible
            if Groupbox.Resize then
                Groupbox:Resize()
            end
            return Label
        end

        Label.Visible = Info == nil or Info.Visible ~= false
        TextLabel.Visible = Label.Visible

        Library:AddComponentAPI(Label, {
            Frame = TextLabel;
            Label = TextLabel;
            Groupbox = Groupbox;
            Info = Info;
            Text = Text;
        })

        if not DoesWrap then
            setmetatable(Label, BaseAddons);
        end

        Groupbox:AddBlank(Info and Info.BlankSize or 5);
        Groupbox:Resize();

        if Idx ~= nil then
            Library.Labels[Idx] = Label
        end

        return Label;
    end;
    function Funcs:AddButton(...)
        local Button = {};
        local ButtonInfo = type(select(1, ...)) == 'table' and select(1, ...) or nil
        local function ProcessButtonParams(Class, Obj, ...)
            local Props = select(1, ...)
            if type(Props) == 'table' then
                Obj.Text = Props.Text
                Obj.Func = Props.Func
                Obj.DoubleClick = Props.DoubleClick
                Obj.Tooltip = Props.Tooltip
                Obj.Popup = Props.Popup
                Obj.Icon = Props.Icon
                Obj.IconFallback = Props.IconFallback
                Obj.IconColor = Props.IconColor
                Obj.IconSize = Props.IconSize
            else
                Obj.Text = select(1, ...)
                Obj.Func = select(2, ...)
            end

            assert(type(Obj.Func) == 'function', 'AddButton: `Func` callback is missing.');
        end

        ProcessButtonParams('Button', Button, ...)

        local Groupbox = self;
        local Container = Groupbox.Container;

        local function CreateBaseButton(Button)
            local Outer = Library:Create('Frame', {
                BackgroundColor3 = Color3.new(0, 0, 0);
                BorderColor3 = Color3.new(0, 0, 0);
                Size = UDim2.new(1, -4, 0, 20);
                ZIndex = 5;
            });
            local Inner = Library:Create('Frame', {
                BackgroundColor3 = Library.MainColor;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 1, 0);
                ZIndex = 6;
                Parent = Outer;
            });
            local         Label = Library:CreateLabel({
                Position = UDim2.fromOffset(0, 0);
                Size = UDim2.new(1, -(Button.Popup and 22 or 0), 1, 0);
                TextSize = Library.FontSize;
                Text = Button.Text;
                TextTruncate = Enum.TextTruncate.AtEnd;
                ZIndex = 6;
                Parent = Inner;
            });

            Library:Create('UIGradient', {
                Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 212, 212))
                });
                Rotation = 90;
                Parent = Inner;
            });
            Library:AddToRegistry(Outer, {
                BorderColor3 = 'Black';
            });
            Library:AddToRegistry(Inner, {
                BackgroundColor3 = 'MainColor';
                BorderColor3 = 'OutlineColor';
            });
            Library:OnHighlight(Outer, Outer,
                { BorderColor3 = 'AccentColor' },
                { BorderColor3 = 'Black' },
                Button
            );
            if Button.Popup then
                Button.PopupInstance, Button.PopupGear = Library:CreatePopupButton(Inner, Button.Popup)
            end
            return Outer, Inner, Label
        end

        local function InitEvents(Button)
            local function WaitForEvent(event, timeout, validator)
                local bindable = Instance.new('BindableEvent')
                local connection = event:Once(function(...)

                    if type(validator) == 'function' and validator(...) then
                        bindable:Fire(true)
                    else
                        bindable:Fire(false)
                    end
                end)
                task.delay(timeout, function()
                    connection:disconnect()
                    bindable:Fire(false)
                end)
                return bindable.Event:Wait()
            end

            local function ValidateClick(Input)
                if Library.PopupClickTime and tick() - Library.PopupClickTime < 0.15 then
                    return false
                end

                if Button.PopupGear and Button.PopupGear.Parent then
                    local Pos, Size = Button.PopupGear.AbsolutePosition, Button.PopupGear.AbsoluteSize
                    if Input.Position.X >= Pos.X and Input.Position.X <= Pos.X + Size.X
                        and Input.Position.Y >= Pos.Y and Input.Position.Y <= Pos.Y + Size.Y then
                        return false
                    end
                end

                if Library:MouseIsOverOpenedFrame() then
                    return false
                end

                if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                    return false
                end

                return true
            end

            Library:ConnectTap(Button.Outer, function(Input)
                if not ValidateClick(Input) then return end

                if Button.Locked or Button.Enabled == false then return end

                if Button.DoubleClick then
                    Library:RemoveFromRegistry(Button.Label)
                    Library:AddToRegistry(Button.Label, { TextColor3 = 'AccentColor' })

                    Button.Label.TextColor3 = Library.AccentColor
                    Button.Label.Text = 'Are you sure?'
                    Button.Locked = true

                    local clicked = WaitForEvent(Button.Outer.InputBegan, 0.5, ValidateClick)

                    Library:RemoveFromRegistry(Button.Label)
                    Library:AddToRegistry(Button.Label, { TextColor3 = 'FontColor' })

                    Button.Label.TextColor3 = Library.FontColor
                    Button.Label.Text = Button.Text
                    task.defer(rawset, Button, 'Locked', false)

                    if clicked then
                        Library:SafeCallback(Button.Func)
                    end

                    return
                end

                Library:SafeCallback(Button.Func);
            end)
        end

        Button.Outer, Button.Inner, Button.Label = CreateBaseButton(Button)
        Button.Outer.Parent = Container
        Button.Type = 'Button'
        function Button:ApplySkinStyle()
            local Modern = Library:GetSkinOption('ComponentStyle', 'Default') == 'Modern'
            local Height = tonumber(Library:GetToken('ControlHeight')) or (Modern and 24 or 20)
            Button.Outer.Size = UDim2.new(1, Modern and 0 or -4, 0, Height)
            local Radius = Modern and (tonumber(Library:GetSkinOption('ButtonCornerRadius', 5)) or 5) or nil
            local Corner = Radius and UDim.new(0, Radius) or Library.CornerRadius
            Library:SetCorner(Button.Outer, Corner)
            Library:SetCorner(Button.Inner, Corner)
            local Gradient = Button.Inner:FindFirstChildOfClass('UIGradient')
            if Gradient then
                Gradient.Enabled = not Modern
            end
            Button.Label.TextSize = Modern and 11 or Library.FontSize
            if Groupbox and Groupbox.Resize then
                Groupbox:Resize()
            end
            return Button
        end

        InitEvents(Button)

        Library:AddComponentAPI(Button, {
            Frame = Button.Outer;
            Label = Button.Label;
            Groupbox = Groupbox;
            ColorTarget = Button.Inner;
            Info = ButtonInfo;
            Text = Button.Text;
            IconParent = Button.Inner;
            IconSize = 14;
            OnIcon = function(Self, Icon, HasIcon)
                local PopupWidth = Self.Popup and 22 or 0
                local Offset = HasIcon and ((tonumber(Self.IconSize) or 14) + 4) or 0
                Button.Label.Position = UDim2.fromOffset(Offset, 0)
                Button.Label.Size = UDim2.new(1, -(Offset + PopupWidth), 1, 0)
                if Icon then
                    Icon.AnchorPoint = Vector2.new(0, 0.5)
                    Icon.Position = UDim2.new(0, 3, 0.5, 0)
                    Icon.Size = UDim2.fromOffset(Self.IconSize or 14, Self.IconSize or 14)
                    Icon.ZIndex = 9
                end
            end;
        })

        Library:AddFocusable(Button.Outer, {
            Activate = function()
                if not Button.Locked and Button.Enabled ~= false then
                    Library:SafeCallback(Button.Func)
                end
            end;
        })

        function Button:AddTooltip(tooltip)
            if type(tooltip) == 'string' then
                Library:AddToolTip(tooltip, self.Outer)
            end
            return self
        end

        function Button:AddPopup(Config)
            if not Button.PopupInstance then
                Button.Popup = true
                Button.PopupInstance, Button.PopupGear = Library:CreatePopupButton(Button.Inner, Config)
                local Offset = Button.IconObject and ((tonumber(Button.IconSize) or 14) + 4) or 0
                Button.Label.Position = UDim2.fromOffset(Offset, 0)
                Button.Label.Size = UDim2.new(1, -(Offset + 22), 1, 0)
            end
            return Button.PopupInstance
        end

        function Button:AddButton(...)
            local SubButton = {}

            ProcessButtonParams('SubButton', SubButton, ...)

            self.Outer.Size = UDim2.new(0.5, -2, 0, 20)

            SubButton.Outer, SubButton.Inner, SubButton.Label = CreateBaseButton(SubButton)

            SubButton.Outer.Position = UDim2.new(1, 3, 0, 0)
            SubButton.Outer.Parent = self.Outer
            local function SyncSubButtonSize()
                local ParentSize = self.Outer.AbsoluteSize
                if ParentSize.X and ParentSize.X > 0 then
                    SubButton.Outer.Size = UDim2.new(0, ParentSize.X - 2, 0, ParentSize.Y)
                end
            end
            SyncSubButtonSize()
            self.Outer:GetPropertyChangedSignal('AbsoluteSize'):Connect(SyncSubButtonSize)

            Library:AddComponentAPI(SubButton, {
                Frame = SubButton.Outer;
                Label = SubButton.Label;
                Groupbox = Groupbox;
                ColorTarget = SubButton.Inner;
                Text = SubButton.Text;
                Icon = SubButton.Icon;
                IconFallback = SubButton.IconFallback;
                IconColor = SubButton.IconColor;
                IconParent = SubButton.Inner;
                IconSize = 14;
                OnIcon = function(Self, Icon, HasIcon)
                    local Offset = HasIcon and ((tonumber(Self.IconSize) or 14) + 4) or 0
                    SubButton.Label.Position = UDim2.fromOffset(Offset, 0)
                    SubButton.Label.Size = UDim2.new(1, -Offset, 1, 0)
                    if Icon then
                        Icon.AnchorPoint = Vector2.new(0, 0.5)
                        Icon.Position = UDim2.new(0, 3, 0.5, 0)
                        Icon.Size = UDim2.fromOffset(Self.IconSize or 14, Self.IconSize or 14)
                        Icon.ZIndex = 9
                    end
                end;
            })

            function SubButton:AddTooltip(tooltip)
                if type(tooltip) == 'string' then
                    Library:AddToolTip(tooltip, self.Outer)
                 end
                return SubButton
            end

            if type(SubButton.Tooltip) == 'string' then
                SubButton:AddTooltip(SubButton.Tooltip)
            end

            InitEvents(SubButton)

            Library:AddFocusable(SubButton.Outer, {
                Activate = function()
                    if not SubButton.Locked then
                        Library:SafeCallback(SubButton.Func)
                    end
                end;
            })

            return SubButton
        end

        if type(Button.Tooltip) == 'string' then
            Button:AddTooltip(Button.Tooltip)
        end

        Groupbox:AddBlank(5);
        Groupbox:Resize();

        return Button;
    end;

    function Funcs:AddDivider()
        local Groupbox = self;
        local Container = self.Container

        local Divider = {
            Type = 'Divider',
        }

        Groupbox:AddBlank(2);
        local DividerOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(0, 0, 0);
            BorderColor3 = Color3.new(0, 0, 0);
            Size = UDim2.new(1, -4, 0, 5);
            ZIndex = 5;
            Parent = Container;
        });
        local DividerInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderColor3 = Library.OutlineColor;
            BorderMode = Enum.BorderMode.Inset;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 6;
            Parent = DividerOuter;
        });
        Library:AddToRegistry(DividerOuter, {
            BorderColor3 = 'Black';
        });
        Library:AddToRegistry(DividerInner, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
        });
        Groupbox:AddBlank(9);
        Groupbox:Resize();
    end

    function Funcs:AddInput(Idx, Info)
        assert(Info.Text, 'AddInput: Missing `Text` string.')

        local Textbox = {
            Value = Info.Default or '';
            Numeric = Info.Numeric or false;
            Finished = Info.Finished or false;
            Type = 'Input';
            Callback = Info.Callback or function(Value) end;
        };
        local Groupbox = self;
        local Container = Groupbox.Container;

        local InputLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 0, 15);
            TextSize = Library.FontSize;
            Text = Info.Text;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 5;
            Parent = Container;
        });

        Groupbox:AddBlank(1);

        local TextBoxOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(0, 0, 0);
            BorderColor3 = Color3.new(0, 0, 0);
            Size = UDim2.new(1, -4, 0, 20);
            ZIndex = 5;
            Parent = Container;
        });
        local TextBoxInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 6;
            Parent = TextBoxOuter;
        });
        Library:AddToRegistry(TextBoxInner, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
        });
        Library:OnHighlight(TextBoxOuter, TextBoxOuter,
            { BorderColor3 = 'AccentColor' },
            { BorderColor3 = 'Black' },
            Textbox
        );
        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, TextBoxOuter)
        end

        Library:Create('UIGradient', {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 212, 212))
            });
            Rotation = 90;
            Parent = TextBoxInner;
        });
        local Container = Library:Create('Frame', {
            BackgroundTransparency = 1;
            ClipsDescendants = true;

            Position = UDim2.new(0, 5, 0, 0);
            Size = UDim2.new(1, -5, 1, 0);

            ZIndex = 7;
            Parent = TextBoxInner;
        })

        local Box = Library:Create('TextBox', {
            BackgroundTransparency = 1;

            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.fromScale(5, 1),

            Font = Library.Font;
            PlaceholderColor3 = Library.FontColor:Lerp(Library.BackgroundColor, 0.4);
            PlaceholderText = Info.Placeholder or '';

            Text = Info.Default or '';
            TextColor3 = Library.FontColor;
            TextSize = Library.FontSize;
            TextStrokeTransparency = 0;
            TextXAlignment = Enum.TextXAlignment.Left;

            ZIndex = 7;
            Parent = Container;
        });

        Library:ApplyTextStroke(Box);
        function Textbox:SetValue(Text)
            if Info.MaxLength and #Text > Info.MaxLength then
                Text = Text:sub(1, Info.MaxLength);
            end;

            if Textbox.Numeric then
                if (not tonumber(Text)) and Text:len() > 0 then
                    Text = Textbox.Value
                end
            end

            Textbox.Value = Text;
            Box.Text = Text;

            Library:SafeCallback(Textbox.Callback, Textbox.Value);
            Library:SafeCallback(Textbox.Changed, Textbox.Value);
        end;

        if Textbox.Finished then
            Box.FocusLost:Connect(function(enter)
                if not enter then return end

                Textbox:SetValue(Box.Text);
                Library:AttemptSave();
            end)
        else
            Box:GetPropertyChangedSignal('Text'):Connect(function()
                Textbox:SetValue(Box.Text);
                Library:AttemptSave();
            end);
        end

        local function Update()
            local PADDING = 2
            local reveal = Container.AbsoluteSize.X

            if not Box:IsFocused() or Box.TextBounds.X <= reveal - 2 * PADDING then
                Box.Position = UDim2.new(0, PADDING, 0, 0)
            else
                local cursor = Box.CursorPosition
                if cursor ~= -1 then
                    local subtext = string.sub(Box.Text, 1, cursor-1)
                    local width = TextService:GetTextSize(subtext, Box.TextSize, Box.Font, Vector2.new(math.huge, math.huge)).X

                    local currentCursorPos = Box.Position.X.Offset + width

                    if currentCursorPos < PADDING then
                        Box.Position = UDim2.fromOffset(PADDING-width, 0)
                    elseif currentCursorPos > reveal - PADDING - 1 then
                        Box.Position = UDim2.fromOffset(reveal-width-PADDING-1, 0)
                    end
                end
            end
        end

        task.spawn(Update)

        Box:GetPropertyChangedSignal('Text'):Connect(Update)
        Box:GetPropertyChangedSignal('CursorPosition'):Connect(Update)
        Box.FocusLost:Connect(Update)
        Box.Focused:Connect(Update)

        Library:AddToRegistry(Box, {
            TextColor3 = 'FontColor';
            PlaceholderColor3 = function()
                return Library.FontColor:Lerp(Library.BackgroundColor, 0.4)
            end;
        });

        function Textbox:OnChanged(Func)
            Textbox.Changed = Func;
            Func(Textbox.Value);
        end;

        Textbox.Outer = TextBoxOuter
        Textbox.Inner = TextBoxInner
        Textbox.TextBox = Box
        Textbox.Type = 'Input'
        function Textbox:ApplySkinStyle()
            local Modern = Library:GetSkinOption('ComponentStyle', 'Default') == 'Modern'
            local Height = tonumber(Library:GetToken('ControlHeight')) or (Modern and 24 or 20)
            TextBoxOuter.Size = UDim2.new(1, Modern and 0 or -4, 0, Height)
            local Radius = Modern and (tonumber(Library:GetSkinOption('InputCornerRadius', 5)) or 5) or Library.CornerRadius
            Library:SetCorner(TextBoxOuter, Radius)
            Library:SetCorner(TextBoxInner, Radius)
            local Gradient = TextBoxInner:FindFirstChildOfClass('UIGradient')
            if Gradient then
                Gradient.Enabled = not Modern
            end
            InputLabel.TextSize = Modern and 11 or Library.FontSize
            Box.TextSize = Modern and 11 or Library.FontSize
            local PadX = Modern and 8 or 5
            Container.Position = UDim2.new(0, PadX, 0, 0)
            Container.Size = UDim2.new(1, -PadX, 1, 0)
            if Groupbox and Groupbox.Resize then
                Groupbox:Resize()
            end
            return Textbox
        end
        Library:AddComponentAPI(Textbox, {
            Frame = TextBoxOuter;
            ExtraFrames = { InputLabel };
            Label = InputLabel;
            Groupbox = Groupbox;
            ColorTarget = TextBoxInner;
            Info = Info;
            Text = Info.Text;
            EnabledHandler = function(Self, Enabled)
                Box.TextEditable = Enabled
                Box.Active = Enabled
            end,
        })

        Groupbox:AddBlank(5);
        Groupbox:Resize();

        Options[Idx] = Textbox;

        return Textbox;
    end;

    local function BuildBooleanControl(Groupbox, Idx, Info, Style)
        Info = Info or {}
        Style = Style or 'Toggle'
        assert(Info.Text, 'AddToggle: Missing `Text` string.')

        local ControlWidth, ControlHeight = 13, 13
        if Style == 'Checkbox' then
            ControlWidth, ControlHeight = 14, 14
        elseif Style == 'ToggleSwitch' then
            ControlWidth, ControlHeight = 28, 14
        end

        local Toggle = {
            Value = Info.Default or false;
            Type = 'Toggle';
            Style = Style;
            Callback = Info.Callback or function(Value) end;
            Addons = {},
            Risky = Info.Risky,
        };
        local Container = Groupbox.Container;

        local Row = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, -4, 0, ControlHeight);
            ZIndex = 5;
            Parent = Container;
        });
        local ToggleOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(0, 0, 0);
            BorderColor3 = Color3.new(0, 0, 0);
            Size = UDim2.fromOffset(ControlWidth, ControlHeight);
            ZIndex = 5;
            Parent = Row;
        });
        Library:AddToRegistry(ToggleOuter, {
            BorderColor3 = 'Black';
        });

        local function SetCorner(Object, Radius)
            Library:SetCorner(Object, Radius)
        end

        if Style == 'ToggleSwitch' then
            SetCorner(ToggleOuter, UDim.new(1, 0))
        end

        local IsToggle = Style == 'Toggle'
        local ToggleInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderColor3 = Library.OutlineColor;
            BorderSizePixel = IsToggle and 0 or 1;
            Position = IsToggle and UDim2.new(0, 0, 0, 0) or UDim2.new(0, 1, 0, 1);
            Size = IsToggle and UDim2.new(1, 0, 1, 0) or UDim2.new(1, -2, 1, -2);
            ZIndex = 6;
            Parent = ToggleOuter;
        });
        Library:AddToRegistry(ToggleInner, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
        });
        if Style == 'ToggleSwitch' then
            SetCorner(ToggleInner, UDim.new(1, 0))
        end

        local CheckMark = Library:CreateLabel({
            Size = UDim2.new(1, 0, 1, 0);
            TextSize = math.max(Library.FontSize - 3, 8);
            Text = '✓';
            TextColor3 = Library.BackgroundColor;
            Visible = false;
            ZIndex = 7;
            Parent = ToggleInner;
        });
        Library:AddToRegistry(CheckMark, {
            TextColor3 = function()
                return ResolveSkinColor(Library:GetSkinOption('CheckmarkColor'), Library.BackgroundColor)
            end
        });

        local Knob = Library:Create('Frame', {
            BackgroundColor3 = Library.FontColor;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(2, 2);
            Size = UDim2.fromOffset(ControlHeight - 4, ControlHeight - 4);
            Visible = Style == 'ToggleSwitch';
            ZIndex = 7;
            Parent = ToggleInner;
        });
        Library:AddToRegistry(Knob, {
            BackgroundColor3 = function()
                if Toggle.Value and (Toggle.ControlStyle or Style) == 'ToggleSwitch' then
                    return ResolveSkinColor(Library:GetSkinOption('ToggleKnobOnColor'), Library.FontColor)
                end
                return ResolveSkinColor(Library:GetSkinOption('ToggleKnobColor'), Library.FontColor)
            end
        })
        SetCorner(Knob, UDim.new(1, 0))

        local ToggleLabel = Library:CreateLabel({
            Position = UDim2.fromOffset(ControlWidth + 6, 0);
            Size = UDim2.new(1, -(ControlWidth + 6), 1, 0);
            TextSize = Library.FontSize;
            Text = Info.Text;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextTruncate = Enum.TextTruncate.AtEnd;
            ZIndex = 6;
            Parent = Row;
        });
        local AddonHolder = Library:Create('Frame', {
            Name = 'Addons';
            BackgroundTransparency = 1;
            AnchorPoint = Vector2.new(1, 0.5);
            Position = UDim2.new(1, 0, 0.5, 0);
            Size = UDim2.new(0, 0, 1, 0);
            AutomaticSize = Enum.AutomaticSize.X;
            ZIndex = 6;
            Parent = Row;
        });
        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 4);
            FillDirection = Enum.FillDirection.Horizontal;
            HorizontalAlignment = Enum.HorizontalAlignment.Right;
            VerticalAlignment = Enum.VerticalAlignment.Center;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = AddonHolder;
        });
        if Info.Popup then
            Toggle.PopupInstance, Toggle.PopupGear = Library:CreatePopupButton(ToggleLabel, Info.Popup)
        end
        local ToggleRegion = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 8;
            Parent = Row;
        });
        Library:OnHighlight(ToggleRegion, ToggleOuter,
            { BorderColor3 = 'AccentColor' },
            { BorderColor3 = 'Black' },
            Toggle
        );
        function Toggle:UpdateColors()
            Toggle:Display();
        end;
        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, ToggleRegion)
        end

        local function GetToggleOffColor()
            if Toggle.MainColor then
                return Toggle.MainColor
            end
            return ResolveSkinColor(Library:GetSkinOption('ToggleOffColor'), Library.MainColor)
        end
        local function GetToggleKnobColor()
            if Toggle.Value and (Toggle.ControlStyle or Style) == 'ToggleSwitch' then
                return ResolveSkinColor(Library:GetSkinOption('ToggleKnobOnColor'), Library.FontColor)
            end
            return ResolveSkinColor(Library:GetSkinOption('ToggleKnobColor'), Library.FontColor)
        end
        function Toggle:Display()
            local On = Toggle.Value and true or false
            local OffColor = GetToggleOffColor()
            local AccentColor = Toggle.AccentColor or Library.AccentColor
            local DisplayStyle = Toggle.ControlStyle or Style
            ToggleInner.BackgroundColor3 = On and AccentColor or OffColor;
            ToggleInner.BorderColor3 = On and Library:GetDarkerColor(AccentColor) or Library.OutlineColor;

            Library.RegistryMap[ToggleInner].Properties.BackgroundColor3 = function()
                return On and (Toggle.AccentColor or Library.AccentColor) or GetToggleOffColor()
            end;
            Library.RegistryMap[ToggleInner].Properties.BorderColor3 = function()
                return On and Library:GetDarkerColor(Toggle.AccentColor or Library.AccentColor) or Library.OutlineColor
            end;

            CheckMark.Visible = DisplayStyle == 'Checkbox' and On or false
            Knob.Visible = DisplayStyle == 'ToggleSwitch'
            if DisplayStyle == 'ToggleSwitch' then
                Knob.BackgroundColor3 = GetToggleKnobColor()
                Knob.Size = UDim2.fromOffset(ControlHeight - 4, ControlHeight - 4)
                local TargetPosition = UDim2.fromOffset(On and (ControlWidth - ControlHeight) or 2, 2)
                if Library:AnimationsEnabled(Toggle) then
                    Library:Tween(Knob, Library:GetAnimationDuration(0.12, Toggle), { Position = TargetPosition }, Library:GetAnimationStyle(Toggle, Enum.EasingStyle.Quad), Enum.EasingDirection.Out)
                else
                    Knob.Position = TargetPosition
                end
            end
        end;

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func;
            Func(Toggle.Value);
        end

        function Toggle:SetText(Text)
            Toggle.Text = tostring(Text)
            ToggleLabel.Text = Toggle.Text
            return Toggle
        end

        function Toggle:AddPopup(Config)
            if not Toggle.PopupInstance then
                Toggle.PopupInstance, Toggle.PopupGear = Library:CreatePopupButton(ToggleLabel, Config)
            end
            return Toggle.PopupInstance
        end;

        function Toggle:SetValue(Bool)
            Bool = (not not Bool);
            Toggle.Value = Bool;
            Toggle:Display();

            for _, Addon in next, Toggle.Addons do
                if Addon.Type == 'KeyPicker' and Addon.SyncToggleState then
                    Addon.Toggled = Bool
                    Addon:Update()
                end
            end

            Library:SafeCallback(Toggle.Callback, Toggle.Value);
            Library:SafeCallback(Toggle.Changed, Toggle.Value);
            Library:UpdateDependencyBoxes();
        end;
        Library:ConnectTap(ToggleRegion, function(Input)
            if Toggle.Enabled == false then
                return
            end
            if Library:MouseIsOverOpenedFrame() then
                return
            end
            if Library.PopupClickTime and tick() - Library.PopupClickTime < 0.15 then
                return
            end
            if Toggle.PopupGear and Toggle.PopupGear.Parent then
                local Pos, Size = Toggle.PopupGear.AbsolutePosition, Toggle.PopupGear.AbsoluteSize
                if Input.Position.X >= Pos.X and Input.Position.X <= Pos.X + Size.X
                    and Input.Position.Y >= Pos.Y and Input.Position.Y <= Pos.Y + Size.Y then
                    return
                end
            end
            Toggle:SetValue(not Toggle.Value)
            Library:AttemptSave();
        end);
        Library:AddFocusable(ToggleOuter, {
            Activate = function()
                if Toggle.Enabled == false then
                    return
                end
                Toggle:SetValue(not Toggle.Value)
                Library:AttemptSave()
            end;
        })
        if Toggle.Risky then
            Library:RemoveFromRegistry(ToggleLabel)
            ToggleLabel.TextColor3 = Library.RiskColor
            Library:AddToRegistry(ToggleLabel, { TextColor3 = 'RiskColor' })
        end

        Toggle:Display();
        Groupbox:AddBlank(Info.BlankSize or 5 + 2);
        Groupbox:Resize();

        Toggle.TextLabel = ToggleLabel;
        Toggle.Container = Container;
        Toggle.Outer = ToggleOuter;
        Toggle.Inner = ToggleInner;
        Toggle.CheckMark = CheckMark;
        Toggle.Knob = Knob;
        Toggle.Row = Row;
        Toggle.AddonHolder = AddonHolder;
        Toggle.Text = Toggle.Text or Info.Text or '';
        function Toggle:RefreshAddonLayout()
            local W = ControlWidth
            local IconSize = tonumber(Toggle.IconSize) or 13
            local IconOffset = 0
            if Toggle.IconObject then
                IconOffset = Toggle.RightAligned and (IconSize + 4) or (IconSize + 2)
            end
            local AddonWidth = 0
            local AddonCount = 0
            for _, Child in next, AddonHolder:GetChildren() do
                if Child:IsA('GuiObject') then
                    AddonCount = AddonCount + 1
                    AddonWidth = AddonWidth + (Child.Size.X.Offset or 0)
                end
            end
            if AddonCount > 1 then
                AddonWidth = AddonWidth + 4 * (AddonCount - 1)
            end
            AddonHolder.Visible = AddonWidth > 0
            local Reserve = AddonWidth > 0 and (AddonWidth + 6) or 0
            if Toggle.RightAligned then
                ToggleOuter.AnchorPoint = Vector2.new(1, 0.5)
                ToggleOuter.Position = UDim2.new(1, 0, 0.5, 0)
                if Toggle.IconObject then
                    Toggle.IconObject.Position = UDim2.new(0, 0, 0.5, 0)
                end
                AddonHolder.Position = UDim2.new(1, -(W + 8), 0.5, 0)
                ToggleLabel.Position = UDim2.fromOffset(IconOffset, 0)
                ToggleLabel.Size = UDim2.new(1, -(W + 12 + IconOffset + Reserve), 1, 0)
                ToggleLabel.TextXAlignment = Enum.TextXAlignment.Left
            else
                ToggleOuter.AnchorPoint = Vector2.new(0, 0)
                ToggleOuter.Position = UDim2.new(0, 0, 0, 0)
                if Toggle.IconObject then
                    Toggle.IconObject.Position = UDim2.new(0, W + 6, 0.5, 0)
                end
                AddonHolder.Position = UDim2.new(1, 0, 0.5, 0)
                ToggleLabel.Position = UDim2.fromOffset(W + 6 + IconOffset, 0)
                ToggleLabel.Size = UDim2.new(1, -(W + 6 + IconOffset + Reserve), 1, 0)
            end
        end
        function Toggle:ApplySkinStyle()
            local Desired = Style
            if Style == 'Toggle' then
                local SkinToggle = Library:GetSkinOption('ToggleStyle', 'Default')
                if SkinToggle == 'Checkbox' then
                    Desired = 'Checkbox'
                elseif SkinToggle == 'Switch' or SkinToggle == 'ToggleSwitch' then
                    Desired = 'ToggleSwitch'
                end
            end
            local SkinDriven = Desired ~= Style
            local SkinToggleStyle = Library:GetSkinOption('ToggleStyle', 'Default')
            local AlignRight = SkinToggleStyle == 'Checkbox' or SkinToggleStyle == 'Switch' or SkinToggleStyle == 'ToggleSwitch'
            Toggle.ControlStyle = Desired
            Toggle.RightAligned = AlignRight
            local W, H = 13, 13
            if Desired == 'Checkbox' then
                W, H = 14, 14
            elseif Desired == 'ToggleSwitch' then
                W, H = 28, 14
            end
            ControlWidth, ControlHeight = W, H
            Row.Size = UDim2.new(1, -4, 0, H)
            ToggleOuter.Size = UDim2.fromOffset(W, H)
            local Radius = tonumber(Library:GetSkinOption('ToggleCornerRadius'))
            if SkinDriven then
                ToggleOuter.BackgroundTransparency = 1
                ToggleOuter.BorderSizePixel = 0
                ToggleInner.Position = UDim2.new(0, 0, 0, 0)
                ToggleInner.Size = UDim2.new(1, 0, 1, 0)
                if Desired == 'ToggleSwitch' then
                    SetCorner(ToggleOuter, UDim.new(1, 0))
                    SetCorner(ToggleInner, UDim.new(1, 0))
                    ToggleInner.BorderSizePixel = 0
                else
                    SetCorner(ToggleOuter, UDim.new(0, 0))
                    SetCorner(ToggleInner, Radius and UDim.new(0, Radius) or Library.CornerRadius)
                    ToggleInner.BorderSizePixel = 1
                end
            else
                ToggleOuter.BackgroundTransparency = 0
                ToggleOuter.BorderSizePixel = 1
                ToggleInner.Position = Style == 'Toggle' and UDim2.new(0, 0, 0, 0) or UDim2.new(0, 1, 0, 1)
                ToggleInner.Size = Style == 'Toggle' and UDim2.new(1, 0, 1, 0) or UDim2.new(1, -2, 1, -2)
                ToggleInner.BorderSizePixel = Style == 'Toggle' and 0 or 1
                if Style == 'ToggleSwitch' then
                    SetCorner(ToggleOuter, UDim.new(1, 0))
                    SetCorner(ToggleInner, UDim.new(1, 0))
                else
                    SetCorner(ToggleOuter, Library.CornerRadius)
                    SetCorner(ToggleInner, (Style == 'Checkbox' and Radius) and UDim.new(0, Radius) or Library.CornerRadius)
                end
            end
            CheckMark.TextSize = math.max(math.min(H - 3, Library.FontSize), 8)
            Knob.Size = UDim2.fromOffset(H - 4, H - 4)
            Toggle:RefreshAddonLayout()
            if Groupbox and Groupbox.Resize then
                Groupbox:Resize()
            end
            Toggle:Display()
            return Toggle
        end
        Library:AddComponentAPI(Toggle, {
            Frame = Row;
            Label = ToggleLabel;
            Groupbox = Groupbox;
            ColorTarget = ToggleInner;
            Info = Info;
            IconParent = Row;
            IconSize = 13;
            OnIcon = function(Self, Icon, HasIcon)
                if Icon then
                    local Size = tonumber(Self.IconSize) or 13
                    Icon.AnchorPoint = Vector2.new(0, 0.5)
                    Icon.Size = UDim2.fromOffset(Size, Size)
                    Icon.ZIndex = 9
                end
                Toggle:RefreshAddonLayout()
            end;
            SetColor = function(Self, Color)
                Self.MainColor = Color
                Self:Display()
            end;
            SetAccentColor = function(Self, Color)
                Self.AccentColor = Color
                Self:Display()
            end;
        })
        setmetatable(Toggle, BaseAddons);

        Toggles[Idx] = Toggle;

        Library:UpdateDependencyBoxes();

        return Toggle;
    end;

    function Funcs:AddToggle(Idx, Info)
        return BuildBooleanControl(self, Idx, Info, 'Toggle')
    end

    function Funcs:AddCheckbox(Idx, Info)
        return BuildBooleanControl(self, Idx, Info, 'Checkbox')
    end

    function Funcs:AddToggleSwitch(Idx, Info)
        return BuildBooleanControl(self, Idx, Info, 'ToggleSwitch')
    end

    local function AddGap(Container, Size)
        Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, Size);
            ZIndex = 1;
            Parent = Container;
        });
    end

    local function BuildSlider(Groupbox, Container, Idx, Info, CompactOverride)
        assert(Info.Default, 'AddSlider: Missing default value.');
        assert(Info.Text, 'AddSlider: Missing slider text.');
        assert(Info.Min, 'AddSlider: Missing minimum value.');
        assert(Info.Max, 'AddSlider: Missing maximum value.');
        assert(Info.Rounding, 'AddSlider: Missing rounding value.');
        local Slider = {
            Value = Info.Default;
            Min = Info.Min;
            Max = Info.Max;
            Rounding = Info.Rounding;
            MaxSize = 232;
            Type = 'Slider';
            Callback = Info.Callback or function(Value) end;
        };

        local SliderTitle = nil
        local SliderValueLabel = nil
        local IsCompact = CompactOverride or Info.Compact
        if not IsCompact then
            SliderTitle = Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 10);
                TextSize = Library.FontSize;
                Text = Info.Text;
                TextXAlignment = Enum.TextXAlignment.Left;
                TextYAlignment = Enum.TextYAlignment.Bottom;
                ZIndex = 5;
                Parent = Container;
            });
            SliderValueLabel = Library:CreateLabel({
                Name = 'Value';
                BackgroundTransparency = 1;
                AnchorPoint = Vector2.new(1, 0);
                Position = UDim2.new(1, 0, 0, 0);
                Size = UDim2.new(0, 0, 1, 0);
                AutomaticSize = Enum.AutomaticSize.X;
                TextSize = math.max(Library.FontSize - 1, 8);
                Text = '';
                TextXAlignment = Enum.TextXAlignment.Right;
                TextYAlignment = Enum.TextYAlignment.Center;
                Visible = false;
                ZIndex = 7;
                Parent = SliderTitle;
            });
            Library:AddToRegistry(SliderValueLabel, {
                TextColor3 = function()
                    return ResolveSkinColor(Library:GetSkinOption('SliderValueColor'), Library.FontColor)
                end;
                BackgroundColor3 = function()
                    return ResolveSkinColor(Library:GetSkinOption('SliderValueBadgeColor'), Library.MainColor)
                end;
            });
            Library:Create('UIPadding', {
                PaddingLeft = UDim.new(0, 0);
                PaddingRight = UDim.new(0, 0);
                Parent = SliderValueLabel;
            });
            AddGap(Container, 3);
        end

        local SliderOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(0, 0, 0);
            BorderSizePixel = 0;
            Size = UDim2.new(1, -4, 0, 13);
            ZIndex = 5;
            Parent = Container;
        });
        Library:AddToRegistry(SliderOuter, {
            BorderColor3 = 'Black';
        });
        local SliderInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 6;
            Parent = SliderOuter;
        });
        Library:AddToRegistry(SliderInner, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
        });
        SliderInner:GetPropertyChangedSignal('AbsoluteSize'):Connect(function()
            if Slider.Display then
                Slider:Display()
            end
        end)
        local Fill = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor;
            BorderSizePixel = 0;
            Size = UDim2.new(0, 0, 1, 0);
            ZIndex = 7;
            Parent = SliderInner;
        });
        Library:AddToRegistry(Fill, {
            BackgroundColor3 = 'AccentColor';
        });
        local Track = Library:Create('Frame', {
            Name = 'Track';
            BackgroundColor3 = Library.MainColor;
            BorderSizePixel = 0;
            AnchorPoint = Vector2.new(0, 0.5);
            Position = UDim2.new(0, 0, 0.5, 0);
            Size = UDim2.new(1, 0, 0, 14);
            Visible = false;
            ZIndex = 6;
            Parent = SliderInner;
        });
        Library:AddToRegistry(Track, {
            BackgroundColor3 = function()
                return ResolveSkinColor(Library:GetSkinOption('SliderTrackColor'), Library.MainColor)
            end;
        });
        Library:SetCorner(Track, UDim.new(1, 0));
        local Knob = Library:Create('Frame', {
            Name = 'Knob';
            BackgroundColor3 = Library.FontColor;
            BorderSizePixel = 0;
            AnchorPoint = Vector2.new(0.5, 0.5);
            Position = UDim2.new(0, 0, 0.5, 0);
            Size = UDim2.fromOffset(10, 10);
            Visible = false;
            ZIndex = 8;
            Parent = Track;
        });
        Library:AddToRegistry(Knob, {
            BackgroundColor3 = function()
                return ResolveSkinColor(Library:GetSkinOption('SliderKnobColor'), Library.FontColor)
            end;
        });
        Library:SetCorner(Knob, UDim.new(1, 0));
        local DisplayLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 1, 0);
            TextSize = Library.FontSize;
            Text = 'Infinite';
            ZIndex = 9;
            Parent = SliderInner;
        });
        local EditBox = Library:Create('TextBox', {
            BackgroundColor3 = Library.MainColor;
            BorderColor3 = Library.AccentColor;
            BorderMode = Enum.BorderMode.Inset;
            Size = UDim2.new(1, 0, 1, 0);
            Text = '';
            TextColor3 = Library.FontColor;
            TextSize = Library.FontSize;
            TextStrokeTransparency = 1;
            TextXAlignment = Enum.TextXAlignment.Center;
            Visible = false;
            ZIndex = 10;
            Parent = SliderInner;
        });
        Library:AddToRegistry(EditBox, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'AccentColor';
            TextColor3 = 'FontColor';
        });
        Library:OnHighlight(SliderOuter, SliderOuter,
            { BorderColor3 = 'AccentColor' },
            { BorderColor3 = 'Black' },
            Slider
        );
        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, SliderOuter)
        end

        function Slider:UpdateColors()
            Fill.BackgroundColor3 = Slider.AccentColor or Library.AccentColor;
        end;

        function Slider:Display()
            local Slim = Slider.Slim == true
            local TrackWidth = Slim and Track.AbsoluteSize.X or SliderInner.AbsoluteSize.X
            if TrackWidth and TrackWidth > 0 then
                Slider.MaxSize = TrackWidth
            end

            local Suffix = Info.Suffix or '';
            local Formatted = nil
            if Info.FormatDisplayValue then
                Formatted = Info.FormatDisplayValue(Slider, Slider.Value)
            end

            if Slim then
                DisplayLabel.Text = ''
                if SliderValueLabel then
                    if Formatted ~= nil then
                        SliderValueLabel.Text = tostring(Formatted)
                    else
                        SliderValueLabel.Text = tostring(Slider.Value) .. Suffix
                    end
                end
            elseif Formatted ~= nil then
                DisplayLabel.Text = tostring(Formatted)
            elseif IsCompact then
                DisplayLabel.Text = Info.Text .. ': ' .. tostring(Slider.Value) .. Suffix
            elseif Info.HideMax then
                DisplayLabel.Text = tostring(Slider.Value) .. Suffix
            else
                DisplayLabel.Text = tostring(Slider.Value) .. Suffix .. '/' .. tostring(Slider.Max) .. Suffix
            end

            local X = math.ceil(Library:MapValue(Slider.Value, Slider.Min, Slider.Max, 0, Slider.MaxSize));
            Fill.Size = UDim2.new(0, X, 1, 0);
            if Slim then
                Knob.Position = UDim2.new(0, X, 0.5, 0)
            end
        end;
        function Slider:StartEditing()
            if Slider.Enabled == false then
                return
            end
            Slider.Editing = true
            EditBox.Text = tostring(Slider.Value)
            EditBox.Visible = true
            DisplayLabel.Visible = false
            EditBox:CaptureFocus()
            EditBox.CursorPosition = #EditBox.Text + 1
        end
        EditBox.FocusLost:Connect(function(Enter)
            if Enter then
                local Num = tonumber(EditBox.Text)
                if Num then
                    Slider:SetValue(Num)
                end
            end
                        Slider.Editing = false
            EditBox.Visible = false
            DisplayLabel.Visible = not Slider.Slim

            Library:AttemptSave()
        end)
        function Slider:OnChanged(Func)
            Slider.Changed = Func;
            Func(Slider.Value);
        end;
        local function Round(Value)
            if Slider.Rounding == 0 then
                return math.floor(Value);
            end;


            return tonumber(string.format('%.' .. Slider.Rounding .. 'f', Value))
        end;
        function Slider:GetValueFromXOffset(X)
            return Round(Library:MapValue(X, 0, Slider.MaxSize, Slider.Min, Slider.Max));
        end;
        function Slider:SetValue(Str)
            local Num = tonumber(Str);
            if (not Num) then
                return;
            end;

            Num = Round(math.clamp(Num, Slider.Min, Slider.Max));

            Slider.Value = Num;
            Slider:Display();

            Library:SafeCallback(Slider.Callback, Slider.Value);
            Library:SafeCallback(Slider.Changed, Slider.Value);
        end;
        Library:LockScrollWhileHeld(SliderInner)
        SliderInner.InputBegan:Connect(function(Input)
            if Slider.Enabled == false then
                return
            end
            if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) and not Library:MouseIsOverOpenedFrame() then
                if Slider.Editing then
                    return
                end

                if tick() - (Slider.LastClick or 0) < 0.35 then
                    Slider.LastClick = 0
                    Slider:StartEditing()
                    return
                end
                Slider.LastClick = tick()

                local function UpdateSlider(PosX)
                    local gPos = Fill.AbsolutePosition.X
                    
                    local Diff = PosX - gPos
                    local nX = math.clamp(Diff, 0, Slider.MaxSize)

                    local nValue = Slider:GetValueFromXOffset(nX);
                    local OldValue = Slider.Value;
    
                    Slider.Value = nValue;

                    Slider:Display();

                    if nValue ~= OldValue then
                        Library:SafeCallback(Slider.Callback, Slider.Value);
                        Library:SafeCallback(Slider.Changed, Slider.Value);
                    end;
                end

                UpdateSlider(Input.Position.X)

                local ChangedConn = Library:TrackedConnect(InputService.InputChanged, function(Change)
                    if Change.UserInputType == Enum.UserInputType.MouseMovement or Change == Input then
                        UpdateSlider(Change.Position.X)
                    end
                end)

                local EndedConn
                EndedConn = Library:TrackedConnect(InputService.InputEnded, function(EndInput)
                    if EndInput == Input or EndInput.UserInputType == Enum.UserInputType.Touch then
                        ChangedConn:Disconnect()
                        EndedConn:Disconnect()
                        Library:AttemptSave()
                    end
                end)
            end;
        end);

        Library:AddFocusable(SliderOuter, {
            Activate = function()
                Slider:StartEditing()
            end;
            Adjust = function(Direction)
                local Step = Info.Step or (10 ^ -(Slider.Rounding or 0))
                Slider:SetValue(Slider.Value + ((Direction == 'Right' or Direction == 'Up') and Step or -Step))
                Library:AttemptSave()
            end;
        })

        Slider.Outer = SliderOuter
        Slider.Inner = SliderInner
        Slider.Fill = Fill
        Slider.Label = SliderTitle
        Slider.Track = Track
        Slider.Knob = Knob
        Slider.ValueLabel = SliderValueLabel
        Slider.DisplayLabel = DisplayLabel
        function Slider:ApplySkinStyle()
            local WantSlim = SliderTitle ~= nil and Library:GetSkinOption('SliderStyle', 'Default') == 'Slim'
            Slider.Slim = WantSlim
            if WantSlim then
                local TrackHeight = tonumber(Library:GetSkinOption('SliderTrackHeight', 4)) or 4
                TrackHeight = math.clamp(TrackHeight, 1, 13)
                local KnobOn = Library:GetSkinOption('SliderKnob', true) ~= false
                local KnobSize = tonumber(Library:GetSkinOption('SliderKnobSize', 10)) or 10
                SliderOuter.BackgroundTransparency = 1
                SliderInner.BackgroundTransparency = 1
                SliderTitle.Size = UDim2.new(1, 0, 0, 15)
                SliderTitle.TextYAlignment = Enum.TextYAlignment.Center
                DisplayLabel.Visible = false
                Track.Visible = true
                Track.Size = UDim2.new(1, 0, 0, TrackHeight)
                Fill.Parent = Track
                Fill.Size = UDim2.new(0, 0, 1, 0)
                Knob.Visible = KnobOn
                Knob.Size = UDim2.fromOffset(KnobSize, KnobSize)
                if SliderValueLabel then
                    SliderValueLabel.Visible = true
                    local Badge = Library:GetSkinOption('SliderValueBadge', false) == true
                    SliderValueLabel.BackgroundTransparency = Badge and 0 or 1
                    local Pad = SliderValueLabel:FindFirstChildOfClass('UIPadding')
                    if Pad then
                        Pad.PaddingLeft = UDim.new(0, Badge and 5 or 0)
                        Pad.PaddingRight = UDim.new(0, Badge and 5 or 0)
                    end
                    Library:SetCorner(SliderValueLabel, UDim.new(0, Badge and 4 or 0))
                end
            else
                SliderOuter.BackgroundTransparency = 0
                SliderInner.BackgroundTransparency = 0
                Track.Visible = false
                Knob.Visible = false
                Fill.Parent = SliderInner
                Fill.Size = UDim2.new(0, 0, 1, 0)
                DisplayLabel.Visible = true
                if SliderTitle then
                    SliderTitle.Size = UDim2.new(1, 0, 0, 10)
                    SliderTitle.TextYAlignment = Enum.TextYAlignment.Bottom
                end
                if SliderValueLabel then
                    SliderValueLabel.Visible = false
                end
            end
            Slider:Display()
            return Slider
        end
        Library:AddComponentAPI(Slider, {
            Frame = SliderOuter;
            ExtraFrames = { SliderTitle };
            Label = SliderTitle;
            Groupbox = Groupbox;
            ColorTarget = SliderInner;
            AccentTarget = Fill;
            Info = Info;
            Text = Info.Text;
            IconParent = function()
                return SliderTitle or SliderOuter
            end;
            OnIcon = function(Self, Icon)
                if Icon and not SliderTitle then
                    Icon.AnchorPoint = Vector2.new(1, 0.5)
                    Icon.Position = UDim2.new(1, -3, 0.5, 0)
                    Icon.Size = UDim2.fromOffset(Self.IconSize or 12, Self.IconSize or 12)
                    Icon.ZIndex = 9
                end
            end;
        })

        Slider:Display();

        return Slider;
    end

    function Funcs:AddSlider(Idx, Info)
        local Slider = BuildSlider(self, self.Container, Idx, Info, false)

        self:AddBlank(Info.BlankSize or 6);
        self:Resize();

        Options[Idx] = Slider;

        return Slider;
    end

    function Funcs:AddSubSlider(Idx, Info)
        assert(type(Info.Sliders) == 'table' and #Info.Sliders == 2, 'AddSubSlider: `Sliders` must contain exactly two slider tables.')

        local Groupbox = self
        local Container = Groupbox.Container
        local Built = {}

        if (Info.Orientation or 'Horizontal') == 'Vertical' then
            for Position, SubInfo in next, Info.Sliders do
                Built[Position] = BuildSlider(Groupbox, Container, SubInfo.Idx or (Idx .. '_' .. Position), SubInfo, false)
            end
        else
            local Row = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Size = UDim2.new(1, 0, 0, 13);
                ZIndex = 1;
                Parent = Container;
            })
            Library:Create('UIListLayout', {
                FillDirection = Enum.FillDirection.Horizontal;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Padding = UDim.new(0, 6);
                Parent = Row;
            })
            for Position, SubInfo in next, Info.Sliders do
                local SubFrame = Library:Create('Frame', {
                    BackgroundTransparency = 1;
                    Size = UDim2.new(0.5, -3, 0, 13);
                    ZIndex = 1;
                    Parent = Row;
                })
                Library:Create('UIListLayout', {
                    FillDirection = Enum.FillDirection.Vertical;
                    SortOrder = Enum.SortOrder.LayoutOrder;
                    Parent = SubFrame;
                })
                Built[Position] = BuildSlider(Groupbox, SubFrame, SubInfo.Idx or (Idx .. '_' .. Position), SubInfo, true)
            end
        end

        if Info.Callback then
            for _, Slider in next, Built do
                local Original = Slider.Callback
                Slider.Callback = function(Value)
                    Library:SafeCallback(Original, Value)

                    local Values = {}
                    for Index, Entry in next, Built do
                        Values[Index] = Entry.Value
                    end
                    Library:SafeCallback(Info.Callback, Values)
                end
            end
        end

        Groupbox:AddBlank(Info.BlankSize or 6)
        Groupbox:Resize()

        return Built
    end

    function Funcs:AddCurve(Idx, Info)
        assert(Info.Text, 'AddCurve: Missing curve text.')
        local PointCount = math.clamp(math.floor(Info.Points or 5), 2, 50)
        local Curve = {
            Type = 'Curve';
            Value = {};
            Min = Info.Min or 0;
            Max = Info.Max or 1;
            Rounding = Info.Rounding or 0;
            Callback = Info.Callback or function(Value) end;
        };

        local Groupbox = self
        local Container = Groupbox.Container

        local function Round(Value)
            if Curve.Rounding == 0 then
                return math.floor(Value + 0.5)
            end
            return tonumber(string.format('%.' .. Curve.Rounding .. 'f', Value))
        end

        local function Normalize(Value)
            if Curve.Max == Curve.Min then
                return 0
            end
            return math.clamp((Value - Curve.Min) / (Curve.Max - Curve.Min), 0, 1)
        end

        if not Info.Compact then
            Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 16);
                TextSize = Library.FontSize;
                Text = Info.Text;
                TextXAlignment = Enum.TextXAlignment.Left;
                TextYAlignment = Enum.TextYAlignment.Top;
                ZIndex = 5;
                Parent = Container;
            });
            AddGap(Container, 5)
        end

        local GraphOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(0, 0, 0);
            BorderSizePixel = 0;
            Size = UDim2.new(1, -4, 0, Info.Height or 130);
            ZIndex = 5;
            Parent = Container;
        });
        Library:AddToRegistry(GraphOuter, {
            BorderColor3 = 'Black';
        });
        local GraphInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderSizePixel = 0;
            ClipsDescendants = true;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 6;
            Parent = GraphOuter;
        });
        Library:AddToRegistry(GraphInner, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
        });
        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, GraphOuter)
        end

        local Plot = Library:Create('Frame', {
            BackgroundColor3 = Library.BackgroundColor;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(8, 8);
            Size = UDim2.new(1, -16, 1, -16);
            ZIndex = 6;
            Parent = GraphInner;
        });
        Library:AddToRegistry(Plot, {
            BackgroundColor3 = 'BackgroundColor';
        });

        for Index = 1, 4 do
            local GridLine = Library:Create('Frame', {
                BackgroundColor3 = Library.OutlineColor;
                BackgroundTransparency = 0.55;
                BorderSizePixel = 0;
                Position = UDim2.fromScale(0, Index / 4);
                Size = UDim2.new(1, 0, 0, 1);
                ZIndex = 8;
                Parent = Plot;
            });
            Library:AddToRegistry(GridLine, { BackgroundColor3 = 'OutlineColor' });
        end
        for Index = 1, 7 do
            local GridLine = Library:Create('Frame', {
                BackgroundColor3 = Library.OutlineColor;
                BackgroundTransparency = 0.55;
                BorderSizePixel = 0;
                Position = UDim2.fromScale(Index / 8, 0);
                Size = UDim2.new(0, 1, 1, 0);
                ZIndex = 8;
                Parent = Plot;
            });
            Library:AddToRegistry(GridLine, { BackgroundColor3 = 'OutlineColor' });
        end

        local Fill = Library:Create('Frame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            ClipsDescendants = true;
            Size = UDim2.fromScale(1, 1);
            ZIndex = 7;
            Parent = Plot;
        });
        local SampleCount = math.clamp(math.floor(Info.Samples or 240), 96, 320)
        local FillBars = {}
        for Index = 1, SampleCount do
            local Bar = Library:Create('Frame', {
                BackgroundColor3 = Library.AccentColor:Lerp(Library.BackgroundColor, 0.45);
                BorderSizePixel = 0;
                Size = UDim2.fromOffset(2, 1);
                ZIndex = 7;
                Parent = Fill;
            });
            local BarCorner = Bar:FindFirstChildOfClass('UICorner')
            if BarCorner then
                BarCorner:Destroy()
            end
            Library:AddToRegistry(Bar, {
                BackgroundColor3 = function()
                    return Library.AccentColor:Lerp(Library.BackgroundColor, 0.45)
                end
            });
            FillBars[Index] = Bar
        end

        local PathLine
        do
            local Success, NewPath = pcall(function() return Instance.new('Path2D') end)
            if Success and NewPath and Path2DControlPoint then
                NewPath.Color3 = Library.AccentColor
                NewPath.Thickness = 2
                NewPath.ZIndex = 9
                NewPath.Parent = Plot
                Library:AddToRegistry(NewPath, { Color3 = 'AccentColor' })
                PathLine = NewPath
            end
        end

        local CurveSegments = math.clamp(math.floor(Info.CurveSegments or 96), 24, 160)
        local Lines = {}
        if not PathLine then
            for Index = 1, CurveSegments do
                local Line = Library:Create('Frame', {
                    BackgroundColor3 = Library.AccentColor;
                    BorderSizePixel = 0;
                    AnchorPoint = Vector2.new(0.5, 0.5);
                    Size = UDim2.fromOffset(2, 2);
                    ZIndex = 9;
                    Parent = Plot;
                });
                Library:AddToRegistry(Line, { BackgroundColor3 = 'AccentColor' });
                Lines[Index] = Line
            end
        end
        local Handles = {}
        for Index = 1, PointCount do
            local Handle = Library:Create('Frame', {
                BackgroundColor3 = Library.FontColor;
                BorderSizePixel = 0;
                AnchorPoint = Vector2.new(0.5, 0.5);
                Size = UDim2.fromOffset(8, 8);
                Active = true;
                ZIndex = 10;
                Parent = Plot;
            });
            Library:AddToRegistry(Handle, { BackgroundColor3 = 'FontColor' })
            Library:SetCorner(Handle, UDim.new(0.32, 0))
            Handles[Index] = Handle
        end

        local Defaults = Info.Default or {}
        for Index = 1, PointCount do
            local Value = Defaults[Index]
            if Value == nil then
                Value = Curve.Min
            end
            Curve.Value[Index] = math.clamp(tonumber(Value) or Curve.Min, Curve.Min, Curve.Max)
        end

        local function BuildSampler()
            local Values, Deltas, Slopes = {}, {}, {}
            for Index = 1, PointCount do
                Values[Index] = Normalize(Curve.Value[Index])
            end

            for Index = 1, PointCount - 1 do
                Deltas[Index] = Values[Index + 1] - Values[Index]
            end

            Slopes[1] = Deltas[1]
            Slopes[PointCount] = Deltas[PointCount - 1]
            for Index = 2, PointCount - 1 do
                if Deltas[Index - 1] * Deltas[Index] <= 0 then
                    Slopes[Index] = 0
                else
                    Slopes[Index] = (Deltas[Index - 1] + Deltas[Index]) / 2
                end
            end

            for Index = 1, PointCount - 1 do
                local Delta = Deltas[Index]
                if Delta == 0 then
                    Slopes[Index] = 0
                    Slopes[Index + 1] = 0
                else
                    local A = Slopes[Index] / Delta
                    local B = Slopes[Index + 1] / Delta
                    local Sum = A * A + B * B
                    if Sum > 9 then
                        local Scale = 3 / math.sqrt(Sum)
                        Slopes[Index] = Scale * A * Delta
                        Slopes[Index + 1] = Scale * B * Delta
                    end
                end
            end

            return Values, Slopes
        end

        local function SampleAt(Values, Slopes, T)
            if PointCount == 2 then
                local Alpha = math.clamp(T, 0, 1)
                return Values[1] + (Values[2] - Values[1]) * Alpha
            end

            local Scaled = math.clamp(T, 0, 1) * (PointCount - 1)
            local Segment = math.clamp(math.floor(Scaled), 0, PointCount - 2)
            local Alpha = Scaled - Segment
            local P1, P2 = Values[Segment + 1], Values[Segment + 2]
            local M1, M2 = Slopes[Segment + 1], Slopes[Segment + 2]
            local A2 = Alpha * Alpha
            local A3 = A2 * Alpha
            local Value = (2 * A3 - 3 * A2 + 1) * P1
                + (A3 - 2 * A2 + Alpha) * M1
                + (-2 * A3 + 3 * A2) * P2
                + (A3 - A2) * M2
            return math.clamp(Value, 0, 1)
        end

        local function GetHandleSize()
            local MinSide = math.min(Plot.AbsoluteSize.X, Plot.AbsoluteSize.Y)
            return math.clamp(math.floor(MinSide * 0.05 + 0.5), 6, 8)
        end

        local function GetPadding()
            return GetHandleSize() / 2 + 1
        end

        local function Update()
            local Width, Height = Plot.AbsoluteSize.X, Plot.AbsoluteSize.Y
            if Width <= 0 or Height <= 0 then
                return
            end

            local MinSide = math.min(Width, Height)
            local HandleSize = GetHandleSize()
            local Pad = GetPadding()
            local DrawWidth = math.max(Width - Pad * 2, 1)
            local DrawHeight = math.max(Height - Pad * 2, 1)
            local LineThickness = math.clamp(MinSide * 0.016, 2, 3)
            local Values, Slopes = BuildSampler()
            local Points = {}

            for Index = 1, PointCount do
                local X = Pad + ((Index - 1) / (PointCount - 1)) * DrawWidth
                local Y = Pad + (1 - Normalize(Curve.Value[Index])) * DrawHeight
                Points[Index] = Vector2.new(X, Y)

                local Handle = Handles[Index]
                Handle.Size = UDim2.fromOffset(HandleSize, HandleSize)
                Handle.Position = UDim2.fromOffset(X, Y)

                local HandleCorner = Handle:FindFirstChildOfClass('UICorner')
                if HandleCorner then
                    HandleCorner.CornerRadius = UDim.new(0.32, 0)
                end
            end

            if PathLine then
                local HandleX = DrawWidth / (PointCount - 1) / 3
                local ControlPoints = {}
                for Index = 1, PointCount do
                    local HandleY = Slopes[Index] * DrawHeight / 3
                    ControlPoints[Index] = Path2DControlPoint.new(
                        UDim2.fromOffset(Points[Index].X, Points[Index].Y),
                        UDim2.fromOffset(-HandleX, HandleY),
                        UDim2.fromOffset(HandleX, -HandleY)
                    )
                end
                PathLine.Thickness = LineThickness
                PathLine:SetControlPoints(ControlPoints)
            else
                for Index = 1, #Lines do
                    local T1 = (Index - 1) / #Lines
                    local T2 = Index / #Lines
                    local A = Vector2.new(Pad + T1 * DrawWidth, Pad + (1 - SampleAt(Values, Slopes, T1)) * DrawHeight)
                    local B = Vector2.new(Pad + T2 * DrawWidth, Pad + (1 - SampleAt(Values, Slopes, T2)) * DrawHeight)
                    local Delta = B - A
                    local Line = Lines[Index]
                    Line.Position = UDim2.fromOffset((A.X + B.X) / 2, (A.Y + B.Y) / 2)
                    Line.Size = UDim2.fromOffset(math.max(Delta.Magnitude + LineThickness, 1), LineThickness)
                    Line.Rotation = math.deg(math.atan2(Delta.Y, Delta.X))
                end
            end

            local BarWidth = math.max(math.ceil(DrawWidth / SampleCount) + 1, 1)
            local FillTopOffset = math.max(LineThickness * 0.5 - 0.4, 0)
            for Index = 1, SampleCount do
                local T = (Index - 1) / (SampleCount - 1)
                local Y = Pad + (1 - SampleAt(Values, Slopes, T)) * DrawHeight + FillTopOffset
                local Bar = FillBars[Index]
                Bar.Position = UDim2.fromOffset(Pad + math.min(T * DrawWidth, math.max(DrawWidth - 1, 0)), Y)
                Bar.Size = UDim2.fromOffset(BarWidth, math.max(Height - Y, 0))
            end
        end

        Plot:GetPropertyChangedSignal('AbsoluteSize'):Connect(Update)
        task.defer(Update)

        Library:LockScrollWhileHeld(Plot)

        for Index = 1, PointCount do
            local Handle = Handles[Index]
            local function SetPointValue(Value)
                Curve.Value[Index] = math.clamp(Round(Value), Curve.Min, Curve.Max)
                Update()
                Library:SafeCallback(Curve.Callback, Curve.Value)
                Library:SafeCallback(Curve.Changed, Curve.Value)
            end

            Library:LockScrollWhileHeld(Handle)
            Handle.InputBegan:Connect(function(Input)
                if not (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) then
                    return
                end

                local function Apply(PosY)
                    local Pad = GetPadding()
                    local DrawHeight = math.max(Plot.AbsoluteSize.Y - Pad * 2, 1)
                    local Relative = (PosY - Plot.AbsolutePosition.Y - Pad) / DrawHeight
                    SetPointValue(Curve.Min + (1 - math.clamp(Relative, 0, 1)) * (Curve.Max - Curve.Min))
                end

                Apply(Input.Position.Y)

                local ChangedConn = Library:TrackedConnect(InputService.InputChanged, function(Change)
                    if Change.UserInputType == Enum.UserInputType.MouseMovement or Change == Input then
                        Apply(Change.Position.Y)
                    end
                end)

                local EndedConn
                EndedConn = Library:TrackedConnect(InputService.InputEnded, function(EndInput)
                    if EndInput == Input or EndInput.UserInputType == Enum.UserInputType.Touch then
                        ChangedConn:Disconnect()
                        EndedConn:Disconnect()
                        Library:AttemptSave()
                    end
                end)
            end)

            Library:AddFocusable(Handle, {
                Activate = function()
                    Library:SetControllerFocus(Handle)
                end;
                Adjust = function(Direction)
                    if Direction ~= 'Up' and Direction ~= 'Down' then
                        Library:MoveControllerFocus(Direction)
                        return
                    end
                    local Step = math.max((Curve.Max - Curve.Min) / 50, 0.001)
                    local Delta = Direction == 'Up' and Step or -Step
                    SetPointValue(Curve.Value[Index] + Delta)
                    Library:AttemptSave()
                end;
            })
        end

        function Curve:SetValue(Values)
            if Values then
                for Index = 1, PointCount do
                    local Value = tonumber(Values[Index])
                    if Value then
                        Curve.Value[Index] = math.clamp(Value, Curve.Min, Curve.Max)
                    end
                end
            end

            Update()
            Library:SafeCallback(Curve.Callback, Curve.Value)
            Library:SafeCallback(Curve.Changed, Curve.Value)
        end
        function Curve:GetValue()
            return Curve.Value;
        end
        function Curve:OnChanged(Func)
            Curve.Changed = Func;
            Func(Curve.Value);
        end

        Update()
        Groupbox:AddBlank(Info.BlankSize or 6);
        Groupbox:Resize();

        Options[Idx] = Curve;

        return Curve;
    end

    local function ParseDropdownValues(Values, Sections)
        local Flat, Groups = {}, {}

        local function AddGroup(Name, List)
            local Group = { Name = Name; Values = {} }
            for _, Value in next, List do
                table.insert(Group.Values, Value)
                table.insert(Flat, Value)
            end
            table.insert(Groups, Group)
        end

        if Sections then
            for _, Section in next, Sections do
                if type(Section) == 'table' and Section.Values then
                    AddGroup(Section.Name or Section.Title or 'Section', Section.Values)
                end
            end
        end

        if Values then
            for _, Entry in next, Values do
                if type(Entry) == 'table' and Entry.Values then
                    AddGroup(Entry.Name or Entry.Title or Entry.Section or 'Section', Entry.Values)
                else
                    local Group = Groups[#Groups]
                    if not Group or Group.Name ~= nil then
                        Group = { Name = nil; Values = {} }
                        table.insert(Groups, Group)
                    end
                    table.insert(Group.Values, Entry)
                    table.insert(Flat, Entry)
                end
            end
        end

        return Flat, Groups
    end

    function Funcs:AddDropdown(Idx, Info)
        if Info.SpecialType == 'Player' then
            Info.Values = GetPlayersString();
            Info.AllowNull = true;
        elseif Info.SpecialType == 'Team' then
            Info.Values = GetTeamsString();
            Info.AllowNull = true;
        end;

        assert(Info.Values or Info.Sections, 'AddDropdown: Missing dropdown value list.');
        assert(Info.AllowNull or Info.Default, 'AddDropdown: Missing default value. Pass `AllowNull` as true if this was intentional.')

        if (not Info.Text) then
            Info.Compact = true;
        end;

        local FlatValues, ValueGroups = ParseDropdownValues(Info.Values, Info.Sections)
        Info.Values = FlatValues

        local Dropdown = {
            Values = FlatValues;
            Groups = ValueGroups;
            Value = Info.Multi and {};
            Multi = Info.Multi;
            Type = 'Dropdown';
            SpecialType = Info.SpecialType;
            SearchText = '';
            Callback = Info.Callback or function(Value) end;
        };

        local Groupbox = self;
        local Container = Groupbox.Container;

        local DropdownLabel = nil
        local DropdownRow = nil
        local RelativeOffset = 0;
        if not Info.Compact then
            DropdownRow = Library:Create('Frame', {
                Name = 'DropdownRow';
                BackgroundTransparency = 1;
                Size = UDim2.new(1, 0, 0, 33);
                ZIndex = 1;
                Parent = Container;
            });
            DropdownLabel = Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 10);
                Position = UDim2.new(0, 0, 0, 0);
                TextSize = Library.FontSize;
                Text = Info.Text;
                TextXAlignment = Enum.TextXAlignment.Left;
                TextYAlignment = Enum.TextYAlignment.Bottom;
                TextTruncate = Enum.TextTruncate.AtEnd;
                ZIndex = 5;
                Parent = DropdownRow;
            });
        end

        for _, Element in next, Container:GetChildren() do
            if Element:IsA('GuiObject') then
                RelativeOffset = RelativeOffset + Element.Size.Y.Offset;
            end;
        end;

        local DropdownOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(0, 0, 0);
            BorderColor3 = Color3.new(0, 0, 0);
            Position = DropdownRow and UDim2.new(0, 0, 0, 13) or UDim2.new(0, 0, 0, 0);
            Size = UDim2.new(1, -4, 0, 20);
            ZIndex = 5;
            Parent = DropdownRow or Container;
        });
        Library:AddToRegistry(DropdownOuter, {
            BorderColor3 = 'Black';
        });
        local DropdownInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderColor3 = Library.OutlineColor;
            BorderMode = Enum.BorderMode.Inset;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 6;
            Parent = DropdownOuter;
        });
        Library:AddToRegistry(DropdownInner, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
        });
        Library:Create('UIGradient', {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 212, 212))
            });
            Rotation = 90;
            Parent = DropdownInner;
        });

        local DropdownArrow = Library:Create('ImageLabel', {
            AnchorPoint = Vector2.new(0, 0.5);
            BackgroundTransparency = 1;
            Position = UDim2.new(1, -16, 0.5, 0);
            Size = UDim2.new(0, 12, 0, 12);
            Image = 'http://www.roblox.com/asset/?id=6282522798';
            ZIndex = 8;
            Parent = DropdownInner;
        });
        local ItemList = Library:CreateLabel({
            Position = UDim2.new(0, 6, 0, 0);
            Size = UDim2.new(1, -24, 1, 0);
            TextSize = Library.FontSize;
            Text = '--';
            TextXAlignment = Enum.TextXAlignment.Left;
            TextTruncate = Enum.TextTruncate.AtEnd;
            TextWrapped = false;
            ZIndex = 7;
            Parent = DropdownInner;
        });
        Library:OnHighlight(DropdownOuter, DropdownOuter,
            { BorderColor3 = 'AccentColor' },
            { BorderColor3 = 'Black' },
            Dropdown
        );
        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, DropdownOuter)
        end

        local MAX_DROPDOWN_ITEMS = Info.MaxVisibleDropdownItems or 8;
        local SearchOffset = Info.Searchable and 24 or 0;
        local LastListHeight = nil;
        local ListOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(0, 0, 0);
            BorderColor3 = Color3.new(0, 0, 0);
            ZIndex = 20;
            Visible = false;
            Parent = Library.PopupGui or ScreenGui;
        });
        local ListScale = Library:Create('UIScale', {
            Name = 'DropdownScale';
            Scale = 1;
            Parent = ListOuter;
        });
        local function RecalculateListPosition()
            ListOuter.Position = UDim2.fromOffset(DropdownOuter.AbsolutePosition.X, DropdownOuter.AbsolutePosition.Y + DropdownOuter.Size.Y.Offset + 1);
        end;

        local function RecalculateListSize(YSize)
            if YSize then
                LastListHeight = YSize
            end
            local Width = DropdownOuter.AbsoluteSize.X
            if not Width or Width <= 0 then
                Width = DropdownOuter.Size.X.Offset
            end
            ListOuter.Size = UDim2.fromOffset(Width, LastListHeight or (SearchOffset + 2))
        end;
        RecalculateListPosition();
        RecalculateListSize();

        DropdownOuter:GetPropertyChangedSignal('AbsolutePosition'):Connect(RecalculateListPosition);
        DropdownOuter:GetPropertyChangedSignal('AbsoluteSize'):Connect(function()
            RecalculateListSize()
        end);

        local ListInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderColor3 = Library.OutlineColor;
            BorderMode = Enum.BorderMode.Inset;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 21;
            Parent = ListOuter;
        });
        Library:AddToRegistry(ListInner, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
        });
        local SearchBox = nil
        if Info.Searchable then
            SearchBox = Library:Create('TextBox', {
                BackgroundColor3 = Library.BackgroundColor;
                BorderColor3 = Library.OutlineColor;
                BorderMode = Enum.BorderMode.Inset;
                Position = UDim2.fromOffset(4, 4);
                Size = UDim2.new(1, -8, 0, 18);
                Font = Library.Font;
                PlaceholderColor3 = Library.FontColor:Lerp(Library.BackgroundColor, 0.4);
                PlaceholderText = 'Search...';
                Text = '';
                TextColor3 = Library.FontColor;
                TextSize = Library.FontSize;
                TextStrokeTransparency = 1;
                TextXAlignment = Enum.TextXAlignment.Left;
                ZIndex = 23;
                Parent = ListInner;
            });
            Library:AddToRegistry(SearchBox, {
                BackgroundColor3 = 'BackgroundColor';
                BorderColor3 = 'OutlineColor';
                TextColor3 = 'FontColor';
                PlaceholderColor3 = function()
                    return Library.FontColor:Lerp(Library.BackgroundColor, 0.4)
                end
            });
            Library:Create('UIPadding', {
                PaddingLeft = UDim.new(0, 4);
                PaddingRight = UDim.new(0, 4);
                Parent = SearchBox;
            });
            SearchBox:GetPropertyChangedSignal('Text'):Connect(function()
                Dropdown.SearchText = SearchBox.Text
                Dropdown:BuildDropdownList()
            end)
        end
        local Scrolling = Library:Create('ScrollingFrame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            CanvasSize = UDim2.new(0, 0, 0, 0);
            Position = UDim2.fromOffset(0, SearchOffset);
            Size = UDim2.new(1, 0, 1, -SearchOffset);
            ZIndex = 21;
            Parent = ListInner;

            TopImage = 'rbxasset://textures/ui/Scroll/scroll-middle.png',
            BottomImage = 'rbxasset://textures/ui/Scroll/scroll-middle.png',

            ScrollBarThickness = Library.DropdownScrollBarThickness,
            ScrollBarImageColor3 = Library.AccentColor,
        });
        Library:AddToRegistry(Scrolling, {
            ScrollBarImageColor3 = 'AccentColor'
        })
        Scrolling:SetAttribute('DropdownScroll', true)
        local ScrollState = { LastScroll = 0 }
        Scrolling:GetPropertyChangedSignal('CanvasPosition'):Connect(function()
            ScrollState.LastScroll = tick()
        end)

        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 0);
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = Scrolling;
        });
        function Dropdown:Display()
            local Values = Dropdown.Values;
            local Str = '';

            if Info.Multi then
                for Idx, Value in next, Values do
                    if Dropdown.Value[Value] then
                        Str = Str .. tostring(Value) .. ', ';
                    end;
                end;

                Str = Str:sub(1, #Str - 2);
            else
                Str = Dropdown.Value and tostring(Dropdown.Value) or '';
            end;

            ItemList.Text = (Str == '' and '--' or Str);
        end;
        function Dropdown:GetActiveValues()
            if Info.Multi then
                local T = {};
                for Value, Bool in next, Dropdown.Value do
                    table.insert(T, Value);
                end;

                return T;
            else
                return Dropdown.Value and 1 or 0;
            end;
        end;

        function Dropdown:BuildDropdownList()
            local Search = (Dropdown.SearchText or ''):lower()
            local Buttons = {}
            local TotalHeight = 0

            for Index = #Library.Focusables, 1, -1 do
                local Object = Library.Focusables[Index].Object
                if Object and Object:IsDescendantOf(Scrolling) then
                    table.remove(Library.Focusables, Index)
                end
            end

            for _, Element in next, Scrolling:GetChildren() do
                if Element:IsA('GuiObject') then
                    Element:Destroy();
                end;
            end;

            local function AddSection(Name)
                local Header = Library:Create('Frame', {
                    BackgroundColor3 = Library.BackgroundColor;
                    BorderSizePixel = 0;
                    Size = UDim2.new(1, 0, 0, 18);
                    ZIndex = 22;
                    Parent = Scrolling;
                });
                Library:AddToRegistry(Header, {
                    BackgroundColor3 = 'BackgroundColor';
                });
                local HeaderLabel = Library:CreateLabel({
                    Active = false;
                    Size = UDim2.new(1, -6, 1, 0);
                    Position = UDim2.new(0, 6, 0, 0);
                    TextSize = Library.FontSize - 1;
                    Text = '• ' .. tostring(Name);
                    TextColor3 = Library.AccentColor;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    ZIndex = 23;
                    Parent = Header;
                });
                Library:AddToRegistry(HeaderLabel, {
                    TextColor3 = 'AccentColor';
                });
                TotalHeight = TotalHeight + 18
            end

            local function AddValue(Value)
                local Table = {}

                local Button = Library:Create('Frame', {
                    BackgroundColor3 = Library.MainColor;
                    BorderColor3 = Library.OutlineColor;
                    BorderMode = Enum.BorderMode.Middle;
                    Size = UDim2.new(1, -1, 0, 20);
                    ZIndex = 23;
                    Active = true,
                    Parent = Scrolling;
                });
                Library:AddToRegistry(Button, {
                    BackgroundColor3 = 'MainColor';
                    BorderColor3 = 'OutlineColor';
                });
                local ButtonLabel = Library:CreateLabel({
                    Active = false;
                    Size = UDim2.new(1, -6, 1, 0);
                    Position = UDim2.new(0, 6, 0, 0);
                    TextSize = Library.FontSize;
                    Text = tostring(Value);
                    TextXAlignment = Enum.TextXAlignment.Left;
                    ZIndex = 25;
                    Parent = Button;
                });

                Library:OnHighlight(Button, Button,
                    { BorderColor3 = 'AccentColor', ZIndex = 24 },
                    { BorderColor3 = 'OutlineColor', ZIndex = 23 },
                    Dropdown
                );
                local Selected;

                if Info.Multi then
                    Selected = Dropdown.Value[Value];
                else
                    Selected = Dropdown.Value == Value;
                end;

                function Table:UpdateButton()
                    if Info.Multi then
                        Selected = Dropdown.Value[Value];
                    else
                        Selected = Dropdown.Value == Value;
                    end;

                    ButtonLabel.TextColor3 = Selected and Library.AccentColor or Library.FontColor;
                    Library.RegistryMap[ButtonLabel].Properties.TextColor3 = Selected and 'AccentColor' or 'FontColor';
                end

                local function ToggleSelection()
                    local Try = not Selected;

                    if Dropdown:GetActiveValues() == 1 and (not Try) and (not Info.AllowNull) then
                        return
                    end

                    if Info.Multi then
                        Selected = Try;

                        if Selected then
                            Dropdown.Value[Value] = true;
                        else
                            Dropdown.Value[Value] = nil;
                        end
                    else
                        Selected = Try;

                        if Selected then
                            Dropdown.Value = Value;
                        else
                            Dropdown.Value = nil;
                        end;

                        for _, OtherButton in next, Buttons do
                            OtherButton:UpdateButton();
                        end
                    end

                    Table:UpdateButton();
                    Dropdown:Display();

                    Library:SafeCallback(Dropdown.Callback, Dropdown.Value);
                    Library:SafeCallback(Dropdown.Changed, Dropdown.Value);
                    Library:UpdateDependencyBoxes();

                    Library:AttemptSave();
                end

                local PressPosition = nil
                local PressCanvas = nil

                Button.InputBegan:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                        PressPosition = Input.Position
                        PressCanvas = Scrolling.CanvasPosition
                    end
                end);

                Button.InputEnded:Connect(function(Input)
                    if not PressPosition then
                        return
                    end
                    if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                        return
                    end

                    local StartPosition = PressPosition
                    local StartCanvas = PressCanvas
                    PressPosition = nil
                    PressCanvas = nil

                    local Moved = (Input.Position - StartPosition).Magnitude
                    local Scrolled = (Scrolling.CanvasPosition - StartCanvas).Magnitude
                    local RecentScroll = (tick() - (ScrollState.LastScroll or 0)) < 0.15

                    if Moved <= 6 and Scrolled <= 2 and not RecentScroll then
                        ToggleSelection()
                    end
                end);

                Library:AddFocusable(Button, {
                    Activate = ToggleSelection;
                })

                Table:UpdateButton();
                Buttons[Button] = Table;
                TotalHeight = TotalHeight + 20
            end

            local Groups = Dropdown.Groups
            if not Groups or #Groups == 0 then
                Groups = { { Name = nil; Values = Dropdown.Values } }
            end

            for _, Group in next, Groups do
                local Matching = {}
                for _, Value in next, Group.Values do
                    if Search == '' or tostring(Value):lower():find(Search, 1, true) then
                        table.insert(Matching, Value)
                    end
                end

                if #Matching > 0 then
                    if Group.Name then
                        AddSection(Group.Name)
                    end

                    for _, Value in next, Matching do
                        AddValue(Value)
                    end
                end
            end

            Scrolling.CanvasSize = UDim2.fromOffset(0, TotalHeight + 1)

            local Y = math.min(TotalHeight, MAX_DROPDOWN_ITEMS * 20) + 1 + SearchOffset
            RecalculateListSize(Y)
            Dropdown:Display()
        end;

        function Dropdown:SetValues(NewValues)
            if NewValues then
                local Flat, Groups = ParseDropdownValues(NewValues, nil)
                Dropdown.Values = Flat
                Dropdown.Groups = Groups
                Dropdown.SearchText = ''
                if SearchBox then
                    SearchBox.Text = ''
                end
            end;

            Dropdown:BuildDropdownList();
        end;

        function Dropdown:OpenDropdown()
            if Dropdown.Enabled == false then
                return;
            end
            ListOuter.Visible = true;
            Library.OpenedFrames[ListOuter] = true;
            if Library:AnimationsEnabled(Dropdown) then
                local Duration = Library:GetAnimationDuration(0.16, Dropdown)
                ListScale.Scale = 0.96
                Library:Tween(ListScale, Duration, { Scale = 1 }, Library:GetAnimationStyle(Dropdown, Enum.EasingStyle.Quint), Enum.EasingDirection.Out)
                Library:Tween(DropdownArrow, Duration, { Rotation = 180 }, Library:GetAnimationStyle(Dropdown, Enum.EasingStyle.Quad), Enum.EasingDirection.Out)
            else
                ListScale.Scale = 1
                DropdownArrow.Rotation = 180;
            end
        end;

        function Dropdown:CloseDropdown()
            ListOuter.Visible = false;
            Library.OpenedFrames[ListOuter] = nil;
            if Library:AnimationsEnabled(Dropdown) then
                Library:Tween(DropdownArrow, Library:GetAnimationDuration(0.14, Dropdown), { Rotation = 0 }, Library:GetAnimationStyle(Dropdown, Enum.EasingStyle.Quad), Enum.EasingDirection.Out)
            else
                DropdownArrow.Rotation = 0;
            end
        end;

        function Dropdown:OnChanged(Func)
            Dropdown.Changed = Func;
            Func(Dropdown.Value);
        end;

        function Dropdown:SetValue(Val)
            if Dropdown.Multi then
                local nTable = {};
                if Val then
                    for Key, Value in next, Val do
                        local Selected = Key
                        if type(Key) == 'number' and type(Value) ~= 'boolean' then
                            Selected = Value
                        end

                        if table.find(Dropdown.Values, Selected) then
                            nTable[Selected] = true
                        end
                    end
                end

                Dropdown.Value = nTable;
            else
                if type(Val) == 'number' then
                    Val = Dropdown.Values[Val]
                end

                if (not Val) then
                    Dropdown.Value = nil;
                elseif table.find(Dropdown.Values, Val) then
                    Dropdown.Value = Val;
                end;
            end;

            Dropdown:BuildDropdownList();

            Library:SafeCallback(Dropdown.Callback, Dropdown.Value);
            Library:SafeCallback(Dropdown.Changed, Dropdown.Value);
            Library:UpdateDependencyBoxes();
        end;

        DropdownOuter.InputBegan:Connect(function(Input)
            if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) and not Library:MouseIsOverOpenedFrame() then
                if ListOuter.Visible then
                    Dropdown:CloseDropdown();
                else
                    Dropdown:OpenDropdown();
                end;
            end;
        end);

        Library:AddFocusable(DropdownOuter, {
            Activate = function()
                if ListOuter.Visible then
                    Dropdown:CloseDropdown();
                else
                    Dropdown:OpenDropdown();
                end
            end;
        })
        Library:TrackedConnect(InputService.InputBegan, function(Input)
            if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) then
                local AbsPos, AbsSize = ListOuter.AbsolutePosition, ListOuter.AbsoluteSize;

                if Mouse.X < AbsPos.X or Mouse.X > AbsPos.X + AbsSize.X
                    or Mouse.Y < (AbsPos.Y - 20 - 1) or Mouse.Y > AbsPos.Y + AbsSize.Y then

                    Dropdown:CloseDropdown();
                end;
            end;
        end);
        Dropdown:BuildDropdownList();
        Dropdown:Display();

        local Defaults = {}

        if type(Info.Default) == 'string' then
            local Idx = table.find(Dropdown.Values, Info.Default)
            if Idx then
                table.insert(Defaults, Idx)
            end
        elseif type(Info.Default) == 'table' then
            for _, Value in next, Info.Default do
                local Idx = table.find(Dropdown.Values, Value)
                if Idx then
                    table.insert(Defaults, Idx)
                end
            end
        elseif type(Info.Default) == 'number' and Dropdown.Values[Info.Default] ~= nil then
            table.insert(Defaults, Info.Default)
        end

        if next(Defaults) then
            for i = 1, #Defaults do
                local Index = Defaults[i]
                if Info.Multi then
                    Dropdown.Value[Dropdown.Values[Index]] = true
                else
                    Dropdown.Value = Dropdown.Values[Index];
                end

                if (not Info.Multi) then break end
            end

            Dropdown:BuildDropdownList();
            Dropdown:Display();
        end

        Dropdown.Outer = DropdownOuter
        Dropdown.Inner = DropdownInner
        Dropdown.Label = DropdownLabel
        Dropdown.Row = DropdownRow
        Dropdown.Text = Info.Text
        local function ApplyDropdownSkin()
            if not DropdownRow then
                return Dropdown
            end
            local Inline = Library:GetSkinOption('DropdownStyle', 'Default') == 'Inline'
            Dropdown.Inline = Inline
            local Modern = Library:GetSkinOption('ComponentStyle', 'Default') == 'Modern'
            if Inline then
                DropdownRow.Size = UDim2.new(1, 0, 0, 22)
                DropdownLabel.Position = UDim2.new(0, 0, 0, 0)
                DropdownLabel.Size = UDim2.new(0.44, 0, 1, 0)
                DropdownLabel.TextYAlignment = Enum.TextYAlignment.Center
                DropdownOuter.Position = UDim2.new(0.46, 0, 0, 1)
                DropdownOuter.Size = UDim2.new(0.54, -2, 0, 20)
            else
                DropdownRow.Size = UDim2.new(1, 0, 0, 33)
                DropdownLabel.Position = UDim2.new(0, 0, 0, 0)
                DropdownLabel.Size = UDim2.new(1, 0, 0, 10)
                DropdownLabel.TextYAlignment = Enum.TextYAlignment.Bottom
                DropdownOuter.Position = UDim2.new(0, 0, 0, 13)
                DropdownOuter.Size = UDim2.new(1, -4, 0, 20)
            end
            local BoxRadius = Modern and 5 or Library.CornerRadius
            local ListRadius = Modern and 6 or Library.CornerRadius
            Library:SetCorner(DropdownOuter, BoxRadius)
            Library:SetCorner(DropdownInner, BoxRadius)
            Library:SetCorner(ListOuter, ListRadius)
            Library:SetCorner(ListInner, ListRadius)
            if SearchBox then
                Library:SetCorner(SearchBox, Modern and 4 or Library.CornerRadius)
            end
            if Groupbox and Groupbox.Resize then
                Groupbox:Resize()
            end
            return Dropdown
        end
        Library:AddComponentAPI(Dropdown, {
            Frame = DropdownOuter;
            ExtraFrames = { DropdownRow, DropdownLabel };
            OnSkin = function()
                ApplyDropdownSkin()
            end;
            Label = DropdownLabel;
            Groupbox = Groupbox;
            ColorTarget = DropdownInner;
            Info = Info;
            Text = Info.Text;
            IconParent = function()
                return DropdownLabel or DropdownInner
            end;
            OnIcon = function(Self, Icon)
                if not DropdownLabel then
                    if Icon then
                        ItemList.Position = UDim2.fromOffset(19, 0)
                        ItemList.Size = UDim2.new(1, -21, 1, 0)
                        Icon.AnchorPoint = Vector2.new(0, 0.5)
                        Icon.Position = UDim2.new(0, 4, 0.5, 0)
                        Icon.Size = UDim2.fromOffset(Self.IconSize or 12, Self.IconSize or 12)
                        Icon.ZIndex = 9
                    else
                        ItemList.Position = UDim2.fromOffset(5, 0)
                        ItemList.Size = UDim2.new(1, -5, 1, 0)
                    end
                end
            end;
            OnVisibility = function(Self, Visible)
                if not Visible then
                    Self:CloseDropdown()
                end
            end;
            DestroyFrames = { ListOuter };
        })

        Groupbox:AddBlank(Info.BlankSize or 5);
        Groupbox:Resize();

        Options[Idx] = Dropdown;

        return Dropdown;
    end;
    function Funcs:AddDependencyBox()
        local Depbox = {
            Dependencies = {};
            ParentGroupbox = self;
        };

        local Groupbox = self;
        local Container = Groupbox.Container;

        local Holder = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, 0);
            Visible = false;
            Parent = Container;
        });
        local Frame = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 1, 0);
            Visible = true;
            Parent = Holder;
        });
        local Layout = Library:Create('UIListLayout', {
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = Frame;
        });
        function Depbox:Resize()
            Holder.Size = UDim2.new(1, 0, 0, Layout.AbsoluteContentSize.Y);
            Groupbox:Resize();
        end;

        Layout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
            Depbox:Resize();
        end);
        Holder:GetPropertyChangedSignal('Visible'):Connect(function()
            Depbox:Resize();
        end);
        function Depbox:Update()
            for _, Dependency in next, Depbox.Dependencies do
                local Elem = Dependency[1];
                local Value = Dependency[2];
                local Matched = true

                if Elem.Type == 'Toggle' then
                    Matched = Elem.Value == Value
                elseif Elem.Type == 'Dropdown' then
                    if Elem.Multi then
                        Matched = (Elem.Value and Elem.Value[Value]) and true or false
                    else
                        Matched = Elem.Value == Value
                    end
                elseif Elem.Type == 'Slider' then
                    Matched = Elem.Value == Value
                elseif Elem.Type == 'Segmented' or Elem.Type == 'Radio' then
                    if Elem.Multi then
                        Matched = (Elem.Value and Elem.Value[Value]) and true or false
                    else
                        Matched = Elem.Value == Value
                    end
                elseif Elem.Type == 'RangeSlider' then
                    Matched = Elem.Lower == Value or Elem.Upper == Value
                elseif Elem.Type == 'Progress' then
                    Matched = Elem.Value == Value
                end

                if not Matched then
                    Holder.Visible = false;
                    Depbox:Resize();
                    return;
                end;
            end;

            Holder.Visible = true;
            Depbox:Resize();
        end;

        function Depbox:SetupDependencies(Dependencies)
            for _, Dependency in next, Dependencies do
                assert(type(Dependency) == 'table', 'SetupDependencies: Dependency is not of type `table`.');
                assert(Dependency[1], 'SetupDependencies: Dependency is missing element argument.');
                assert(Dependency[2] ~= nil, 'SetupDependencies: Dependency is missing value argument.');
            end;

            Depbox.Dependencies = Dependencies;
            Depbox:Update();
        end;

        Depbox.Container = Frame;

        setmetatable(Depbox, BaseGroupbox);

        table.insert(Library.DependencyBoxes, Depbox);

        return Depbox;
    end;

    function Funcs:AddSubTabbox(Name)
        local ParentBox = self
        local Tabbox = { Tabs = {}; Visible = true }

        local BoxOuter = Library:Create('Frame', {
            BackgroundColor3 = Library.BackgroundColor;
            BorderColor3 = Library.OutlineColor;
            BorderMode = Enum.BorderMode.Inset;
            Size = UDim2.new(1, 0, 0, 22);
            ZIndex = 2;
            Parent = ParentBox.Container;
        });
        Library:AddToRegistry(BoxOuter, {
            BackgroundColor3 = 'BackgroundColor';
            BorderColor3 = 'OutlineColor';
        });
        local BoxInner = Library:Create('Frame', {
            BackgroundColor3 = Library.BackgroundColor;
            BorderColor3 = Color3.new(0, 0, 0);
            Size = UDim2.new(1, -2, 1, -2);
            Position = UDim2.new(0, 1, 0, 1);
            ZIndex = 4;
            Parent = BoxOuter;
        });
        Library:AddToRegistry(BoxInner, {
            BackgroundColor3 = 'BackgroundColor';
        });
        local TabBarList, TabboxButtons = Library:CreateTabBoxBar(BoxInner)

        function Tabbox:SetVisible(Bool)
            Tabbox.Visible = Bool
            BoxOuter.Visible = Bool
            if not Bool then
                BoxOuter.Size = UDim2.new(1, 0, 0, 0)
            elseif Tabbox.ActiveTab then
                Tabbox.ActiveTab:Show()
            end
            if ParentBox.Resize then
                ParentBox:Resize()
            end
        end

        function Tabbox:AddTab(TabName)
            local Tab = {}
            local Button = Library:Create('Frame', {
                BackgroundColor3 = Library.MainColor;
                BorderColor3 = Color3.new(0, 0, 0);
                Size = UDim2.new(0, 0, 1, -1);
                LayoutOrder = #TabBarList.Buttons + 1;
                ZIndex = 6;
                Parent = TabboxButtons;
            });
            Library:AddToRegistry(Button, {
                BackgroundColor3 = 'MainColor';
            });
            local TabHighlight = Library:Create('Frame', {
                BackgroundColor3 = Library.AccentColor;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 0, 2);
                Visible = false;
                ZIndex = 10;
                Parent = Button;
            });
            Library:AddToRegistry(TabHighlight, {
                BackgroundColor3 = 'AccentColor';
            });
            local ButtonLabel = Library:CreateLabel({
                Size = UDim2.new(1, 0, 1, 0);
                TextSize = Library.FontSize;
                Text = TabName;
                TextXAlignment = Enum.TextXAlignment.Center;
                ZIndex = 7;
                Parent = Button;
            });
            table.insert(TabBarList.Buttons, Button)
            table.insert(TabBarList.Labels, ButtonLabel)
            local Container = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Position = UDim2.new(0, 4, 0, 20);
                Size = UDim2.new(1, -8, 1, -20);
                ZIndex = 1;
                Visible = false;
                Parent = BoxInner;
            });
            Library:Create('UIListLayout', {
                FillDirection = Enum.FillDirection.Vertical;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Parent = Container;
            });

            function Tab:Show()
                for _, Other in next, Tabbox.Tabs do
                    Other:Hide()
                end

                Container.Visible = true
                TabHighlight.Visible = true
                Tabbox.ActiveTab = Tab

                Button.BackgroundColor3 = Library.BackgroundColor
                Library.RegistryMap[Button].Properties.BackgroundColor3 = 'BackgroundColor'

                Tab:Resize()
                Library:ScrollIntoView(TabboxButtons, Button)
            end

            function Tab:Hide()
                Container.Visible = false
                TabHighlight.Visible = false

                Button.BackgroundColor3 = Library.MainColor
                Library.RegistryMap[Button].Properties.BackgroundColor3 = 'MainColor'
            end

            function Tab:Resize()
                TabBarList:LayoutButtons()

                if (not Container.Visible) or (not Tabbox.Visible) then
                    return
                end

                local Size = 0
                for _, Element in next, Container:GetChildren() do
                    if Element:IsA('GuiObject') and Element.Visible then
                        Size = Size + Element.Size.Y.Offset
                    end
                end

                BoxOuter.Size = UDim2.new(1, 0, 0, 20 + Size + 2 + 2)

                if ParentBox.Resize then
                    ParentBox:Resize()
                end
            end

            Library:ConnectTap(Button, function()
                if Library:MouseIsOverOpenedFrame() then
                    return
                end
                Tab:Show()
                Tab:Resize()
            end)

            Library:AddFocusable(Button, {
                Activate = function()
                    Tab:Show()
                    Tab:Resize()
                end
            })

            Tab.Container = Container
            Tabbox.Tabs[TabName] = Tab

            setmetatable(Tab, BaseGroupbox)

            Tab:AddBlank(3)
            Tab:Resize()

            if CountGuiChildren(TabboxButtons) == 1 then
                Tab:Show()
            end

            return Tab
        end

        if Name then
            Tabbox.Name = Name
        end

        ParentBox:AddBlank(2)
        if ParentBox.Resize then
            ParentBox:Resize()
        end

        return Tabbox
    end

    function Funcs:AddSegmented(Idx, Info)
        Info = Info or {}
        assert(type(Info.Values) == 'table' and #Info.Values > 0, 'AddSegmented: Missing `Values` list.')

        local Multi = Info.Multi == true
        local Groupbox = self
        local Container = Groupbox.Container
        local Segmented = {
            Type = 'Segmented';
            Multi = Multi;
            Values = {};
            Value = Multi and {} or nil;
            Callback = Info.Callback or function() end;
        }

        for Index, Entry in next, Info.Values do
            if type(Entry) == 'table' then
                local Value = Entry.Value
                if Value == nil then
                    Value = Entry.Text or Entry.Name or tostring(Index)
                end
                Segmented.Values[Index] = {
                    Text = tostring(Entry.Text or Entry.Name or Value);
                    Value = Value;
                    Icon = Entry.Icon;
                }
            else
                Segmented.Values[Index] = { Text = tostring(Entry); Value = Entry }
            end
        end

        local function FindOption(Value)
            if type(Value) == 'number' and Segmented.Values[Value] then
                return Segmented.Values[Value].Value
            end
            for _, Option in next, Segmented.Values do
                if Option.Value == Value then
                    return Option.Value
                end
            end
        end

        local Buttons = {}
        local SegmentedTitle = nil

        if not Info.Compact and Info.Text and Info.Text ~= '' then
            SegmentedTitle = Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 15);
                TextSize = Library.FontSize;
                Text = tostring(Info.Text);
                TextXAlignment = Enum.TextXAlignment.Left;
                ZIndex = 5;
                Parent = Container;
            })
            Groupbox:AddBlank(2)
        end

        local Row = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, -4, 0, 20);
            ZIndex = 5;
            Parent = Container;
        })
        Library:Create('UIListLayout', {
            FillDirection = Enum.FillDirection.Horizontal;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Padding = UDim.new(0, 2);
            Parent = Row;
        })

        local function Update()
            for _, Btn in next, Buttons do
                local Selected
                if Multi then
                    Selected = Segmented.Value[Btn.Value] == true
                else
                    Selected = Segmented.Value == Btn.Value
                end
                Btn.Inner.BackgroundColor3 = Selected and Library.MainColor or Library.BackgroundColor
                Library.RegistryMap[Btn.Inner].Properties.BackgroundColor3 = Selected and 'MainColor' or 'BackgroundColor'
                Btn.Indicator.Visible = Selected
                Btn.Label.TextColor3 = Selected and Library.AccentColor or Library.FontColor
                Library.RegistryMap[Btn.Label].Properties.TextColor3 = Selected and 'AccentColor' or 'FontColor'
            end
        end

        local function Commit()
            Update()
            Library:SafeCallback(Segmented.Callback, Segmented.Value)
            Library:SafeCallback(Segmented.Changed, Segmented.Value)
            Library:UpdateDependencyBoxes()
            Library:AttemptSave()
        end

        local function ToggleOption(Option)
            if Multi then
                local Current = Segmented.Value[Option.Value] == true
                if Current and not Info.AllowNull then
                    return
                end
                Segmented.Value[Option.Value] = (not Current) and true or nil
            else
                local Current = Segmented.Value == Option.Value
                if Current and not Info.AllowNull then
                    return
                end
                Segmented.Value = (not Current) and Option.Value or nil
            end
            Commit()
        end

        local Count = #Segmented.Values
        for Index, Option in next, Segmented.Values do
            local Outer = Library:Create('Frame', {
                BackgroundColor3 = Color3.new(0, 0, 0);
                BorderColor3 = Color3.new(0, 0, 0);
                LayoutOrder = Index;
                Size = UDim2.new(1 / Count, -2, 1, 0);
                ZIndex = 5;
                Parent = Row;
            })
            Library:AddToRegistry(Outer, { BorderColor3 = 'Black' })
            local Inner = Library:Create('Frame', {
                BackgroundColor3 = Library.BackgroundColor;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 1, 0);
                ZIndex = 6;
                Parent = Outer;
            })
            Library:AddToRegistry(Inner, {
                BackgroundColor3 = 'BackgroundColor';
                BorderColor3 = 'OutlineColor';
            })
            local Indicator = Library:Create('Frame', {
                BackgroundColor3 = Library.AccentColor;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 0, 2);
                Visible = false;
                ZIndex = 8;
                Parent = Inner;
            })
            Library:AddToRegistry(Indicator, { BackgroundColor3 = 'AccentColor' })
            local Label = Library:CreateLabel({
                Position = UDim2.fromOffset(Option.Icon and 16 or 2, 0);
                Size = UDim2.new(1, Option.Icon and -18 or -4, 1, 0);
                TextSize = math.max(Library.FontSize - 1, 8);
                Text = Option.Text;
                TextXAlignment = Enum.TextXAlignment.Center;
                ZIndex = 7;
                Parent = Inner;
            })
            if Option.Icon then
                Library:CreateIcon(Option.Icon, {
                    Position = UDim2.fromOffset(4, 4);
                    Size = UDim2.fromOffset(12, 12);
                    ZIndex = 8;
                    Parent = Inner;
                }, '•')
            end
            Library:OnHighlight(Outer, Outer,
                { BorderColor3 = 'AccentColor' },
                { BorderColor3 = 'Black' },
                Segmented
            )
            Library:ConnectTap(Outer, function()
                if Segmented.Enabled == false then
                    return
                end
                if Library:MouseIsOverOpenedFrame() then
                    return
                end
                ToggleOption(Option)
            end)
            Library:AddFocusable(Outer, {
                Activate = function()
                    if Segmented.Enabled == false then
                        return
                    end
                    ToggleOption(Option)
                end
            })
            table.insert(Buttons, {
                Value = Option.Value;
                Outer = Outer;
                Inner = Inner;
                Label = Label;
                Indicator = Indicator;
            })
        end

        if Info.Default ~= nil then
            if Multi then
                if type(Info.Default) == 'table' then
                    for Key, Value in next, Info.Default do
                        local Selected = nil
                        if type(Key) == 'number' and type(Value) ~= 'boolean' then
                            Selected = FindOption(Value)
                        elseif Value == true then
                            Selected = FindOption(Key)
                        end
                        if Selected ~= nil then
                            Segmented.Value[Selected] = true
                        end
                    end
                else
                    local Selected = FindOption(Info.Default)
                    if Selected ~= nil then
                        Segmented.Value[Selected] = true
                    end
                end
            else
                Segmented.Value = FindOption(Info.Default)
            end
        end

        function Segmented:SetValue(Value)
            if Multi then
                local NewValue = {}
                if type(Value) == 'table' then
                    for Key, Item in next, Value do
                        local Selected = nil
                        if type(Key) == 'number' and type(Item) ~= 'boolean' then
                            Selected = FindOption(Item)
                        elseif Item == true then
                            Selected = FindOption(Key)
                        end
                        if Selected ~= nil then
                            NewValue[Selected] = true
                        end
                    end
                elseif Value ~= nil then
                    local Selected = FindOption(Value)
                    if Selected ~= nil then
                        NewValue[Selected] = true
                    end
                end
                Segmented.Value = NewValue
            else
                Segmented.Value = FindOption(Value)
            end

            Update()
            Library:SafeCallback(Segmented.Callback, Segmented.Value)
            Library:SafeCallback(Segmented.Changed, Segmented.Value)
            Library:UpdateDependencyBoxes()
            return Segmented
        end

        function Segmented:GetValue()
            return Segmented.Value
        end

        function Segmented:OnChanged(Func)
            Segmented.Changed = Func
            Func(Segmented.Value)
        end

        Segmented.Frame = Row
        Segmented.TitleLabel = SegmentedTitle
        Library:AddComponentAPI(Segmented, {
            Frame = Row;
            ExtraFrames = { SegmentedTitle };
            Label = SegmentedTitle;
            Groupbox = Groupbox;
            Info = Info;
            Text = Info.Text;
            IconParent = function()
                return SegmentedTitle or Row
            end;
            OnIcon = function(Self, Icon)
                if Icon and not SegmentedTitle then
                    Icon.AnchorPoint = Vector2.new(0, 0.5)
                    Icon.Size = UDim2.fromOffset(Self.IconSize or 12, Self.IconSize or 12)
                    Icon.LayoutOrder = -1
                    Icon.ZIndex = 9
                end
            end;
        })

        Update()
        Groupbox:AddBlank(Info.BlankSize or 5)
        Groupbox:Resize()

        Options[Idx] = Segmented
        return Segmented
    end

    function Funcs:AddRadio(Idx, Info)
        Info = Info or {}
        assert(type(Info.Values) == 'table' and #Info.Values > 0, 'AddRadio: Missing `Values` list.')

        local Groupbox = self
        local Container = Groupbox.Container
        local Radio = {
            Type = 'Radio';
            Values = {};
            Value = nil;
            Callback = Info.Callback or function() end;
        }

        for Index, Entry in next, Info.Values do
            if type(Entry) == 'table' then
                local Value = Entry.Value
                if Value == nil then
                    Value = Entry.Text or Entry.Name or tostring(Index)
                end
                Radio.Values[Index] = { Text = tostring(Entry.Text or Entry.Name or Value); Value = Value }
            else
                Radio.Values[Index] = { Text = tostring(Entry); Value = Entry }
            end
        end

        local function FindOption(Value)
            if type(Value) == 'number' and Radio.Values[Value] then
                return Radio.Values[Value].Value
            end
            for _, Option in next, Radio.Values do
                if Option.Value == Value then
                    return Option.Value
                end
            end
        end

        local RadioTitle = nil
        if Info.Text and Info.Text ~= '' then
            RadioTitle = Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 15);
                TextSize = Library.FontSize;
                Text = tostring(Info.Text);
                TextXAlignment = Enum.TextXAlignment.Left;
                ZIndex = 5;
                Parent = Container;
            })
            Groupbox:AddBlank(2)
        end

        local Count = #Radio.Values
        local Rows = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, -4, 0, Count * 18 + math.max(Count - 1, 0) * 2);
            ZIndex = 5;
            Parent = Container;
        })
        Library:Create('UIListLayout', {
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Padding = UDim.new(0, 2);
            Parent = Rows;
        })

        local Buttons = {}
        local function Update()
            for _, Btn in next, Buttons do
                local Selected = Radio.Value == Btn.Value
                Btn.Dot.Visible = Selected
                Btn.Label.TextColor3 = Selected and Library.AccentColor or Library.FontColor
                Library.RegistryMap[Btn.Label].Properties.TextColor3 = Selected and 'AccentColor' or 'FontColor'
            end
        end

        local function Select(Option)
            if Radio.Value == Option.Value and not Info.AllowNull then
                Update()
                return
            end
            Radio.Value = (Radio.Value == Option.Value) and nil or Option.Value
            Update()
            Library:SafeCallback(Radio.Callback, Radio.Value)
            Library:SafeCallback(Radio.Changed, Radio.Value)
            Library:UpdateDependencyBoxes()
            Library:AttemptSave()
        end

        for Index, Option in next, Radio.Values do
            local Row = Library:Create('Frame', {
                BackgroundTransparency = 1;
                LayoutOrder = Index;
                Size = UDim2.new(1, 0, 0, 18);
                ZIndex = 5;
                Parent = Rows;
            })
            local CircleOuter = Library:Create('Frame', {
                BackgroundColor3 = Color3.new(0, 0, 0);
                BorderColor3 = Color3.new(0, 0, 0);
                Position = UDim2.new(0, 0, 0.5, -6);
                Size = UDim2.fromOffset(12, 12);
                ZIndex = 5;
                Parent = Row;
            })
            Library:AddToRegistry(CircleOuter, { BorderColor3 = 'Black' })
            Library:SetCorner(CircleOuter, UDim.new(1, 0))
            local CircleInner = Library:Create('Frame', {
                BackgroundColor3 = Library.MainColor;
                BorderColor3 = Library.OutlineColor;
                BorderMode = Enum.BorderMode.Inset;
                BorderSizePixel = 0;
                Position = UDim2.fromOffset(1, 1);
                Size = UDim2.new(1, -2, 1, -2);
                ZIndex = 6;
                Parent = CircleOuter;
            })
            Library:AddToRegistry(CircleInner, {
                BackgroundColor3 = 'MainColor';
                BorderColor3 = 'OutlineColor';
            })
            Library:SetCorner(CircleInner, UDim.new(1, 0))
            local Dot = Library:Create('Frame', {
                BackgroundColor3 = Library.AccentColor;
                BorderSizePixel = 0;
                AnchorPoint = Vector2.new(0.5, 0.5);
                Position = UDim2.fromScale(0.5, 0.5);
                Size = UDim2.fromOffset(6, 6);
                Visible = false;
                ZIndex = 7;
                Parent = CircleInner;
            })
            Library:AddToRegistry(Dot, { BackgroundColor3 = 'AccentColor' })
            Library:SetCorner(Dot, UDim.new(1, 0))
            local Label = Library:CreateLabel({
                Position = UDim2.fromOffset(18, 0);
                Size = UDim2.new(1, -20, 1, 0);
                TextSize = Library.FontSize;
                Text = Option.Text;
                TextXAlignment = Enum.TextXAlignment.Left;
                ZIndex = 6;
                Parent = Row;
            })
            local Region = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Size = UDim2.new(1, 0, 1, 0);
                ZIndex = 8;
                Parent = Row;
            })
            Library:OnHighlight(Region, CircleOuter,
                { BorderColor3 = 'AccentColor' },
                { BorderColor3 = 'Black' },
                Radio
            )
            Library:ConnectTap(Region, function()
                if Radio.Enabled == false then
                    return
                end
                if Library:MouseIsOverOpenedFrame() then
                    return
                end
                Select(Option)
            end)
            Library:AddFocusable(Row, {
                Activate = function()
                    if Radio.Enabled == false then
                        return
                    end
                    Select(Option)
                end
            })
            table.insert(Buttons, { Value = Option.Value; Row = Row; Label = Label; Dot = Dot })
        end

        if Info.Default ~= nil then
            local Selected = FindOption(Info.Default)
            if Selected ~= nil then
                Radio.Value = Selected
            end
        end

        function Radio:SetValue(Value)
            Radio.Value = FindOption(Value)
            Update()
            Library:SafeCallback(Radio.Callback, Radio.Value)
            Library:SafeCallback(Radio.Changed, Radio.Value)
            Library:UpdateDependencyBoxes()
            return Radio
        end

        function Radio:GetValue()
            return Radio.Value
        end

        function Radio:OnChanged(Func)
            Radio.Changed = Func
            Func(Radio.Value)
        end

        Radio.Frame = Rows
        Radio.TitleLabel = RadioTitle
        Library:AddComponentAPI(Radio, {
            Frame = Rows;
            ExtraFrames = { RadioTitle };
            Label = RadioTitle;
            Groupbox = Groupbox;
            Info = Info;
            Text = Info.Text;
            IconParent = function()
                return RadioTitle or Rows
            end;
            OnIcon = function(Self, Icon)
                if Icon and not RadioTitle then
                    Icon.AnchorPoint = Vector2.new(0, 0.5)
                    Icon.Size = UDim2.fromOffset(Self.IconSize or 12, Self.IconSize or 12)
                    Icon.LayoutOrder = -1
                    Icon.ZIndex = 9
                end
            end;
        })

        Update()
        Groupbox:AddBlank(Info.BlankSize or 5)
        Groupbox:Resize()

        Options[Idx] = Radio
        return Radio
    end

    function Funcs:AddRangeSlider(Idx, Info)
        Info = Info or {}
        assert(Info.Min ~= nil and Info.Max ~= nil, 'AddRangeSlider: Missing `Min` or `Max`.')
        Info.Rounding = Info.Rounding or 0

        local Groupbox = self
        local Container = Groupbox.Container
        local Slider = {
            Type = 'RangeSlider';
            Min = Info.Min;
            Max = Info.Max;
            Rounding = Info.Rounding;
            Lower = Info.Min;
            Upper = Info.Max;
            Value = { Lower = Info.Min; Upper = Info.Max };
            Suffix = Info.Suffix or '';
            Callback = Info.Callback or function() end;
            TrackWidth = 1;
        }

        local function Round(Value)
            if Slider.Rounding == 0 then
                return math.floor(Value + 0.5)
            end
            return tonumber(string.format('%.' .. Slider.Rounding .. 'f', Value))
        end

        local RangeTitle = nil
        if not Info.Compact then
            RangeTitle = Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 10);
                TextSize = Library.FontSize;
                Text = tostring(Info.Text or 'Range');
                TextXAlignment = Enum.TextXAlignment.Left;
                TextYAlignment = Enum.TextYAlignment.Bottom;
                ZIndex = 5;
                Parent = Container;
            })
            Groupbox:AddBlank(3)
        end

        local SliderOuter = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(0, 0, 0);
            BorderColor3 = Color3.new(0, 0, 0);
            Size = UDim2.new(1, -4, 0, 16);
            ZIndex = 5;
            Parent = Container;
        })
        Library:AddToRegistry(SliderOuter, { BorderColor3 = 'Black' })
        local SliderInner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 6;
            Parent = SliderOuter;
        })
        Library:AddToRegistry(SliderInner, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
        })
        local Fill = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(0, 0);
            Size = UDim2.new(0, 0, 1, 0);
            ZIndex = 7;
            Parent = SliderInner;
        })
        Library:AddToRegistry(Fill, { BackgroundColor3 = 'AccentColor' })
        local DisplayLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 1, 0);
            TextSize = Library.FontSize;
            Text = '';
            ZIndex = 8;
            Parent = SliderInner;
        })
        local HandleLow = Library:Create('Frame', {
            BackgroundColor3 = Library.FontColor;
            BorderSizePixel = 0;
            AnchorPoint = Vector2.new(0.5, 0.5);
            Position = UDim2.fromScale(0, 0.5);
            Size = UDim2.fromOffset(8, 16);
            ZIndex = 10;
            Parent = SliderInner;
        })
        Library:AddToRegistry(HandleLow, { BackgroundColor3 = 'FontColor' })
        Library:SetCorner(HandleLow, 2)
        local HandleHigh = Library:Create('Frame', {
            BackgroundColor3 = Library.FontColor;
            BorderSizePixel = 0;
            AnchorPoint = Vector2.new(0.5, 0.5);
            Position = UDim2.fromScale(1, 0.5);
            Size = UDim2.fromOffset(8, 16);
            ZIndex = 10;
            Parent = SliderInner;
        })
        Library:AddToRegistry(HandleHigh, { BackgroundColor3 = 'FontColor' })
        Library:SetCorner(HandleHigh, 2)
        Library:OnHighlight(SliderOuter, SliderOuter,
            { BorderColor3 = 'AccentColor' },
            { BorderColor3 = 'Black' },
            Slider
        )
        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, SliderOuter)
        end

        function Slider:Display()
            local Width = SliderInner.AbsoluteSize.X
            if Width > 0 then
                Slider.TrackWidth = Width
            end
            local TrackWidth = math.max(Slider.TrackWidth, 1)
            local Range = Slider.Max - Slider.Min
            local RatioLow = Range == 0 and 0 or math.clamp((Slider.Lower - Slider.Min) / Range, 0, 1)
            local RatioHigh = Range == 0 and 1 or math.clamp((Slider.Upper - Slider.Min) / Range, 0, 1)
            local X1 = RatioLow * TrackWidth
            local X2 = RatioHigh * TrackWidth
            Fill.Position = UDim2.fromOffset(X1, 0)
            Fill.Size = UDim2.new(0, math.max(X2 - X1, 0), 1, 0)
            HandleLow.Position = UDim2.new(0, X1, 0.5, 0)
            HandleHigh.Position = UDim2.new(0, X2, 0.5, 0)
            DisplayLabel.Text = tostring(Slider.Lower) .. Slider.Suffix .. ' - ' .. tostring(Slider.Upper) .. Slider.Suffix
            Slider.Value.Lower = Slider.Lower
            Slider.Value.Upper = Slider.Upper
        end

        function Slider:GetValue()
            return Slider.Value
        end

        function Slider:OnChanged(Func)
            Slider.Changed = Func
            Func(Slider.Value)
        end

        local function Apply(Lower, Upper, Silent)
            Lower = Round(math.clamp(tonumber(Lower) or Slider.Min, Slider.Min, Slider.Max))
            Upper = Round(math.clamp(tonumber(Upper) or Slider.Max, Slider.Min, Slider.Max))
            if Lower > Upper then
                Lower, Upper = Upper, Lower
            end
            Slider.Lower = Lower
            Slider.Upper = Upper
            Slider:Display()
            if not Silent then
                Library:SafeCallback(Slider.Callback, Slider.Value)
                Library:SafeCallback(Slider.Changed, Slider.Value)
            end
        end

        function Slider:SetValue(A, B)
            local Lower, Upper = A, B
            if type(A) == 'table' then
                Lower = A.Lower or A.lower or A[1] or A.Min or A.min or Slider.Lower
                Upper = A.Upper or A.upper or A[2] or A.Max or A.max or Slider.Upper
            end
            Apply(Lower, Upper)
            Library:UpdateDependencyBoxes()
            return Slider
        end

        if type(Info.Default) == 'table' then
            Apply(
                Info.Default.Lower or Info.Default.lower or Info.Default[1] or Info.Default.Min or Info.Default.min or Info.Min,
                Info.Default.Upper or Info.Default.upper or Info.Default[2] or Info.Default.Max or Info.Default.max or Info.Max,
                true
            )
        else
            Apply(Slider.Min, Slider.Max, true)
        end

        SliderInner:GetPropertyChangedSignal('AbsoluteSize'):Connect(function()
            Slider:Display()
        end)

        SliderInner.InputBegan:Connect(function(Input)
            if Slider.Enabled == false or not Library:IsTapInput(Input) or Library:MouseIsOverOpenedFrame() then
                return
            end
            local TrackWidth = math.max(SliderInner.AbsoluteSize.X, 1)
            local PointerX = Input.Position.X - SliderInner.AbsolutePosition.X
            local Range = Slider.Max - Slider.Min
            local RatioLow = Range == 0 and 0 or math.clamp((Slider.Lower - Slider.Min) / Range, 0, 1)
            local RatioHigh = Range == 0 and 1 or math.clamp((Slider.Upper - Slider.Min) / Range, 0, 1)
            local Handle = 'Lower'
            if math.abs(PointerX - RatioHigh * TrackWidth) < math.abs(PointerX - RatioLow * TrackWidth) then
                Handle = 'Upper'
            end
            local function UpdateSlider(PosX)
                local Ratio = math.clamp((PosX - SliderInner.AbsolutePosition.X) / TrackWidth, 0, 1)
                local Value = Round(Slider.Min + Ratio * (Slider.Max - Slider.Min))
                if Handle == 'Lower' then
                    Value = math.clamp(Value, Slider.Min, Slider.Upper)
                    if Value == Slider.Lower then return end
                    Slider.Lower = Value
                else
                    Value = math.clamp(Value, Slider.Lower, Slider.Max)
                    if Value == Slider.Upper then return end
                    Slider.Upper = Value
                end
                Slider:Display()
                Library:SafeCallback(Slider.Callback, Slider.Value)
                Library:SafeCallback(Slider.Changed, Slider.Value)
            end
            UpdateSlider(Input.Position.X)
            local ChangedConn = Library:TrackedConnect(InputService.InputChanged, function(Change)
                if Change == Input or Change.UserInputType == Enum.UserInputType.MouseMovement or Change.UserInputType == Enum.UserInputType.Touch then
                    UpdateSlider(Change.Position.X)
                end
            end)
            local EndedConn
            EndedConn = Library:TrackedConnect(InputService.InputEnded, function(EndInput)
                if EndInput == Input or EndInput.UserInputType == Input.UserInputType then
                    ChangedConn:Disconnect()
                    EndedConn:Disconnect()
                    Library:UpdateDependencyBoxes()
                    Library:AttemptSave()
                end
            end)
        end)

        Library:AddFocusable(SliderOuter, {
            Activate = function()
                Library:SetControllerFocus(SliderOuter)
            end;
        })

        Slider.Outer = SliderOuter
        Slider.Inner = SliderInner
        Slider.Fill = Fill
        Slider.Label = RangeTitle
        Library:AddComponentAPI(Slider, {
            Frame = SliderOuter;
            ExtraFrames = { RangeTitle };
            Label = RangeTitle;
            Groupbox = Groupbox;
            ColorTarget = SliderInner;
            AccentTarget = Fill;
            Info = Info;
            Text = Info.Text;
            IconParent = function()
                return RangeTitle or SliderOuter
            end;
            OnIcon = function(Self, Icon)
                if Icon and not RangeTitle then
                    Icon.AnchorPoint = Vector2.new(1, 0.5)
                    Icon.Position = UDim2.new(1, -3, 0.5, 0)
                    Icon.Size = UDim2.fromOffset(Self.IconSize or 12, Self.IconSize or 12)
                    Icon.ZIndex = 9
                end
            end;
        })

        Groupbox:AddBlank(Info.BlankSize or 6)
        Groupbox:Resize()
        task.defer(function()
            if SliderInner.Parent then
                Slider:Display()
            end
        end)

        Options[Idx] = Slider
        return Slider
    end

    function Funcs:AddProgress(Idx, Info)
        Info = Info or {}
        local Groupbox = self
        local Container = Groupbox.Container
        local Progress = {
            Type = 'Progress';
            Value = 0;
            Min = tonumber(Info.Min) or 0;
            Max = tonumber(Info.Max) or 100;
            Callback = Info.Callback or function() end;
            Suffix = Info.Suffix or '';
        }
        Progress.Value = math.clamp(tonumber(Info.Default) or Progress.Min, Progress.Min, Progress.Max)

        local ProgressTitle = nil
        if Info.Text and Info.Text ~= '' then
            ProgressTitle = Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 10);
                TextSize = Library.FontSize;
                Text = tostring(Info.Text);
                TextXAlignment = Enum.TextXAlignment.Left;
                TextYAlignment = Enum.TextYAlignment.Bottom;
                ZIndex = 5;
                Parent = Container;
            })
            Groupbox:AddBlank(3)
        end

        local BarHeight = math.max(tonumber(Info.Height) or 14, 8)
        local Outer = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(0, 0, 0);
            BorderColor3 = Color3.new(0, 0, 0);
            Size = UDim2.new(1, -4, 0, BarHeight);
            ZIndex = 5;
            Parent = Container;
        })
        Library:AddToRegistry(Outer, { BorderColor3 = 'Black' })
        local Inner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 6;
            Parent = Outer;
        })
        Library:AddToRegistry(Inner, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
        })
        local Fill = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor;
            BorderSizePixel = 0;
            Size = UDim2.new(0, 0, 1, 0);
            ZIndex = 7;
            Parent = Inner;
        })
        Library:AddToRegistry(Fill, { BackgroundColor3 = 'AccentColor' })
        local DisplayLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 1, 0);
            TextSize = math.max(Library.FontSize - 1, 8);
            Text = '';
            ZIndex = 8;
            Parent = Inner;
        })

        function Progress:Display()
            local Range = Progress.Max - Progress.Min
            local Ratio = Range == 0 and 0 or math.clamp((Progress.Value - Progress.Min) / Range, 0, 1)
            Fill.Size = UDim2.new(Ratio, 0, 1, 0)
            if Info.FormatDisplayValue then
                local Formatted = Info.FormatDisplayValue(Progress, Progress.Value)
                if Formatted ~= nil then
                    DisplayLabel.Text = tostring(Formatted)
                    return
                end
            end
            if Info.HideMax then
                DisplayLabel.Text = tostring(Progress.Value) .. Progress.Suffix
            else
                DisplayLabel.Text = tostring(Progress.Value) .. Progress.Suffix .. '/' .. tostring(Progress.Max) .. Progress.Suffix
            end
        end

        function Progress:SetValue(Value)
            local Num = tonumber(Value)
            if not Num then
                return Progress
            end
            Progress.Value = math.clamp(Num, Progress.Min, Progress.Max)
            Progress:Display()
            Library:SafeCallback(Progress.Callback, Progress.Value)
            Library:SafeCallback(Progress.Changed, Progress.Value)
            Library:UpdateDependencyBoxes()
            return Progress
        end

        function Progress:GetValue()
            return Progress.Value
        end

        function Progress:SetMax(Value)
            local Num = tonumber(Value)
            if Num then
                Progress.Max = Num
                if Progress.Value > Progress.Max then
                    Progress.Value = Progress.Max
                end
                Progress:Display()
            end
            return Progress
        end

        function Progress:OnChanged(Func)
            Progress.Changed = Func
            Func(Progress.Value)
        end

        Progress.Outer = Outer
        Progress.Inner = Inner
        Progress.Fill = Fill
        Progress.Label = ProgressTitle
        Library:AddComponentAPI(Progress, {
            Frame = Outer;
            ExtraFrames = { ProgressTitle };
            Label = ProgressTitle;
            Groupbox = Groupbox;
            ColorTarget = Inner;
            AccentTarget = Fill;
            Info = Info;
            Text = Info.Text;
            IconParent = function()
                return ProgressTitle or Outer
            end;
            OnIcon = function(Self, Icon)
                if Icon and not ProgressTitle then
                    Icon.AnchorPoint = Vector2.new(1, 0.5)
                    Icon.Position = UDim2.new(1, -3, 0.5, 0)
                    Icon.Size = UDim2.fromOffset(Self.IconSize or 12, Self.IconSize or 12)
                    Icon.ZIndex = 9
                end
            end;
        })

        Progress:Display()
        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, Outer)
        end
        Groupbox:AddBlank(Info.BlankSize or 6)
        Groupbox:Resize()

        Options[Idx] = Progress
        return Progress
    end

    function Funcs:AddTextArea(Idx, Info)
        Info = Info or {}
        local Groupbox = self
        local Container = Groupbox.Container
        local Height = math.max(tonumber(Info.Height) or 60, 30)
        local TextArea = {
            Type = 'TextArea';
            Value = tostring(Info.Default or '');
            Callback = Info.Callback or function() end;
        }

        local TextAreaTitle = Library:CreateLabel({
            Size = UDim2.new(1, 0, 0, 15);
            TextSize = Library.FontSize;
            Text = tostring(Info.Text or 'Text');
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 5;
            Parent = Container;
        })
        Groupbox:AddBlank(1)

        local Outer = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(0, 0, 0);
            BorderColor3 = Color3.new(0, 0, 0);
            Size = UDim2.new(1, -4, 0, Height);
            ZIndex = 5;
            Parent = Container;
        })
        Library:AddToRegistry(Outer, { BorderColor3 = 'Black' })
        local Inner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 6;
            Parent = Outer;
        })
        Library:AddToRegistry(Inner, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
        })
        Library:OnHighlight(Outer, Outer,
            { BorderColor3 = 'AccentColor' },
            { BorderColor3 = 'Black' },
            TextArea
        )
        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, Outer)
        end

        local Box = Library:Create('TextBox', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            ClearTextOnFocus = false;
            MultiLine = true;
            TextWrapped = true;
            Font = Library.Font;
            PlaceholderColor3 = Library.FontColor:Lerp(Library.BackgroundColor, 0.4);
            PlaceholderText = tostring(Info.Placeholder or '');
            Text = TextArea.Value;
            TextColor3 = Library.FontColor;
            TextSize = Library.FontSize;
            TextStrokeTransparency = 1;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextYAlignment = Enum.TextYAlignment.Top;
            ZIndex = 7;
            Parent = Inner;
        })
        Library:ApplyTextStroke(Box)
        Library:AddToRegistry(Box, {
            TextColor3 = 'FontColor';
            PlaceholderColor3 = function()
                return Library.FontColor:Lerp(Library.BackgroundColor, 0.4)
            end
        })
        Library:Create('UIPadding', {
            PaddingTop = UDim.new(0, 4);
            PaddingBottom = UDim.new(0, 4);
            PaddingLeft = UDim.new(0, 5);
            PaddingRight = UDim.new(0, 5);
            Parent = Box;
        })

        function TextArea:SetValue(Text)
            Text = tostring(Text or '')
            if Info.MaxLength and #Text > Info.MaxLength then
                Text = Text:sub(1, Info.MaxLength)
            end
            TextArea.Value = Text
            if Box.Text ~= Text then
                Box.Text = Text
            end
            Library:SafeCallback(TextArea.Callback, TextArea.Value)
            Library:SafeCallback(TextArea.Changed, TextArea.Value)
            Library:AttemptSave()
            return TextArea
        end

        function TextArea:GetValue()
            return TextArea.Value
        end

        function TextArea:OnChanged(Func)
            TextArea.Changed = Func
            Func(TextArea.Value)
        end

        Box:GetPropertyChangedSignal('Text'):Connect(function()
            if Box.Text ~= TextArea.Value then
                TextArea:SetValue(Box.Text)
            end
        end)

        TextArea.Outer = Outer
        TextArea.Inner = Inner
        TextArea.TextBox = Box
        TextArea.Label = TextAreaTitle
        Library:AddComponentAPI(TextArea, {
            Frame = Outer;
            ExtraFrames = { TextAreaTitle };
            Label = TextAreaTitle;
            Groupbox = Groupbox;
            ColorTarget = Inner;
            Info = Info;
            Text = Info.Text,
            EnabledHandler = function(Self, Enabled)
                Box.TextEditable = Enabled
                Box.Active = Enabled
            end,
        })

        Groupbox:AddBlank(5)
        Groupbox:Resize()

        Options[Idx] = TextArea
        return TextArea
    end

    function Funcs:AddKeyValue(Idx, Info)
        Info = Info or {}
        local Groupbox = self
        local Container = Groupbox.Container
        local KeyValue = {
            Type = 'KeyValue';
            Rows = {};
            Callback = Info.Callback or function() end;
        }
        local Source = {}
        if type(Info.Rows) == 'table' then
            for _, Row in next, Info.Rows do
                table.insert(Source, Row)
            end
        end
        if Info.Label ~= nil or Info.Value ~= nil then
            table.insert(Source, { Label = Info.Label or '', Value = Info.Value or '', Key = Info.Key or Info.Label })
        end

        local IconHeader = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, -4, 0, 16);
            Visible = false;
            ZIndex = 5;
            Parent = Container;
        })
        local Holder = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, -4, 0, 0);
            ZIndex = 5;
            Parent = Container;
        })
        local Layout = Library:Create('UIListLayout', {
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Padding = UDim.new(0, 2);
            Parent = Holder;
        })
        Layout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
            Holder.Size = UDim2.new(1, -4, 0, Layout.AbsoluteContentSize.Y)
            if Groupbox.Resize then
                Groupbox:Resize()
            end
        end)

        local function BuildRow(RowData, Order)
            local LabelText, ValueText, Key
            if type(RowData) == 'table' then
                LabelText = RowData.Label or RowData.Name or RowData[1] or ''
                ValueText = RowData.Value or RowData[2] or ''
                Key = RowData.Key or RowData.Label or RowData.Name or RowData[1] or Order
            else
                LabelText = tostring(RowData or '')
                ValueText = ''
                Key = Order
            end
            local Entry = { Key = Key; Label = LabelText; Value = ValueText; Order = Order }
            local RowFrame = Library:Create('Frame', {
                BackgroundTransparency = 1;
                LayoutOrder = Order;
                Size = UDim2.new(1, 0, 0, 16);
                ZIndex = 5;
                Parent = Holder;
            })
            Entry.Frame = RowFrame
            Entry.NameLabel = Library:CreateLabel({
                Position = UDim2.fromOffset(4, 0);
                Size = UDim2.new(0.55, -4, 1, 0);
                TextSize = Library.FontSize;
                Text = tostring(LabelText);
                TextXAlignment = Enum.TextXAlignment.Left;
                ZIndex = 6;
                Parent = RowFrame;
            })
            Entry.ValueLabel = Library:CreateLabel({
                Position = UDim2.new(0.55, 0, 0, 0);
                Size = UDim2.new(0.45, -4, 1, 0);
                TextSize = Library.FontSize;
                Text = tostring(ValueText);
                TextXAlignment = Enum.TextXAlignment.Right;
                ZIndex = 6;
                Parent = RowFrame;
            })
            Library:RemoveFromRegistry(Entry.ValueLabel)
            Library:AddToRegistry(Entry.ValueLabel, { TextColor3 = 'AccentColor' })
            Entry.ValueLabel.TextColor3 = Library.AccentColor
            return Entry
        end

        function KeyValue:SetRows(Rows)
            for _, Child in next, Holder:GetChildren() do
                if Child:IsA('GuiObject') then
                    for _, Descendant in next, Child:GetDescendants() do
                        if Library.RegistryMap[Descendant] then
                            Library:RemoveFromRegistry(Descendant)
                        end
                    end
                    if Library.RegistryMap[Child] then
                        Library:RemoveFromRegistry(Child)
                    end
                    Child:Destroy()
                end
            end
            KeyValue.Rows = {}
            for Order, RowData in next, Rows or {} do
                table.insert(KeyValue.Rows, BuildRow(RowData, Order))
            end
            Holder.Size = UDim2.new(1, -4, 0, #KeyValue.Rows * 16 + math.max(#KeyValue.Rows - 1, 0) * 2)
            if Groupbox.Resize then
                Groupbox:Resize()
            end
            return KeyValue
        end

        function KeyValue:SetValue(Key, Value)
            for Index, Entry in next, KeyValue.Rows do
                if Entry.Key == Key or Index == Key or Entry.Label == Key then
                    Entry.Value = Value
                    Entry.ValueLabel.Text = tostring(Value)
                    Library:SafeCallback(KeyValue.Callback, Entry.Key, Value, KeyValue)
                    return KeyValue
                end
            end
            return KeyValue
        end

        function KeyValue:GetValue(Key)
            if Key ~= nil then
                for Index, Entry in next, KeyValue.Rows do
                    if Entry.Key == Key or Index == Key or Entry.Label == Key then
                        return Entry.Value
                    end
                end
                return nil
            end
            local Result = {}
            for _, Entry in next, KeyValue.Rows do
                Result[Entry.Key] = Entry.Value
            end
            return Result
        end

        KeyValue.Frame = Holder
        KeyValue.IconHeader = IconHeader
        Library:AddComponentAPI(KeyValue, {
            Frame = Holder;
            ExtraFrames = { IconHeader };
            IconParent = IconHeader;
            IconSize = 14;
            Groupbox = Groupbox;
            Info = Info;
            OnIcon = function(Self, Icon)
                IconHeader.Visible = Icon ~= nil
            end;
            OnVisibility = function(Self, Visible)
                if not Self.IconObject then
                    IconHeader.Visible = false
                end
            end;
        })

        KeyValue:SetRows(Source)
        Groupbox:AddBlank(Info.BlankSize or 5)
        Groupbox:Resize()

        Options[Idx] = KeyValue
        return KeyValue
    end

    function Funcs:AddTable(Idx, Info)
        Info = Info or {}
        assert(type(Info.Columns) == 'table' and #Info.Columns > 0, 'AddTable: Missing `Columns` list.')
        local Groupbox = self
        local Container = Groupbox.Container
        local Table = {
            Type = 'Table';
            Columns = {};
            Rows = {};
            RowFrames = {};
            Callback = Info.Callback or function() end;
            RowClick = Info.OnRowClick or Info.RowCallback;
            RowHeight = math.max(tonumber(Info.RowHeight) or 18, 14);
            MaxHeight = math.max(tonumber(Info.MaxHeight) or 150, 40);
        }
        for Index, Column in next, Info.Columns do
            if type(Column) == 'table' then
                local Name = Column.Name or Column.Text or Column.Key or ('Column ' .. Index)
                Table.Columns[Index] = { Name = tostring(Name); Key = Column.Key or Name }
            else
                Table.Columns[Index] = { Name = tostring(Column); Key = Column }
            end
        end
        local ColumnCount = #Table.Columns

        local TableTitle = nil
        if Info.Text and Info.Text ~= '' then
            TableTitle = Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 15);
                TextSize = Library.FontSize;
                Text = tostring(Info.Text);
                TextXAlignment = Enum.TextXAlignment.Left;
                ZIndex = 5;
                Parent = Container;
            })
            Groupbox:AddBlank(2)
        end

        local Outer = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(0, 0, 0);
            BorderColor3 = Color3.new(0, 0, 0);
            Size = UDim2.new(1, -4, 0, Table.RowHeight + 2);
            ZIndex = 5;
            Parent = Container;
        })
        Library:AddToRegistry(Outer, { BorderColor3 = 'Black' })
        local Inner = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 6;
            Parent = Outer;
        })
        Library:AddToRegistry(Inner, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
        })
        local Scroll = Library:Create('ScrollingFrame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            CanvasSize = UDim2.new(0, 0, 0, 0);
            CanvasPosition = Vector2.new(0, 0);
            ScrollingDirection = Enum.ScrollingDirection.Y;
            ElasticBehavior = Enum.ElasticBehavior.Never;
            TopImage = '';
            BottomImage = '';
            ScrollBarThickness = Library.ScrollBarThickness;
            ScrollBarImageColor3 = Library.AccentColor;
            ZIndex = 7;
            Parent = Inner;
        })
        Library:AddToRegistry(Scroll, { ScrollBarImageColor3 = 'AccentColor' })
        Library:Create('UIListLayout', {
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Parent = Scroll;
        })

        local function BuildHeader()
            local Header = Library:Create('Frame', {
                BackgroundColor3 = Library.BackgroundColor;
                BorderSizePixel = 0;
                LayoutOrder = 0;
                Size = UDim2.new(1, 0, 0, Table.RowHeight);
                ZIndex = 7;
                Parent = Scroll;
            })
            Library:AddToRegistry(Header, { BackgroundColor3 = 'BackgroundColor' })
            for ColumnIndex, Column in next, Table.Columns do
                local Cell = Library:Create('Frame', {
                    BackgroundTransparency = 1;
                    Position = UDim2.new((ColumnIndex - 1) / ColumnCount, 0, 0, 0);
                    Size = UDim2.new(1 / ColumnCount, 0, 1, 0);
                    ZIndex = 8;
                    Parent = Header;
                })
                local HeaderLabel = Library:CreateLabel({
                    Position = UDim2.fromOffset(4, 0);
                    Size = UDim2.new(1, -8, 1, 0);
                    TextSize = math.max(Library.FontSize - 1, 8);
                    Text = Column.Name;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    ZIndex = 9;
                    Parent = Cell;
                })
                Library:RemoveFromRegistry(HeaderLabel)
                Library:AddToRegistry(HeaderLabel, { TextColor3 = 'AccentColor' })
                HeaderLabel.TextColor3 = Library.AccentColor
            end
            return Header
        end

        local function BuildRow(RowData, RowIndex)
            local RowFrame = Library:Create('Frame', {
                BackgroundColor3 = (RowIndex % 2 == 1) and Library.BackgroundColor or Library.MainColor;
                BorderSizePixel = 0;
                Active = Table.RowClick ~= nil;
                LayoutOrder = RowIndex;
                Size = UDim2.new(1, 0, 0, Table.RowHeight);
                ZIndex = 7;
                Parent = Scroll;
            })
            Library:AddToRegistry(RowFrame, {
                BackgroundColor3 = function()
                    return (RowIndex % 2 == 1) and Library.BackgroundColor or Library.MainColor
                end
            })
            for ColumnIndex, Column in next, Table.Columns do
                local Value
                if type(RowData) == 'table' then
                    Value = RowData[Column.Key]
                    if Value == nil then
                        Value = RowData[ColumnIndex]
                    end
                    if Value == nil then
                        Value = RowData[Column.Name]
                    end
                elseif ColumnIndex == 1 then
                    Value = RowData
                end
                local Cell = Library:Create('Frame', {
                    BackgroundTransparency = 1;
                    Position = UDim2.new((ColumnIndex - 1) / ColumnCount, 0, 0, 0);
                    Size = UDim2.new(1 / ColumnCount, 0, 1, 0);
                    ZIndex = 8;
                    Parent = RowFrame;
                })
                Library:CreateLabel({
                    Position = UDim2.fromOffset(4, 0);
                    Size = UDim2.new(1, -8, 1, 0);
                    TextSize = math.max(Library.FontSize - 1, 8);
                    Text = tostring(Value == nil and '' or Value);
                    TextXAlignment = Enum.TextXAlignment.Left;
                    ZIndex = 9;
                    Parent = Cell;
                })
            end
            return RowFrame
        end

        local function UpdateSize()
            local Total = (#Table.Rows + 1) * Table.RowHeight
            local Visible = math.min(Total, Table.MaxHeight)
            Outer.Size = UDim2.new(1, -4, 0, math.max(Visible + 2, Table.RowHeight + 2))
            Scroll.CanvasSize = UDim2.new(0, 0, 0, Total)
            if Groupbox.Resize then
                Groupbox:Resize()
            end
        end

        function Table:SetRows(Rows)
            for _, Child in next, Scroll:GetChildren() do
                if Child:IsA('GuiObject') then
                    for _, Descendant in next, Child:GetDescendants() do
                        if Library.RegistryMap[Descendant] then
                            Library:RemoveFromRegistry(Descendant)
                        end
                    end
                    if Library.RegistryMap[Child] then
                        Library:RemoveFromRegistry(Child)
                    end
                    Child:Destroy()
                end
            end
            for Index = #Library.Focusables, 1, -1 do
                local Focusable = Library.Focusables[Index]
                if Focusable.Object and not Focusable.Object.Parent then
                    table.remove(Library.Focusables, Index)
                end
            end
            Table.Rows = {}
            Table.RowFrames = {}
            BuildHeader()
            for RowIndex, RowData in next, Rows or {} do
                table.insert(Table.Rows, RowData)
                local RowFrame = BuildRow(RowData, RowIndex)
                table.insert(Table.RowFrames, RowFrame)
                if Table.RowClick then
                    Library:ConnectTap(RowFrame, function()
                        if Table.Enabled == false or Library:MouseIsOverOpenedFrame() then
                            return
                        end
                        Library:SafeCallback(Table.RowClick, RowData, RowIndex, Table)
                        Library:SafeCallback(Table.Callback, RowData, RowIndex, Table)
                    end)
                end
            end
            Scroll.CanvasPosition = Vector2.new(0, 0)
            UpdateSize()
            return Table
        end

        function Table:AddRow(RowData)
            table.insert(Table.Rows, RowData)
            local RowIndex = #Table.Rows
            local RowFrame = BuildRow(RowData, RowIndex)
            table.insert(Table.RowFrames, RowFrame)
            if Table.RowClick then
                Library:ConnectTap(RowFrame, function()
                    if Table.Enabled == false or Library:MouseIsOverOpenedFrame() then
                        return
                    end
                    Library:SafeCallback(Table.RowClick, RowData, RowIndex, Table)
                    Library:SafeCallback(Table.Callback, RowData, RowIndex, Table)
                end)
            end
            UpdateSize()
            return Table
        end

        function Table:GetRows()
            return Table.Rows
        end

        function Table:SetRow(Index, RowData)
            if Table.Rows[Index] ~= nil then
                Table.Rows[Index] = RowData
                Table:SetRows(Table.Rows)
            end
            return Table
        end

        Table.Outer = Outer
        Table.Inner = Inner
        Table.Scroll = Scroll
        Table.Label = TableTitle
        Library:AddComponentAPI(Table, {
            Frame = Outer;
            ExtraFrames = { TableTitle };
            Label = TableTitle;
            Groupbox = Groupbox;
            ColorTarget = Inner;
            Info = Info;
            Text = Info.Text,
            IconParent = function()
                return TableTitle or Outer
            end;
            OnIcon = function(Self, Icon)
                if Icon and not TableTitle then
                    Icon.AnchorPoint = Vector2.new(1, 0)
                    Icon.Position = UDim2.new(1, -4, 0, 3)
                    Icon.Size = UDim2.fromOffset(Self.IconSize or 12, Self.IconSize or 12)
                    Icon.ZIndex = 9
                end
            end;
        })

        Table:SetRows(Info.Rows or {})
        Groupbox:AddBlank(Info.BlankSize or 5)
        Groupbox:Resize()

        Options[Idx] = Table
        return Table
    end

    function Funcs:AddBadge(Idx, Info)
        Info = Info or {}
        local Groupbox = self
        local Container = Groupbox.Container
        local Badge = {
            Type = 'Badge';
            Text = tostring(Info.Text or '');
            Badge = tostring(Info.Badge or Info.Value or '');
            Callback = Info.Callback or function() end;
        }
        local Row = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, -4, 0, 16);
            ZIndex = 5;
            Parent = Container;
        })
        local Label = Library:CreateLabel({
            Position = UDim2.fromOffset(4, 0);
            Size = UDim2.new(1, -60, 1, 0);
            TextSize = Library.FontSize;
            Text = Badge.Text;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 6;
            Parent = Row;
        })
        local BadgeOuter = Library:Create('Frame', {
            AnchorPoint = Vector2.new(1, 0.5);
            BackgroundColor3 = Color3.new(0, 0, 0);
            BorderColor3 = Color3.new(0, 0, 0);
            Position = UDim2.new(1, -2, 0.5, 0);
            Size = UDim2.fromOffset(20, 14);
            ZIndex = 6;
            Parent = Row;
        })
        Library:AddToRegistry(BadgeOuter, { BorderColor3 = 'Black' })
        local BadgeInner = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 7;
            Parent = BadgeOuter;
        })
        Library:AddToRegistry(BadgeInner, { BackgroundColor3 = 'AccentColor' })
        local BadgeLabel = Library:CreateLabel({
            Size = UDim2.new(1, -4, 1, 0);
            TextSize = math.max(Library.FontSize - 2, 8);
            Text = Badge.Badge;
            ZIndex = 8;
            Parent = BadgeInner;
        })
        Library:RemoveFromRegistry(BadgeLabel)
        Library:AddToRegistry(BadgeLabel, { TextColor3 = 'MainColor' })
        BadgeLabel.TextColor3 = Library.MainColor

        local function Fit()
            local Width = math.ceil(Library:GetTextBounds(Badge.Badge, Library.Font, math.max(Library.FontSize - 2, 8))) + 6
            Width = math.max(Width, 16)
            BadgeOuter.Size = UDim2.fromOffset(Width, 14)
            BadgeLabel.Text = Badge.Badge
            Label.Text = Badge.Text
            local IconOffset = Badge.IconObject and ((tonumber(Badge.IconSize) or 14) + 2) or 0
            Label.Position = UDim2.fromOffset(4 + IconOffset, 0)
            Label.Size = UDim2.new(1, -(Width + 10 + IconOffset), 1, 0)
        end

        function Badge:SetBadge(Text)
            Badge.Badge = tostring(Text or '')
            Fit()
            Library:SafeCallback(Badge.Callback, Badge.Badge, Badge)
            return Badge
        end

        function Badge:SetText(Text)
            Badge.Text = tostring(Text or '')
            Fit()
            return Badge
        end

        function Badge:GetBadge()
            return Badge.Badge
        end

        Badge.Frame = Row
        Badge.Outer = BadgeOuter
        Badge.Inner = BadgeInner
        Library:AddComponentAPI(Badge, {
            Frame = Row;
            Label = Label;
            Groupbox = Groupbox;
            AccentTarget = BadgeInner;
            Info = Info;
            Text = Info.Text,
            IconParent = Row;
            IconSize = 14,
            OnIcon = function(Self, Icon)
                if Icon then
                    Icon.AnchorPoint = Vector2.new(0, 0.5)
                    Icon.Position = UDim2.new(0, 2, 0.5, 0)
                    Icon.Size = UDim2.fromOffset(Self.IconSize or 14, Self.IconSize or 14)
                    Icon.ZIndex = 9
                end
                Fit()
            end;
        })

        Fit()
        Groupbox:AddBlank(Info.BlankSize or 4)
        Groupbox:Resize()

        Options[Idx] = Badge
        return Badge
    end

    function Funcs:AddImage(Idx, Info)
        if type(Info) ~= 'table' then
            Info = { Image = tostring(Info or '') }
        end
        local Groupbox = self
        local Container = Groupbox.Container
        local TotalHeight = math.max(tonumber(Info.Height) or 100, 30)
        local Caption = Info.Caption and tostring(Info.Caption) or nil
        local Image = {
            Type = 'Image';
            Image = Info.Image or Info.ImageId or '';
            Caption = Caption;
            Callback = Info.Callback or Info.OnClick;
        }

        local ImageTitle = nil
        if Info.Text and Info.Text ~= '' then
            ImageTitle = Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 15);
                TextSize = Library.FontSize;
                Text = tostring(Info.Text);
                TextXAlignment = Enum.TextXAlignment.Left;
                ZIndex = 5;
                Parent = Container;
            })
            Groupbox:AddBlank(2)
        end

        local Holder = Library:Create('Frame', {
            BackgroundColor3 = Library.MainColor;
            BorderColor3 = Library.OutlineColor;
            BorderMode = Enum.BorderMode.Inset;
            BorderSizePixel = 0;
            Size = UDim2.new(1, -4, 0, TotalHeight);
            ZIndex = 5;
            Active = true;
            Parent = Container;
        })
        Library:AddToRegistry(Holder, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
        })
        local ImageLabel = Library:Create('ImageLabel', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(3, 3);
            Size = UDim2.new(1, -6, 1, -(Caption and 22 or 6));
            Image = Image.Image;
            ImageColor3 = Info.ImageColor3 or Info.Color or Library.FontColor;
            ImageTransparency = tonumber(Info.ImageTransparency) or 0;
            ScaleType = Info.ScaleType or Enum.ScaleType.Fit;
            ZIndex = 6;
            Parent = Holder;
        })
        Library:AddToRegistry(ImageLabel, {
            ImageColor3 = function()
                if Info.ImageColor3 or Info.Color then
                    return Info.ImageColor3 or Info.Color
                end
                return Library.FontColor
            end
        })
        local CaptionLabel = nil
        if Caption then
            CaptionLabel = Library:CreateLabel({
                Position = UDim2.new(0, 4, 1, -17);
                Size = UDim2.new(1, -8, 0, 14);
                TextSize = math.max(Library.FontSize - 1, 8);
                Text = Caption;
                TextXAlignment = Enum.TextXAlignment.Left;
                ZIndex = 6;
                Parent = Holder;
            })
        end

        if type(Image.Callback) == 'function' then
            Library:ConnectTap(Holder, function()
                if Image.Enabled == false or Library:MouseIsOverOpenedFrame() then
                    return
                end
                Library:SafeCallback(Image.Callback, Image)
            end)
        end

        function Image:SetImage(ImageId)
            Image.Image = tostring(ImageId or '')
            ImageLabel.Image = Image.Image
            return Image
        end

        function Image:GetImage()
            return Image.Image
        end

        function Image:SetCaption(Text)
            Image.Caption = tostring(Text or '')
            if CaptionLabel then
                CaptionLabel.Text = Image.Caption
                CaptionLabel.Visible = true
                ImageLabel.Size = UDim2.new(1, -6, 1, -22)
            else
                CaptionLabel = Library:CreateLabel({
                    Position = UDim2.new(0, 4, 1, -17);
                    Size = UDim2.new(1, -8, 0, 14);
                    TextSize = math.max(Library.FontSize - 1, 8);
                    Text = Image.Caption;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    ZIndex = 6;
                    Parent = Holder;
                })
                ImageLabel.Size = UDim2.new(1, -6, 1, -22)
            end
            return Image
        end

        Image.Frame = Holder
        Image.Outer = Holder
        Image.Label = ImageTitle
        Library:AddComponentAPI(Image, {
            Frame = Holder;
            ExtraFrames = { ImageTitle };
            Label = ImageTitle;
            Groupbox = Groupbox;
            ColorTarget = Holder;
            Info = Info;
            Text = Info.Text,
            IconParent = function()
                return ImageTitle or Holder
            end;
            OnIcon = function(Self, Icon)
                if Icon and not ImageTitle then
                    Icon.AnchorPoint = Vector2.new(1, 0)
                    Icon.Position = UDim2.new(1, -4, 0, 4)
                    Icon.Size = UDim2.fromOffset(Self.IconSize or 12, Self.IconSize or 12)
                    Icon.ZIndex = 9
                end
            end;
        })

        Groupbox:AddBlank(Info.BlankSize or 5)
        Groupbox:Resize()

        Options[Idx] = Image
        return Image
    end

    function Funcs:AddReorderableDropdown(Idx, Info)
        Info = Info or {}
        local Groupbox = self
        local Container = Groupbox.Container

        local HeaderHeight = 20
        local RowHeight = 20
        local RowGap = 2
        local SectionHeight = 16
        local SectionGap = 4
        local BodyGap = 2
        local ArrowSize = 14
        local ArrowGap = 2
        local RightPad = 2
        local ArrowReserve = RightPad + ArrowSize * 2 + ArrowGap
        local MaxBodyHeight = tonumber(Info.MaxHeight) or (tonumber(Info.MaxVisibleOptions) or 8) * (RowHeight + RowGap)

        local Reorderable = {
            Type = 'ReorderableDropdown';
            Sections = {};
            Value = {};
            Expanded = false;
            Enabled = true;
            Callback = Info.Callback or function() end;
        }

        local function NormalizeOption(Entry, Index)
            if type(Entry) == 'table' then
                local Value = Entry.Value
                local Label = Entry.Label or Entry.Text or Entry.Name
                if Value == nil then
                    Value = Label
                end
                if Value == nil then
                    Value = tostring(Index)
                end
                if Label == nil then
                    Label = tostring(Value)
                end
                return {
                    Value = Value;
                    Label = tostring(Label);
                    Icon = Entry.Icon;
                    IconFallback = Entry.IconFallback;
                    IconColor = Entry.IconColor;
                    Indicator = Entry.Indicator;
                    IndicatorColor = Entry.IndicatorColor;
                    Badge = Entry.Badge;
                    Tooltip = Entry.Tooltip;
                    Source = Entry;
                }
            end
            return {
                Value = Entry;
                Label = tostring(Entry);
                Source = Entry;
            }
        end

        local function IsSectionEntry(Entry)
            return type(Entry) == 'table' and Entry.Value == nil and (type(Entry.Options) == 'table' or type(Entry.Values) == 'table')
        end

        local function ParseOptions(RawOptions, RawSections)
            local Parsed = {}
            local function AddSection(Name, List)
                local Section = { Name = Name; Options = {} }
                for Index, Entry in next, List or {} do
                    local Option = NormalizeOption(Entry, Index)
                    Option.Section = Section
                    table.insert(Section.Options, Option)
                end
                if #Section.Options > 0 then
                    table.insert(Parsed, Section)
                end
            end
            local Raw = type(RawOptions) == 'table' and RawOptions or {}
            local HasEntries = false
            for _, Entry in next, Raw do
                if IsSectionEntry(Entry) then
                    HasEntries = true
                    break
                end
            end
            if HasEntries then
                local Current = nil
                for Index, Entry in next, Raw do
                    if IsSectionEntry(Entry) then
                        Current = { Name = Entry.Name or Entry.Title or Entry.Section or 'Section'; Options = {} }
                        for OptIndex, OptEntry in next, Entry.Options or Entry.Values do
                            local Option = NormalizeOption(OptEntry, OptIndex)
                            Option.Section = Current
                            table.insert(Current.Options, Option)
                        end
                        if #Current.Options > 0 then
                            table.insert(Parsed, Current)
                        else
                            Current = nil
                        end
                    else
                        if not Current or Current.Name ~= nil then
                            Current = { Name = nil; Options = {} }
                            table.insert(Parsed, Current)
                        end
                        local Option = NormalizeOption(Entry, Index)
                        Option.Section = Current
                        table.insert(Current.Options, Option)
                    end
                end
                for Index = #Parsed, 1, -1 do
                    if #Parsed[Index].Options == 0 then
                        table.remove(Parsed, Index)
                    end
                end
            elseif type(RawSections) == 'table' and #RawSections > 0 then
                if #Raw > 0 then
                    AddSection(nil, Raw)
                end
                for _, Section in next, RawSections do
                    if type(Section) == 'table' then
                        AddSection(Section.Name or Section.Title or Section.Section or 'Section', Section.Options or Section.Values or {})
                    end
                end
            else
                AddSection(nil, Raw)
            end
            return Parsed
        end

        local Root = Library:Create('Frame', {
            Name = 'ReorderableDropdown';
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, HeaderHeight);
            ZIndex = 1;
            Parent = Container;
        })

        local HeaderOuter = Library:Create('Frame', {
            Name = 'Header';
            BackgroundColor3 = Color3.new(0, 0, 0);
            BorderColor3 = Color3.new(0, 0, 0);
            Size = UDim2.new(1, -4, 0, HeaderHeight);
            ZIndex = 5;
            Parent = Root;
        })
        Library:AddToRegistry(HeaderOuter, { BorderColor3 = 'Black' })
        local HeaderInner = Library:Create('Frame', {
            Name = 'Inner';
            BackgroundColor3 = Library.MainColor;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = 6;
            Parent = HeaderOuter;
        })
        Library:AddToRegistry(HeaderInner, {
            BackgroundColor3 = 'MainColor';
            BorderColor3 = 'OutlineColor';
        })
        local HeaderTitle = tostring(Info.Text or Info.Title or 'Options')
        local HeaderLabel = Library:CreateLabel({
            Name = 'HeaderLabel';
            Position = UDim2.fromOffset(6, 0);
            Size = UDim2.new(1, -30, 1, 0);
            TextSize = Library.FontSize;
            Text = HeaderTitle;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextTruncate = Enum.TextTruncate.AtEnd;
            ZIndex = 7;
            Parent = HeaderInner;
        })
        local Chevron = Library:CreateIcon('chevron-down', {
            Name = 'ToggleIcon';
            AnchorPoint = Vector2.new(0, 0.5);
            Position = UDim2.new(1, -16, 0.5, 0);
            Size = UDim2.fromOffset(12, 12);
            TextSize = 12;
            ZIndex = 8;
            Parent = HeaderInner;
        }, '⌄')

        local Body = Library:Create('ScrollingFrame', {
            Name = 'Options';
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            ClipsDescendants = true;
            Position = UDim2.fromOffset(0, HeaderHeight + BodyGap);
            Size = UDim2.new(1, -4, 0, 0);
            CanvasSize = UDim2.new(0, 0, 0, 0);
            Visible = false;
            ScrollingEnabled = true;
            ScrollingDirection = Enum.ScrollingDirection.Y;
            ScrollBarThickness = Library.ScrollBarThickness;
            ZIndex = 5;
            Parent = Root;
        })
        Library:AddToRegistry(Body, { ScrollBarImageColor3 = 'AccentColor' })
        Reorderable.Frame = Root
        Reorderable.Header = HeaderOuter
        Reorderable.HeaderOuter = HeaderOuter
        Reorderable.HeaderInner = HeaderInner
        Reorderable.HeaderLabel = HeaderLabel
        Reorderable.Label = HeaderLabel
        Reorderable.Chevron = Chevron
        Reorderable.Body = Body

        local TotalContentHeight = 0
        local function UpdateRootSize()
            local Height = HeaderHeight
            if Body.Visible and Body.Size.Y.Offset > 0 then
                Height = Height + BodyGap + Body.Size.Y.Offset
            end
            Root.Size = UDim2.new(1, 0, 0, Height)
            if Groupbox and Groupbox.Resize then
                Groupbox:Resize()
            end
        end
        Body:GetPropertyChangedSignal('Size'):Connect(UpdateRootSize)
        Body:GetPropertyChangedSignal('Visible'):Connect(UpdateRootSize)

        local function CreateIndicator(Option, ParentFrame)
            local Indicator = Option.Indicator
            if Indicator == nil and Option.Badge ~= nil then
                Indicator = { Text = Option.Badge }
            end
            if Indicator == nil and typeof(Option.IndicatorColor) == 'Color3' then
                Indicator = Option.IndicatorColor
            end
            if Indicator == nil then
                return nil, 0
            end
            if typeof(Indicator) == 'Color3' then
                local Dot = Library:Create('Frame', {
                    Name = 'Indicator';
                    AnchorPoint = Vector2.new(0, 0.5);
                    BackgroundColor3 = Indicator;
                    BorderSizePixel = 0;
                    Size = UDim2.fromOffset(6, 6);
                    ZIndex = 8;
                    Parent = ParentFrame;
                })
                Library:AddToRegistry(Dot, { BackgroundColor3 = function() return Indicator end })
                return Dot, 6
            end
            if type(Indicator) == 'string' then
                Indicator = { Text = Indicator }
            end
            if type(Indicator) ~= 'table' then
                return nil, 0
            end
            if Indicator.Text ~= nil then
                local Text = tostring(Indicator.Text)
                local TextSize = math.max(Library.FontSize - 3, 8)
                local Width = math.max(math.ceil(Library:GetTextBounds(Text, Library.Font, TextSize)) + 10, 14)
                local Bg = Indicator.BackgroundColor or Indicator.Color
                local Pill = Library:Create('Frame', {
                    Name = 'Indicator';
                    AnchorPoint = Vector2.new(0, 0.5);
                    BackgroundColor3 = typeof(Bg) == 'Color3' and Bg or Library.AccentColor;
                    BorderSizePixel = 0;
                    Size = UDim2.fromOffset(Width, math.max(TextSize + 4, 12));
                    ZIndex = 8;
                    Parent = ParentFrame;
                })
                if typeof(Bg) == 'Color3' then
                    Library:AddToRegistry(Pill, { BackgroundColor3 = function() return Bg end })
                else
                    Library:AddToRegistry(Pill, { BackgroundColor3 = 'AccentColor' })
                end
                Library:SetCorner(Pill, tonumber(Indicator.CornerRadius) or 4)
                local Label = Library:CreateLabel({
                    Name = 'IndicatorLabel';
                    Size = UDim2.new(1, 0, 1, 0);
                    TextSize = TextSize;
                    Text = Text;
                    TextXAlignment = Enum.TextXAlignment.Center;
                    TextTruncate = Enum.TextTruncate.AtEnd;
                    ZIndex = 9;
                    Parent = Pill;
                })
                local TextColor = Indicator.TextColor
                if typeof(TextColor) == 'Color3' then
                    Library:SetRegistryColor(Label, 'TextColor3', TextColor)
                else
                    Library:RemoveFromRegistry(Label)
                    Library:AddToRegistry(Label, { TextColor3 = 'MainColor' })
                    Label.TextColor3 = Library.MainColor
                end
                return Pill, Width
            end
            if type(Indicator.Icon) == 'string' and Indicator.Icon ~= '' then
                local Size = tonumber(Indicator.Size) or 12
                local Icon = Library:CreateIcon(Indicator.Icon, {
                    Name = 'Indicator';
                    AnchorPoint = Vector2.new(0, 0.5);
                    Size = UDim2.fromOffset(Size, Size);
                    TextSize = Size;
                    ZIndex = 8;
                    Parent = ParentFrame;
                }, Indicator.IconFallback or '•')
                local Color = Indicator.IconColor or Indicator.Color
                if typeof(Color) == 'Color3' then
                    Library:SetRegistryColor(Icon, 'TextColor3', Color)
                end
                return Icon, Size
            end
            local DotColor = Indicator.Color
            if typeof(DotColor) == 'Color3' then
                local Dot = Library:Create('Frame', {
                    Name = 'Indicator';
                    AnchorPoint = Vector2.new(0, 0.5);
                    BackgroundColor3 = DotColor;
                    BorderSizePixel = 0;
                    Size = UDim2.fromOffset(6, 6);
                    ZIndex = 8;
                    Parent = ParentFrame;
                })
                Library:AddToRegistry(Dot, { BackgroundColor3 = function() return DotColor end })
                return Dot, 6
            end
            return nil, 0
        end

        local function CreateArrow(Option, ParentFrame, Direction)
            local Up = Direction == 'Up'
            local Arrow = Library:Create('Frame', {
                Name = Up and 'MoveUp' or 'MoveDown';
                AnchorPoint = Vector2.new(0, 0.5);
                BackgroundColor3 = Library.BackgroundColor;
                BorderSizePixel = 0;
                Position = Up and UDim2.new(1, -(RightPad + ArrowSize * 2 + ArrowGap), 0.5, 0) or UDim2.new(1, -(RightPad + ArrowSize), 0.5, 0);
                Size = UDim2.fromOffset(ArrowSize, ArrowSize);
                ZIndex = 8;
                Active = true;
                Parent = ParentFrame;
            })
            Library:AddToRegistry(Arrow, { BackgroundColor3 = 'BackgroundColor' })
            Library:SetCorner(Arrow, 3)
            local Icon = Library:CreateIcon(Up and 'arrow-up' or 'arrow-down', {
                Name = 'ArrowIcon';
                AnchorPoint = Vector2.new(0.5, 0.5);
                Position = UDim2.fromScale(0.5, 0.5);
                Size = UDim2.fromOffset(10, 10);
                TextSize = 10;
                ZIndex = 9;
                Parent = Arrow;
            }, Up and '↑' or '↓')
            Library:OnHighlight(Arrow, Arrow,
                { BackgroundColor3 = 'AccentColor' },
                { BackgroundColor3 = 'BackgroundColor' },
                Reorderable
            )
            local Field = Up and 'ArrowUp' or 'ArrowDown'
            Option[Field] = Arrow
            Option[Field .. 'Icon'] = Icon
            Library:ConnectTap(Arrow, function()
                if Reorderable.Enabled == false or not Arrow.Active then
                    return
                end
                if Library:MouseIsOverOpenedFrame() then
                    return
                end
                if Up then
                    Reorderable:MoveUp(Option.Value)
                else
                    Reorderable:MoveDown(Option.Value)
                end
            end)
            Library:AddFocusable(Arrow, {
                Activate = function()
                    if Reorderable.Enabled == false or not Arrow.Active then
                        return
                    end
                    if Up then
                        Reorderable:MoveUp(Option.Value)
                    else
                        Reorderable:MoveDown(Option.Value)
                    end
                end;
            })
            return Arrow
        end

        local function CreateRow(Option, Section)
            local Row = Library:Create('Frame', {
                Name = 'Option';
                BackgroundColor3 = Color3.new(0, 0, 0);
                BorderColor3 = Color3.new(0, 0, 0);
                Position = UDim2.fromOffset(0, 0);
                Size = UDim2.new(1, -6, 0, RowHeight);
                ZIndex = 6;
                Parent = Body;
            })
            Library:AddToRegistry(Row, { BorderColor3 = 'Black' })
            local Inner = Library:Create('Frame', {
                Name = 'Inner';
                BackgroundColor3 = Library.MainColor;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 1, 0);
                ZIndex = 7;
                Parent = Row;
            })
            Library:AddToRegistry(Inner, {
                BackgroundColor3 = 'MainColor';
                BorderColor3 = 'OutlineColor';
            })
            Library:OnHighlight(Row, Row,
                { BorderColor3 = 'AccentColor' },
                { BorderColor3 = 'Black' },
                Reorderable
            )
            Option.Row = Row
            Option.RowInner = Inner
            local Left = 5
            if type(Option.Icon) == 'string' and Option.Icon ~= '' then
                local Icon = Library:CreateIcon(Option.Icon, {
                    Name = 'OptionIcon';
                    AnchorPoint = Vector2.new(0, 0.5);
                    Position = UDim2.new(0, 4, 0.5, 0);
                    Size = UDim2.fromOffset(12, 12);
                    TextSize = 12;
                    ZIndex = 9;
                    Parent = Inner;
                }, Option.IconFallback or '•')
                if typeof(Option.IconColor) == 'Color3' then
                    Library:SetRegistryColor(Icon, 'TextColor3', Option.IconColor)
                end
                Option.IconObject = Icon
                Left = 19
            end
            CreateArrow(Option, Inner, 'Up')
            CreateArrow(Option, Inner, 'Down')
            local IndicatorObject, IndicatorWidth = CreateIndicator(Option, Inner)
            if IndicatorObject then
                IndicatorObject.Position = UDim2.new(1, -(ArrowReserve + 2 + IndicatorWidth), 0.5, 0)
            end
            local Label = Library:CreateLabel({
                Name = 'OptionLabel';
                Position = UDim2.fromOffset(Left, 0);
                Size = UDim2.new(1, -(Left + ArrowReserve + 4 + (IndicatorWidth > 0 and (IndicatorWidth + 2) or 0)), 1, 0);
                TextSize = Library.FontSize;
                Text = Option.Label;
                TextXAlignment = Enum.TextXAlignment.Left;
                TextTruncate = Enum.TextTruncate.AtEnd;
                ZIndex = 8;
                Parent = Inner;
            })
            Option.LabelObject = Label
            Option.IndicatorObject = IndicatorObject
            if type(Option.Tooltip) == 'string' then
                Library:AddToolTip(Option.Tooltip, Row)
            end
        end

        local function CreateSectionHeader(Section)
            local Header = Library:Create('Frame', {
                Name = 'SectionHeader';
                BackgroundTransparency = 1;
                Position = UDim2.fromOffset(0, 0);
                Size = UDim2.new(1, -6, 0, SectionHeight);
                ZIndex = 6;
                Parent = Body;
            })
            local Label = Library:CreateLabel({
                Name = 'SectionLabel';
                Position = UDim2.fromOffset(5, 0);
                Size = UDim2.new(1, -10, 1, 0);
                TextSize = math.max(Library.FontSize - 2, 8);
                Text = '• ' .. tostring(Section.Name);
                TextColor3 = Library.AccentColor;
                TextXAlignment = Enum.TextXAlignment.Left;
                TextTruncate = Enum.TextTruncate.AtEnd;
                ZIndex = 7;
                Parent = Header;
            })
            Library:AddToRegistry(Label, { TextColor3 = 'AccentColor' })
            Section.HeaderFrame = Header
            Section.HeaderLabel = Label
        end

        local function DestroyFrameTree(Frame)
            if not Frame then
                return
            end
            for _, Descendant in next, Frame:GetDescendants() do
                Library:RemoveFocusable(Descendant)
                Library:RemoveFromRegistry(Descendant)
            end
            Library:RemoveFocusable(Frame)
            Library:RemoveFromRegistry(Frame)
            pcall(function() Frame:Destroy() end)
        end

        local function ClearFrames()
            for _, Section in next, Reorderable.Sections do
                for _, Option in next, Section.Options do
                    DestroyFrameTree(Option.Row)
                    Option.Row = nil
                    Option.RowInner = nil
                    Option.IconObject = nil
                    Option.LabelObject = nil
                    Option.IndicatorObject = nil
                    Option.ArrowUp = nil
                    Option.ArrowDown = nil
                    Option.ArrowUpIcon = nil
                    Option.ArrowDownIcon = nil
                end
                DestroyFrameTree(Section.HeaderFrame)
                Section.HeaderFrame = nil
                Section.HeaderLabel = nil
            end
        end

        local function CreateFrames()
            for _, Section in next, Reorderable.Sections do
                if Section.Name ~= nil and #Section.Options > 0 then
                    CreateSectionHeader(Section)
                end
                for _, Option in next, Section.Options do
                    CreateRow(Option, Section)
                end
            end
        end

        local function ApplyLayout(Animate)
            local Entries = {}
            local Y = 0
            for _, Section in next, Reorderable.Sections do
                if #Section.Options > 0 then
                    if Section.Name ~= nil and Section.HeaderFrame then
                        if #Entries > 0 then
                            Y = Y + SectionGap
                        end
                        table.insert(Entries, { Type = 'Section'; Section = Section; Frame = Section.HeaderFrame; Y = Y })
                        Y = Y + SectionHeight
                    end
                    for _, Option in next, Section.Options do
                        table.insert(Entries, { Type = 'Option'; Option = Option; Section = Section; Frame = Option.Row; Y = Y })
                        Y = Y + RowHeight + RowGap
                    end
                end
            end
            TotalContentHeight = math.max(Y - RowGap, 0)
            local Animated = Animate and Library:AnimationsEnabled(Reorderable)
            local Duration = Library:GetAnimationDuration(0.16, Reorderable)
            local Style = Library:GetAnimationStyle(Reorderable)
            for _, Entry in next, Entries do
                local Frame = Entry.Frame
                if Frame then
                    local Target = UDim2.fromOffset(0, Entry.Y)
                    if Animated then
                        Library:Tween(Frame, Duration, { Position = Target }, Style, Enum.EasingDirection.Out)
                    else
                        Frame.Position = Target
                    end
                end
            end
            for _, Section in next, Reorderable.Sections do
                local Count = #Section.Options
                for Position, Option in next, Section.Options do
                    local CanUp = Position > 1
                    local CanDown = Position < Count
                    if Option.ArrowUp then
                        Option.ArrowUp.Active = CanUp
                        Option.ArrowUpIcon.TextTransparency = CanUp and 0 or 0.65
                    end
                    if Option.ArrowDown then
                        Option.ArrowDown.Active = CanDown
                        Option.ArrowDownIcon.TextTransparency = CanDown and 0 or 0.65
                    end
                end
            end
            Body.CanvasSize = UDim2.new(0, 0, 0, TotalContentHeight)
            if Reorderable.Expanded then
                local Target = math.min(TotalContentHeight, MaxBodyHeight)
                Body.Visible = Target > 0
                if Body.Size.Y.Offset ~= Target then
                    if Animated then
                        Library:Tween(Body, Duration, { Size = UDim2.new(Body.Size.X.Scale, Body.Size.X.Offset, 0, Target) }, Style, Enum.EasingDirection.Out)
                    else
                        Body.Size = UDim2.new(Body.Size.X.Scale, Body.Size.X.Offset, 0, Target)
                    end
                end
            end
            UpdateRootSize()
        end

        local ExpandToken = nil
        local function ApplyExpanded(Expanded, Instant)
            Expanded = Expanded == true
            Reorderable.Expanded = Expanded
            local Token = {}
            ExpandToken = Token
            local Animated = Library:AnimationsEnabled(Reorderable) and not Instant
            local Duration = Library:GetAnimationDuration(0.18, Reorderable)
            local Style = Library:GetAnimationStyle(Reorderable)
            local Target = math.min(TotalContentHeight, MaxBodyHeight)
            if Expanded and Target > 0 then
                Body.Visible = true
                if Animated then
                    Library:Tween(Body, Duration, { Size = UDim2.new(Body.Size.X.Scale, Body.Size.X.Offset, 0, Target) }, Style, Enum.EasingDirection.Out)
                    Library:Tween(Chevron, Duration, { Rotation = 180 }, Library:GetAnimationStyle(Reorderable, Enum.EasingStyle.Quad), Enum.EasingDirection.Out)
                    task.delay(Duration, function()
                        if ExpandToken == Token and Reorderable.Expanded then
                            UpdateRootSize()
                        end
                    end)
                else
                    Body.Size = UDim2.new(Body.Size.X.Scale, Body.Size.X.Offset, 0, Target)
                    Chevron.Rotation = 180
                end
            else
                if Animated and Body.Visible and Body.Size.Y.Offset > 0 then
                    Library:Tween(Body, Duration, { Size = UDim2.new(Body.Size.X.Scale, Body.Size.X.Offset, 0, 0) }, Style, Enum.EasingDirection.Out)
                    Library:Tween(Chevron, Duration, { Rotation = 0 }, Library:GetAnimationStyle(Reorderable, Enum.EasingStyle.Quad), Enum.EasingDirection.Out)
                    task.delay(Duration, function()
                        if ExpandToken == Token and not Reorderable.Expanded then
                            Body.Visible = false
                            UpdateRootSize()
                        end
                    end)
                else
                    Body.Size = UDim2.new(Body.Size.X.Scale, Body.Size.X.Offset, 0, 0)
                    Body.Visible = false
                    Chevron.Rotation = 0
                end
            end
            UpdateRootSize()
        end

        function Reorderable:GetOrder()
            local Order = {}
            for _, Section in next, self.Sections do
                for _, Option in next, Section.Options do
                    table.insert(Order, Option.Value)
                end
            end
            return Order
        end

        function Reorderable:GetOptions()
            local List = {}
            for _, Section in next, self.Sections do
                for _, Option in next, Section.Options do
                    table.insert(List, {
                        Value = Option.Value;
                        Label = Option.Label;
                        Icon = Option.Icon;
                        IconFallback = Option.IconFallback;
                        IconColor = Option.IconColor;
                        Indicator = Option.Indicator;
                        Badge = Option.Badge;
                        Tooltip = Option.Tooltip;
                        Section = Section.Name;
                    })
                end
            end
            return List
        end

        function Reorderable:GetSections()
            local List = {}
            for _, Section in next, self.Sections do
                local Values = {}
                for _, Option in next, Section.Options do
                    table.insert(Values, Option.Value)
                end
                table.insert(List, { Name = Section.Name; Values = Values; Options = Values })
            end
            return List
        end

        function Reorderable:GetValue()
            return self:GetOrder()
        end

        local function Commit()
            Reorderable.Value = Reorderable:GetOrder()
            Library:SafeCallback(Reorderable.Callback, Reorderable.Value, Reorderable)
            Library:SafeCallback(Reorderable.Changed, Reorderable.Value, Reorderable)
            Library:UpdateDependencyBoxes()
            Library:AttemptSave()
        end

        local function FindOption(Target)
            if type(Target) == 'table' and Target.Value ~= nil then
                Target = Target.Value
            end
            for _, Section in next, Reorderable.Sections do
                for Position, Option in next, Section.Options do
                    if Option.Value == Target then
                        return Option, Section, Position
                    end
                end
            end
            return nil, nil, nil
        end

        local function ReorderAt(Section, Position, Delta, Silent)
            local Target = Position + Delta
            if Target < 1 or Target > #Section.Options then
                return false
            end
            Section.Options[Position], Section.Options[Target] = Section.Options[Target], Section.Options[Position]
            ApplyLayout(true)
            Reorderable.Value = Reorderable:GetOrder()
            if not Silent then
                Commit()
            end
            return true
        end

        function Reorderable:MoveUp(Target, Silent)
            local Option, Section, Position = FindOption(Target)
            if not Option then
                return false
            end
            return ReorderAt(Section, Position, -1, Silent)
        end

        function Reorderable:MoveDown(Target, Silent)
            local Option, Section, Position = FindOption(Target)
            if not Option then
                return false
            end
            return ReorderAt(Section, Position, 1, Silent)
        end

        function Reorderable:Move(Target, Delta, Silent)
            Delta = tonumber(Delta)
            if not Delta or Delta == 0 then
                return false
            end
            local Step = Delta > 0 and 1 or -1
            local Moved = false
            for _ = 1, math.abs(Delta) do
                local Option, Section, Position = FindOption(Target)
                if not Option or not ReorderAt(Section, Position, Step, true) then
                    break
                end
                Moved = true
            end
            if Moved then
                Reorderable.Value = Reorderable:GetOrder()
                if not Silent then
                    Commit()
                end
            end
            return Moved
        end

        function Reorderable:SetOrder(Order, Silent, Instant)
            if type(Order) ~= 'table' then
                return self
            end
            local Rank = {}
            local NextRank = 0
            for _, Entry in next, Order do
                local Value = Entry
                if type(Entry) == 'table' and Entry.Value ~= nil then
                    Value = Entry.Value
                end
                if Rank[Value] == nil then
                    NextRank = NextRank + 1
                    Rank[Value] = NextRank
                end
            end
            local Changed = false
            for _, Section in next, self.Sections do
                local Indexed = {}
                for Index, Option in next, Section.Options do
                    Indexed[Index] = { Option = Option; Index = Index }
                end
                table.sort(Indexed, function(A, B)
                    local RA, RB = Rank[A.Option.Value], Rank[B.Option.Value]
                    if RA ~= nil and RB ~= nil then
                        if RA == RB then
                            return A.Index < B.Index
                        end
                        return RA < RB
                    elseif RA ~= nil then
                        return true
                    elseif RB ~= nil then
                        return false
                    end
                    return A.Index < B.Index
                end)
                local NewOrder = {}
                for Index, Entry in next, Indexed do
                    if Section.Options[Index] ~= Entry.Option then
                        Changed = true
                    end
                    NewOrder[Index] = Entry.Option
                end
                Section.Options = NewOrder
            end
            if Changed then
                ApplyLayout(not Instant)
            end
            self.Value = self:GetOrder()
            if Changed and not Silent then
                Commit()
            end
            return self
        end

        function Reorderable:SetValue(Value)
            return self:SetOrder(Value)
        end

        function Reorderable:SetOptions(NewOptions, NewSections)
            ClearFrames()
            self.Sections = ParseOptions(NewOptions, NewSections)
            CreateFrames()
            ApplyLayout(false)
            self.Value = self:GetOrder()
            return self
        end

        function Reorderable:SetSections(NewSections)
            return self:SetOptions({}, NewSections)
        end

        function Reorderable:OnReordered(Func)
            Reorderable.Changed = Func
            if type(Func) == 'function' then
                Func(Reorderable:GetOrder(), Reorderable)
            end
            return Reorderable
        end

        function Reorderable:OnChanged(Func)
            return Reorderable:OnReordered(Func)
        end

        function Reorderable:SetExpanded(Expanded, Instant)
            ApplyExpanded(Expanded, Instant)
            return self
        end

        function Reorderable:IsExpanded()
            return self.Expanded == true
        end

        function Reorderable:Expand(Instant)
            return self:SetExpanded(true, Instant)
        end

        function Reorderable:Collapse(Instant)
            return self:SetExpanded(false, Instant)
        end

        function Reorderable:ToggleExpanded(Instant)
            return self:SetExpanded(not self.Expanded, Instant)
        end

        function Reorderable:Toggle(Instant)
            return self:ToggleExpanded(Instant)
        end

        function Reorderable:Open(Instant)
            return self:Expand(Instant)
        end

        function Reorderable:Close(Instant)
            return self:Collapse(Instant)
        end

        function Reorderable:ApplySkinStyle()
            local Modern = Library:GetSkinOption('ComponentStyle', 'Default') == 'Modern'
            local Height = tonumber(Library:GetToken('ControlHeight')) or (Modern and 24 or 20)
            HeaderHeight = Height
            self.HeaderHeight = Height
            local WidthOffset = Modern and 0 or -4
            HeaderOuter.Size = UDim2.new(1, WidthOffset, 0, Height)
            HeaderLabel.Position = UDim2.fromOffset(6, 0)
            HeaderLabel.Size = UDim2.new(1, -30, 1, 0)
            if self.IconObject then
                HeaderLabel.Position = UDim2.fromOffset(19, 0)
                HeaderLabel.Size = UDim2.new(1, -45, 1, 0)
            end
            Chevron.Position = UDim2.new(1, -16, 0.5, 0)
            Body.Position = UDim2.fromOffset(0, Height + BodyGap)
            local Corner = Library.CornerRadius
            local Radius = Modern and tonumber(Library:GetSkinOption('ButtonCornerRadius', 5)) or nil
            if Radius then
                Corner = UDim.new(0, Radius)
            end
            Library:SetCorner(HeaderOuter, Corner)
            Library:SetCorner(HeaderInner, Corner)
            for _, Section in next, self.Sections do
                for _, Option in next, Section.Options do
                    if Option.Row then
                        Library:SetCorner(Option.Row, Corner)
                        Library:SetCorner(Option.RowInner, Corner)
                    end
                    if Option.ArrowUp then
                        Library:SetCorner(Option.ArrowUp, 4)
                    end
                    if Option.ArrowDown then
                        Library:SetCorner(Option.ArrowDown, 4)
                    end
                end
            end
            local TargetHeight = self.Expanded and math.min(TotalContentHeight, MaxBodyHeight) or Body.Size.Y.Offset
            Body.Size = UDim2.new(1, WidthOffset, 0, TargetHeight)
            if self.Expanded then
                Body.Visible = TotalContentHeight > 0
            end
            UpdateRootSize()
            return self
        end

        Reorderable.Sections = ParseOptions(Info.Options or Info.Values, Info.Sections)
        CreateFrames()
        ApplyLayout(false)
        local InitialOrder = Info.Order or Info.Default
        if type(InitialOrder) == 'table' then
            Reorderable:SetOrder(InitialOrder, true, true)
        end
        ApplyExpanded(Info.Expanded == true or Info.DefaultExpanded == true or Info.Open == true, true)

        Library:OnHighlight(HeaderOuter, HeaderOuter,
            { BorderColor3 = 'AccentColor' },
            { BorderColor3 = 'Black' },
            Reorderable
        )
        if type(Info.Tooltip) == 'string' then
            Library:AddToolTip(Info.Tooltip, HeaderOuter)
        end
        Library:ConnectTap(HeaderOuter, function()
            if Reorderable.Enabled == false then
                return
            end
            if Library:MouseIsOverOpenedFrame() then
                return
            end
            Reorderable:ToggleExpanded()
        end)
        Library:AddFocusable(HeaderOuter, {
            Activate = function()
                if Reorderable.Enabled == false then
                    return
                end
                Reorderable:ToggleExpanded()
            end;
        })

        Library:AddComponentAPI(Reorderable, {
            Frame = Root;
            Label = HeaderLabel;
            Groupbox = Groupbox;
            ColorTarget = HeaderInner;
            Info = Info;
            Text = HeaderTitle;
            IconParent = function()
                return HeaderInner
            end;
            IconSize = 12;
            OnIcon = function(Self, Icon)
                if Icon then
                    Icon.AnchorPoint = Vector2.new(0, 0.5)
                    Icon.Position = UDim2.new(0, 5, 0.5, 0)
                    Icon.Size = UDim2.fromOffset(Self.IconSize or 12, Self.IconSize or 12)
                    Icon.ZIndex = 9
                    HeaderLabel.Position = UDim2.fromOffset(19, 0)
                    HeaderLabel.Size = UDim2.new(1, -45, 1, 0)
                else
                    HeaderLabel.Position = UDim2.fromOffset(6, 0)
                    HeaderLabel.Size = UDim2.new(1, -30, 1, 0)
                end
            end;
            OnDestroy = function(Self)
                for _, Section in next, Self.Sections do
                    for _, Option in next, Section.Options do
                        if Option.ArrowUp then
                            Library:RemoveFocusable(Option.ArrowUp)
                        end
                        if Option.ArrowDown then
                            Library:RemoveFocusable(Option.ArrowDown)
                        end
                    end
                end
                Library:RemoveFocusable(HeaderOuter)
            end;
        })

        Groupbox:AddBlank(Info.BlankSize or 5)
        Groupbox:Resize()

        Options[Idx] = Reorderable
        return Reorderable
    end

    function Funcs:AddSpacer(Size)
        return self:AddBlank(tonumber(Size) or 6)
    end

    BaseGroupbox.__index = Funcs;
    BaseGroupbox.__namecall = function(Table, Key, ...)
        return Funcs[Key](...);
    end;
end;

local function GetPanelInset(Gui)
    local Origin, BottomInset = Vector2.zero, Vector2.zero
    if Gui and Gui:IsA('ScreenGui') and not Gui.IgnoreGuiInset then
        local Success, TopLeft, BottomRight = pcall(function()
            return game:GetService('GuiService'):GetGuiInset()
        end)
        if Success and typeof(TopLeft) == 'Vector2' then
            Origin = TopLeft
            if typeof(BottomRight) == 'Vector2' then
                BottomInset = BottomRight
            end
        end
    end
    return Origin, BottomInset
end

local function GetPanelBounds(Gui, Margin)
    local Origin, BottomInset = GetPanelInset(Gui)
    local Camera = workspace.CurrentCamera
    local Viewport = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
    local Pad = tonumber(Margin) or 6
    return Vector2.new(Origin.X + Pad, Origin.Y + Pad),
        Vector2.new(Viewport.X - BottomInset.X - Pad, Viewport.Y - BottomInset.Y - Pad)
end

function Library:CreatePanelGui(Name)
    local Gui = Instance.new('ScreenGui')
    Gui.Name = 'LinoriaPanel' .. tostring(Name or '')
    Library.NextPanelOrder = (Library.NextPanelOrder or 10) + 1
    Gui.DisplayOrder = Library.NextPanelOrder
    Gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    ProtectGui(Gui)
    Gui.Parent = CoreGui
    table.insert(Library.PanelGuis, Gui)
    return Gui
end

function Library:RaisePanelGui(Gui)
    if not Gui or not Gui.Parent then
        return
    end
    Library.NextPanelOrder = (Library.NextPanelOrder or 10) + 1
    Gui.DisplayOrder = Library.NextPanelOrder
end

local function AttachPanelDrag(Panel, DragArea)
    local Drag = nil
    DragArea.Active = true

    local function IsOverControl(Point)
        for _, Control in next, Panel.Controls or {} do
            if Control and Control.Parent then
                local Pos, Size = Control.AbsolutePosition, Control.AbsoluteSize
                if Point.X >= Pos.X and Point.X <= Pos.X + Size.X and Point.Y >= Pos.Y and Point.Y <= Pos.Y + Size.Y then
                    return true
                end
            end
        end
        return false
    end

    DragArea.InputBegan:Connect(function(Input)
        if Panel.Destroyed or not Library:IsTapInput(Input) then
            return
        end
        if Panel.Locked or not Panel.Draggable then
            return
        end
        if IsOverControl(Input.Position) then
            return
        end

        local Targets = Panel.GetDragTargets and Panel:GetDragTargets() or { Panel }
        local DragData = { Input = Input; StartPointer = Input.Position; Moved = false; Targets = {} }
        for _, Target in next, Targets do
            if Target and Target.Outer then
                table.insert(DragData.Targets, { Panel = Target; StartPosition = Target.Outer.Position })
            end
        end
        Drag = DragData
        Panel:Raise()
        if Panel.DragBegan then
            Panel:DragBegan(DragData)
        end

        local ChangedConn = Library:TrackedConnect(InputService.InputChanged, function(Change)
            if Drag ~= DragData then
                return
            end
            if Change.UserInputType ~= Enum.UserInputType.MouseMovement and Change ~= Input and Change.UserInputType ~= Enum.UserInputType.Touch then
                return
            end
            local Delta = Change.Position - DragData.StartPointer
            if Delta.Magnitude > 2 then
                DragData.Moved = true
            end
            if not DragData.Moved then
                return
            end
            if Panel.DragMove then
                Panel:DragMove(Delta, DragData)
            else
                for _, Entry in next, DragData.Targets do
                    local Start = Entry.StartPosition
                    Entry.Panel.Outer.Position = UDim2.new(Start.X.Scale, Start.X.Offset + Delta.X, Start.Y.Scale, Start.Y.Offset + Delta.Y)
                end
                Panel:Place()
            end
        end)

        local EndedConn
        EndedConn = Library:TrackedConnect(InputService.InputEnded, function(EndInput)
            if Drag ~= DragData then
                return
            end
            if EndInput ~= Input and EndInput.UserInputType ~= Input.UserInputType then
                return
            end
            Drag = nil
            ChangedConn:Disconnect()
            EndedConn:Disconnect()
            if Panel.DragEnded then
                Panel:DragEnded(DragData.Moved, DragData)
            elseif DragData.Moved then
                Panel:Place()
                Library:SafeCallback(Panel.Moved, Panel)
            end
        end)
    end)
end

local function CreatePanelWindow(Config, Kind)
    Config = Config or {}
    local Panel = {
        Type = Kind or 'Panel';
        Title = type(Config.Title) == 'string' and Config.Title or 'Window';
        Destroyed = false;
        Collapsed = false;
        Locked = Config.Locked == true;
        Draggable = Config.Draggable ~= false;
        Connectable = Config.Connectable ~= false;
        ShowHeader = Config.ShowHeader ~= false;
        Closable = Config.Closable ~= false;
        Collapsible = Config.Collapsible ~= false;
        Width = math.max(tonumber(Config.Width) or 210, 80);
        Controls = {};
        ContentHeight = 0;
        Transparency = 0;
        Visible = Config.Visible ~= false;
    }

    local Gui = Config.Gui or Library:CreatePanelGui(Kind or 'Panel')
    Panel.Gui = Gui

    local AccentEnabled = Config.Accent
    if AccentEnabled == nil then
        AccentEnabled = Library.PanelAccent == true
    end
    local AccentThickness = AccentEnabled and 2 or 0
    local TitleHeight = math.max(tonumber(Config.TitleHeight) or 20, 14)
    local HeaderHeight = AccentThickness + TitleHeight
    Panel.AccentThickness = AccentThickness
    Panel.TitleHeight = TitleHeight
    Panel.HeaderHeight = HeaderHeight

    local Outer = Library:Create('Frame', {
        Name = tostring(Kind or 'Panel') .. '_Outer';
        Active = true;
        BackgroundColor3 = Library.Black;
        BorderSizePixel = 0;
        Position = typeof(Config.Position) == 'UDim2' and Config.Position or UDim2.fromOffset(220, 120);
        Size = UDim2.fromOffset(Panel.Width, HeaderHeight + 24);
        Visible = Config.Visible ~= false;
        ZIndex = 1;
        Parent = Gui;
    })
    Library:AddToRegistry(Outer, { BackgroundColor3 = 'Black' })

    local Inner = Library:Create('Frame', {
        Name = 'Inner';
        BackgroundColor3 = Library.MainColor;
        BorderColor3 = Library.OutlineColor;
        BorderMode = Enum.BorderMode.Inset;
        Position = UDim2.new(0, 1, 0, 1);
        Size = UDim2.new(1, -2, 1, -2);
        ZIndex = 2;
        Parent = Outer;
    })
    Library:AddToRegistry(Inner, {
        BackgroundColor3 = 'MainColor';
        BorderColor3 = 'OutlineColor';
    })
    Library:MarkOutlinePair(Outer, Inner)

    local AccentBar = nil
    if Config.Accent ~= false then
        AccentBar = Library:Create('Frame', {
            Name = 'Accent';
            BackgroundColor3 = Library.AccentColor;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 0, AccentThickness);
            Visible = AccentThickness > 0;
            ZIndex = 3;
            Parent = Inner;
        })
        Library:AddToRegistry(AccentBar, { BackgroundColor3 = 'AccentColor' })
    end

    local TitleBar = Library:Create('Frame', {
        Name = 'TitleBar';
        Active = true;
        BackgroundColor3 = Library.BackgroundColor;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(0, AccentThickness);
        Size = UDim2.new(1, 0, 0, TitleHeight);
        ZIndex = 3;
        Parent = Inner;
    })
    Library:AddToRegistry(TitleBar, { BackgroundColor3 = 'BackgroundColor' })

    local RightSpace = 4 + (Panel.Collapsible and 18 or 0) + (Panel.Closable and 18 or 0)
    local TitleLeft = 5

    local TitleLabel = Library:CreateLabel({
        Name = 'Title';
        Position = UDim2.fromOffset(TitleLeft, 0);
        Size = UDim2.new(1, -(TitleLeft + RightSpace), 1, 0);
        TextSize = Library.FontSize;
        Text = Panel.Title;
        TextXAlignment = Enum.TextXAlignment.Left;
        ZIndex = 4;
        Parent = TitleBar;
    })

    local IconObject = nil
    local IconFallback = Config.IconFallback
    local function ApplyPanelIcon(Name, Fallback)
        Panel.IconName = Name
        if not Name then
            return
        end
        if not IconObject then
            IconObject = Library:CreateIcon(Name, {
                Name = 'Icon';
                Active = false;
                Position = UDim2.fromOffset(4, math.floor((TitleHeight - 12) / 2));
                Size = UDim2.fromOffset(12, 12);
                ZIndex = 4;
                Parent = TitleBar;
            }, Fallback or IconFallback or '•')
            Library:AddToRegistry(IconObject, { TextColor3 = 'FontColor' })
            IconObject.TextColor3 = Library.FontColor
            if typeof(Panel.IconColor) == 'Color3' then
                Library:SetRegistryColor(IconObject, 'TextColor3', Panel.IconColor)
            end
            TitleLeft = 18
            TitleLabel.Position = UDim2.fromOffset(TitleLeft, 0)
            TitleLabel.Size = UDim2.new(1, -(TitleLeft + RightSpace), 1, 0)
            Panel.Icon = IconObject
            Panel.IconObject = IconObject
        else
            Library:SetIcon(IconObject, Name, Fallback or IconFallback)
            Panel.IconObject = IconObject
        end
    end

    if typeof(Config.IconColor) == 'Color3' then
        Panel.IconColor = Config.IconColor
    end
    if Config.Icon then
        ApplyPanelIcon(Config.Icon, Config.IconFallback)
    end

    local Container = Library:Create('Frame', {
        Name = 'Container';
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(4, HeaderHeight + 3);
        Size = UDim2.new(1, -8, 0, 0);
        ZIndex = 2;
        Parent = Inner;
    })
    local Layout = Library:Create('UIListLayout', {
        FillDirection = Enum.FillDirection.Vertical;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Padding = UDim.new(0, 2);
        Parent = Container;
    })

    local CollapseButton = nil
    if Panel.Collapsible then
        CollapseButton = Library:CreateLabel({
            Name = 'Collapse';
            Active = true;
            AnchorPoint = Vector2.new(1, 0);
            Position = UDim2.new(1, -(Panel.Closable and 18 or 0) - 2, 0, 0);
            Size = UDim2.fromOffset(16, TitleHeight);
            TextSize = Library.FontSize;
            Text = '-';
            ZIndex = 5;
            Parent = TitleBar;
        })
        table.insert(Panel.Controls, CollapseButton)
        Panel.CollapseButton = CollapseButton
    end

    local CloseButton = nil
    if Panel.Closable then
        CloseButton = Library:CreateLabel({
            Name = 'Close';
            Active = true;
            AnchorPoint = Vector2.new(1, 0);
            Position = UDim2.new(1, -2, 0, 0);
            Size = UDim2.fromOffset(16, TitleHeight);
            TextSize = Library.FontSize;
            Text = 'X';
            TextColor3 = Library.AccentColor;
            ZIndex = 5;
            Parent = TitleBar;
        })
        Library:RemoveFromRegistry(CloseButton)
        Library:AddToRegistry(CloseButton, { TextColor3 = 'AccentColor' })
        table.insert(Panel.Controls, CloseButton)
        Panel.CloseButton = CloseButton
    end

    Panel.Outer = Outer
    Panel.Inner = Inner
    Panel.TitleBar = TitleBar
    Panel.TitleLabel = TitleLabel
    Panel.AccentBar = AccentBar
    Panel.Container = Container
    Panel.Layout = Layout

    function Panel:Place()
        if self.Destroyed or not Outer.Parent then
            return self
        end
        local Min, Max = GetPanelBounds(Outer.Parent, self.Margin or 6)
        local Pos, Size = Outer.AbsolutePosition, Outer.AbsoluteSize
        local DeltaX, DeltaY = 0, 0
        if Pos.X + Size.X > Max.X then
            DeltaX = Max.X - (Pos.X + Size.X)
        end
        if Pos.X + DeltaX < Min.X then
            DeltaX = Min.X - Pos.X
        end
        if Pos.Y + Size.Y > Max.Y then
            DeltaY = Max.Y - (Pos.Y + Size.Y)
        end
        if Pos.Y + DeltaY < Min.Y then
            DeltaY = Min.Y - Pos.Y
        end
        if DeltaX ~= 0 or DeltaY ~= 0 then
            local Current = Outer.Position
            Outer.Position = UDim2.new(Current.X.Scale, Current.X.Offset + DeltaX, Current.Y.Scale, Current.Y.Offset + DeltaY)
        end
        return self
    end

    function Panel:Resize()
        if self.Destroyed then
            return self
        end

        if not self.Collapsed then
            self.ContentHeight = math.max(Layout.AbsoluteContentSize.Y, 0)
        end

        local ContentHeight = self.ContentHeight or 0
        local TotalHeight

        if self.Collapsed then
            Container.Visible = false
            TotalHeight = HeaderHeight + 2
        else
            Container.Visible = true
            Container.Position = UDim2.fromOffset(4, HeaderHeight + 3)
            Container.Size = UDim2.new(1, -8, 0, ContentHeight)
            TotalHeight = HeaderHeight + ContentHeight + 9
        end

        Outer.Size = UDim2.fromOffset(self.Width, math.max(TotalHeight, 12))
        self:Place()
        return self
    end

    function Panel:SetTitle(Title)
        self.Title = tostring(Title)
        TitleLabel.Text = self.Title
        return self
    end

    function Panel:SetAccent(Enabled)
        if not AccentBar then
            return self
        end
        local Show = Enabled ~= false
        AccentThickness = Show and 2 or 0
        HeaderHeight = AccentThickness + TitleHeight
        self.AccentThickness = AccentThickness
        self.HeaderHeight = HeaderHeight
        AccentBar.Visible = Show
        AccentBar.Size = UDim2.new(1, 0, 0, AccentThickness)
        TitleBar.Position = UDim2.fromOffset(0, AccentThickness)
        self:Resize()
        return self
    end

    function Panel:GetTitle()
        return self.Title
    end

    function Panel:SetIcon(Name, Fallback)
        ApplyPanelIcon(Name, Fallback)
        return self
    end

    function Panel:GetIcon()
        return self.IconName
    end

    function Panel:RemoveIcon()
        if IconObject then
            Library:RemoveIcon(IconObject)
            IconObject = nil
        end
        Panel.Icon = nil
        Panel.IconObject = nil
        Panel.IconName = nil
        TitleLeft = 5
        TitleLabel.Position = UDim2.fromOffset(TitleLeft, 0)
        TitleLabel.Size = UDim2.new(1, -(TitleLeft + RightSpace), 1, 0)
        return self
    end

    function Panel:SetIconColor(Color)
        if typeof(Color) ~= 'Color3' then
            return self
        end
        self.IconColor = Color
        if IconObject then
            Library:SetRegistryColor(IconObject, 'TextColor3', Color)
        end
        return self
    end

    function Panel:SetPosition(X, Y)
        if typeof(X) == 'UDim2' then
            Outer.Position = X
        else
            local NewX, NewY = tonumber(X), tonumber(Y)
            if not NewX or not NewY then
                return self
            end
            Outer.Position = UDim2.fromOffset(NewX, NewY)
        end
        self:Place()
        return self
    end

    function Panel:GetPosition()
        return Outer.Position.X.Offset, Outer.Position.Y.Offset
    end

    function Panel:SetSize(Size)
        local NewWidth = nil
        if typeof(Size) == 'UDim2' then
            NewWidth = Size.X.Offset
        elseif type(Size) == 'table' and tonumber(Size.Width) then
            NewWidth = tonumber(Size.Width)
        else
            NewWidth = tonumber(Size)
        end
        if not NewWidth then
            return self
        end
        self.Width = math.max(NewWidth, 80)
        self:Resize()
        return self
    end

    function Panel:GetSize()
        return Outer.Size
    end

    function Panel:SetCornerRadius(Radius)
        self.CornerRadius = Radius
        for _, Frame in next, { Outer, Inner, TitleBar } do
            Library:SetCorner(Frame, Radius)
        end
        return self
    end

    function Panel:GetCornerRadius()
        return self.CornerRadius
    end

    function Panel:Raise()
        Library:RaisePanelGui(Gui)
        return self
    end

    function Panel:BringToFront()
        return self:Raise()
    end

    function Panel:Focus()
        return self:Raise()
    end

    function Panel:Show()
        if self.Destroyed or not Outer.Parent then
            return self
        end
        Outer.Visible = true
        self.Visible = true
        self:Resize()
        self:Raise()
        return self
    end

    function Panel:Hide()
        if self.Destroyed then
            return self
        end
        Outer.Visible = false
        self.Visible = false
        if self.UpdateLines then
            self:UpdateLines()
        end
        return self
    end

    function Panel:Toggle()
        if Outer.Visible then
            return self:Hide()
        end
        return self:Show()
    end

    function Panel:SetVisible(Bool)
        if Bool == false then
            return self:Hide()
        end
        return self:Show()
    end

    function Panel:Close()
        self:Hide()
        Library:SafeCallback(self.OnClose, self)
        return self
    end

    function Panel:SetCollapsed(Bool)
        local Collapsed = Bool == true
        if self.Collapsed == Collapsed then
            return self
        end
        self.Collapsed = Collapsed
        if CollapseButton then
            CollapseButton.Text = Collapsed and '+' or '-'
        end
        Container.Visible = not Collapsed
        self:Resize()
        if not Collapsed then
            task.defer(function()
                if not self.Destroyed then
                    self:Resize()
                    if self.UpdateLines then
                        self:UpdateLines()
                    end
                end
            end)
        end
        Library:SafeCallback(self.OnCollapse, Collapsed, self)
        return self
    end

    function Panel:Collapse()
        return self:SetCollapsed(true)
    end

    function Panel:Expand()
        return self:SetCollapsed(false)
    end

    function Panel:ToggleCollapse()
        return self:SetCollapsed(not self.Collapsed)
    end

    function Panel:SetDraggable(Bool)
        self.Draggable = Bool ~= false
        return self
    end

    function Panel:SetLocked(Bool)
        self.Locked = Bool == true
        return self
    end

    function Panel:Lock()
        return self:SetLocked(true)
    end

    function Panel:Unlock()
        return self:SetLocked(false)
    end

    function Panel:SetTransparency(Value)
        local T = math.clamp(tonumber(Value) or 0, 0, 1)
        self.Transparency = T
        Inner.BackgroundTransparency = T
        TitleBar.BackgroundTransparency = T
        Outer.BackgroundTransparency = T
        return self
    end

    function Panel:GetTransparency()
        return self.Transparency
    end

    if CollapseButton then
        Library:ConnectTap(CollapseButton, function()
            Panel:ToggleCollapse()
        end)
        Library:AddFocusable(CollapseButton, {
            Activate = function()
                Panel:ToggleCollapse()
            end
        })
    end

    if CloseButton then
        Library:ConnectTap(CloseButton, function()
            Panel:Close()
        end)
        Library:AddFocusable(CloseButton, {
            Activate = function()
                Panel:Close()
            end
        })
    end

    function Panel:Destroy()
        if self.Destroyed then
            return
        end
        self.Destroyed = true
        if Library.Sections then
            Library.Sections[self] = nil
        end
        if self.Lines then
            for _, Line in next, self.Lines do
                pcall(function() Line:Destroy() end)
            end
            self.Lines = {}
        end
        for _, Descendant in next, Outer:GetDescendants() do
            if Library.RegistryMap[Descendant] then
                Library:RemoveFromRegistry(Descendant)
            end
        end
        if Library.RegistryMap[Outer] then
            Library:RemoveFromRegistry(Outer)
        end
        for Index = #Library.PanelGuis, 1, -1 do
            if Library.PanelGuis[Index] == Gui then
                table.remove(Library.PanelGuis, Index)
            end
        end
        Outer:Destroy()
        if Gui and Gui.Parent and Gui ~= Library.ConnectGui and Gui ~= Library.PopupGui and Gui ~= Library.ScreenGui and Gui ~= Library.MobileGui then
            Gui:Destroy()
        end
    end

    Panel.OnClose = Config.OnClose
    Panel.OnCollapse = Config.OnCollapse
    Panel.Moved = Config.OnMove
    Panel.Margin = tonumber(Config.Margin) or 6

    AttachPanelDrag(Panel, TitleBar)

    Layout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
        if not Panel.Destroyed then
            Panel:Resize()
        end
    end)

    local Camera = workspace.CurrentCamera
    if Camera and type(Camera.GetPropertyChangedSignal) == 'function' then
        Library:TrackedConnect(Camera:GetPropertyChangedSignal('ViewportSize'), function()
            if not Panel.Destroyed and Outer.Parent and Outer.Visible then
                Panel:Place()
            end
        end)
    end

    setmetatable(Panel, BaseGroupbox)
    return Panel
end

function Library:CreateFloatingWindow(Config)
    Config = Config or {}
    local Panel = CreatePanelWindow(Config, 'FloatingWindow')
    Panel.Width = math.max(tonumber(Config.Width) or 240, 100)
    Panel:Resize()
    if type(Config.Builder) == 'function' then
        Library:SafeCallback(Config.Builder, Panel)
    end
    return Panel
end

function Library:CreateMiniWindow(Config)
    Config = Config or {}
    local MiniConfig = {}
    for Key, Value in next, Config do
        MiniConfig[Key] = Value
    end
    if MiniConfig.Width == nil then
        local Size = MiniConfig.Size
        if typeof(Size) == 'UDim2' and Size.X.Offset > 0 then
            MiniConfig.Width = Size.X.Offset
        else
            MiniConfig.Width = 210
        end
    end
    if MiniConfig.Position == nil then
        MiniConfig.Position = UDim2.fromOffset(220, 120)
    end
    if MiniConfig.Closable == nil then MiniConfig.Closable = true end
    if MiniConfig.Collapsible == nil then MiniConfig.Collapsible = true end
    if MiniConfig.Draggable == nil then MiniConfig.Draggable = true end

    local Mini = CreatePanelWindow(MiniConfig, 'MiniWindow')
    Mini:AddBlank(2)
    Mini:Resize()
    Mini:Place()

    if type(Config.Builder) == 'function' then
        Library:SafeCallback(Config.Builder, Mini)
    end

    return Mini
end

function Library:CreatePopup(Config)
    Config = Config or {}
    local Popup = { Type = 'Popup'; Title = Config.Title or 'Options'; Anchor = nil }
    local Width = Config.Width or 200
    Popup.Width = Width
    Popup.Height = Config.Height
    Popup.Moved = false

    local Outer = Library:Create('Frame', {
        Active = true;
        BackgroundColor3 = Color3.new(0, 0, 0);
        BackgroundTransparency = 0;
        BorderSizePixel = 0;
        Size = UDim2.fromOffset(Width, 24);
        Visible = false;
        ZIndex = 1;
        Parent = Library.PopupGui or ScreenGui;
    })
    local Inner = Library:Create('Frame', {
        BackgroundColor3 = Library.MainColor;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 1, 0, 1);
        Size = UDim2.new(1, -2, 1, -2);
        ZIndex = 2;
        Parent = Outer;
    })
    Library:AddToRegistry(Inner, { BackgroundColor3 = 'MainColor' })

    local AccentBar = Library:Create('Frame', {
        BackgroundColor3 = Library.AccentColor;
        BorderSizePixel = 0;
        Size = UDim2.new(1, 0, 0, 2);
        ZIndex = 6;
        Parent = Inner;
    })
    Library:AddToRegistry(AccentBar, { BackgroundColor3 = 'AccentColor' })

    local TitleBar = Library:Create('Frame', {
        Active = true;
        BackgroundColor3 = Library.BackgroundColor;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(0, 2);
        Size = UDim2.new(1, 0, 0, 18);
        ZIndex = 3;
        Parent = Inner;
    })
    Library:AddToRegistry(TitleBar, { BackgroundColor3 = 'BackgroundColor' })

    local TitleLabel = Library:CreateLabel({
        Position = UDim2.new(0, 5, 0, 0);
        Size = UDim2.new(1, -22, 1, 0);
        TextSize = Library.FontSize;
        Text = Popup.Title;
        TextXAlignment = Enum.TextXAlignment.Left;
        ZIndex = 4;
        Parent = TitleBar;
    })

    local CloseButton = Library:CreateLabel({
        Active = true;
        Position = UDim2.new(1, -18, 0, 0);
        Size = UDim2.fromOffset(16, 18);
        TextSize = Library.FontSize;
        Text = 'X';
        TextColor3 = Library.AccentColor;
        ZIndex = 5;
        Parent = TitleBar;
    })
    Library:AddToRegistry(CloseButton, { TextColor3 = 'AccentColor' })

    local MaxHeight = Config.MaxHeight or 340
    local Container = Library:Create('ScrollingFrame', {
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 4, 0, 22);
        Size = UDim2.new(1, -8, 0, 0);
        CanvasSize = UDim2.new(1, 0, 0, 0);
        AutomaticCanvasSize = Enum.AutomaticSize.Y;
        ScrollingDirection = Enum.ScrollingDirection.Y;
        ScrollBarThickness = Library.ScrollBarThickness;
        ScrollBarImageColor3 = Library.AccentColor;
        ZIndex = 4;
        Parent = Inner;
    })
    Library:AddToRegistry(Container, {
        ScrollBarImageColor3 = 'AccentColor';
    })
    local Layout = Library:Create('UIListLayout', {
        FillDirection = Enum.FillDirection.Vertical;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Padding = UDim.new(0, 2);
        Parent = Container;
    })

    local function GetScreenArea()
        local Camera = workspace.CurrentCamera
        local Viewport = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
        local Origin, BottomInset = Vector2.zero, Vector2.zero
        local Gui = Outer.Parent

        if Gui and Gui:IsA('ScreenGui') and not Gui.IgnoreGuiInset then
            local Success, TopLeft, BottomRight = pcall(function()
                return game:GetService('GuiService'):GetGuiInset()
            end)

            if Success and typeof(TopLeft) == 'Vector2' then
                Origin = TopLeft
                if typeof(BottomRight) == 'Vector2' then
                    BottomInset = BottomRight
                end
            end
        end

        return Origin, Viewport - Origin - BottomInset
    end

    function Popup:Place(Anchor)
        if Anchor then
            Popup.Anchor = Anchor
        end
        Anchor = Popup.Anchor

        if Popup.Moved then
            Popup:ClampToScreen()
            return
        end

        local Origin, Area = GetScreenArea()
        local Margin = 6
        local Width = math.max(Popup.Width or Outer.Size.X.Offset, 1)
        local Height = math.max(Outer.Size.Y.Offset, 1)
        local MaxX = math.max(Margin, Area.X - Width - Margin)
        local MaxY = math.max(Margin, Area.Y - Height - Margin)
        local X, Y

        if Anchor and Anchor.Parent then
            local AnchorPos, AnchorSize = Anchor.AbsolutePosition - Origin, Anchor.AbsoluteSize
            X = AnchorPos.X
            Y = AnchorPos.Y + AnchorSize.Y + 2

            if Y > MaxY then
                local Above = AnchorPos.Y - Height - 2
                if Above >= Margin then
                    Y = Above
                end
            end
        else
            X = (Area.X - Width) / 2
            Y = (Area.Y - Height) / 2
        end

        Outer.Position = UDim2.fromOffset(math.clamp(X, Margin, MaxX), math.clamp(Y, Margin, MaxY))
    end

    function Popup:ClampToScreen()
        local _, Area = GetScreenArea()
        local Margin = 6
        local MaxX = math.max(Margin, Area.X - Outer.Size.X.Offset - Margin)
        local MaxY = math.max(Margin, Area.Y - Outer.Size.Y.Offset - Margin)
        local X = math.clamp(Outer.Position.X.Offset, Margin, MaxX)
        local Y = math.clamp(Outer.Position.Y.Offset, Margin, MaxY)

        if X ~= Outer.Position.X.Offset or Y ~= Outer.Position.Y.Offset then
            Outer.Position = UDim2.fromOffset(X, Y)
        end
    end

    function Popup:Resize()
        local ContentHeight = Layout.AbsoluteContentSize.Y
        local _, Area = GetScreenArea()
        local Margin = 6
        local MaxWidth = math.max(Area.X - Margin * 2, 120)
        local MaxHeightValue = math.max(Area.Y - Margin * 2, 100)
        local Limit = math.min(MaxHeight, math.max(Area.Y - 80, 80))

        Popup.Width = math.clamp(Popup.Width or Width, math.min(140, MaxWidth), MaxWidth)

        local VisibleHeight = math.min(ContentHeight, Limit)
        local TotalHeight = 22 + VisibleHeight + 8

        if Popup.Height then
            TotalHeight = math.clamp(Popup.Height, math.min(80, MaxHeightValue), MaxHeightValue)
            VisibleHeight = math.max(TotalHeight - 30, 8)
        end

        Container.Size = UDim2.new(1, -8, 0, VisibleHeight)
        Outer.Size = UDim2.fromOffset(Popup.Width, TotalHeight)

        if Outer.Visible then
            Popup:ClampToScreen()
        end
    end
    Layout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
        Popup:Resize()
    end)

    function Popup:Hide()
        Outer.Visible = false
    end

    function Popup:Show(Anchor)
        Popup:Resize()
        Popup:Place(Anchor)
        Outer.Visible = true
        Popup:ClampToScreen()
    end

    function Popup:Toggle(Anchor)
        if Outer.Visible then
            Popup:Hide()
        else
            Popup:Show(Anchor)
        end
    end

    local ResizeGrip = Library:Create('TextButton', {
        Name = 'ResizeGrip';
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        AnchorPoint = Vector2.new(1, 1);
        Position = UDim2.new(1, 0, 1, 0);
        Size = UDim2.fromOffset(16, 16);
        Text = '';
        AutoButtonColor = false;
        ZIndex = 9;
        Parent = Outer;
    })
    for Index = 1, 3 do
        local Line = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor;
            BorderSizePixel = 0;
            AnchorPoint = Vector2.new(1, 1);
            Position = UDim2.new(1, -1, 1, -1 - (Index - 1) * 3);
            Size = UDim2.fromOffset(2 + (Index - 1) * 3, 1);
            ZIndex = 10;
            Parent = ResizeGrip;
        })
        Library:AddToRegistry(Line, { BackgroundColor3 = 'AccentColor' })
    end

    function Popup:SetSize(NewWidth, NewHeight)
        local _, Area = GetScreenArea()
        local Margin = 6
        local MaxWidth = math.max(Area.X - Margin * 2, 120)
        local MaxHeightValue = math.max(Area.Y - Margin * 2, 100)

        Popup.Width = math.clamp(NewWidth, math.min(140, MaxWidth), MaxWidth)
        Popup.Height = math.clamp(NewHeight, math.min(80, MaxHeightValue), MaxHeightValue)
        Popup:Resize()
    end

    local DragInput, DragPosition, DragOrigin = nil, nil, nil
    local ResizeInput, ResizePosition, ResizeStartSize = nil, nil, nil

    local function BeginDrag(Input)
        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        DragInput = Input
        DragPosition = Input.Position
        DragOrigin = Outer.Position
    end

    local function EndDrag()
        DragInput = nil
        DragPosition = nil
        DragOrigin = nil
    end

    TitleBar.InputBegan:Connect(BeginDrag)
    Outer.InputBegan:Connect(function(Input)
        if (Input.Position.Y - Outer.AbsolutePosition.Y) > 20 then
            return
        end
        BeginDrag(Input)
    end)

    ResizeGrip.InputBegan:Connect(function(Input)
        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        ResizeInput = Input
        ResizePosition = Input.Position
        ResizeStartSize = Vector2.new(Outer.AbsoluteSize.X, Outer.AbsoluteSize.Y)
    end)

    Library:TrackedConnect(InputService.InputChanged, function(Input)
        if Input.UserInputType ~= Enum.UserInputType.MouseMovement and Input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        if DragInput and (Input == DragInput or Input.UserInputType == Enum.UserInputType.MouseMovement) then
            local Delta = Input.Position - DragPosition
            Outer.Position = UDim2.new(DragOrigin.X.Scale, DragOrigin.X.Offset + Delta.X, DragOrigin.Y.Scale, DragOrigin.Y.Offset + Delta.Y)
            Popup.Moved = true
            Popup:ClampToScreen()
        end

        if ResizeInput and (Input == ResizeInput or Input.UserInputType == Enum.UserInputType.MouseMovement) then
            local Delta = Input.Position - ResizePosition
            Popup:SetSize(ResizeStartSize.X + Delta.X, ResizeStartSize.Y + Delta.Y)
            Popup:ClampToScreen()
        end
    end)

    Library:TrackedConnect(InputService.InputEnded, function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 then
            EndDrag()
            ResizeInput = nil
        elseif Input == DragInput then
            EndDrag()
        elseif Input == ResizeInput then
            ResizeInput = nil
        end
    end)

    CloseButton.InputBegan:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
            Popup:Hide()
        end
    end)
    Library:AddFocusable(CloseButton, { Activate = function() Popup:Hide() end })

    Library:TrackedConnect(InputService.InputEnded, function(Input)
        if not Outer.Visible then
            return
        end
        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        Popup:ClampToScreen()
    end)

    Popup.Outer = Outer
    Popup.Inner = Inner
    Popup.Container = Container
    setmetatable(Popup, BaseGroupbox)
    Popup:AddBlank(3)
    Popup:Resize()

    if type(Config.Builder) == 'function' then
        Library:SafeCallback(Config.Builder, Popup)
    end

    Library:TrackedConnect(InputService.InputBegan, function(Input)
        if not Outer.Visible then
            return
        end
        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        if Library.PopupClickTime and tick() - Library.PopupClickTime < 0.15 then
            return
        end
        if Library:IsMouseOverFrame(Outer, Input) then
            return
        end
        if Library:MouseIsOverOpenedFrame(Input) then
            return
        end

        Popup:Hide()
    end)

    table.insert(Library.Popups, Popup)

    return Popup
end

function Library:IsWarningOpen()
    return next(Library.Warnings or {}) ~= nil
end

function Library:ShowWarning(Config)
    if Library.Unloaded then
        return
    end

    if type(Config) == 'string' then
        Config = { Text = Config }
    end
    Config = Config or {}

    local Title = type(Config.Title) == 'string' and Config.Title or 'Warning'
    local Text = type(Config.Text) == 'string' and Config.Text or 'Do you wish to proceed? This action cannot be reverted.'
    local ConfirmText = type(Config.ConfirmText) == 'string' and Config.ConfirmText or 'Confirm'
    local CancelText = type(Config.CancelText) == 'string' and Config.CancelText or 'Cancel'
    local Parent = Library.PopupGui or ScreenGui
    local HasController = Library:IsControllerConnected()

    local PreviousBlurEnabled, PreviousBlurSize = false, 0
    if Library.BlurEffect then
        PreviousBlurEnabled = Library.BlurEffect.Enabled
        PreviousBlurSize = Library.BlurEffect.Size
        Library.BlurEffect.Enabled = true
        TweenService:Create(Library.BlurEffect, TweenInfo.new(0.2, Enum.EasingStyle.Linear), { Size = Library.BlurSize }):Play()
    end

    local PanelWidth = 300
    local TextWidth = PanelWidth - 24
    local _, TextHeight = Library:GetTextBounds(Text, Library.Font, Library.FontSize, Vector2.new(TextWidth, math.huge))
    local PanelHeight = 76 + TextHeight + (HasController and 18 or 0)

    local Blocker = Library:Create('TextButton', {
        BackgroundColor3 = Color3.new(0, 0, 0);
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Size = UDim2.new(1, 0, 1, 0);
        Text = '';
        AutoButtonColor = false;
        Active = true;
        ZIndex = 500;
        Parent = Parent;
    })

    local Panel = Library:Create('TextButton', {
        AnchorPoint = Vector2.new(0.5, 0.5);
        Position = UDim2.fromScale(0.5, 0.5);
        Size = UDim2.fromOffset(PanelWidth, PanelHeight);
        BackgroundColor3 = Color3.new(0, 0, 0);
        BorderSizePixel = 0;
        Text = '';
        AutoButtonColor = false;
        Active = true;
        ZIndex = 501;
        Parent = Parent;
    })

    local Inner = Library:Create('Frame', {
        BackgroundColor3 = Library.MainColor;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(1, 1);
        Size = UDim2.new(1, -2, 1, -2);
        ZIndex = 502;
        Parent = Panel;
    })
    Library:AddToRegistry(Inner, { BackgroundColor3 = 'MainColor' })

    local AccentBar = Library:Create('Frame', {
        BackgroundColor3 = Library.AccentColor;
        BorderSizePixel = 0;
        Size = UDim2.new(1, 0, 0, 2);
        ZIndex = 503;
        Parent = Inner;
    })
    Library:AddToRegistry(AccentBar, { BackgroundColor3 = 'AccentColor' })

    local TitleLabel = Library:CreateLabel({
        Position = UDim2.fromOffset(12, 8);
        Size = UDim2.new(1, -24, 0, 16);
        Text = Title;
        TextSize = Library.FontSize + 1;
        TextXAlignment = Enum.TextXAlignment.Left;
        ZIndex = 503;
        Parent = Inner;
    })
    Library:RemoveFromRegistry(TitleLabel)
    Library:AddToRegistry(TitleLabel, { TextColor3 = 'AccentColor' })
    TitleLabel.TextColor3 = Library.AccentColor

    Library:CreateLabel({
        Position = UDim2.fromOffset(12, 30);
        Size = UDim2.new(1, -24, 0, TextHeight);
        Text = Text;
        TextSize = Library.FontSize;
        TextWrapped = true;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextYAlignment = Enum.TextYAlignment.Top;
        ZIndex = 503;
        Parent = Inner;
    })

    if HasController then
        local Hint = Library:CreateLabel({
            Position = UDim2.new(0, 12, 1, -54);
            Size = UDim2.new(1, -24, 0, 14);
            Text = 'A confirms  |  B or Escape cancels';
            TextSize = math.max(10, Library.FontSize - 2);
            TextXAlignment = Enum.TextXAlignment.Left;
            TextTransparency = 0.35;
            ZIndex = 503;
            Parent = Inner;
        })
        Hint.Font = Library.BoldFont or Library.Font
    end

    local Warning
    local InputConnection

    local function Close(Confirmed, Silent)
        if not Warning.Closed then
            Warning.Closed = true
        else
            return
        end

        for Index = #Library.Warnings, 1, -1 do
            if Library.Warnings[Index] == Warning then
                table.remove(Library.Warnings, Index)
            end
        end

        if Library.BlurEffect and not Library.Unloaded and not Library:IsWarningOpen() then
            TweenService:Create(Library.BlurEffect, TweenInfo.new(0.2, Enum.EasingStyle.Linear), { Size = PreviousBlurSize }):Play()
            if PreviousBlurEnabled then
                Library.BlurEffect.Enabled = true
            else
                Library:Delay(0.22, function()
                    if Library.Unloaded or not Library.BlurEffect or Library:IsWarningOpen() then
                        return
                    end
                    if Library.BlurEffect.Size <= 0.05 then
                        Library.BlurEffect.Enabled = false
                    end
                end)
            end
        end

        if InputConnection then
            InputConnection:Disconnect()
            InputConnection = nil
        end

        if Blocker then
            Blocker:Destroy()
        end
        if Panel then
            Panel:Destroy()
        end

        if Silent then
            return
        end

        if Confirmed then
            Library:SafeCallback(Config.OnConfirm)
        else
            Library:SafeCallback(Config.OnCancel)
        end
    end

    local function MakeButton(Text, Position, Width, TextColor, OnClick)
        local Outer = Library:Create('Frame', {
            BackgroundColor3 = Color3.new(0, 0, 0);
            BorderSizePixel = 0;
            Position = Position;
            Size = UDim2.fromOffset(Width, 22);
            ZIndex = 504;
            Parent = Inner;
        })

        local Button = Library:Create('TextButton', {
            BackgroundColor3 = Library.BackgroundColor;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            Text = Text;
            TextColor3 = TextColor;
            TextSize = Library.FontSize;
            ZIndex = 505;
            Parent = Outer;
        })
        Library:AddToRegistry(Button, { BackgroundColor3 = 'BackgroundColor' })
        Library:OnHighlight(Button, Button,
            { BackgroundColor3 = 'MainColor' },
            { BackgroundColor3 = 'BackgroundColor' }
        )

        Button.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                OnClick()
            end
        end)
    end

    MakeButton(CancelText, UDim2.new(1, -228, 1, -34), 104, Library.FontColor, function()
        Close(false)
    end)
    MakeButton(ConfirmText, UDim2.new(1, -116, 1, -34), 104, Library.RiskColor, function()
        Close(true)
    end)

    Blocker.InputBegan:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
            Close(false)
        end
    end)

    InputConnection = Library:TrackedConnect(InputService.InputBegan, function(Input)
        if not Warning or Warning.Closed then
            return
        end
        if InputService:GetFocusedTextBox() then
            return
        end

        local Key = Input.KeyCode
        if Key == Enum.KeyCode.Escape or Key == Enum.KeyCode.ButtonB then
            Close(false)
        elseif Key == Enum.KeyCode.ButtonA then
            Close(true)
        end
    end)

    Warning = {
        Closed = false;
        Close = function()
            Close(false, true)
        end;
    }
    table.insert(Library.Warnings, Warning)
end

function Library:CreatePopupButton(Anchor, Config)
    Config = Config or {}
    local Gear = Library:Create('TextLabel', {
        Name = 'PopupGear';
        BackgroundTransparency = 1;
        Active = true;
        Position = Config.Position or UDim2.new(1, -17, 0, 2);
        Size = UDim2.fromOffset(14, 14);
        Text = '⚙';
        TextColor3 = Library.FontColor;
        TextSize = 14;
        TextXAlignment = Enum.TextXAlignment.Center;
        TextYAlignment = Enum.TextYAlignment.Center;
        ZIndex = 9;
        Parent = Anchor;
    })
    Gear:SetAttribute('LibraryIcon', Config.Icon or 'settings')
    Library:AddToRegistry(Gear, { TextColor3 = 'FontColor' })

    task.spawn(function()
        Library:SetIcon(Gear, Config.Icon or 'settings', '⚙')
    end)

    local Popup = Library:CreatePopup(Config)
    local function TogglePopup()
        Popup:Toggle(Gear)
    end

    Gear.InputBegan:Connect(function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
            Library.PopupClickTime = tick()
            TogglePopup()
        end
    end)
    Library:AddFocusable(Gear, { Activate = TogglePopup })

    return Popup, Gear
end

Library.Overlays = {}
Library.OverlayConfig = {
    Enter = 'Fade';
    Exit = 'Fade';
    EnterTime = 0.18;
    ExitTime = 0.14;
    Margin = 4;
    ZIndex = 450;
}

do
    local OverlayAnchors = {
        TopLeft = Vector2.new(0, 0);
        Top = Vector2.new(0.5, 0);
        TopRight = Vector2.new(1, 0);
        Left = Vector2.new(0, 0.5);
        Center = Vector2.new(0.5, 0.5);
        Right = Vector2.new(1, 0.5);
        BottomLeft = Vector2.new(0, 1);
        Bottom = Vector2.new(0.5, 1);
        BottomRight = Vector2.new(1, 1);
    }

    local ActiveOverlayDrag = nil

    local function ToOverlayUDim2(Value)
        if typeof(Value) == 'UDim2' then
            return Value
        end
        if typeof(Value) == 'Vector2' then
            return UDim2.fromOffset(Value.X, Value.Y)
        end
        if type(Value) == 'table' and tonumber(Value.X) and tonumber(Value.Y) then
            return UDim2.fromOffset(tonumber(Value.X), tonumber(Value.Y))
        end
    end

    local function ToOverlayVector2(Value)
        if typeof(Value) == 'Vector2' then
            return Value
        end
        if type(Value) == 'table' and tonumber(Value.X) and tonumber(Value.Y) then
            return Vector2.new(tonumber(Value.X), tonumber(Value.Y))
        end
    end

    local function ToOverlayCorner(Value, Default)
        if typeof(Value) == 'UDim' then
            return Value
        end
        if tonumber(Value) then
            return UDim.new(0, tonumber(Value))
        end
        return Default or Library.CornerRadius or UDim.new(0, 3)
    end

    local function GetOverlayGuiInset(Gui)
        local Origin, BottomInset = Vector2.zero, Vector2.zero

        if Gui and Gui:IsA('ScreenGui') and not Gui.IgnoreGuiInset then
            local Success, TopLeft, BottomRight = pcall(function()
                return game:GetService('GuiService'):GetGuiInset()
            end)

            if Success and typeof(TopLeft) == 'Vector2' then
                Origin = TopLeft
                if typeof(BottomRight) == 'Vector2' then
                    BottomInset = BottomRight
                end
            end
        end

        return Origin, BottomInset
    end

    local function GetOverlayBounds(Gui, Margin)
        local Origin, BottomInset = GetOverlayGuiInset(Gui)
        local Camera = workspace.CurrentCamera
        local Viewport = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
        local Pad = tonumber(Margin) or 4

        return Vector2.new(Origin.X + Pad, Origin.Y + Pad),
            Vector2.new(Viewport.X - BottomInset.X - Pad, Viewport.Y - BottomInset.Y - Pad)
    end

    local function AddOverlayPart(Widget, Object, Property, Group, Base)
        local Part = { Object = Object; Prop = Property; Group = Group or 'Surface'; Base = Base or 0 }
        table.insert(Widget.Parts, Part)
        return Part
    end

    local function ApplyWidgetColors(Widget)
        if Widget.Destroyed then
            return
        end
        if Widget.Inner then
            Widget.Inner.BackgroundColor3 = Widget.BackgroundColor or Library[Widget.DefaultBackground or 'MainColor']
        end
        if Widget.Stroke then
            Widget.Stroke.Color = Widget.BorderColor or Library.OutlineColor
        end
        if Widget.Dot then
            Widget.Dot.BackgroundColor3 = Widget.DotColor or Library.AccentColor
        end
        if Widget.AccentBar then
            Widget.AccentBar.BackgroundColor3 = Widget.AccentColor or Library.AccentColor
        end
        if Widget.TextObject then
            Widget.TextObject.TextColor3 = Widget.TextColor or Library.FontColor
        end
        if Widget.TitleObject then
            Widget.TitleObject.TextColor3 = Widget.TitleColor or Library.FontColor
        end
        if Widget.ValueObject then
            Widget.ValueObject.TextColor3 = Widget.ValueColor or Library.AccentColor
        end
        if Widget.IconObject then
            Widget.IconObject.TextColor3 = Widget.IconColor or Widget.TextColor or Library.FontColor
        end
    end

    local function ApplyVisual(Widget)
        local AnimAlpha = Widget.AnimAlpha or 0
        local AccentDim = (Widget.ToggleMode and not Widget.Active) and 0.6 or 0

        for _, Part in next, Widget.Parts do
            if Part.Object then
                local Base = math.clamp(Part.Base or 0, 0, 1)
                if Part == Widget.AccentPart then
                    Base = math.clamp(Base + AccentDim, 0, 1)
                end
                Part.Object[Part.Prop] = math.clamp(Base + (1 - Base) * AnimAlpha, 0, 1)
            end
        end

        if Widget.Scale then
            Widget.Scale.Scale = Widget.AnimScale or 1
        end
    end

    local function ApplyPosition(Widget)
        local Outer = Widget.Outer
        if not Outer or not Outer.Parent then
            return
        end

        local AnimOffset = Widget.AnimOffset or Vector2.zero

        if Widget.Follow and Widget.ParentObject and Widget.ParentObject.Parent then
            local ParentPos, ParentSize = Widget.ParentObject.AbsolutePosition, Widget.ParentObject.AbsoluteSize
            local Fraction = Widget.AnchorFraction
            local AnchorPoint = Outer.AnchorPoint
            local Size = Outer.AbsoluteSize
            local TargetX = ParentPos.X + ParentSize.X * Fraction.X + Widget.Offset.X - Size.X * AnchorPoint.X + AnimOffset.X
            local TargetY = ParentPos.Y + ParentSize.Y * Fraction.Y + Widget.Offset.Y - Size.Y * AnchorPoint.Y + AnimOffset.Y
            local Current = Outer.AbsolutePosition
            local DeltaX, DeltaY = TargetX - Current.X, TargetY - Current.Y

            if math.abs(DeltaX) > 0.001 or math.abs(DeltaY) > 0.001 then
                local Position = Outer.Position
                Outer.Position = UDim2.new(Position.X.Scale, Position.X.Offset + DeltaX, Position.Y.Scale, Position.Y.Offset + DeltaY)
            end
        else
            local Base = Widget.BasePosition or UDim2.fromOffset(0, 0)
            Outer.Position = UDim2.new(Base.X.Scale, Base.X.Offset + AnimOffset.X, Base.Y.Scale, Base.Y.Offset + AnimOffset.Y)
        end
    end

    local function ClampOverlay(Widget)
        local Outer = Widget.Outer
        if not Outer or not Outer.Parent or not Outer.Visible then
            return
        end

        local Min, Max = GetOverlayBounds(Outer.Parent, Widget.Margin or 4)
        local Position, Size = Outer.AbsolutePosition, Outer.AbsoluteSize
        local DeltaX, DeltaY = 0, 0

        if Position.X + Size.X > Max.X then
            DeltaX = Max.X - (Position.X + Size.X)
        end
        if Position.X + DeltaX < Min.X then
            DeltaX = Min.X - Position.X
        end
        if Position.Y + Size.Y > Max.Y then
            DeltaY = Max.Y - (Position.Y + Size.Y)
        end
        if Position.Y + DeltaY < Min.Y then
            DeltaY = Min.Y - Position.Y
        end

        if DeltaX ~= 0 or DeltaY ~= 0 then
            local Current = Outer.Position
            local NewPosition = UDim2.new(Current.X.Scale, Current.X.Offset + DeltaX, Current.Y.Scale, Current.Y.Offset + DeltaY)
            Outer.Position = NewPosition

            if not Widget.Follow then
                local AnimOffset = Widget.AnimOffset or Vector2.zero
                Widget.BasePosition = UDim2.new(NewPosition.X.Scale, NewPosition.X.Offset - AnimOffset.X, NewPosition.Y.Scale, NewPosition.Y.Offset - AnimOffset.Y)
            end
        end
    end

    local function PlaceOverlayByAnchor(Widget)
        local Outer = Widget.Outer
        if not Outer or not Outer.Parent or Widget.Follow then
            return
        end

        local Origin, BottomInset = GetOverlayGuiInset(Outer.Parent)
        local Camera = workspace.CurrentCamera
        local Viewport = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
        local MinX, MinY = Origin.X, Origin.Y
        local MaxX, MaxY = Viewport.X - BottomInset.X, Viewport.Y - BottomInset.Y
        local Fraction = Widget.AnchorFraction
        local Size = Outer.AbsoluteSize
        local AnchorPoint = Outer.AnchorPoint
        local PointX = MinX + (MaxX - MinX) * Fraction.X + Widget.Offset.X
        local PointY = MinY + (MaxY - MinY) * Fraction.Y + Widget.Offset.Y
        local TargetX = PointX - Size.X * AnchorPoint.X
        local TargetY = PointY - Size.Y * AnchorPoint.Y
        local Current = Outer.AbsolutePosition
        local Position = Outer.Position
        local DeltaX, DeltaY = TargetX - Current.X, TargetY - Current.Y

        if math.abs(DeltaX) > 0.001 or math.abs(DeltaY) > 0.001 then
            Outer.Position = UDim2.new(Position.X.Scale, Position.X.Offset + DeltaX, Position.Y.Scale, Position.Y.Offset + DeltaY)
        end
        Widget.BasePosition = Outer.Position
    end

    local function GetSlideOffset(Style)
        if Style == 'SlideUp' then
            return Vector2.new(0, 14)
        elseif Style == 'SlideDown' then
            return Vector2.new(0, -14)
        elseif Style == 'SlideLeft' then
            return Vector2.new(14, 0)
        elseif Style == 'SlideRight' then
            return Vector2.new(-14, 0)
        end
        return Vector2.zero
    end

    local function EaseOut(Alpha)
        return 1 - (1 - Alpha) * (1 - Alpha)
    end

    local function EaseIn(Alpha)
        return Alpha * Alpha
    end

    local function Animate(Widget, Show)
        local Token = {}
        Widget.AnimToken = Token
        local Style = Show and (Widget.EnterStyle or 'Fade') or (Widget.ExitStyle or 'Fade')
        local Time = Show and (Widget.EnterTime or 0.18) or (Widget.ExitTime or 0.14)
        local Slide = GetSlideOffset(Style)
        local FinalCallback = Show and Widget.OnShown or Widget.OnHidden

        if Style == 'None' or not tonumber(Time) or Time <= 0 then
            Widget.AnimAlpha = Show and 0 or 1
            Widget.AnimOffset = Vector2.zero
            Widget.AnimScale = 1
            if not Show then
                Widget.Outer.Visible = false
            end
            ApplyVisual(Widget)
            ApplyPosition(Widget)
            if not Widget.Destroyed then
                Library:SafeCallback(FinalCallback, Widget)
            end
            return
        end

        task.spawn(function()
            local Start = os.clock()
            while not Widget.Destroyed and Widget.AnimToken == Token do
                local Alpha = math.clamp((os.clock() - Start) / Time, 0, 1)
                local Eased = Show and EaseOut(Alpha) or EaseIn(Alpha)
                local ShownAlpha = Show and Eased or (1 - Eased)
                Widget.AnimAlpha = 1 - ShownAlpha

                if Style == 'Scale' then
                    Widget.AnimScale = 0.6 + 0.4 * ShownAlpha
                    Widget.AnimOffset = Vector2.zero
                elseif Slide.Magnitude > 0 then
                    Widget.AnimScale = 1
                    Widget.AnimOffset = Slide * (Show and (1 - Eased) or Eased)
                else
                    Widget.AnimScale = 1
                    Widget.AnimOffset = Vector2.zero
                end

                ApplyVisual(Widget)
                ApplyPosition(Widget)

                if Alpha >= 1 then
                    break
                end
                RenderStepped:Wait()
            end

            if not Widget.Destroyed and Widget.AnimToken == Token then
                Widget.AnimAlpha = Show and 0 or 1
                Widget.AnimOffset = Vector2.zero
                Widget.AnimScale = 1
                if not Show then
                    Widget.Outer.Visible = false
                end
                ApplyVisual(Widget)
                ApplyPosition(Widget)
                Library:SafeCallback(FinalCallback, Widget)
            end
        end)
    end

    local function CancelDuration(Widget)
        Widget.DurationToken = nil
        if Widget.DurationTimer then
            pcall(task.cancel, Widget.DurationTimer)
            Widget.DurationTimer = nil
        end
    end

    local function StartDuration(Widget)
        CancelDuration(Widget)
        local Duration = tonumber(Widget.Duration) or 0
        if Duration > 0 then
            local Token = {}
            Widget.DurationToken = Token
            Widget.DurationTimer = task.delay(Duration, function()
                Widget.DurationTimer = nil
                if not Widget.Destroyed and Widget.DurationToken == Token and Widget.ShownState then
                    Widget:Hide()
                end
            end)
        end
    end

    local function RefreshOverlayInput(Widget)
        if not Widget.Hit then
            return
        end
        Widget.Hit.Visible = Widget.Clickable == true or (Widget.Draggable == true and not Widget.Locked)
    end

    local function AddOverlayRowItem(Widget, Object, IsText)
        local Item = { Object = Object; Text = IsText == true }
        table.insert(Widget.RowItems, Item)
        return Item
    end

    local function MeasureOverlayItem(Item)
        local Object = Item.Object
        if not Object or not Object.Parent or Object.Visible == false then
            return 0, 0
        end
        if Item.Text then
            if Object.Text == '' then
                return 0, 0
            end
            local Width, Height = Library:GetTextBounds(Object.Text, Object.Font, Object.TextSize)
            return math.ceil(Width) + 2, math.ceil(Height)
        end
        local Size = Item.Size or Object.Size
        return Size.X.Offset, Size.Y.Offset
    end

    local function MeasureOverlayRow(Widget, Gap)
        local TotalWidth, MaxHeight, Count = 0, 0, 0
        for _, Item in next, Widget.RowItems do
            local Width, Height = MeasureOverlayItem(Item)
            if Width > 0 or Height > 0 then
                if Count > 0 then
                    TotalWidth = TotalWidth + Gap
                end
                TotalWidth = TotalWidth + Width
                MaxHeight = math.max(MaxHeight, Height)
                Count = Count + 1
            end
        end
        return TotalWidth, MaxHeight
    end

    local function LayoutOverlayRow(Widget, PadX, Gap, Center)
        local Width = Widget.Outer.Size.X.Offset
        local Height = Widget.Outer.Size.Y.Offset
        local TotalWidth = MeasureOverlayRow(Widget, Gap)
        local CursorX = PadX

        if Center and TotalWidth < Width - PadX * 2 then
            CursorX = (Width - TotalWidth) / 2
        end

        for _, Item in next, Widget.RowItems do
            local Object = Item.Object
            if Object and Object.Parent then
                local ItemWidth, ItemHeight = MeasureOverlayItem(Item)
                if ItemWidth > 0 or ItemHeight > 0 then
                    if Item.Text then
                        Object.Size = UDim2.fromOffset(math.ceil(ItemWidth), math.ceil(ItemHeight))
                    end
                    Object.Position = UDim2.fromOffset(math.floor(CursorX), math.floor((Height - ItemHeight) / 2))
                    CursorX = CursorX + ItemWidth + Gap
                end
            end
        end
    end

    local function CreateOverlayText(Widget, Name, Alignment)
        local ColorGetter
        if Name == 'Title' then
            ColorGetter = function() return Widget.TitleColor or Library.FontColor end
        elseif Name == 'Value' then
            ColorGetter = function() return Widget.ValueColor or Library.AccentColor end
        else
            ColorGetter = function() return Widget.TextColor or Library.FontColor end
        end

        local Label = Library:Create('TextLabel', {
            Name = Name;
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Font = Library.Font;
            Text = '';
            TextColor3 = ColorGetter();
            TextSize = math.max(Library.FontSize - 2, 8);
            TextXAlignment = Alignment or Enum.TextXAlignment.Left;
            TextYAlignment = Enum.TextYAlignment.Center;
            TextWrapped = false;
            Size = UDim2.fromOffset(0, 0);
            ZIndex = Widget.ZIndex + 4;
            Parent = Widget.Content;
        })
        Library:ApplyTextStroke(Label)
        local LabelCorner = Label:FindFirstChildOfClass('UICorner')
        if LabelCorner then
            LabelCorner:Destroy()
        end
        AddOverlayPart(Widget, Label, 'TextTransparency', 'Content', Widget.TextTransparency)
        Library:AddToRegistry(Label, { TextColor3 = ColorGetter })
        return Label
    end

    local function CreateOverlayAccentBar(Widget, Side)
        local Thickness = Widget.AccentThickness or 2
        local Properties = {
            Name = 'Accent';
            BackgroundColor3 = Widget.AccentColor or Library.AccentColor;
            BorderSizePixel = 0;
            ZIndex = Widget.ZIndex + 2;
            Parent = Widget.Inner;
        }

        if Side == 'Top' then
            Properties.Position = UDim2.fromOffset(0, 0)
            Properties.Size = UDim2.new(1, 0, 0, Thickness)
        elseif Side == 'Bottom' then
            Properties.AnchorPoint = Vector2.new(0, 1)
            Properties.Position = UDim2.new(0, 0, 1, 0)
            Properties.Size = UDim2.new(1, 0, 0, Thickness)
        elseif Side == 'Right' then
            Properties.AnchorPoint = Vector2.new(1, 0)
            Properties.Position = UDim2.new(1, 0, 0, 0)
            Properties.Size = UDim2.new(0, Thickness, 1, 0)
        else
            Properties.Position = UDim2.fromOffset(0, 0)
            Properties.Size = UDim2.new(0, Thickness, 1, 0)
        end

        local Bar = Library:Create('Frame', Properties)
        Library:AddToRegistry(Bar, {
            BackgroundColor3 = function()
                return Widget.AccentColor or Library.AccentColor
            end;
        })
        Widget.AccentBar = Bar
        Widget.AccentPart = AddOverlayPart(Widget, Bar, 'BackgroundTransparency', 'Surface', Widget.Transparency)
    end

    local function InitOverlayMethods(Widget)
        function Widget:Show(Text)
            if self.Destroyed or not self.Outer.Parent then
                return self
            end

            if type(Text) == 'string' then
                self:SetText(Text)
            end

            if self.ShownState and self.Outer.Visible then
                StartDuration(self)
                return self
            end

            self.ShownState = true
            self.AnimToken = nil
            self.Outer.Visible = true

            local Style = self.EnterStyle or 'Fade'
            self.AnimAlpha = 1
            self.AnimOffset = GetSlideOffset(Style)
            self.AnimScale = Style == 'Scale' and 0.6 or 1
            ApplyVisual(self)
            ApplyPosition(self)
            Animate(self, true)
            StartDuration(self)
            return self
        end

        function Widget:Hide()
            if self.Destroyed or not self.Outer.Visible then
                self.ShownState = false
                CancelDuration(self)
                return self
            end

            self.ShownState = false
            CancelDuration(self)
            Animate(self, false)
            return self
        end

        function Widget:Toggle(Value)
            if Value == nil then
                Value = not (self.ShownState and self.Outer.Visible)
            end
            if Value then
                self:Show()
            else
                self:Hide()
            end
            return self
        end

        function Widget:Destroy()
            if self.Destroyed then
                return
            end

            self.Destroyed = true
            self.AnimToken = nil
            self.ShownState = false
            CancelDuration(self)

            if ActiveOverlayDrag and ActiveOverlayDrag.Widget == self then
                ActiveOverlayDrag = nil
            end

            for _, Entry in next, self.Modules do
                local Module = Entry.Module
                if Module and type(Module.Destroy) == 'function' then
                    pcall(Module.Destroy, Module, Entry.Instance, self)
                end
            end
            self.Modules = {}

            Library.Overlays[self] = nil

            if self.Outer then
                for _, Descendant in next, self.Outer:GetDescendants() do
                    if Library.RegistryMap[Descendant] then
                        Library:RemoveFromRegistry(Descendant)
                    end
                end
                self.Outer:Destroy()
            end
        end

        function Widget:SetText(Text)
            if self.Destroyed then
                return self
            end
            Text = tostring(Text or '')
            self.TextValue = Text
            if self.TextObject then
                self.TextObject.Text = Text
            end
            if self.Resize then
                self:Resize()
            end
            return self
        end

        function Widget:GetText()
            return self.TextValue or ''
        end

        function Widget:SetBackgroundColor(Color)
            if typeof(Color) ~= 'Color3' then
                return self
            end
            self.BackgroundColor = Color
            ApplyWidgetColors(self)
            return self
        end

        function Widget:SetColor(Color, TextColor)
            self:SetBackgroundColor(Color)
            if typeof(TextColor) == 'Color3' then
                self:SetTextColor(TextColor)
            end
            return self
        end

        function Widget:SetBorderColor(Color)
            if typeof(Color) ~= 'Color3' then
                return self
            end
            self.BorderColor = Color
            ApplyWidgetColors(self)
            return self
        end

        function Widget:SetTextColor(Color)
            if typeof(Color) ~= 'Color3' then
                return self
            end
            self.TextColor = Color
            ApplyWidgetColors(self)
            return self
        end

        function Widget:SetAccentColor(Color)
            if typeof(Color) ~= 'Color3' then
                return self
            end
            self.AccentColor = Color
            ApplyWidgetColors(self)
            return self
        end

        function Widget:SetDotColor(Color)
            if typeof(Color) ~= 'Color3' then
                return self
            end
            self.DotColor = Color
            ApplyWidgetColors(self)
            return self
        end

        function Widget:SetTransparency(Value)
            local T = math.clamp(tonumber(Value) or 0, 0, 1)
            self.Transparency = T
            for _, Part in next, self.Parts do
                if Part.Group == 'Surface' then
                    Part.Base = T
                end
            end
            ApplyVisual(self)
            return self
        end

        function Widget:GetTransparency()
            return self.Transparency
        end

        function Widget:SetTextTransparency(Value)
            local T = math.clamp(tonumber(Value) or 0, 0, 1)
            self.TextTransparency = T
            for _, Part in next, self.Parts do
                if Part.Group == 'Content' then
                    Part.Base = T
                end
            end
            ApplyVisual(self)
            return self
        end

        function Widget:SetCornerRadius(Radius)
            self.CornerRadius = ToOverlayCorner(Radius, self.CornerRadius)
            if self.Inner then
                Library:SetCorner(self.Inner, self.CornerRadius)
            end
            if self.Corner then
                self.Corner.CornerRadius = self.CornerRadius
            end
            return self
        end

        function Widget:GetCornerRadius()
            return self.CornerRadius
        end

        function Widget:SetBorderThickness(Thickness)
            self.Stroke.Thickness = math.max(tonumber(Thickness) or 1, 0)
            return self
        end

        function Widget:SetSize(Size)
            local NewSize = ToOverlayUDim2(Size)
            if not NewSize then
                return self
            end
            self.FixedSize = NewSize
            self.Outer.Size = NewSize
            if self.Resize then
                self:Resize()
            else
                ApplyPosition(self)
            end
            if self.ClampToScreen ~= false then
                ClampOverlay(self)
            end
            return self
        end

        function Widget:GetSize()
            return self.Outer.Size
        end

        function Widget:SetPosition(Position)
            local NewPosition = ToOverlayUDim2(Position)
            if not NewPosition then
                return self
            end
            self.Follow = false
            self.BasePosition = NewPosition
            ApplyPosition(self)
            if self.ClampToScreen ~= false then
                ClampOverlay(self)
            end
            return self
        end

        function Widget:GetPosition()
            return self.BasePosition
        end

        function Widget:SetOffset(Offset)
            local NewOffset = ToOverlayVector2(Offset)
            if NewOffset then
                self.Offset = NewOffset
            end
            return self
        end

        function Widget:SetAnchor(Anchor, Offset)
            if OverlayAnchors[Anchor] then
                self.AnchorFraction = OverlayAnchors[Anchor]
            end
            if Offset then
                self:SetOffset(Offset)
            end
            return self
        end

        function Widget:SetAnchorPoint(Point)
            local NewPoint = ToOverlayVector2(Point)
            if NewPoint then
                self.Outer.AnchorPoint = NewPoint
                ApplyPosition(self)
            end
            return self
        end

        function Widget:Attach(Parent, Anchor, Offset)
            self.ParentObject = Parent
            if OverlayAnchors[Anchor] then
                self.AnchorFraction = OverlayAnchors[Anchor]
            end
            if Offset then
                self.Offset = ToOverlayVector2(Offset) or self.Offset
            end
            self.Follow = Parent ~= nil
            ApplyPosition(self)
            return self
        end

        function Widget:Detach(Position)
            self.Follow = false
            self.ParentObject = nil
            self.BasePosition = ToOverlayUDim2(Position) or UDim2.fromOffset(self.Outer.Position.X.Offset, self.Outer.Position.Y.Offset)
            ApplyPosition(self)
            return self
        end

        function Widget:Place(Anchor, Offset)
            if OverlayAnchors[Anchor] then
                self.AnchorFraction = OverlayAnchors[Anchor]
            end
            if Offset then
                self.Offset = ToOverlayVector2(Offset) or self.Offset
            end
            self.Follow = false
            self.ParentObject = nil
            PlaceOverlayByAnchor(self)
            if self.ClampToScreen ~= false then
                ClampOverlay(self)
            end
            return self
        end

        function Widget:SetDuration(Seconds)
            self.Duration = tonumber(Seconds) or 0
            if self.ShownState then
                StartDuration(self)
            end
            return self
        end

        function Widget:SetEnterStyle(Style, Time)
            self.EnterStyle = Style
            if tonumber(Time) then
                self.EnterTime = tonumber(Time)
            end
            return self
        end

        function Widget:SetExitStyle(Style, Time)
            self.ExitStyle = Style
            if tonumber(Time) then
                self.ExitTime = tonumber(Time)
            end
            return self
        end

        function Widget:SetMargin(Margin)
            self.Margin = tonumber(Margin) or self.Margin
            return self
        end

        function Widget:SetClampToScreen(Bool)
            self.ClampToScreen = Bool ~= false
            return self
        end

        function Widget:SetZIndex(ZIndex)
            local NewZ = tonumber(ZIndex)
            if not NewZ then
                return self
            end
            local Delta = NewZ - self.ZIndex
            self.ZIndex = NewZ
            for _, Descendant in next, self.Outer:GetDescendants() do
                if Descendant:IsA('GuiObject') then
                    Descendant.ZIndex = Descendant.ZIndex + Delta
                end
            end
            return self
        end

        function Widget:SetDraggable(Bool)
            self.Draggable = Bool == true
            RefreshOverlayInput(self)
            return self
        end

        function Widget:SetLocked(Bool)
            self.Locked = Bool == true
            if self.Locked then
                self.Follow = false
                self.BasePosition = UDim2.fromOffset(self.Outer.Position.X.Offset, self.Outer.Position.Y.Offset)
            end
            RefreshOverlayInput(self)
            return self
        end

        function Widget:SetClickable(Bool)
            self.Clickable = Bool == true
            RefreshOverlayInput(self)
            return self
        end

        function Widget:OnClick(Func)
            if type(Func) == 'function' then
                self.ClickCallback = Func
                self.Clickable = true
                RefreshOverlayInput(self)
            end
            return self
        end

        function Widget:OnHold(Func)
            if type(Func) == 'function' then
                self.HoldCallback = Func
                self.Clickable = true
                RefreshOverlayInput(self)
            end
            return self
        end

        function Widget:OnShow(Func)
            if type(Func) == 'function' then
                self.OnShown = Func
            end
            return self
        end

        function Widget:OnHide(Func)
            if type(Func) == 'function' then
                self.OnHidden = Func
            end
            return self
        end

        function Widget:OnMove(Func)
            if type(Func) == 'function' then
                self.Moved = Func
            end
            return self
        end

        function Widget:OnToggle(Func)
            if type(Func) == 'function' then
                self.ToggleCallback = Func
            end
            return self
        end

        function Widget:FireClick()
            if self.Destroyed then
                return self
            end

            local Mode = self.ClickMode or 'Once'
            if Mode == 'Twice' then
                local Now = tick()
                if Now - (self.LastClick or 0) <= 0.4 then
                    self.LastClick = 0
                else
                    self.LastClick = Now
                    return self
                end
            end

            if self.ToggleMode then
                self:SetActive(not self.Active)
            end

            if type(self.ClickCallback) == 'function' then
                Library:SafeCallback(self.ClickCallback, self)
            end
            return self
        end

        function Widget:SetActive(Active)
            self.Active = Active and true or false
            ApplyVisual(self)
            Library:SafeCallback(self.ToggleCallback, self.Active, self)
            return self
        end

        function Widget:GetActive()
            return self.Active == true
        end

        function Widget:SetToggleMode(Bool, Active)
            self.ToggleMode = Bool == true
            if not self.ToggleMode then
                self.Active = true
            elseif Active ~= nil then
                self.Active = Active and true or false
            end
            ApplyVisual(self)
            return self
        end

        function Widget:SetClickMode(Mode)
            if Mode == 'Once' or Mode == 'Twice' or Mode == 'Hold' then
                self.ClickMode = Mode
            end
            return self
        end

        function Widget:SetHoldTime(Seconds)
            self.HoldTime = tonumber(Seconds) or self.HoldTime
            return self
        end

        function Widget:GetFrame()
            return self.Outer
        end

        function Widget:SetIconColor(Color)
            if typeof(Color) ~= 'Color3' then
                return self
            end
            self.IconColor = Color
            if self.IconObject then
                Library:SetRegistryColor(self.IconObject, 'TextColor3', Color)
            end
            return self
        end

        function Widget:GetIcon()
            return self.Icon
        end

        function Widget:RemoveIcon()
            if self.IconObject then
                for Index, Item in next, self.RowItems do
                    if Item.Object == self.IconObject then
                        table.remove(self.RowItems, Index)
                        break
                    end
                end
                Library:RemoveIcon(self.IconObject)
                self.IconObject = nil
            end
            self.Icon = nil
            if self.Resize then
                self:Resize()
            end
            return self
        end

        function Widget:SetIcon(IconName, Fallback)
            if self.Destroyed or type(IconName) ~= 'string' then
                return self
            end

            if not self.IconObject then
                local Icon = Library:Create('TextLabel', {
                    Name = 'Icon';
                    BackgroundTransparency = 1;
                    BorderSizePixel = 0;
                    Font = Library.Font;
                    Text = '';
                    TextColor3 = self.IconColor or self.TextColor or Library.FontColor;
                    TextSize = math.max(Library.FontSize, 12);
                    TextXAlignment = Enum.TextXAlignment.Center;
                    TextYAlignment = Enum.TextYAlignment.Center;
                    Size = UDim2.fromOffset(16, 16);
                    ZIndex = self.ZIndex + 4;
                    Parent = self.Content;
                })
                Library:ApplyTextStroke(Icon)
                Library:AddToRegistry(Icon, {
                    TextColor3 = function()
                        return self.IconColor or self.TextColor or Library.FontColor
                    end;
                })
                AddOverlayPart(self, Icon, 'TextTransparency', 'Content', self.TextTransparency)
                self.IconObject = Icon
                table.insert(self.RowItems, 1, { Object = Icon })
            end

            local Target = self.IconObject
            self.Icon = IconName
            task.spawn(function()
                if not self.Destroyed and Target and Target.Parent then
                    Library:SetIcon(Target, IconName, Fallback or '')
                end
            end)
            if self.Resize then
                self:Resize()
            end
            return self
        end

        function Widget:AddLabel(Info)
            if self.Destroyed then
                return
            end
            local Config = type(Info) == 'table' and Info or { Text = tostring(Info or '') }
            local Label = Library:Create('TextLabel', {
                Name = Config.Name or 'Label';
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Font = Library.Font;
                Text = tostring(Config.Text or Config.Title or '');
                TextColor3 = Config.TextColor or Config.Color or Library.FontColor;
                TextSize = tonumber(Config.TextSize) or math.max(Library.FontSize - 2, 8);
                TextXAlignment = Config.TextXAlignment or Enum.TextXAlignment.Left;
                TextYAlignment = Enum.TextYAlignment.Center;
                Size = UDim2.fromOffset(0, 0);
                ZIndex = Config.ZIndex or (self.ZIndex + 4);
                Parent = Config.Parent or self.Content;
            })
            Library:ApplyTextStroke(Label)
            local LabelCorner = Label:FindFirstChildOfClass('UICorner')
            if LabelCorner then
                LabelCorner:Destroy()
            end
            if typeof(Config.Size) == 'UDim2' then
                Label.Size = Config.Size
                table.insert(self.RowItems, { Object = Label })
            else
                table.insert(self.RowItems, { Object = Label; Text = true })
            end
            if Config.Icon then
                local Icon = Library:Create('TextLabel', {
                    Name = 'Icon';
                    BackgroundTransparency = 1;
                    BorderSizePixel = 0;
                    Text = '';
                    TextColor3 = Config.TextColor or Config.Color or Library.FontColor;
                    TextSize = Label.TextSize;
                    Size = UDim2.fromOffset(14, 14);
                    ZIndex = Label.ZIndex;
                    Parent = Label.Parent;
                })
                Library:AddToRegistry(Icon, { TextColor3 = function() return Config.TextColor or Config.Color or Library.FontColor end })
                table.insert(self.RowItems, { Object = Icon })
                task.spawn(function()
                    if not self.Destroyed and Icon and Icon.Parent then
                        Library:SetIcon(Icon, Config.Icon, '')
                    end
                end)
            end
            if type(Config.Callback) == 'function' or type(Config.OnClick) == 'function' then
                Library:ConnectTap(Label, function()
                    Library:SafeCallback(Config.Callback or Config.OnClick, Label, self)
                end)
            end
            if self.Resize then
                self:Resize()
            end
            return Label
        end

        function Widget:AddButton(Info)
            if self.Destroyed then
                return
            end
            local Config = type(Info) == 'table' and Info or { Text = tostring(Info or '') }
            local Button = Library:Create('TextButton', {
                Name = Config.Name or 'Button';
                BackgroundColor3 = Config.BackgroundColor3 or Config.Color or Library.MainColor;
                BorderColor3 = Config.BorderColor3 or Library.OutlineColor;
                BorderMode = Enum.BorderMode.Inset;
                BorderSizePixel = 1;
                Position = Config.Position or UDim2.fromOffset(0, 0);
                Size = Config.Size or UDim2.fromOffset(tonumber(Config.Width) or 60, tonumber(Config.Height) or 16);
                Font = Library.Font;
                Text = tostring(Config.Text or '');
                TextColor3 = Config.TextColor or Library.FontColor;
                TextSize = tonumber(Config.TextSize) or math.max(Library.FontSize - 2, 8);
                AutoButtonColor = false;
                ZIndex = Config.ZIndex or (self.ZIndex + 4);
                Parent = Config.Parent or self.Content;
            })
            if not Config.BackgroundColor3 and not Config.Color then
                Library:AddToRegistry(Button, {
                    BackgroundColor3 = 'MainColor';
                    BorderColor3 = 'OutlineColor';
                    TextColor3 = 'FontColor';
                })
            end
            if Config.Place ~= false and not Config.Position then
                table.insert(self.RowItems, { Object = Button })
            end
            Library:ConnectTap(Button, function()
                local Callback = Config.Func or Config.Callback or Config.OnClick
                if type(Callback) == 'function' then
                    Library:SafeCallback(Callback, Button, self)
                end
            end)
            if type(Config.Builder) == 'function' then
                Library:SafeCallback(Config.Builder, Button, self)
            end
            if self.Resize then
                self:Resize()
            end
            return Button
        end

        function Widget:AddImage(Info)
            if self.Destroyed then
                return
            end
            local Config = type(Info) == 'table' and Info or { Image = tostring(Info or '') }
            local Image = Library:Create('ImageLabel', {
                Name = Config.Name or 'Image';
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Image = Config.Image or Config.ImageId or '';
                ImageColor3 = Config.ImageColor3 or Config.Color or Color3.new(1, 1, 1);
                ImageTransparency = Config.ImageTransparency or 0;
                ScaleType = Config.ScaleType or Enum.ScaleType.Fit;
                Size = Config.Size or UDim2.fromOffset(tonumber(Config.Width) or 16, tonumber(Config.Height) or 16);
                ZIndex = Config.ZIndex or (self.ZIndex + 4);
                Parent = Config.Parent or self.Content;
            })
            table.insert(self.RowItems, { Object = Image })
            if type(Config.Callback) == 'function' or type(Config.OnClick) == 'function' then
                Library:ConnectTap(Image, function()
                    Library:SafeCallback(Config.Callback or Config.OnClick, Image, self)
                end)
            end
            if self.Resize then
                self:Resize()
            end
            return Image
        end

        function Widget:AddFrame(Info)
            if self.Destroyed then
                return
            end
            local Config = type(Info) == 'table' and Info or {}
            local Frame = Library:Create('Frame', {
                Name = Config.Name or 'Custom';
                BackgroundColor3 = Config.BackgroundColor3 or Config.Color or Library.MainColor;
                BackgroundTransparency = Config.BackgroundTransparency or 0;
                BorderColor3 = Config.BorderColor3 or Library.OutlineColor;
                BorderMode = Enum.BorderMode.Inset;
                BorderSizePixel = Config.BorderSizePixel or 1;
                Position = Config.Position or UDim2.fromOffset(0, 0);
                Size = Config.Size or UDim2.fromOffset(tonumber(Config.Width) or 40, tonumber(Config.Height) or 16);
                ZIndex = Config.ZIndex or (self.ZIndex + 4);
                Parent = Config.Parent or self.Content;
            })
            if Config.Place ~= false and not Config.Position then
                table.insert(self.RowItems, { Object = Frame })
            end
            if type(Config.Builder) == 'function' then
                Library:SafeCallback(Config.Builder, Frame, self)
            end
            if type(Config.Children) == 'table' then
                for _, Child in next, Config.Children do
                    if typeof(Child) == 'Instance' then
                        Child.Parent = Frame
                    end
                end
            end
            if self.Resize then
                self:Resize()
            end
            return Frame
        end

        function Widget:AddModule(Module)
            if self.Destroyed or Module == nil then
                return
            end

            local Entry = {}
            local Host = self.Content or self.Outer
            local Mount = nil

            if type(Module) == 'function' then
                Mount = Module
            elseif type(Module) == 'table' then
                Entry.Module = Module
                Mount = Module.Mount or Module.Create or Module.Builder
                if Module.Parent == 'Screen' then
                    Host = self.Outer.Parent
                elseif Module.Parent == 'Outer' then
                    Host = self.Outer
                elseif Module.Parent == 'Inner' then
                    Host = self.Inner
                elseif typeof(Module.Parent) == 'Instance' then
                    Host = Module.Parent
                end
            end

            if type(Mount) == 'function' then
                local Result = Mount(Host, self)
                if typeof(Result) == 'Instance' then
                    Entry.Instance = Result
                end
            end

            table.insert(self.Modules, Entry)
            if self.Resize then
                self:Resize()
            end
            return Entry.Instance
        end

        function Widget:AddCustom(Func)
            return self:AddModule(Func)
        end

        function Widget:AddSpacer(Width)
            if self.Destroyed then
                return
            end
            local Spacer = Library:Create('Frame', {
                Name = 'Spacer';
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Size = UDim2.fromOffset(tonumber(Width) or 4, 1);
                Position = UDim2.fromOffset(0, 0);
                ZIndex = self.ZIndex + 2;
                Parent = self.Content;
            })
            table.insert(self.RowItems, { Object = Spacer })
            if self.Resize then
                self:Resize()
            end
            return Spacer
        end
    end

    local function BindOverlayInput(Widget, InputObject)
        InputObject.InputBegan:Connect(function(Input)
            if Widget.Destroyed or not Widget.Outer.Visible or not Library:IsTapInput(Input) then
                return
            end

            local CanDrag = Widget.Draggable == true and not Widget.Locked
            local CanClick = Widget.Clickable == true
            if not CanDrag and not CanClick then
                return
            end

            local StartPointer = Input.Position
            local StartOuterPosition = Widget.Outer.Position
            local Moved = false
            local Holding = true
            local HoldToken = {}
            Widget.HoldToken = HoldToken

            local DragRecord = nil
            if CanDrag then
                DragRecord = {
                    Widget = Widget;
                    Input = Input;
                    StartPointer = StartPointer;
                    StartOuterPosition = StartOuterPosition;
                    Moved = false;
                }
                ActiveOverlayDrag = DragRecord
            end

            if CanClick and (Widget.ClickMode or 'Once') == 'Hold' then
                local HoldTime = tonumber(Widget.HoldTime) or 0.4
                task.delay(HoldTime, function()
                    if Widget.Destroyed or not Holding or Moved or Widget.HoldToken ~= HoldToken then
                        return
                    end
                    if DragRecord and DragRecord.Moved then
                        return
                    end
                    Widget.HoldToken = nil
                    Holding = false
                    local Callback = Widget.HoldCallback or Widget.ClickCallback
                    Library:SafeCallback(Callback, Widget)
                end)
            end

            local ChangedConnection = InputService.InputChanged:Connect(function(Change)
                if Change ~= Input and Change.UserInputType ~= Enum.UserInputType.MouseMovement then
                    return
                end
                if (Change.Position - StartPointer).Magnitude > 3 then
                    Moved = true
                end
            end)

            local EndedConnection
            EndedConnection = Input.Changed:Connect(function()
                if Input.UserInputState ~= Enum.UserInputState.End then
                    return
                end
                EndedConnection:Disconnect()
                ChangedConnection:Disconnect()
                Holding = false
                Widget.HoldToken = nil

                if DragRecord and ActiveOverlayDrag == DragRecord then
                    ActiveOverlayDrag = nil
                end
                if DragRecord and DragRecord.Moved then
                    Moved = true
                end

                if Widget.Destroyed then
                    return
                end

                if Moved then
                    if DragRecord then
                        ClampOverlay(Widget)
                        Library:SafeCallback(Widget.Moved, Widget)
                    end
                    return
                end

                if not CanClick or (Widget.ClickMode or 'Once') == 'Hold' then
                    return
                end

                Widget:FireClick()
            end)
        end)
    end

    local function NewOverlayWidget(Config, Kind, DefaultBackground)
        local Widget = {
            Kind = Kind;
            Id = Config.Id or Config.Name;
            Destroyed = false;
            Parts = {};
            RowItems = {};
            Modules = {};
            ZIndex = tonumber(Config.ZIndex) or Library.OverlayConfig.ZIndex;
            Margin = tonumber(Config.Margin) or Library.OverlayConfig.Margin;
            EnterStyle = Config.Enter or Config.EnterStyle or Library.OverlayConfig.Enter;
            ExitStyle = Config.Exit or Config.ExitStyle or Library.OverlayConfig.Exit;
            EnterTime = tonumber(Config.EnterTime) or Library.OverlayConfig.EnterTime;
            ExitTime = tonumber(Config.ExitTime) or Library.OverlayConfig.ExitTime;
            Duration = tonumber(Config.Duration) or 0;
            Visible = Config.Visible ~= false;
            ClampToScreen = Config.ClampToScreen ~= false;
            DefaultBackground = DefaultBackground or 'MainColor';
            BackgroundColor = Config.BackgroundColor3 or Config.Color;
            BorderColor = Config.BorderColor3;
            TextColor = Config.TextColor;
            AccentColor = Config.AccentColor;
            Transparency = math.clamp(tonumber(Config.Transparency) or 0, 0, 1);
            TextTransparency = math.clamp(tonumber(Config.TextTransparency) or 0, 0, 1);
            Follow = false;
            Draggable = false;
            Locked = Config.Locked == true;
            Clickable = false;
            ToggleMode = Config.ToggleMode == true;
            Active = true;
            ClickMode = Config.ClickMode or 'Once';
            HoldTime = tonumber(Config.HoldTime) or 0.4;
            BasePosition = ToOverlayUDim2(Config.Position) or UDim2.fromOffset(10, 10);
            AnchorFraction = OverlayAnchors[Config.Anchor] or Vector2.zero;
            Offset = ToOverlayVector2(Config.Offset) or Vector2.zero;
            AnimOffset = Vector2.zero;
            AnimAlpha = 1;
            AnimScale = 1;
            ShownState = false;
            OnShown = Config.OnShow;
            OnHidden = Config.OnHide;
            Moved = Config.OnMove;
            ClickCallback = Config.OnClick or Config.Action;
            HoldCallback = Config.OnHold;
            ToggleCallback = Config.OnToggle;
        }

        local Gui = Config.Gui or Library.PopupGui or ScreenGui
        local Size = Config.Size
        if typeof(Size) ~= 'UDim2' then
            Size = UDim2.fromOffset(tonumber(Config.Width) or 100, tonumber(Config.Height) or 22)
        end

        local Outer = Library:Create('Frame', {
            Name = (type(Widget.Id) == 'string' and Widget.Id or Kind) .. '_Overlay';
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = Widget.BasePosition;
            Size = Size;
            Visible = false;
            ClipsDescendants = false;
            ZIndex = Widget.ZIndex;
            Parent = Gui;
        })
        Outer:SetAttribute('OverlayRoot', true)
        local AutoCorner = Outer:FindFirstChildOfClass('UICorner')
        if AutoCorner then
            AutoCorner:Destroy()
        end
        if typeof(Config.AnchorPoint) == 'Vector2' then
            Outer.AnchorPoint = Config.AnchorPoint
        end

        local Inner = Library:Create('Frame', {
            Name = 'Inner';
            BackgroundColor3 = Library[Widget.DefaultBackground] or Library.MainColor;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = Widget.ZIndex + 1;
            Parent = Outer;
        })
        Inner:SetAttribute('OverlayCorner', true)
        Inner:SetAttribute('OverlayPanelCorner', true)

        local Corner = Inner:FindFirstChildOfClass('UICorner')
        if not Corner then
            Corner = Library:Create('UICorner', { Parent = Inner })
        end
        Corner.CornerRadius = Library.CornerRadius or UDim.new(0, 3)

        local Stroke = Library:Create('UIStroke', {
            Name = 'Border';
            Color = Library.OutlineColor;
            Thickness = tonumber(Config.BorderThickness) or 1;
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
            Parent = Inner;
        })

        Library:AddToRegistry(Inner, {
            BackgroundColor3 = function()
                return Widget.BackgroundColor or Library[Widget.DefaultBackground or 'MainColor']
            end;
        })
        Library:AddToRegistry(Stroke, {
            Color = function()
                return Widget.BorderColor or Library.OutlineColor
            end;
        })

        local Scale = Library:Create('UIScale', { Scale = 1; Parent = Outer })

        local Hit = Library:Create('TextButton', {
            Name = 'Hit';
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            Text = '';
            AutoButtonColor = false;
            Visible = false;
            ZIndex = Widget.ZIndex + 10;
            Parent = Outer;
        })

        local Content = Library:Create('Frame', {
            Name = 'Content';
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 1, 0);
            ZIndex = Widget.ZIndex + 3;
            Parent = Inner;
        })
        local ContentCorner = Content:FindFirstChildOfClass('UICorner')
        if ContentCorner then
            ContentCorner:Destroy()
        end

        Widget.Outer = Outer
        Widget.Inner = Inner
        Widget.Corner = Corner
        Widget.Stroke = Stroke
        Widget.Scale = Scale
        Widget.Hit = Hit
        Widget.Content = Content
        Widget.Container = Content

        AddOverlayPart(Widget, Inner, 'BackgroundTransparency', 'Surface', Widget.Transparency)
        AddOverlayPart(Widget, Stroke, 'Transparency', 'Surface', Widget.Transparency)

        InitOverlayMethods(Widget)
        BindOverlayInput(Widget, Hit)

        return Widget
    end

    local function FinishOverlay(Widget, Config)
        Widget:Resize()
        if Widget.CornerRadius ~= nil and Widget.Inner then
            Library:SetCorner(Widget.Inner, Widget.CornerRadius)
        end
        ApplyWidgetColors(Widget)
        ApplyVisual(Widget)

        local PlaceByAnchor = not Widget.Follow and Config and Config.Anchor and not Config.Position
        if PlaceByAnchor then
            PlaceOverlayByAnchor(Widget)
        else
            ApplyPosition(Widget)
        end
        if Widget.ClampToScreen ~= false then
            ClampOverlay(Widget)
        end

        task.defer(function()
            if Widget.Destroyed then
                return
            end
            if PlaceByAnchor and not Widget.Follow then
                PlaceOverlayByAnchor(Widget)
            else
                ApplyPosition(Widget)
            end
            if Widget.ClampToScreen ~= false and Widget.Outer.Visible then
                ClampOverlay(Widget)
            end
        end)

        Library.Overlays[Widget] = true
        RefreshOverlayInput(Widget)

        if Widget.Visible then
            Widget:Show()
        else
            Widget.ShownState = false
            Widget.AnimAlpha = 1
            ApplyVisual(Widget)
        end
    end

    function Library:CreateIndicator(Config)
        Config = Config or {}
        if Library.Unloaded then
            return
        end

        local Shape = Config.Shape
        if Shape ~= 'Dot' and Shape ~= 'Pill' and Shape ~= 'Label' then
            Shape = (Config.Text ~= nil and Config.Text ~= '') and 'Pill' or 'Dot'
        end

        local Widget = NewOverlayWidget(Config, 'Indicator', Shape == 'Dot' and 'AccentColor' or 'MainColor')
        Widget.Shape = Shape
        Widget.Visible = Config.Visible ~= false
        Widget.ClickCallback = Config.OnClick or Config.Action
        Widget.OnShown = Config.OnShow
        Widget.OnHidden = Config.OnHide
        Widget.Moved = Config.OnMove
        Widget.TextValue = tostring(Config.Text or '')
        Widget.DotColor = Config.DotColor
        Widget.IconColor = Config.IconColor
        Widget.PaddingX = tonumber(Config.PaddingX or Config.Padding) or (Shape == 'Dot' and 0 or 7)
        Widget.PaddingY = tonumber(Config.PaddingY or Config.Padding) or (Shape == 'Dot' and 0 or 3)
        Widget.DotSize = tonumber(Config.DotSize) or (Shape == 'Dot' and 8 or 6)
        Widget.Draggable = Config.Draggable == true or (Config.Draggable == nil and Config.Floating == true)
        Widget.Clickable = Config.Clickable == true or type(Widget.ClickCallback) == 'function'
        Widget.ClickMode = Config.ClickMode or 'Once'
        Widget.HoldTime = tonumber(Config.HoldTime) or 0.4

        if typeof(Config.CornerRadius) == 'UDim' or tonumber(Config.CornerRadius) then
            Widget.CornerRadius = ToOverlayCorner(Config.CornerRadius)
        elseif Shape == 'Label' then
            Widget.CornerRadius = Library.CornerRadius or UDim.new(0, 3)
        else
            Widget.CornerRadius = UDim.new(1, 0)
        end
        Widget.Corner.CornerRadius = Widget.CornerRadius

        if Config.Parent and typeof(Config.Parent) == 'Instance' then
            Widget.ParentObject = Config.Parent
            Widget.Follow = true
            Widget.AnchorFraction = OverlayAnchors[Config.Anchor or 'TopRight'] or Vector2.new(1, 0)
            local Offset = ToOverlayVector2(Config.Offset)
            if not Offset and typeof(Config.Position) == 'UDim2' and Config.Position.X.Scale == 0 and Config.Position.Y.Scale == 0 then
                Offset = Vector2.new(Config.Position.X.Offset, Config.Position.Y.Offset)
            end
            Widget.Offset = Offset or Vector2.zero
        end

        if Shape ~= 'Label' then
            local Dot = Library:Create('Frame', {
                Name = 'Dot';
                BackgroundColor3 = Config.DotColor or Library.AccentColor;
                BorderSizePixel = 0;
                Size = UDim2.fromOffset(Widget.DotSize, Widget.DotSize);
                Position = UDim2.fromOffset(0, 0);
                ZIndex = Widget.ZIndex + 3;
                Parent = Widget.Content;
            })
            local DotCorner = Dot:FindFirstChildOfClass('UICorner')
            if not DotCorner then
                DotCorner = Library:Create('UICorner', { Parent = Dot })
            end
            DotCorner.CornerRadius = UDim.new(1, 0)
            Dot:SetAttribute('OverlayCorner', true)
            Library:AddToRegistry(Dot, {
                BackgroundColor3 = function()
                    return Widget.DotColor or Library.AccentColor
                end;
            })
            AddOverlayPart(Widget, Dot, 'BackgroundTransparency', 'Surface', Widget.Transparency)
            Widget.Dot = Dot
            table.insert(Widget.RowItems, { Object = Dot })
        end

        if Config.Icon then
            Widget:SetIcon(Config.Icon, Config.IconFallback)
        end

        local Label = CreateOverlayText(Widget, 'Label', Enum.TextXAlignment.Left)
        Label.Text = Widget.TextValue
        Label.TextSize = tonumber(Config.TextSize) or math.max(Library.FontSize - 2, 8)
        Widget.TextObject = Label
        if Shape ~= 'Dot' then
            table.insert(Widget.RowItems, { Object = Label; Text = true })
        else
            Label.Visible = false
        end

        local function Resize()
            if Widget.Destroyed then
                return
            end

            local Gap = 4
            local TotalWidth, MaxHeight = MeasureOverlayRow(Widget, Gap)
            local Width = TotalWidth + Widget.PaddingX * 2
            local Height = math.max(MaxHeight + Widget.PaddingY * 2, Shape == 'Dot' and Widget.DotSize or 0)

            if Widget.FixedSize then
                if Widget.FixedSize.X.Scale ~= 0 or Widget.FixedSize.Y.Scale ~= 0 then
                    return
                end
                Width = Widget.FixedSize.X.Offset
                Height = Widget.FixedSize.Y.Offset
            end

            Widget.Outer.Size = UDim2.fromOffset(math.max(Width, 1), math.max(Height, 1))
            LayoutOverlayRow(Widget, Widget.PaddingX, Gap, true)
            ApplyPosition(Widget)
            if Widget.ClampToScreen ~= false and Widget.Outer.Visible then
                ClampOverlay(Widget)
            end
        end
        Widget.Resize = Resize

        FinishOverlay(Widget, Config)
        return Widget
    end

    function Library:CreateStaticIndicator(Config)
        Config = Config or {}
        local NewConfig = {}
        for Key, Value in next, Config do
            NewConfig[Key] = Value
        end
        NewConfig.Floating = false
        return Library:CreateIndicator(NewConfig)
    end

    function Library:CreateFloatingIndicator(Config)
        Config = Config or {}
        local NewConfig = {}
        for Key, Value in next, Config do
            NewConfig[Key] = Value
        end
        NewConfig.Floating = true
        return Library:CreateIndicator(NewConfig)
    end

    local function BuildOverlayLabel(Config, Floating)
        Config = Config or {}
        if Library.Unloaded then
            return
        end

        local Widget = NewOverlayWidget(Config, 'Label', 'MainColor')
        Widget.Visible = Config.Visible ~= false
        Widget.ClickCallback = Config.OnClick or Config.Action
        Widget.OnShown = Config.OnShow
        Widget.OnHidden = Config.OnHide
        Widget.Moved = Config.OnMove
        Widget.TitleColor = Config.TitleColor
        Widget.ValueColor = Config.ValueColor
        Widget.IconColor = Config.IconColor
        Widget.Draggable = Floating
        if Config.Draggable ~= nil then
            Widget.Draggable = Config.Draggable == true
        end
        Widget.Locked = Config.Locked == true
        Widget.Clickable = Config.Clickable == true or type(Widget.ClickCallback) == 'function'
        Widget.PaddingX = tonumber(Config.PaddingX or Config.Padding) or 8
        Widget.PaddingY = tonumber(Config.PaddingY or Config.Padding) or 4
        Widget.CornerRadius = ToOverlayCorner(Config.CornerRadius, Library.CornerRadius or UDim.new(0, 3))
        Widget.Corner.CornerRadius = Widget.CornerRadius
        Widget.TextValue = tostring(Config.Text or '')
        Widget.TitleValue = tostring(Config.Title or '')
        Widget.ValueValue = tostring(Config.Value or '')

        local AccentSide = Config.AccentSide
        if Config.Accent == false or Config.ShowAccent == false then
            AccentSide = 'None'
        end
        if AccentSide == nil then
            AccentSide = 'Left'
        end
        Widget.AccentSide = AccentSide
        Widget.AccentThickness = tonumber(Config.AccentThickness) or 2

        if Config.Parent and typeof(Config.Parent) == 'Instance' then
            Widget.ParentObject = Config.Parent
            Widget.Follow = true
            Widget.AnchorFraction = OverlayAnchors[Config.Anchor or 'TopLeft'] or Vector2.zero
            local Offset = ToOverlayVector2(Config.Offset)
            if not Offset and typeof(Config.Position) == 'UDim2' and Config.Position.X.Scale == 0 and Config.Position.Y.Scale == 0 then
                Offset = Vector2.new(Config.Position.X.Offset, Config.Position.Y.Offset)
            end
            Widget.Offset = Offset or Vector2.zero
        end

        if AccentSide ~= 'None' then
            CreateOverlayAccentBar(Widget, AccentSide)
        end

        local TitleObject = CreateOverlayText(Widget, 'Title', Enum.TextXAlignment.Left)
        TitleObject.Text = Widget.TitleValue
        TitleObject.TextSize = tonumber(Config.TitleSize) or math.max(Library.FontSize - 2, 8)
        Widget.TitleObject = TitleObject
        table.insert(Widget.RowItems, { Object = TitleObject; Text = true })

        if Config.Icon then
            Widget:SetIcon(Config.Icon, Config.IconFallback)
        end

        local TextObject = CreateOverlayText(Widget, 'Label', Enum.TextXAlignment.Left)
        TextObject.Text = Widget.TextValue
        TextObject.TextSize = tonumber(Config.TextSize) or Library.FontSize
        Widget.TextObject = TextObject
        table.insert(Widget.RowItems, { Object = TextObject; Text = true })

        local ValueObject = CreateOverlayText(Widget, 'Value', Enum.TextXAlignment.Left)
        ValueObject.Text = Widget.ValueValue
        ValueObject.TextSize = tonumber(Config.ValueSize) or math.max(Library.FontSize - 1, 8)
        Widget.ValueObject = ValueObject
        table.insert(Widget.RowItems, { Object = ValueObject; Text = true })

        function Widget:SetTitle(Title)
            self.TitleValue = tostring(Title or '')
            if self.TitleObject then
                self.TitleObject.Text = self.TitleValue
            end
            if self.Resize then
                self:Resize()
            end
            return self
        end

        function Widget:SetValue(Value)
            self.ValueValue = tostring(Value or '')
            if self.ValueObject then
                self.ValueObject.Text = self.ValueValue
            end
            if self.Resize then
                self:Resize()
            end
            return self
        end

        function Widget:SetTitleColor(Color)
            if typeof(Color) ~= 'Color3' then
                return self
            end
            self.TitleColor = Color
            ApplyWidgetColors(self)
            return self
        end

        function Widget:SetValueColor(Color)
            if typeof(Color) ~= 'Color3' then
                return self
            end
            self.ValueColor = Color
            ApplyWidgetColors(self)
            return self
        end

        local function Resize()
            if Widget.Destroyed then
                return
            end

            local Gap = 4
            local TotalWidth, MaxHeight = MeasureOverlayRow(Widget, Gap)
            local HorizontalAccent = (Widget.AccentSide == 'Left' or Widget.AccentSide == 'Right') and (Widget.AccentThickness or 0) or 0
            local VerticalAccent = (Widget.AccentSide == 'Top' or Widget.AccentSide == 'Bottom') and (Widget.AccentThickness or 0) or 0
            local Width = TotalWidth + Widget.PaddingX * 2 + HorizontalAccent
            local Height = math.max(MaxHeight + Widget.PaddingY * 2, 20) + VerticalAccent

            if Widget.FixedSize then
                if Widget.FixedSize.X.Scale ~= 0 or Widget.FixedSize.Y.Scale ~= 0 then
                    return
                end
                Width = Widget.FixedSize.X.Offset
                Height = Widget.FixedSize.Y.Offset
            end

            Widget.Outer.Size = UDim2.fromOffset(math.max(Width, 1), math.max(Height, 1))
            local PadLeft = Widget.PaddingX + ((Widget.AccentSide == 'Left') and (Widget.AccentThickness or 0) or 0)
            LayoutOverlayRow(Widget, PadLeft, Gap, false)
            ApplyPosition(Widget)
            if Widget.ClampToScreen ~= false and Widget.Outer.Visible then
                ClampOverlay(Widget)
            end
        end
        Widget.Resize = Resize

        FinishOverlay(Widget, Config)
        return Widget
    end

    function Library:CreateFloatingLabel(Config)
        return BuildOverlayLabel(Config, true)
    end

    function Library:CreateStaticLabel(Config)
        return BuildOverlayLabel(Config, false)
    end

    function Library:CreateOnScreenButton(Config)
        Config = Config or {}
        if Library.Unloaded then
            return
        end

        local Widget = NewOverlayWidget(Config, 'Button', 'MainColor')
        Widget.Visible = Config.Visible ~= false
        Widget.ClickCallback = Config.OnClick or Config.Action
        Widget.HoldCallback = Config.OnHold
        Widget.ToggleCallback = Config.OnToggle
        Widget.OnShown = Config.OnShow
        Widget.OnHidden = Config.OnHide
        Widget.Moved = Config.OnMove
        Widget.TextValue = tostring(Config.Text or '')
        Widget.PaddingX = tonumber(Config.PaddingX or Config.Padding) or 12
        Widget.PaddingY = tonumber(Config.PaddingY or Config.Padding) or 5
        Widget.MinHeight = tonumber(Config.MinHeight) or 26
        Widget.IconColor = Config.IconColor
        Widget.CornerRadius = ToOverlayCorner(Config.CornerRadius, Library.CornerRadius or UDim.new(0, 3))
        Widget.Corner.CornerRadius = Widget.CornerRadius
        Widget.Draggable = Config.Draggable ~= false
        Widget.Locked = Config.Locked == true
        Widget.Clickable = true
        Widget.ClickMode = Config.ClickMode or 'Once'
        Widget.HoldTime = tonumber(Config.HoldTime) or 0.4
        Widget.ToggleMode = Config.ToggleMode == true
        Widget.Active = Config.Active == true or not Widget.ToggleMode

        if not Widget.ClickCallback then
            local TargetWindow = Config.Window or Config.ToggleWindow
            if TargetWindow == true or TargetWindow == 'Main' then
                Widget.ClickCallback = function()
                    Library:Toggle()
                end
            elseif type(TargetWindow) == 'table' and type(TargetWindow.Toggle) == 'function' then
                Widget.ClickCallback = function()
                    TargetWindow:Toggle()
                end
            end
        end

        if Config.Accent == false or Config.ShowAccent == false then
            Widget.AccentSide = 'None'
        else
            Widget.AccentSide = Config.AccentSide or 'Top'
            Widget.AccentThickness = tonumber(Config.AccentThickness) or 2
            CreateOverlayAccentBar(Widget, Widget.AccentSide)
        end

        if Config.Icon then
            Widget:SetIcon(Config.Icon, Config.IconFallback)
        end

        local Label = CreateOverlayText(Widget, 'Label', Enum.TextXAlignment.Center)
        Label.Text = Widget.TextValue
        Label.TextSize = tonumber(Config.TextSize) or Library.FontSize
        Widget.TextObject = Label
        table.insert(Widget.RowItems, { Object = Label; Text = true })

        local function Resize()
            if Widget.Destroyed then
                return
            end

            local Gap = 4
            local TotalWidth, MaxHeight = MeasureOverlayRow(Widget, Gap)
            local Width = TotalWidth + Widget.PaddingX * 2
            local Height = math.max(MaxHeight + Widget.PaddingY * 2, Widget.MinHeight or 0)

            if Widget.FixedSize then
                if Widget.FixedSize.X.Scale ~= 0 or Widget.FixedSize.Y.Scale ~= 0 then
                    return
                end
                Width = Widget.FixedSize.X.Offset
                Height = Widget.FixedSize.Y.Offset
            end

            Widget.Outer.Size = UDim2.fromOffset(math.max(Width, 1), math.max(Height, 1))
            LayoutOverlayRow(Widget, Widget.PaddingX, Gap, true)
            ApplyPosition(Widget)
            if Widget.ClampToScreen ~= false and Widget.Outer.Visible then
                ClampOverlay(Widget)
            end
        end
        Widget.Resize = Resize

        FinishOverlay(Widget, Config)
        return Widget
    end

    function Library:GetOverlay(Id)
        for Widget in next, Library.Overlays do
            if Widget.Id == Id then
                return Widget
            end
        end
    end

    function Library:GetOverlays()
        return Library.Overlays
    end

    Library:TrackedConnect(InputService.InputChanged, function(Input)
        local Drag = ActiveOverlayDrag
        if not Drag then
            return
        end
        if Input.UserInputType ~= Enum.UserInputType.MouseMovement and Input ~= Drag.Input then
            return
        end

        local Delta = Input.Position - Drag.StartPointer
        if Delta.Magnitude > 3 then
            Drag.Moved = true
        end
        if not Drag.Moved then
            return
        end

        local Widget = Drag.Widget
        if Widget.Destroyed then
            ActiveOverlayDrag = nil
            return
        end

        Widget.Follow = false
        local Base = Drag.StartOuterPosition
        Widget.BasePosition = UDim2.new(Base.X.Scale, Base.X.Offset + Delta.X, Base.Y.Scale, Base.Y.Offset + Delta.Y)
        ApplyPosition(Widget)
    end)

    Library:TrackedConnect(InputService.InputEnded, function(Input)
        local Drag = ActiveOverlayDrag
        if not Drag then
            return
        end
        if Input ~= Drag.Input and Input.UserInputType ~= Drag.Input.UserInputType then
            return
        end
        ActiveOverlayDrag = nil
    end)

    Library:GiveSignal(RenderStepped:Connect(function()
        for Widget in next, Library.Overlays do
            if not Widget.Destroyed and Widget.Outer and Widget.Outer.Parent and Widget.Outer.Visible then
                ApplyPosition(Widget)
                if Widget.ClampToScreen ~= false then
                    ClampOverlay(Widget)
                end
            end
        end
    end))
end

do
    Library.NotificationArea = Library:Create('Frame', {
        BackgroundTransparency = 1;
        Position = UDim2.new(0, Library.NotifyConfig.PositionX, 0, Library.NotifyConfig.PositionY);
        Size = UDim2.new(0, Library.NotifyConfig.Width or Library.NotifyConfig.MaxWidth or 420, 1, -Library.NotifyConfig.PositionY);
        ZIndex = 100;
        Parent = ScreenGui;
    });
    Library.NotifLayout = Library:Create('UIListLayout', {
        Padding = UDim.new(0, 4);
        FillDirection = Enum.FillDirection.Vertical;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Parent = Library.NotificationArea;
    });
    local function Library_UpdateNotifAlignment()
        local cfg = Library.NotifyConfig
        local area = Library.NotificationArea
        local layout = Library.NotifLayout

        area.Size = UDim2.new(0, cfg.Width or cfg.MaxWidth or 420, 1, -cfg.PositionY)

        local align = cfg.Alignment or 'Left'
        if align == 'Left' then
            layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
            area.AnchorPoint = Vector2.new(0, 0)
            area.Position = UDim2.new(0, cfg.PositionX, 0, cfg.PositionY)
        elseif align == 'Right' then
            layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
            area.AnchorPoint = Vector2.new(1, 0)
            area.Position = UDim2.new(1, -cfg.PositionX, 0, cfg.PositionY)
        elseif align == 'Center' then
            layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
            area.AnchorPoint = Vector2.new(0.5, 0)
            area.Position = UDim2.new(0.5, cfg.PositionX, 0, cfg.PositionY)
        end

        if cfg.Vertical == 'Bottom' then
            area.AnchorPoint = Vector2.new(area.AnchorPoint.X, 1)
            area.Position = UDim2.new(area.Position.X.Scale, area.Position.X.Offset, 1, -cfg.PositionY)
            area.Size = UDim2.new(0, cfg.Width or cfg.MaxWidth or 420, 1, -cfg.PositionY)
            layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
        else
            layout.VerticalAlignment = Enum.VerticalAlignment.Top
        end
    end
    Library.UpdateNotifAlignment = Library_UpdateNotifAlignment
    Library_UpdateNotifAlignment()

    local function GetWatermarkSurfaceColor()
        if Library:GetSkinOption('WatermarkStyle', 'Default') == 'Modern' then
            return GetRoleColor('WindowColor')
        end
        return Library.MainColor
    end

    local WatermarkOuter = Library:Create('Frame', {
        BackgroundTransparency = 1;
        Position = UDim2.fromOffset(10, 10);
        Size = UDim2.new(0, 213, 0, 20);
        ZIndex = 200;
        Visible = false;
        Parent = ScreenGui;
    });

    local WatermarkInner = Library:Create('Frame', {
        BackgroundColor3 = Library.MainColor;
        BorderSizePixel = 0;
        ClipsDescendants = true;
        Size = UDim2.new(1, 0, 1, 0);
        ZIndex = 201;
        Parent = WatermarkOuter;
    });
    local WatermarkStroke = Library:Create('UIStroke', {
        Color = Library.AccentColor;
        Thickness = 0.5;
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
        Parent = WatermarkInner;
    });
    Library:AddToRegistry(WatermarkInner, {
        BackgroundColor3 = GetWatermarkSurfaceColor
    });
    Library:AddToRegistry(WatermarkStroke, {
        Color = 'AccentColor'
    });
    local InnerFrame = Library:Create('Frame', {
        BackgroundColor3 = Library.MainColor;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 1, 0, 1);
        Size = UDim2.new(1, -2, 1, -2);
        ZIndex = 202;
        Parent = WatermarkInner;
    });
    Library:AddToRegistry(InnerFrame, {
        BackgroundColor3 = 'MainColor'
    });
    local WatermarkLabel = Library:CreateLabel({
        Position = UDim2.new(0, 5, 0, 0);
        Size = UDim2.new(1, -4, 1, 0);
        TextSize = Library.FontSize;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextTruncate = Enum.TextTruncate.AtEnd;
        ZIndex = 204;
        Parent = InnerFrame;
    });
    local VersionBadge = Library:Create('Frame', {
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        AnchorPoint = Vector2.new(0, 0.5);
        Size = UDim2.fromOffset(40, 14);
        Visible = false;
        ZIndex = 205;
        Parent = InnerFrame;
    });
    local VersionLabel = Library:CreateLabel({
        Position = UDim2.new(0, 0, 0, 0);
        Size = UDim2.new(1, 0, 1, 0);
        Text = '';
        TextSize = 8;
        TextXAlignment = Enum.TextXAlignment.Center;
        TextYAlignment = Enum.TextYAlignment.Center;
        ZIndex = 206;
        Parent = VersionBadge;
    });
    Library.RegistryMap[VersionLabel].Properties.TextColor3 = function()
        return Library.FontColor:Lerp(Library.BackgroundColor, 0.16)
    end
    local UserIcon = Library:CreateIcon('user', {
        AnchorPoint = Vector2.new(0, 0.5);
        Size = UDim2.fromOffset(10, 10);
        TextSize = 10;
        Visible = false;
        ZIndex = 205;
        Parent = InnerFrame;
    }, '◉');
    Library.RegistryMap[UserIcon].Properties.TextColor3 = function()
        return Library.FontColor:Lerp(Library.BackgroundColor, 0.16)
    end
    local UserLabel = Library:CreateLabel({
        Size = UDim2.new(0, 0, 1, 0);
        Text = '';
        TextSize = 9;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextYAlignment = Enum.TextYAlignment.Center;
        Visible = false;
        ZIndex = 205;
        Parent = InnerFrame;
    });
    Library.RegistryMap[UserLabel].Properties.TextColor3 = function()
        return Library.FontColor:Lerp(Library.BackgroundColor, 0.16)
    end
    local VerifiedIcon = Library:CreateIcon('badge-check', {
        AnchorPoint = Vector2.new(0, 0.5);
        Size = UDim2.fromOffset(10, 10);
        TextSize = 10;
        Visible = false;
        ZIndex = 205;
        Parent = InnerFrame;
    }, '✓');
    Library.RegistryMap[VerifiedIcon].Properties.TextColor3 = function()
        return Library.AccentColor:Lerp(Library.BackgroundColor, 0.2)
    end
    VerifiedIcon.TextColor3 = Library.AccentColor:Lerp(Library.BackgroundColor, 0.2)
    local ClockIcon = Library:CreateIcon('clock', {
        AnchorPoint = Vector2.new(0, 0.5);
        Size = UDim2.fromOffset(10, 10);
        TextSize = 10;
        Visible = false;
        ZIndex = 205;
        Parent = InnerFrame;
    }, '◷');
    Library.RegistryMap[ClockIcon].Properties.TextColor3 = function()
        return Library.FontColor:Lerp(Library.BackgroundColor, 0.38)
    end
    local TimeLabel = Library:CreateLabel({
        Size = UDim2.new(0, 0, 1, 0);
        Text = '';
        TextSize = 9;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextYAlignment = Enum.TextYAlignment.Center;
        Visible = false;
        ZIndex = 205;
        Parent = InnerFrame;
    });
    Library.RegistryMap[TimeLabel].Properties.TextColor3 = function()
        return Library.FontColor:Lerp(Library.BackgroundColor, 0.38)
    end
    local CalendarIcon = Library:CreateIcon('calendar', {
        AnchorPoint = Vector2.new(0, 0.5);
        Size = UDim2.fromOffset(10, 10);
        TextSize = 10;
        Visible = false;
        ZIndex = 205;
        Parent = InnerFrame;
    }, '▦');
    Library.RegistryMap[CalendarIcon].Properties.TextColor3 = function()
        return Library.FontColor:Lerp(Library.BackgroundColor, 0.38)
    end
    local DateLabel = Library:CreateLabel({
        Size = UDim2.new(0, 0, 1, 0);
        Text = '';
        TextSize = 9;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextYAlignment = Enum.TextYAlignment.Center;
        Visible = false;
        ZIndex = 205;
        Parent = InnerFrame;
    });
    Library.RegistryMap[DateLabel].Properties.TextColor3 = function()
        return Library.FontColor:Lerp(Library.BackgroundColor, 0.38)
    end
    local ActivityIcon = Library:CreateIcon('activity', {
        AnchorPoint = Vector2.new(0, 0.5);
        Size = UDim2.fromOffset(10, 10);
        TextSize = 10;
        Visible = false;
        ZIndex = 205;
        Parent = InnerFrame;
    }, '∿');
    Library.RegistryMap[ActivityIcon].Properties.TextColor3 = function()
        return Library.FontColor:Lerp(Library.BackgroundColor, 0.38)
    end
    local FpsLabel = Library:CreateLabel({
        Size = UDim2.new(0, 0, 1, 0);
        Text = '';
        TextSize = 9;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextYAlignment = Enum.TextYAlignment.Center;
        Visible = false;
        ZIndex = 205;
        Parent = InnerFrame;
    });
    Library.RegistryMap[FpsLabel].Properties.TextColor3 = function()
        return Library.FontColor:Lerp(Library.BackgroundColor, 0.38)
    end
    local WifiIcon = Library:CreateIcon('wifi', {
        AnchorPoint = Vector2.new(0, 0.5);
        Size = UDim2.fromOffset(10, 10);
        TextSize = 10;
        Visible = false;
        ZIndex = 205;
        Parent = InnerFrame;
    }, '≋');
    Library.RegistryMap[WifiIcon].Properties.TextColor3 = function()
        return Library.FontColor:Lerp(Library.BackgroundColor, 0.38)
    end
    local PingLabel = Library:CreateLabel({
        Size = UDim2.new(0, 0, 1, 0);
        Text = '';
        TextSize = 9;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextYAlignment = Enum.TextYAlignment.Center;
        Visible = false;
        ZIndex = 205;
        Parent = InnerFrame;
    });
    Library.RegistryMap[PingLabel].Properties.TextColor3 = function()
        return Library.FontColor:Lerp(Library.BackgroundColor, 0.38)
    end
    local UsersIcon = Library:CreateIcon('users', {
        AnchorPoint = Vector2.new(0, 0.5);
        Size = UDim2.fromOffset(10, 10);
        TextSize = 10;
        Visible = false;
        ZIndex = 205;
        Parent = InnerFrame;
    }, '👥');
    Library.RegistryMap[UsersIcon].Properties.TextColor3 = function()
        return Library.FontColor:Lerp(Library.BackgroundColor, 0.38)
    end
    local PlayersLabel = Library:CreateLabel({
        Size = UDim2.new(0, 0, 1, 0);
        Text = '';
        TextSize = 9;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextYAlignment = Enum.TextYAlignment.Center;
        Visible = false;
        ZIndex = 205;
        Parent = InnerFrame;
    });
    Library.RegistryMap[PlayersLabel].Properties.TextColor3 = function()
        return Library.FontColor:Lerp(Library.BackgroundColor, 0.38)
    end
    local UserSeparator = Library:Create('Frame', {
        BackgroundColor3 = Library.OutlineColor;
        BorderSizePixel = 0;
        AnchorPoint = Vector2.new(0, 0.5);
        Size = UDim2.fromOffset(1, 12);
        Visible = false;
        ZIndex = 205;
        Parent = InnerFrame;
    });
    Library:AddToRegistry(UserSeparator, {
        BackgroundColor3 = function()
            return Library.OutlineColor
        end
    });
    local ClockSeparator = Library:Create('Frame', {
        BackgroundColor3 = Library.OutlineColor;
        BorderSizePixel = 0;
        AnchorPoint = Vector2.new(0, 0.5);
        Size = UDim2.fromOffset(1, 12);
        Visible = false;
        ZIndex = 205;
        Parent = InnerFrame;
    });
    Library:AddToRegistry(ClockSeparator, {
        BackgroundColor3 = function()
            return Library.OutlineColor
        end
    });
    Library.Watermark = WatermarkOuter;
    Library.WatermarkText = WatermarkLabel;
    Library.WatermarkInner = WatermarkInner;
    Library.WatermarkStroke = WatermarkStroke;
    Library.WatermarkInnerFrame = InnerFrame;
    Library.WatermarkVersionBadge = VersionBadge;
    Library.WatermarkVersionLabel = VersionLabel;
    Library.WatermarkUserIcon = UserIcon;
    Library.WatermarkUserLabel = UserLabel;
    Library.WatermarkVerifiedIcon = VerifiedIcon;
    Library.WatermarkClockIcon = ClockIcon;
    Library.WatermarkTimeLabel = TimeLabel;
    Library.WatermarkCalendarIcon = CalendarIcon;
    Library.WatermarkDateLabel = DateLabel;
    Library.WatermarkUserSeparator = UserSeparator;
    Library.WatermarkClockSeparator = ClockSeparator;
    Library.WatermarkActivityIcon = ActivityIcon;
    Library.WatermarkFpsLabel = FpsLabel;
    Library.WatermarkWifiIcon = WifiIcon;
    Library.WatermarkPingLabel = PingLabel;
    Library.WatermarkUsersIcon = UsersIcon;
    Library.WatermarkPlayersLabel = PlayersLabel;
    Library:MakeDraggable(Library.Watermark);

    local KeybindOuter = Library:Create('Frame', {
        AnchorPoint = Vector2.new(0, 0.5);
        BorderColor3 = Color3.new(0, 0, 0);
        Position = UDim2.new(0, 10, 0.5, 0);
        Size = UDim2.new(0, 210, 0, 20);
        Visible = false;
        ZIndex = 100;
        Parent = ScreenGui;
    });
    Library:ApplyGlow(KeybindOuter);

    local KeybindInner = Library:Create('Frame', {
        BackgroundColor3 = Library.MainColor;
        BorderColor3 = Library.OutlineColor;
        BorderMode = Enum.BorderMode.Inset;
        Size = UDim2.new(1, 0, 1, 0);
        ZIndex = 101;
        Parent = KeybindOuter;
    });
    Library:AddToRegistry(KeybindInner, {
        BackgroundColor3 = function()
            if Library:GetSkinOption('KeybindStyle', 'Default') == 'Modern' then
                return GetRoleColor('WindowColor')
            end
            return Library.MainColor
        end;
        BorderColor3 = 'OutlineColor';
    }, true);
    local ColorFrame = Library:Create('Frame', {
        BackgroundColor3 = Library.AccentColor;
        BorderSizePixel = 0;
        Size = UDim2.new(1, 0, 0, 2);
        ZIndex = 102;
        Parent = KeybindInner;
    });
    Library:AddToRegistry(ColorFrame, {
        BackgroundColor3 = 'AccentColor';
    }, true);
    local KeybindIcon = Library:CreateIcon('keyboard', {
        Position = UDim2.new(0, 8, 0, 14);
        AnchorPoint = Vector2.new(0, 0.5);
        Size = UDim2.fromOffset(12, 12);
        TextSize = 11;
        Visible = false;
        ZIndex = 104;
        Parent = KeybindInner;
    }, '⌨');
    Library:AddToRegistry(KeybindIcon, {
        TextColor3 = 'FontColor';
    });
    local KeybindLabel = Library:CreateLabel({
        Size = UDim2.new(1, 0, 0, 20);
        Position = UDim2.fromOffset(5, 2),
        TextXAlignment = Enum.TextXAlignment.Left,

        Text = 'Keybinds';
        ZIndex = 104;
        Parent = KeybindInner;
    });
    local KeybindCountLabel = Library:CreateLabel({
        Position = UDim2.new(1, 8, 0, 0);
        Size = UDim2.new(0, 54, 0, 28);
        Text = '[0 / 0]';
        TextSize = 13;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextYAlignment = Enum.TextYAlignment.Center;
        Visible = false;
        ZIndex = 104;
        Parent = KeybindInner;
    });
    Library:AddToRegistry(KeybindCountLabel, {
        TextColor3 = function()
            if Library:GetSkinOption('KeybindStyle', 'Default') == 'Modern' then
                return Library.FontColor
            end
            return Library.FontColor:Lerp(Library.BackgroundColor, 0.35)
        end
    });
    local KeybindContainer = Library:Create('Frame', {
        BackgroundTransparency = 1;
        Size = UDim2.new(1, 0, 1, -20);
        Position = UDim2.new(0, 0, 0, 20);
        ZIndex = 1;
        Parent = KeybindInner;
    });
    Library:Create('UIListLayout', {
        FillDirection = Enum.FillDirection.Vertical;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Parent = KeybindContainer;
    });
    local KeybindPadding = Library:Create('UIPadding', {
        PaddingLeft = UDim.new(0, 5),
        Parent = KeybindContainer,
    })
    local KeybindEmpty = Library:CreateLabel({
        Size = UDim2.new(1, 0, 0, 20);
        Text = 'No keybinds assigned';
        TextSize = 10;
        TextXAlignment = Enum.TextXAlignment.Left;
        Visible = false;
        ZIndex = 104;
        Parent = KeybindContainer;
    });
    Library:AddToRegistry(KeybindEmpty, {
        TextColor3 = function()
            return Library.FontColor:Lerp(Library.BackgroundColor, 0.45)
        end
    });

    Library.KeybindFrame = KeybindOuter;
    Library.KeybindInner = KeybindInner;
    Library.KeybindContainer = KeybindContainer;
    Library.KeybindLabel = KeybindLabel;
    Library.KeybindIcon = KeybindIcon;
    Library.KeybindCountLabel = KeybindCountLabel;
    Library.KeybindEmpty = KeybindEmpty;
    Library.KeybindColorFrame = ColorFrame
    Library.KeybindPadding = KeybindPadding
    Library:MakeDraggable(KeybindOuter);

    local WatermarkMonths = { 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec' }

    function Library:UpdateWatermarkClock()
        local Now = os.date('*t', os.time()) or {}
        if Library.WatermarkTimeLabel then
            Library.WatermarkTimeLabel.Text = string.format('%02d:%02d:%02d', tonumber(Now.hour) or 0, tonumber(Now.min) or 0, tonumber(Now.sec) or 0)
        end
        if Library.WatermarkDateLabel then
            Library.WatermarkDateLabel.Text = string.format('%d %s %d', tonumber(Now.day) or 1, WatermarkMonths[tonumber(Now.month) or 1] or 'Jan', tonumber(Now.year) or 1970)
        end
    end

    Library.WatermarkFPS = 60
    Library.WatermarkPing = 0
    Library.WatermarkLiveFrames = 0
    Library.WatermarkLiveAccum = 0
    Library.WatermarkPlayerDisplay = nil
    Library.WatermarkPlayerLimit = 0
    Library.WatermarkPlayerTarget = nil
    Library.WatermarkPlayerAnim = nil

    local function GetServerPlayerCount()
        local Ok, List = pcall(function()
            return Players:GetPlayers()
        end)
        if Ok and type(List) == 'table' then
            return #List
        end
        return 0
    end

    local function GetServerPlayerLimit()
        local Ok, MaxPlayers = pcall(function()
            return Players.MaxPlayers
        end)
        local Limit = Ok and tonumber(MaxPlayers) or 0
        return Limit or 0
    end

    function Library:GetWatermarkPlayerText()
        local Count = math.floor((tonumber(Library.WatermarkPlayerDisplay) or 0) + 0.5)
        local Limit = tonumber(Library.WatermarkPlayerLimit) or 0
        if Limit > 0 then
            return string.format('%d/%d', Count, Limit)
        end
        return string.format('%d', Count)
    end

    function Library:RefreshWatermarkPlayers(Animate, CountOverride)
        local Count = tonumber(CountOverride)
        if Count == nil then
            Count = GetServerPlayerCount()
        end
        Library.WatermarkPlayerLimit = GetServerPlayerLimit()
        local Old = Library.WatermarkPlayerTarget
        Library.WatermarkPlayerTarget = Count
        if Old == nil or Library.WatermarkPlayerDisplay == nil then
            Library.WatermarkPlayerDisplay = Count
            Library.WatermarkPlayerAnim = nil
        elseif Old ~= Count then
            if Animate == false then
                Library.WatermarkPlayerDisplay = Count
                Library.WatermarkPlayerAnim = nil
            else
                local Current = tonumber(Library.WatermarkPlayerDisplay) or Old
                Library.WatermarkPlayerAnim = {
                    From = Current;
                    To = Count;
                    Elapsed = 0;
                    Duration = 0.45;
                }
            end
        end
    end

    function Library:UpdateWatermarkLive(DeltaTime)
        local FrameTime = tonumber(DeltaTime)
        if not FrameTime or FrameTime < 0 then
            FrameTime = 0
        end
        Library.WatermarkLiveFrames = (Library.WatermarkLiveFrames or 0) + 1
        Library.WatermarkLiveAccum = (Library.WatermarkLiveAccum or 0) + FrameTime
        local Changed = false
        if Library.WatermarkLiveAccum >= 1 then
            local Seconds = Library.WatermarkLiveAccum
            Library.WatermarkFPS = math.floor((Library.WatermarkLiveFrames / Seconds) + 0.5)
            Library.WatermarkLiveFrames = 0
            Library.WatermarkLiveAccum = 0
            local Ok, Ping = pcall(function()
                local Network = game:GetService('Stats').Network
                return tonumber(Network.ServerStatsItem['Data Ping']:GetValue())
            end)
            if Ok and Ping then
                Library.WatermarkPing = math.floor(Ping + 0.5)
            end
            Changed = true
        end
        local Anim = Library.WatermarkPlayerAnim
        if Anim then
            Anim.Elapsed = Anim.Elapsed + FrameTime
            local Alpha = math.clamp(Anim.Elapsed / Anim.Duration, 0, 1)
            local Eased = 1 - (1 - Alpha) ^ 3
            local Value = Anim.From + (Anim.To - Anim.From) * Eased
            local Rounded = math.floor(Value + 0.5)
            local Previous = math.floor((tonumber(Library.WatermarkPlayerDisplay) or Value) + 0.5)
            Library.WatermarkPlayerDisplay = Value
            if Alpha >= 1 then
                Library.WatermarkPlayerDisplay = Anim.To
                Library.WatermarkPlayerAnim = nil
            end
            if Rounded ~= Previous then
                Changed = true
            end
        end
        return Changed
    end

    function Library:FitWatermark()
        if Library.Unloaded or not Library.Watermark or not Library.WatermarkText then
            return
        end
        local Label = Library.WatermarkText
        local TitleText = tostring(Library.WatermarkTitle or Label.Text or '')
        local Modern = Library:GetSkinOption('WatermarkStyle', 'Default') == 'Modern'
        local Info = type(Library.WatermarkInfo) == 'table' and Library.WatermarkInfo or nil
        local Structured = Modern and Info ~= nil
        local ShowVersion = Structured and type(Info.Version) == 'string' and Info.Version ~= ''
        local ShowUser = Structured and type(Info.User) == 'string' and Info.User ~= ''
        local ShowVerified = ShowUser and Info.Verified == true
        local ShowClock = Structured and Info.ShowClock ~= false
        local ShowDate = Structured and Info.ShowDate ~= false
        local ShowModernFPS = Structured and Info.ShowFPS == true
        local ShowModernPing = Structured and Info.ShowPing == true
        local ShowModernPlayers = Structured and Info.ShowPlayers == true

        local ShowUserSeparator = Structured and ShowVersion and ShowUser
        local ShowClockSeparator = Structured and ShowUser and (ShowClock or ShowDate)

        VersionBadge.Visible = ShowVersion
        UserIcon.Visible = ShowUser
        UserLabel.Visible = ShowUser
        VerifiedIcon.Visible = ShowVerified
        ClockIcon.Visible = ShowClock
        TimeLabel.Visible = ShowClock
        CalendarIcon.Visible = ShowDate
        DateLabel.Visible = ShowDate
        UserSeparator.Visible = ShowUserSeparator
        ClockSeparator.Visible = ShowClockSeparator
        ActivityIcon.Visible = ShowModernFPS
        FpsLabel.Visible = ShowModernFPS
        WifiIcon.Visible = ShowModernPing
        PingLabel.Visible = ShowModernPing
        UsersIcon.Visible = ShowModernPlayers
        PlayersLabel.Visible = ShowModernPlayers

        local function Measure(Value, Font, FontSize)
            local Width = Library:GetTextBounds(Value, Font, FontSize)
            return math.ceil(tonumber(Width) or (#tostring(Value) * FontSize * 0.6))
        end

        if Structured then
            Label.Text = TitleText
            if ShowVersion then
                VersionLabel.Text = tostring(Info.Version)
            end
            if ShowUser then
                UserLabel.Text = tostring(Info.User)
            end
            Library:UpdateWatermarkClock()

            local PrimaryMuted = Library.FontColor:Lerp(Library.BackgroundColor, 0.16)
            local Secondary = Library.FontColor:Lerp(Library.BackgroundColor, 0.38)
            VersionLabel.TextColor3 = PrimaryMuted
            UserIcon.TextColor3 = PrimaryMuted
            UserLabel.TextColor3 = PrimaryMuted
            VerifiedIcon.TextColor3 = Library.AccentColor:Lerp(Library.BackgroundColor, 0.2)
            ClockIcon.TextColor3 = Secondary
            TimeLabel.TextColor3 = Secondary
            CalendarIcon.TextColor3 = Secondary
            DateLabel.TextColor3 = Secondary
            UserSeparator.BackgroundColor3 = Library.OutlineColor
            ClockSeparator.BackgroundColor3 = Library.OutlineColor
            ActivityIcon.TextColor3 = Secondary
            FpsLabel.TextColor3 = Secondary
            WifiIcon.TextColor3 = Secondary
            PingLabel.TextColor3 = Secondary
            UsersIcon.TextColor3 = Secondary
            PlayersLabel.TextColor3 = Secondary
            if ShowModernPlayers and Library.WatermarkPlayerDisplay == nil then
                Library:RefreshWatermarkPlayers(false)
            end

            local X = 12
            local TitleWidth = Measure(TitleText, Label.Font, Label.TextSize)
            Label.Position = UDim2.new(0, X, 0, 0)
            Label.Size = UDim2.new(0, TitleWidth + 3, 1, 0)
            X = X + TitleWidth + 6

            if ShowVersion then
                VersionLabel.Font = ResolveFont('GothamBold')
                VersionLabel.TextSize = 8
                local VersionWidth = math.max(Measure(VersionLabel.Text, VersionLabel.Font, VersionLabel.TextSize) + 2, 8)
                VersionBadge.Position = UDim2.new(0, X, 0.5, 0)
                VersionBadge.Size = UDim2.fromOffset(VersionWidth, 14)
                X = X + VersionWidth + 6
            end

            if ShowUserSeparator then
                UserSeparator.Position = UDim2.new(0, X, 0.5, 0)
                X = X + 7
            end

            if ShowUser then
                UserLabel.Font = Library.Font
                UserLabel.TextSize = 9
                local UserWidth = Measure(UserLabel.Text, UserLabel.Font, UserLabel.TextSize) + 2
                UserIcon.Position = UDim2.new(0, X, 0.5, 0)
                X = X + 12
                UserLabel.Position = UDim2.new(0, X, 0, 0)
                UserLabel.Size = UDim2.new(0, UserWidth, 1, 0)
                X = X + UserWidth + 1
                if ShowVerified then
                    VerifiedIcon.Position = UDim2.new(0, X, 0.5, 0)
                    X = X + 12
                end
                X = X + 6
            end

            if ShowClockSeparator then
                ClockSeparator.Position = UDim2.new(0, X, 0.5, 0)
                X = X + 7
            end

            if ShowClock then
                TimeLabel.Font = Library.Font
                TimeLabel.TextSize = 9
                ClockIcon.Position = UDim2.new(0, X, 0.5, 0)
                X = X + 12
                local TimeWidth = Measure(TimeLabel.Text, TimeLabel.Font, TimeLabel.TextSize) + 2
                TimeLabel.Position = UDim2.new(0, X, 0, 0)
                TimeLabel.Size = UDim2.new(0, TimeWidth, 1, 0)
                X = X + TimeWidth + 6
            end

            if ShowDate then
                DateLabel.Font = Library.Font
                DateLabel.TextSize = 9
                CalendarIcon.Position = UDim2.new(0, X, 0.5, 0)
                X = X + 12
                local DateWidth = Measure(DateLabel.Text, DateLabel.Font, DateLabel.TextSize) + 2
                DateLabel.Position = UDim2.new(0, X, 0, 0)
                DateLabel.Size = UDim2.new(0, DateWidth, 1, 0)
                X = X + DateWidth + 2
            end

            if ShowModernFPS or ShowModernPing or ShowModernPlayers then
                X = X + 4
            end
            if ShowModernFPS then
                FpsLabel.Font = Library.Font
                FpsLabel.TextSize = 9
                FpsLabel.Text = string.format('%d FPS', tonumber(Library.WatermarkFPS) or 0)
                ActivityIcon.Position = UDim2.new(0, X, 0.5, 0)
                X = X + 12
                local FpsWidth = Measure(FpsLabel.Text, FpsLabel.Font, FpsLabel.TextSize) + 2
                FpsLabel.Position = UDim2.new(0, X, 0, 0)
                FpsLabel.Size = UDim2.new(0, FpsWidth, 1, 0)
                X = X + FpsWidth + 6
            end
            if ShowModernPing then
                PingLabel.Font = Library.Font
                PingLabel.TextSize = 9
                PingLabel.Text = string.format('%d ms', tonumber(Library.WatermarkPing) or 0)
                WifiIcon.Position = UDim2.new(0, X, 0.5, 0)
                X = X + 12
                local PingWidth = Measure(PingLabel.Text, PingLabel.Font, PingLabel.TextSize) + 2
                PingLabel.Position = UDim2.new(0, X, 0, 0)
                PingLabel.Size = UDim2.new(0, PingWidth, 1, 0)
                X = X + PingWidth + 6
            end
            if ShowModernPlayers then
                PlayersLabel.Font = Library.Font
                PlayersLabel.TextSize = 9
                PlayersLabel.Text = Library:GetWatermarkPlayerText()
                UsersIcon.Position = UDim2.new(0, X, 0.5, 0)
                X = X + 12
                local PlayersWidth = Measure(PlayersLabel.Text, PlayersLabel.Font, PlayersLabel.TextSize) + 2
                PlayersLabel.Position = UDim2.new(0, X, 0, 0)
                PlayersLabel.Size = UDim2.new(0, PlayersWidth, 1, 0)
                X = X + PlayersWidth + 2
            end

            Library.Watermark.Size = UDim2.fromOffset(math.max(X + 8, 46), 24)
            return
        end

        local DisplayText = TitleText
        if Info ~= nil then
            local Parts = {}
            if TitleText ~= '' then
                table.insert(Parts, TitleText)
            end
            if Info.ShowFPS ~= false then
                table.insert(Parts, string.format('%d FPS', tonumber(Library.WatermarkFPS) or 0))
            end
            if Info.ShowPing ~= false then
                table.insert(Parts, string.format('%d ms', tonumber(Library.WatermarkPing) or 0))
            end
            if Info.ShowPlayers ~= false then
                if Library.WatermarkPlayerDisplay == nil then
                    Library:RefreshWatermarkPlayers(false)
                end
                table.insert(Parts, Library:GetWatermarkPlayerText())
            end
            DisplayText = table.concat(Parts, ' | ')
        end
        Label.Text = DisplayText
        local X, Y = Library:GetTextBounds(DisplayText, Label.Font, Label.TextSize)
        local Width = X + (Modern and 20 or 15)
        local Height = (Y * 1.5) + 3
        if Modern then
            Width = math.max(Width, 46)
            Height = math.max(Height, 24)
        end
        Library.Watermark.Size = UDim2.new(0, Width, 0, Height)
    end

    function Library:ApplyWatermarkStyle()
        local ModernWatermark = Library:GetSkinOption('WatermarkStyle', 'Default') == 'Modern'
        local Label = Library.WatermarkText
        Library:SetCorner(WatermarkOuter)
        Library:SetCorner(WatermarkInner)
        Library:SetCorner(InnerFrame)
        if ModernWatermark then
            WatermarkStroke.Thickness = 0.5
            WatermarkStroke.Color = Library.OutlineColor
            Library.RegistryMap[WatermarkStroke].Properties.Color = function()
                return Library.OutlineColor
            end
            local GradientEntry = Library.ThemeGradientObjects and Library.ThemeGradientObjects[WatermarkStroke]
            if GradientEntry then
                if GradientEntry.Gradient then
                    pcall(function() GradientEntry.Gradient:Destroy() end)
                end
                Library.ThemeGradientObjects[WatermarkStroke] = nil
            end
            InnerFrame.BackgroundTransparency = 1
            Label.Position = UDim2.new(0, 12, 0, 0)
            Label.Size = UDim2.new(1, -20, 1, 0)
            Label.Font = ResolveFont('GothamBold')
            Label.TextSize = 10
            Label.TextXAlignment = Enum.TextXAlignment.Left
        else
            WatermarkStroke.Thickness = 0.5
            WatermarkStroke.Color = Library.AccentColor
            Library.RegistryMap[WatermarkStroke].Properties.Color = 'AccentColor'
            InnerFrame.BackgroundTransparency = 0
            Label.Position = UDim2.new(0, 5, 0, 0)
            Label.Size = UDim2.new(1, -4, 1, 0)
            Label.Font = Library.Font
            Label.TextSize = Library.FontSize
            Label.TextXAlignment = Enum.TextXAlignment.Left
        end
        Library:FitWatermark()
    end

    function Library:ApplySystemWidgetStyles()
        local ModernKeybinds = Library:GetSkinOption('KeybindStyle', 'Default') == 'Modern'
        Library:ApplyWatermarkStyle()

        if ModernKeybinds then
            Library:SetCorner(KeybindOuter, 8)
            Library:SetCorner(KeybindInner, 8)
            Library:SetCorner(ColorFrame, 4)
            ColorFrame.Visible = false
            KeybindIcon.Visible = true
            KeybindLabel.Text = 'KEYBINDS'
            KeybindLabel.Position = UDim2.new(0, 26, 0, 0)
            KeybindLabel.Size = UDim2.new(1, -34, 0, 28)
            KeybindLabel.Font = ResolveFont('GothamBold')
            KeybindLabel.TextSize = 10
            KeybindLabel.TextYAlignment = Enum.TextYAlignment.Center
            KeybindCountLabel.Visible = true
            KeybindCountLabel.Position = UDim2.new(1, 8, 0, 0)
            KeybindCountLabel.Size = UDim2.new(0, 54, 0, 28)
            KeybindCountLabel.Font = ResolveFont('GothamBold')
            KeybindCountLabel.TextSize = 13
            KeybindCountLabel.TextXAlignment = Enum.TextXAlignment.Left
            KeybindContainer.Position = UDim2.new(0, 0, 0, 28)
            KeybindContainer.Size = UDim2.new(1, 0, 1, -32)
            KeybindPadding.PaddingLeft = UDim.new(0, 8)
            KeybindPadding.PaddingRight = UDim.new(0, 8)
            KeybindPadding.PaddingTop = UDim.new(0, 2)
            KeybindPadding.PaddingBottom = UDim.new(0, 4)
            KeybindEmpty.Size = UDim2.new(1, 0, 0, 20)
            KeybindEmpty.Visible = true
            local HasVisibleUI = false
            for _, KeyPicker in ipairs(Library.KeyPickerList or {}) do
                if not KeyPicker.NoUI then
                    HasVisibleUI = true
                    break
                end
            end
            if not HasVisibleUI then
                KeybindCountLabel.Text = '[0 / 0]'
                KeybindOuter.Size = UDim2.new(0, 214, 0, 54)
            end
        else
            Library:SetCorner(KeybindOuter, 0)
            Library:SetCorner(KeybindInner, 0)
            Library:SetCorner(ColorFrame, 0)
            ColorFrame.Visible = true
            KeybindIcon.Visible = false
            KeybindLabel.Text = 'Keybinds'
            KeybindLabel.Position = UDim2.fromOffset(5, 2)
            KeybindLabel.Size = UDim2.new(1, 0, 0, 20)
            KeybindLabel.Font = Library.Font
            KeybindLabel.TextSize = Library.FontSize
            KeybindLabel.TextYAlignment = Enum.TextYAlignment.Center
            KeybindCountLabel.Visible = false
            KeybindContainer.Position = UDim2.new(0, 0, 0, 20)
            KeybindContainer.Size = UDim2.new(1, 0, 1, -20)
            KeybindPadding.PaddingLeft = UDim.new(0, 5)
            KeybindPadding.PaddingRight = UDim.new(0, 0)
            KeybindPadding.PaddingTop = UDim.new(0, 0)
            KeybindPadding.PaddingBottom = UDim.new(0, 0)
            KeybindEmpty.Visible = false
            local HasVisibleUI = false
            for _, KeyPicker in ipairs(Library.KeyPickerList or {}) do
                if not KeyPicker.NoUI then
                    HasVisibleUI = true
                    break
                end
            end
            if not HasVisibleUI then
                KeybindOuter.Size = UDim2.new(0, 210, 0, 23)
            end
        end
    end

    function Library:SetWatermarkInfo(Data)
        if Library.Unloaded or not Library.Watermark then
            return
        end
        if Data == nil then
            Library.WatermarkInfo = nil
            if Library.WatermarkTitle then
                Library.WatermarkText.Text = Library.WatermarkTitle
            end
            if Library.ApplyWatermarkStyle then
                Library:ApplyWatermarkStyle()
            elseif Library.FitWatermark then
                Library:FitWatermark()
            end
            return
        end
        if type(Data) ~= 'table' then
            return
        end
        local Info = {}
        for Key, Value in next, Data do
            Info[Key] = Value
        end
        if Info.User == nil then
            local Ok, Player = pcall(function()
                return game:GetService('Players').LocalPlayer
            end)
            if Ok and Player then
                Info.User = Player.Name
            end
        end
        Library.WatermarkInfo = Info
        if type(Info.Title) == 'string' and Info.Title ~= '' then
            Library.WatermarkTitle = Info.Title
        elseif Library.WatermarkTitle == nil or Library.WatermarkTitle == '' then
            Library.WatermarkTitle = Library.WatermarkText.Text ~= '' and Library.WatermarkText.Text or 'Watermark'
        end
        Library.WatermarkText.Text = Library.WatermarkTitle
        Library.WatermarkLiveFrames = 0
        Library.WatermarkLiveAccum = 0
        Library:UpdateWatermarkClock()
        Library:RefreshWatermarkPlayers(false)
        if Library.ApplyWatermarkStyle then
            Library:ApplyWatermarkStyle()
        else
            Library:FitWatermark()
        end
        if not Library.WatermarkShown then
            Library.WatermarkShown = true
            Library:SetWatermarkVisibility(true)
        end
    end
    Library.SetWatermarkData = Library.SetWatermarkInfo

    local LastWatermarkClock = nil
    Library:GiveSignal(RenderStepped:Connect(function(DeltaTime)
        if Library.Unloaded then
            return
        end
        local Info = Library.WatermarkInfo
        if type(Info) ~= 'table' then
            return
        end
        local Now = os.time()
        local ClockChanged = false
        if Now ~= LastWatermarkClock then
            LastWatermarkClock = Now
            Library:UpdateWatermarkClock()
            ClockChanged = true
        end
        local LiveChanged = Library:UpdateWatermarkLive(DeltaTime)
        if (ClockChanged or LiveChanged) and Library.FitWatermark then
            Library:FitWatermark()
        end
    end))
    Library:TrackedConnect(Players.PlayerAdded, function()
        local Target = tonumber(Library.WatermarkPlayerTarget) or GetServerPlayerCount()
        Library:RefreshWatermarkPlayers(true, Target + 1)
        if Library.FitWatermark then
            Library:FitWatermark()
        end
    end)
    Library:TrackedConnect(Players.PlayerRemoving, function()
        local Target = tonumber(Library.WatermarkPlayerTarget) or GetServerPlayerCount()
        Library:RefreshWatermarkPlayers(true, math.max(Target - 1, 0))
        if Library.FitWatermark then
            Library:FitWatermark()
        end
    end)
end;

function Library:CreateSection(Config)
    Config = Config or {}
    if Library.Unloaded then
        return
    end

    local SectionConfig = {}
    for Key, Value in next, Config do
        SectionConfig[Key] = Value
    end
    if SectionConfig.Title == nil then
        SectionConfig.Title = Config.Name or 'Section'
    end
    if SectionConfig.Closable == nil then
        SectionConfig.Closable = false
    end
    if SectionConfig.Collapsible == nil then
        SectionConfig.Collapsible = true
    end
    if SectionConfig.Draggable == nil then
        SectionConfig.Draggable = true
    end
    if SectionConfig.Width == nil then
        SectionConfig.Width = 220
    end
    if SectionConfig.Position == nil then
        SectionConfig.Position = UDim2.fromOffset(60, 80)
    end
    if SectionConfig.Icon == nil then
        SectionConfig.Icon = 'move'
    end
    if SectionConfig.IconFallback == nil then
        SectionConfig.IconFallback = '⠿'
    end

    local Section = CreatePanelWindow(SectionConfig, 'Section')
    Section.IsSection = true
    Section.Connections = {}
    Section.Lines = {}
    Section.SnapDistance = tonumber(Config.SnapDistance) or 14
    Section.AutoConnect = Config.AutoConnect ~= false
    Section.Gap = tonumber(Config.Gap) or 2
    Section.Connectable = Config.Connectable ~= false
    Section.PreviewLine = nil
    Library.Sections[Section] = true

    local function GetSectionRect(Panel)
        local Origin = GetPanelInset(Panel.Gui)
        local Position, Size = Panel.Outer.AbsolutePosition, Panel.Outer.AbsoluteSize
        return Position.X - Origin.X, Position.Y - Origin.Y, Size.X, Size.Y
    end

    local function GetSectionArea(Panel)
        local Origin, BottomInset = GetPanelInset(Panel.Gui)
        local Camera = workspace.CurrentCamera
        local Viewport = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
        return Viewport.X - Origin.X - BottomInset.X, Viewport.Y - Origin.Y - BottomInset.Y
    end

    local function GetEdgePoint(X, Y, Width, Height, TargetX, TargetY)
        local CX, CY = X + Width / 2, Y + Height / 2
        local DX, DY = TargetX - CX, TargetY - CY
        if math.abs(DX) * Height > math.abs(DY) * Width then
            return (DX > 0 and (X + Width) or X), CY
        end
        return CX, (DY > 0 and (Y + Height) or Y)
    end

    local function UpdateLine(Record)
        local A, B = Record.A, Record.B
        if not A or not B or A.Destroyed or B.Destroyed or not A.Outer.Visible or not B.Outer.Visible then
            Record.Frame.Visible = false
            return
        end
        local AX, AY, AW, AH = GetSectionRect(A)
        local BX, BY, BW, BH = GetSectionRect(B)
        local X1, Y1 = GetEdgePoint(AX, AY, AW, AH, BX + BW / 2, BY + BH / 2)
        local X2, Y2 = GetEdgePoint(BX, BY, BW, BH, AX + AW / 2, AY + AH / 2)
        local DX, DY = X2 - X1, Y2 - Y1
        local Length = math.sqrt(DX * DX + DY * DY)
        Record.Frame.Visible = true
        Record.Frame.Position = UDim2.fromOffset((X1 + X2) / 2, (Y1 + Y2) / 2)
        Record.Frame.Size = UDim2.fromOffset(math.max(Length, 2), 2)
        Record.Frame.Rotation = math.deg(math.atan2(DY, DX))
    end

    function Section:UpdateLines()
        for _, Record in next, self.Lines do
            UpdateLine(Record)
        end
        return self
    end

    local function GetGroup(Start)
        local Seen, Order, Stack = { [Start] = true }, {}, { Start }
        while #Stack > 0 do
            local Current = table.remove(Stack)
            table.insert(Order, Current)
            for Other in next, Current.Connections do
                if not Seen[Other] and not Other.Destroyed and Other.Outer and Other.Outer.Parent then
                    Seen[Other] = true
                    table.insert(Stack, Other)
                end
            end
        end
        return Order
    end

    function Section:GetConnections()
        local List = {}
        for Other in next, self.Connections do
            table.insert(List, Other)
        end
        return List
    end

    function Section:IsConnected(Other)
        return self.Connections[Other] == true
    end

    local function PlaceBeside(Target, Other)
        if not Other or Other.Destroyed or Target.Destroyed then
            return
        end
        local OX, OY, OW, OH = GetSectionRect(Other)
        local SW, SH = Target.Outer.AbsoluteSize.X, Target.Outer.AbsoluteSize.Y
        if SW <= 0 then SW = Target.Width end
        if SH <= 0 then SH = Target.HeaderHeight end
        local AreaW, AreaH = GetSectionArea(Target)
        local Gap = Target.Gap or 2
        local Candidates = {
            { X = OX + OW + Gap, Y = OY };
            { X = OX - SW - Gap, Y = OY };
            { X = OX, Y = OY + OH + Gap };
            { X = OX, Y = OY - SH - Gap };
        }
        local Placed = false
        for _, Candidate in next, Candidates do
            if Candidate.X >= 4 and Candidate.Y >= 4 and Candidate.X + SW <= AreaW - 4 and Candidate.Y + SH <= AreaH - 4 then
                Target.Outer.Position = UDim2.fromOffset(Candidate.X, Candidate.Y)
                Placed = true
                break
            end
        end
        if not Placed then
            Target.Outer.Position = UDim2.fromOffset(OX + OW + Gap, OY)
        end
        Target:Place()
    end

    function Section:Connect(Other, Options)
        if Other == self or type(Other) ~= 'table' or not Other.IsSection or not Other.Outer then
            return self
        end
        if self.Destroyed or Other.Destroyed or self.Connections[Other] then
            return self
        end
        Options = Options or {}
        self.Connections[Other] = true
        Other.Connections[self] = true
        local Line = Library:Create('Frame', {
            Name = 'SectionLink';
            AnchorPoint = Vector2.new(0.5, 0.5);
            BackgroundColor3 = Library.AccentColor;
            BackgroundTransparency = 0.2;
            BorderSizePixel = 0;
            Size = UDim2.fromOffset(2, 2);
            ZIndex = 1;
            Visible = false;
            Parent = Library.ConnectGui or Library.PopupGui;
        })
        Library:AddToRegistry(Line, { BackgroundColor3 = 'AccentColor' })
        local Record = { A = self; B = Other; Frame = Line }
        self.Lines[Other] = Record
        Other.Lines[self] = Record
        if Options.Snap ~= false then
            PlaceBeside(self, Other)
        end
        self:UpdateLines()
        Other:UpdateLines()
        return self
    end

    function Section:Disconnect(Other)
        local Record = self.Lines[Other]
        if not Record then
            return self
        end
        self.Lines[Other] = nil
        self.Connections[Other] = nil
        if Other and Other.Lines then
            Other.Lines[self] = nil
            Other.Connections[self] = nil
        end
        if Record.Frame then
            if Library.RegistryMap[Record.Frame] then
                Library:RemoveFromRegistry(Record.Frame)
            end
            Record.Frame:Destroy()
        end
        return self
    end

    function Section:DisconnectAll()
        local List = {}
        for Other in next, self.Connections do
            table.insert(List, Other)
        end
        for _, Other in next, List do
            self:Disconnect(Other)
        end
        return self
    end

    function Section:SetConnectable(Bool)
        self.Connectable = Bool ~= false
        return self
    end

    function Section:SetSnapDistance(Distance)
        self.SnapDistance = math.max(tonumber(Distance) or self.SnapDistance, 0)
        return self
    end

    local function EnsurePreview()
        if Section.PreviewLine and Section.PreviewLine.Parent then
            return Section.PreviewLine
        end
        local Line = Library:Create('Frame', {
            Name = 'SectionPreview';
            AnchorPoint = Vector2.new(0.5, 0.5);
            BackgroundColor3 = Library.AccentColor;
            BackgroundTransparency = 0.5;
            BorderSizePixel = 0;
            Size = UDim2.fromOffset(2, 2);
            ZIndex = 2;
            Visible = false;
            Parent = Library.ConnectGui or Library.PopupGui;
        })
        Library:AddToRegistry(Line, { BackgroundColor3 = 'AccentColor' })
        Section.PreviewLine = Line
        return Line
    end

    local function DrawPreview(Other)
        local Line = EnsurePreview()
        local AX, AY, AW, AH = GetSectionRect(Section)
        local BX, BY, BW, BH = GetSectionRect(Other)
        local X1, Y1 = GetEdgePoint(AX, AY, AW, AH, BX + BW / 2, BY + BH / 2)
        local X2, Y2 = GetEdgePoint(BX, BY, BW, BH, AX + AW / 2, AY + AH / 2)
        local DX, DY = X2 - X1, Y2 - Y1
        local Length = math.sqrt(DX * DX + DY * DY)
        Line.Visible = true
        Line.Position = UDim2.fromOffset((X1 + X2) / 2, (Y1 + Y2) / 2)
        Line.Size = UDim2.fromOffset(math.max(Length, 2), 2)
        Line.Rotation = math.deg(math.atan2(DY, DX))
    end

    function Section:GetDragTargets()
        return GetGroup(self)
    end

    function Section:DragBegan(DragData)
        DragData.Group = GetGroup(self)
        DragData.Others = {}
        local InGroup = {}
        for _, Target in next, DragData.Group do
            InGroup[Target] = true
        end
        for Other in next, Library.Sections do
            if Other ~= self and not InGroup[Other] and not Other.Destroyed and Other.Outer and Other.Outer.Parent and Other.Outer.Visible then
                table.insert(DragData.Others, Other)
            end
        end
        DragData.Snap = nil
    end

    function Section:DragMove(Delta, DragData)
        local AreaW, AreaH = GetSectionArea(self)
        local SnapDistance = self.SnapDistance or 14
        local Group = DragData.Group or { self }
        local Entries = {}
        local MinX, MinY, MaxX, MaxY = math.huge, math.huge, -math.huge, -math.huge

        for _, Target in next, DragData.Targets do
            local Start = Target.StartPosition
            local X = Start.X.Offset + Delta.X
            local Y = Start.Y.Offset + Delta.Y
            local Width, Height = Target.Panel.Outer.Size.X.Offset, Target.Panel.Outer.Size.Y.Offset
            table.insert(Entries, {
                Panel = Target.Panel;
                StartX = Start.X.Offset;
                StartY = Start.Y.Offset;
                W = Width;
                H = Height;
            })
            MinX = math.min(MinX, X)
            MinY = math.min(MinY, Y)
            MaxX = math.max(MaxX, X + Width)
            MaxY = math.max(MaxY, Y + Height)
        end

        local Margin = 4
        local ClampedX, ClampedY = Delta.X, Delta.Y
        if MinX < Margin then
            ClampedX = ClampedX + (Margin - MinX)
        end
        if MinY < Margin then
            ClampedY = ClampedY + (Margin - MinY)
        end
        MaxX = MaxX + (ClampedX - Delta.X)
        MaxY = MaxY + (ClampedY - Delta.Y)
        if MaxX > AreaW - Margin then
            ClampedX = ClampedX - (MaxX - (AreaW - Margin))
        end
        if MaxY > AreaH - Margin then
            ClampedY = ClampedY - (MaxY - (AreaH - Margin))
        end

        local SelfEntry = nil
        for _, Entry in next, Entries do
            if Entry.Panel == self then
                SelfEntry = Entry
            end
        end

        local Best = nil
        if SelfEntry and self.Connectable then
            local MoveX = SelfEntry.StartX + ClampedX
            local MoveY = SelfEntry.StartY + ClampedY
            local SW, SH = SelfEntry.W, SelfEntry.H
            local BestDistance = nil
            for _, Other in next, DragData.Others or {} do
                if Other.Connectable ~= false and not self.Connections[Other] then
                    local OX, OY, OW, OH = GetSectionRect(Other)
                    local Gap = self.Gap or 2
                    local function Consider(Distance, Side, Axis, SnapDelta)
                        if Distance <= SnapDistance and (not BestDistance or Distance < BestDistance) then
                            BestDistance = Distance
                            Best = { Other = Other; Side = Side; Axis = Axis; Delta = SnapDelta }
                        end
                    end
                    local OverlapY = MoveY < OY + OH and MoveY + SH > OY
                    local OverlapX = MoveX < OX + OW and MoveX + SW > OX
                    if OverlapY then
                        Consider(math.abs((MoveX + SW + Gap) - OX), 'Right', 'X', OX - Gap - SW - SelfEntry.StartX)
                        Consider(math.abs((MoveX - Gap) - (OX + OW)), 'Left', 'X', OX + OW + Gap - SelfEntry.StartX)
                    end
                    if OverlapX then
                        Consider(math.abs((MoveY + SH + Gap) - OY), 'Bottom', 'Y', OY - Gap - SH - SelfEntry.StartY)
                        Consider(math.abs((MoveY - Gap) - (OY + OH)), 'Top', 'Y', OY + OH + Gap - SelfEntry.StartY)
                    end
                end
            end
        end

        if Best then
            local TestX, TestY = ClampedX, ClampedY
            if Best.Axis == 'X' then
                TestX = Best.Delta
            else
                TestY = Best.Delta
            end
            local TestMinX, TestMinY, TestMaxX, TestMaxY = math.huge, math.huge, -math.huge, -math.huge
            for _, Entry in next, Entries do
                local X = Entry.StartX + TestX
                local Y = Entry.StartY + TestY
                TestMinX = math.min(TestMinX, X)
                TestMinY = math.min(TestMinY, Y)
                TestMaxX = math.max(TestMaxX, X + Entry.W)
                TestMaxY = math.max(TestMaxY, Y + Entry.H)
            end
            if TestMinX >= Margin and TestMinY >= Margin and TestMaxX <= AreaW - Margin and TestMaxY <= AreaH - Margin then
                ClampedX, ClampedY = TestX, TestY
            else
                Best = nil
            end
        end
        DragData.Snap = Best

        for _, Entry in next, Entries do
            Entry.Panel.Outer.Position = UDim2.fromOffset(Entry.StartX + ClampedX, Entry.StartY + ClampedY)
        end
        for _, Target in next, Group do
            if Target.UpdateLines then
                Target:UpdateLines()
            end
        end

        if Best and Best.Other then
            DrawPreview(Best.Other)
            if self.PreviewLine then
                self.PreviewLine.Visible = true
            end
        elseif self.PreviewLine then
            self.PreviewLine.Visible = false
        end
    end

    function Section:DragEnded(Moved, DragData)
        if self.PreviewLine then
            self.PreviewLine.Visible = false
        end
        if not Moved then
            return
        end
        local Snap = DragData.Snap
        if Snap and self.AutoConnect and Snap.Other and not self.Connections[Snap.Other] and self.Connectable and Snap.Other.Connectable ~= false then
            self:Connect(Snap.Other, { Snap = false })
        end
        for _, Target in next, DragData.Group or { self } do
            if Target.UpdateLines then
                Target:UpdateLines()
            end
        end
        Library:SafeCallback(self.Moved, self)
    end

    local BasePlace = Section.Place
    function Section:Place()
        BasePlace(self)
        if self.UpdateLines then
            self:UpdateLines()
        end
        return self
    end

    local BaseDestroy = Section.Destroy
    function Section:Destroy()
        if self.Destroyed then
            return
        end
        self:DisconnectAll()
        if self.PreviewLine then
            if Library.RegistryMap[self.PreviewLine] then
                Library:RemoveFromRegistry(self.PreviewLine)
            end
            self.PreviewLine:Destroy()
            self.PreviewLine = nil
        end
        BaseDestroy(self)
    end

    Section:AddBlank(2)
    Section:Resize()
    Section:Place()
    if type(Config.Builder) == 'function' then
        Library:SafeCallback(Config.Builder, Section)
        Section:Resize()
    end
    return Section
end

function Library:GetSections()
    return Library.Sections
end

function Library:CreateModal(Config)
    Config = Config or {}
    if Library.Unloaded then
        return
    end

    local Modal = {
        Type = 'Modal';
        Title = type(Config.Title) == 'string' and Config.Title or 'Confirm';
        Visible = false;
        Destroyed = false;
        Width = math.max(tonumber(Config.Width) or 300, 180);
        OnConfirm = Config.OnConfirm or Config.Callback;
        OnCancel = Config.OnCancel;
        OnClose = Config.OnClose;
        OnShow = Config.OnShow;
    }

    local Gui = Instance.new('ScreenGui')
    Gui.Name = 'LinoriaModal'
    Gui.DisplayOrder = 1900
    Gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    ProtectGui(Gui)
    Gui.Parent = CoreGui
    table.insert(Library.PanelGuis, Gui)
    Modal.Gui = Gui

    local Blocker = Library:Create('TextButton', {
        Name = 'ModalBlocker';
        BackgroundColor3 = Library.Black;
        BackgroundTransparency = 0.45;
        BorderSizePixel = 0;
        Size = UDim2.new(1, 0, 1, 0);
        Text = '';
        AutoButtonColor = false;
        Active = true;
        Visible = false;
        ZIndex = 1;
        Parent = Gui;
    })
    Library:AddToRegistry(Blocker, { BackgroundColor3 = 'Black' })

    local Outer = Library:Create('Frame', {
        Name = 'ModalPanel';
        Active = true;
        AnchorPoint = Vector2.new(0.5, 0.5);
        BackgroundColor3 = Library.Black;
        BorderSizePixel = 0;
        Position = UDim2.fromScale(0.5, 0.5);
        Size = UDim2.fromOffset(Modal.Width, 80);
        Visible = false;
        ZIndex = 2;
        Parent = Gui;
    })
    Library:AddToRegistry(Outer, { BackgroundColor3 = 'Black' })
    local Inner = Library:Create('Frame', {
        BackgroundColor3 = Library.MainColor;
        BorderColor3 = Library.OutlineColor;
        BorderMode = Enum.BorderMode.Inset;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 1, 0, 1);
        Size = UDim2.new(1, -2, 1, -2);
        ZIndex = 3;
        Parent = Outer;
    })
    Library:AddToRegistry(Inner, {
        BackgroundColor3 = 'MainColor';
        BorderColor3 = 'OutlineColor';
    })
    Library:MarkOutlinePair(Outer, Inner)
    local AccentEnabled = Config.Accent
    if AccentEnabled == nil then
        AccentEnabled = Library.PanelAccent == true
    end
    local AccentThickness = AccentEnabled and 2 or 0
    local AccentBar = nil
    if Config.Accent ~= false then
        AccentBar = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor;
            BorderSizePixel = 0;
            Size = UDim2.new(1, 0, 0, AccentThickness);
            Visible = AccentThickness > 0;
            ZIndex = 4;
            Parent = Inner;
        })
        Library:AddToRegistry(AccentBar, { BackgroundColor3 = 'AccentColor' })
    end
    local TitleBar = Library:Create('Frame', {
        Active = true;
        BackgroundColor3 = Library.BackgroundColor;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(0, AccentThickness);
        Size = UDim2.new(1, 0, 0, 20);
        ZIndex = 4;
        Parent = Inner;
    })
    Library:AddToRegistry(TitleBar, { BackgroundColor3 = 'BackgroundColor' })
    local TitleLabel = Library:CreateLabel({
        Position = UDim2.fromOffset(6, 0);
        Size = UDim2.new(1, -28, 1, 0);
        TextSize = Library.FontSize;
        Text = Modal.Title;
        TextXAlignment = Enum.TextXAlignment.Left;
        ZIndex = 5;
        Parent = TitleBar;
    })
    local CloseButton = Library:CreateLabel({
        Active = true;
        AnchorPoint = Vector2.new(1, 0);
        Position = UDim2.new(1, -3, 0, 0);
        Size = UDim2.fromOffset(16, 20);
        TextSize = Library.FontSize;
        Text = 'X';
        TextColor3 = Library.AccentColor;
        ZIndex = 5;
        Parent = TitleBar;
    })
    Library:RemoveFromRegistry(CloseButton)
    Library:AddToRegistry(CloseButton, { TextColor3 = 'AccentColor' })

    local Container = Library:Create('Frame', {
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(6, 26 + AccentThickness);
        Size = UDim2.new(1, -12, 0, 0);
        ZIndex = 3;
        Parent = Inner;
    })
    local Layout = Library:Create('UIListLayout', {
        FillDirection = Enum.FillDirection.Vertical;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Padding = UDim.new(0, 2);
        Parent = Container;
    })

    Modal.Outer = Outer
    Modal.Inner = Inner
    Modal.Container = Container
    Modal.Blocker = Blocker
    Modal.TitleBar = TitleBar
    Modal.AccentBar = AccentBar
    Modal.AccentThickness = AccentThickness
    Library:AttachHeaderIcon(Modal, TitleBar, TitleLabel, {
        X = 5;
        Size = 14;
        Shift = true;
        ZIndex = 9;
        Icon = Config.Icon;
        IconFallback = Config.IconFallback;
        IconColor = Config.IconColor;
    })
    local DragInput, DragStart, DragOrigin = nil, nil, nil

    function Modal:Resize()
        if self.Destroyed then
            return self
        end
        local ContentHeight = math.max(Layout.AbsoluteContentSize.Y, 0)
        Container.Size = UDim2.new(1, -12, 0, ContentHeight)
        Outer.Size = UDim2.fromOffset(self.Width, 26 + (self.AccentThickness or 0) + ContentHeight + 8)
        return self
    end

    function Modal:SetAccent(Enabled)
        if not AccentBar then
            return self
        end
        local Show = Enabled ~= false
        self.AccentThickness = Show and 2 or 0
        AccentBar.Visible = Show
        AccentBar.Size = UDim2.new(1, 0, 0, self.AccentThickness)
        TitleBar.Position = UDim2.fromOffset(0, self.AccentThickness)
        Container.Position = UDim2.fromOffset(6, 26 + self.AccentThickness)
        self:Resize()
        return self
    end

    function Modal:SetWidth(Width)
        local NewWidth = tonumber(Width)
        if NewWidth then
            self.Width = math.max(NewWidth, 120)
            self:Resize()
            self:Clamp()
        end
        return self
    end

    function Modal:GetWidth()
        return self.Width
    end

    function Modal:SetCornerRadius(Radius)
        self.CornerRadius = Radius
        for _, Frame in next, { Outer, Inner, TitleBar } do
            Library:SetCorner(Frame, Radius)
        end
        return self
    end

    function Modal:GetCornerRadius()
        return self.CornerRadius
    end

    function Modal:Clamp()
        if self.Destroyed or not Outer.Parent then
            return self
        end
        local Min, Max = GetPanelBounds(Gui, 8)
        local Position, Size = Outer.AbsolutePosition, Outer.AbsoluteSize
        local DeltaX, DeltaY = 0, 0
        if Position.X + Size.X > Max.X then
            DeltaX = Max.X - (Position.X + Size.X)
        end
        if Position.X + DeltaX < Min.X then
            DeltaX = Min.X - Position.X
        end
        if Position.Y + Size.Y > Max.Y then
            DeltaY = Max.Y - (Position.Y + Size.Y)
        end
        if Position.Y + DeltaY < Min.Y then
            DeltaY = Min.Y - Position.Y
        end
        if DeltaX ~= 0 or DeltaY ~= 0 then
            local Current = Outer.Position
            Outer.Position = UDim2.new(Current.X.Scale, Current.X.Offset + DeltaX, Current.Y.Scale, Current.Y.Offset + DeltaY)
        end
        return self
    end

    function Modal:SetTitle(Title)
        self.Title = tostring(Title or '')
        TitleLabel.Text = self.Title
        return self
    end

    function Modal:SetMessage(Text)
        if self.MessageLabel then
            self.MessageLabel.Text = tostring(Text or '')
            local _, TextHeight = Library:GetTextBounds(self.MessageLabel.Text, Library.Font, Library.FontSize, Vector2.new(math.max(self.Width - 24, 80), math.huge))
            self.MessageLabel.Size = UDim2.new(1, 0, 0, math.max(TextHeight, 15))
            self:Resize()
        end
        return self
    end

    function Modal:Show()
        if self.Destroyed or not Gui.Parent then
            return self
        end
        Blocker.Visible = true
        Outer.Visible = true
        self.Visible = true
        self:Resize()
        task.defer(function()
            if not self.Destroyed and self.Visible then
                self:Resize()
            end
        end)
        Library:SafeCallback(self.OnShow, self)
        return self
    end

    function Modal:Hide()
        if self.Destroyed then
            return self
        end
        Blocker.Visible = false
        Outer.Visible = false
        self.Visible = false
        DragInput = nil
        return self
    end

    function Modal:Close()
        return self:Hide()
    end

    function Modal:Toggle()
        if self.Visible then
            return self:Hide()
        end
        return self:Show()
    end

    function Modal:SetVisible(Bool)
        if Bool == false then
            return self:Hide()
        end
        return self:Show()
    end

    function Modal:Confirm()
        self:Hide()
        Library:SafeCallback(self.OnConfirm, self)
        Library:SafeCallback(self.OnClose, true, self)
        return self
    end

    function Modal:Cancel()
        self:Hide()
        Library:SafeCallback(self.OnCancel, self)
        Library:SafeCallback(self.OnClose, false, self)
        return self
    end

    function Modal:Destroy()
        if self.Destroyed then
            return
        end
        DragInput = nil
        self.Destroyed = true
        self:Hide()
        for _, Descendant in next, Gui:GetDescendants() do
            if Library.RegistryMap[Descendant] then
                Library:RemoveFromRegistry(Descendant)
            end
        end
        for Index = #Library.PanelGuis, 1, -1 do
            if Library.PanelGuis[Index] == Gui then
                table.remove(Library.PanelGuis, Index)
            end
        end
        Library.Modals[self] = nil
        Gui:Destroy()
    end

    setmetatable(Modal, BaseGroupbox)
    Modal:AddBlank(2)

    local Message = Config.Text or Config.Message or Config.Content
    if type(Message) == 'string' and Message ~= '' then
        local _, TextHeight = Library:GetTextBounds(Message, Library.Font, Library.FontSize, Vector2.new(math.max(Modal.Width - 24, 80), math.huge))
        Modal.MessageLabel = Library:CreateLabel({
            Size = UDim2.new(1, 0, 0, math.max(TextHeight, 15));
            TextSize = Library.FontSize;
            Text = Message;
            TextWrapped = true;
            TextXAlignment = Enum.TextXAlignment.Left;
            TextYAlignment = Enum.TextYAlignment.Top;
            ZIndex = 5;
            Parent = Container;
        })
        Modal:AddBlank(2)
    end

    if type(Config.Builder) == 'function' then
        Library:SafeCallback(Config.Builder, Modal)
    end

    if Config.Actions ~= false then
        local ShowCancel = Config.CancelText ~= false
        local ShowConfirm = Config.ConfirmText ~= false
        local ButtonRow = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, 22);
            ZIndex = 5;
            Parent = Container;
        })
        local function MakeButton(Text, OffsetX, ColorKey, Callback)
            local ButtonOuter = Library:Create('Frame', {
                AnchorPoint = Vector2.new(1, 0);
                BackgroundColor3 = Color3.new(0, 0, 0);
                BorderColor3 = Color3.new(0, 0, 0);
                Position = UDim2.new(1, OffsetX, 0, 0);
                Size = UDim2.fromOffset(96, 22);
                ZIndex = 5;
                Parent = ButtonRow;
            })
            Library:AddToRegistry(ButtonOuter, { BorderColor3 = 'Black' })
            local ButtonInner = Library:Create('Frame', {
                BackgroundColor3 = Library.MainColor;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 1, 0);
                ZIndex = 6;
                Parent = ButtonOuter;
            })
            Library:AddToRegistry(ButtonInner, {
                BackgroundColor3 = 'MainColor';
                BorderColor3 = 'OutlineColor';
            })
            local ButtonLabel = Library:CreateLabel({
                Size = UDim2.new(1, 0, 1, 0);
                TextSize = Library.FontSize;
                Text = Text;
                ZIndex = 7;
                Parent = ButtonInner;
            })
            if ColorKey then
                Library:RemoveFromRegistry(ButtonLabel)
                Library:AddToRegistry(ButtonLabel, { TextColor3 = ColorKey })
                ButtonLabel.TextColor3 = Library[ColorKey]
            end
            Library:OnHighlight(ButtonOuter, ButtonOuter,
                { BorderColor3 = 'AccentColor' },
                { BorderColor3 = 'Black' }
            )
            Library:ConnectTap(ButtonOuter, function()
                if Library:MouseIsOverOpenedFrame() then
                    return
                end
                Callback()
            end)
            Library:AddFocusable(ButtonOuter, {
                Activate = Callback
            })
            return ButtonOuter
        end
        if ShowConfirm then
            MakeButton(type(Config.ConfirmText) == 'string' and Config.ConfirmText or 'Confirm', -1, 'AccentColor', function()
                Modal:Confirm()
            end)
        end
        if ShowCancel then
            local CancelOffset = ShowConfirm and -101 or -1
            MakeButton(type(Config.CancelText) == 'string' and Config.CancelText or 'Cancel', CancelOffset, nil, function()
                Modal:Cancel()
            end)
        end
    end

    Layout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
        if not Modal.Destroyed then
            Modal:Resize()
        end
    end)

    Library:ConnectTap(Blocker, function()
        if Config.Dismissable ~= false then
            Modal:Cancel()
        end
    end)

    Library:ConnectTap(CloseButton, function()
        Modal:Cancel()
    end)
    Library:AddFocusable(CloseButton, {
        Activate = function()
            Modal:Cancel()
        end
    })

    TitleBar.InputBegan:Connect(function(Input)
        if not Library:IsTapInput(Input) or Library.Locked then
            return
        end
        local Position = Input.Position
        local ClosePos, CloseSize = CloseButton.AbsolutePosition, CloseButton.AbsoluteSize
        if Position.X >= ClosePos.X and Position.X <= ClosePos.X + CloseSize.X and Position.Y >= ClosePos.Y and Position.Y <= ClosePos.Y + CloseSize.Y then
            return
        end
        DragInput = Input
        DragStart = Input.Position
        DragOrigin = Outer.Position
    end)
    Library:TrackedConnect(InputService.InputChanged, function(Input)
        if not DragInput or Modal.Destroyed then
            return
        end
        if Input ~= DragInput and Input.UserInputType ~= Enum.UserInputType.MouseMovement and Input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        local Delta = Input.Position - DragStart
        Outer.Position = UDim2.new(DragOrigin.X.Scale, DragOrigin.X.Offset + Delta.X, DragOrigin.Y.Scale, DragOrigin.Y.Offset + Delta.Y)
    end)
    Library:TrackedConnect(InputService.InputEnded, function(Input)
        if DragInput and (Input == DragInput or Input.UserInputType == DragInput.UserInputType) then
            DragInput = nil
            Modal:Clamp()
        end
    end)

    Library:TrackedConnect(InputService.InputBegan, function(Input)
        if not Modal.Visible or Modal.Destroyed then
            return
        end
        if InputService:GetFocusedTextBox() then
            return
        end
        local Key = Input.KeyCode
        if Key == Enum.KeyCode.Escape or Key == Enum.KeyCode.ButtonB then
            Modal:Cancel()
        elseif Key == Enum.KeyCode.ButtonA then
            Modal:Confirm()
        end
    end)

    Library.Modals[Modal] = true
    Modal:Resize()
    task.defer(function()
        if not Modal.Destroyed then
            Modal:Resize()
        end
    end)
    if Config.Visible ~= false then
        Modal:Show()
    end
    return Modal
end

function Library:CreateContextMenu(InputConfig, Position)
    if Library.Unloaded then
        return
    end

    local Options = {}
    local Items = nil
    if type(InputConfig) == 'table' and InputConfig.Items then
        Options = InputConfig
        Items = InputConfig.Items
        Position = InputConfig.Position or Position
    else
        Items = InputConfig
    end
    Items = Items or {}

    local Menu = {
        Type = 'ContextMenu';
        Items = {};
        Destroyed = false;
        Visible = true;
        Width = tonumber(Options.Width) or 150;
    }
    local Parent = Library.PopupGui or ScreenGui
    local Outer = Library:Create('Frame', {
        Name = 'ContextMenu';
        Active = true;
        BackgroundColor3 = Library.Black;
        BorderSizePixel = 0;
        Size = UDim2.fromOffset(Menu.Width + 2, 2);
        Visible = false;
        ZIndex = 800;
        Parent = Parent;
    })
    Library:AddToRegistry(Outer, { BackgroundColor3 = 'Black' })
    local Inner = Library:Create('Frame', {
        BackgroundColor3 = Library.MainColor;
        BorderColor3 = Library.OutlineColor;
        BorderMode = Enum.BorderMode.Inset;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(1, 1);
        Size = UDim2.new(1, -2, 1, -2);
        ZIndex = 801;
        Parent = Outer;
    })
    Library:AddToRegistry(Inner, {
        BackgroundColor3 = 'MainColor';
        BorderColor3 = 'OutlineColor';
    })
    Library:MarkOutlinePair(Outer, Inner)
    local Scroll = Library:Create('ScrollingFrame', {
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Size = UDim2.new(1, 0, 1, 0);
        CanvasSize = UDim2.new(0, 0, 0, 0);
        CanvasPosition = Vector2.new(0, 0);
        ScrollingDirection = Enum.ScrollingDirection.Y;
        ElasticBehavior = Enum.ElasticBehavior.Never;
        TopImage = '';
        BottomImage = '';
        ScrollBarThickness = Library.DropdownScrollBarThickness;
        ScrollBarImageColor3 = Library.AccentColor;
        ZIndex = 802;
        Parent = Inner;
    })
    Scroll:SetAttribute('DropdownScroll', true)
    Library:AddToRegistry(Scroll, { ScrollBarImageColor3 = 'AccentColor' })
    Library:Create('UIListLayout', {
        FillDirection = Enum.FillDirection.Vertical;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Parent = Scroll;
    })

    local MaxText = 0
    if type(Options.Title) == 'string' then
        local TitleWidth = Library:GetTextBounds('• ' .. Options.Title, Library.Font, math.max(Library.FontSize - 1, 8))
        MaxText = math.max(MaxText, TitleWidth)
    end
    for _, Item in next, Items do
        if type(Item) == 'table' and not Item.Separator then
            local ItemText = tostring(Item.Text or Item.Name or Item.Label or '')
            local Width = Library:GetTextBounds(ItemText, Library.Font, Library.FontSize) + (Item.Icon and 16 or 0)
            if Item.Shortcut then
                local ShortcutWidth = Library:GetTextBounds(tostring(Item.Shortcut), Library.Font, math.max(Library.FontSize - 1, 8))
                Width = Width + ShortcutWidth + 14
            end
            MaxText = math.max(MaxText, Width)
        end
    end
    Menu.Width = math.clamp(math.max(Menu.Width, math.ceil(MaxText) + 16), 120, 340)

    function Menu:Place()
        local Origin, BottomInset = GetPanelInset(Parent)
        local Camera = workspace.CurrentCamera
        local Viewport = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
        local AreaW, AreaH = Viewport.X - Origin.X - BottomInset.X, Viewport.Y - Origin.Y - BottomInset.Y
        local Width, Height = Outer.Size.X.Offset, Outer.Size.Y.Offset
        local MaxX = math.max(6, AreaW - Width - 6)
        local MaxY = math.max(6, AreaH - Height - 6)
        Outer.Position = UDim2.fromOffset(math.clamp(self.X or 0, 6, MaxX), math.clamp(self.Y or 0, 6, MaxY))
        return self
    end

    function Menu:Close()
        if not self.Visible then
            return self
        end
        self.Visible = false
        Outer.Visible = false
        Library.OpenedFrames[Outer] = nil
        return self
    end

    function Menu:Show()
        if self.Destroyed then
            return self
        end
        self.Visible = true
        Outer.Visible = true
        Library.OpenedFrames[Outer] = true
        self:Place()
        return self
    end

    function Menu:SetPosition(X, Y)
        local PointX, PointY
        if typeof(X) == 'UDim2' then
            PointX, PointY = X.X.Offset, X.Y.Offset
        elseif typeof(X) == 'Vector2' then
            PointX, PointY = X.X, X.Y
        elseif type(X) == 'table' and tonumber(X.X) and tonumber(X.Y) then
            PointX, PointY = tonumber(X.X), tonumber(X.Y)
        elseif tonumber(X) and tonumber(Y) then
            PointX, PointY = tonumber(X), tonumber(Y)
        end
        if PointX and PointY then
            self.X = PointX
            self.Y = PointY
            self:Place()
        end
        return self
    end

    function Menu:Destroy()
        if self.Destroyed then
            return
        end
        self.Destroyed = true
        self:Close()
        if Menu.OutsideConnection then
            Menu.OutsideConnection:Disconnect()
            Menu.OutsideConnection = nil
        end
        for _, Descendant in next, Outer:GetDescendants() do
            if Library.RegistryMap[Descendant] then
                Library:RemoveFromRegistry(Descendant)
            end
        end
        if Library.RegistryMap[Outer] then
            Library:RemoveFromRegistry(Outer)
        end
        Outer:Destroy()
    end

    local TotalHeight = 4
    local Order = 0

    if type(Options.Title) == 'string' and Options.Title ~= '' then
        Order = Order + 1
        local Header = Library:Create('Frame', {
            BackgroundColor3 = Library.BackgroundColor;
            BorderSizePixel = 0;
            LayoutOrder = Order;
            Size = UDim2.new(1, 0, 0, 18);
            ZIndex = 803;
            Parent = Scroll;
        })
        Library:AddToRegistry(Header, { BackgroundColor3 = 'BackgroundColor' })
        local HeaderLabel = Library:CreateLabel({
            Position = UDim2.fromOffset(6, 0);
            Size = UDim2.new(1, -8, 1, 0);
            TextSize = math.max(Library.FontSize - 1, 8);
            Text = '• ' .. Options.Title;
            TextColor3 = Library.AccentColor;
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 804;
            Parent = Header;
        })
        Library:RemoveFromRegistry(HeaderLabel)
        Library:AddToRegistry(HeaderLabel, { TextColor3 = 'AccentColor' })
        TotalHeight = TotalHeight + 18
    end

    for _, Item in next, Items do
        if type(Item) == 'table' then
            Order = Order + 1
            if Item.Separator then
                local Separator = Library:Create('Frame', {
                    BackgroundTransparency = 1;
                    BorderSizePixel = 0;
                    LayoutOrder = Order;
                    Size = UDim2.new(1, 0, 0, 9);
                    ZIndex = 803;
                    Parent = Scroll;
                })
                local Line = Library:Create('Frame', {
                    BackgroundColor3 = Library.OutlineColor;
                    BorderSizePixel = 0;
                    Position = UDim2.fromOffset(5, 4);
                    Size = UDim2.new(1, -10, 0, 1);
                    ZIndex = 804;
                    Parent = Separator;
                })
                Library:AddToRegistry(Line, { BackgroundColor3 = 'OutlineColor' })
                TotalHeight = TotalHeight + 9
            else
                local ItemText = tostring(Item.Text or Item.Name or Item.Label or '')
                local ItemButton = Library:Create('Frame', {
                    Active = true;
                    BackgroundColor3 = Library.MainColor;
                    BorderColor3 = Library.OutlineColor;
                    BorderMode = Enum.BorderMode.Middle;
                    LayoutOrder = Order;
                    Size = UDim2.new(1, -1, 0, 20);
                    ZIndex = 803;
                    Parent = Scroll;
                })
                Library:AddToRegistry(ItemButton, {
                    BackgroundColor3 = 'MainColor';
                    BorderColor3 = 'OutlineColor';
                })
                local TextLeft = 6
                if Item.Icon then
                    Library:CreateIcon(Item.Icon, {
                        Position = UDim2.fromOffset(5, 4);
                        Size = UDim2.fromOffset(12, 12);
                        ZIndex = 805;
                        Parent = ItemButton;
                    }, Item.IconFallback or '•')
                    TextLeft = 21
                end
                local Shortcut = nil
                if Item.Shortcut then
                    Shortcut = Library:CreateLabel({
                        AnchorPoint = Vector2.new(1, 0);
                        Position = UDim2.new(1, -5, 0, 0);
                        Size = UDim2.new(0.35, -5, 1, 0);
                        TextSize = math.max(Library.FontSize - 1, 8);
                        Text = tostring(Item.Shortcut);
                        TextXAlignment = Enum.TextXAlignment.Right;
                        TextColor3 = Library.AccentColor;
                        ZIndex = 805;
                        Parent = ItemButton;
                    })
                    Library:RemoveFromRegistry(Shortcut)
                    Library:AddToRegistry(Shortcut, { TextColor3 = 'AccentColor' })
                end
                local ItemLabel = Library:CreateLabel({
                    Position = UDim2.fromOffset(TextLeft, 0);
                    Size = UDim2.new(1, -(TextLeft + (Item.Shortcut and 60 or 6)), 1, 0);
                    TextSize = Library.FontSize;
                    Text = ItemText;
                    TextXAlignment = Enum.TextXAlignment.Left;
                    ZIndex = 805;
                    Parent = ItemButton;
                })
                if Item.Disabled then
                    ItemLabel.TextTransparency = 0.5
                end
                if Item.Color then
                    ItemLabel.TextColor3 = Item.Color
                elseif Item.Risk or Item.Danger then
                    Library:RemoveFromRegistry(ItemLabel)
                    Library:AddToRegistry(ItemLabel, { TextColor3 = 'RiskColor' })
                    ItemLabel.TextColor3 = Library.RiskColor
                end
                if not Item.Disabled then
                    Library:OnHighlight(ItemButton, ItemButton,
                        { BorderColor3 = 'AccentColor', ZIndex = 804 },
                        { BorderColor3 = 'OutlineColor', ZIndex = 803 }
                    )
                    Library:ConnectTap(ItemButton, function()
                        if Library:MouseIsOverOpenedFrame() and not Library.OpenedFrames[Outer] then
                            return
                        end
                        if Menu.OutsideConnection then
                            Menu.OutsideConnection:Disconnect()
                            Menu.OutsideConnection = nil
                        end
                        Menu:Close()
                        Library:SafeCallback(Item.Callback or Item.Func, Menu, Item)
                    end)
                    Library:AddFocusable(ItemButton, {
                        Activate = function()
                            Menu:Close()
                            Library:SafeCallback(Item.Callback or Item.Func, Menu, Item)
                        end
                    })
                end
                table.insert(Menu.Items, { Item = Item; Frame = ItemButton; Label = ItemLabel })
                TotalHeight = TotalHeight + 20
            end
        elseif type(Item) == 'string' then
            Order = Order + 1
            local ItemButton = Library:Create('Frame', {
                Active = true;
                BackgroundColor3 = Library.MainColor;
                BorderColor3 = Library.OutlineColor;
                BorderMode = Enum.BorderMode.Middle;
                LayoutOrder = Order;
                Size = UDim2.new(1, -1, 0, 20);
                ZIndex = 803;
                Parent = Scroll;
            })
            Library:AddToRegistry(ItemButton, {
                BackgroundColor3 = 'MainColor';
                BorderColor3 = 'OutlineColor';
            })
            local ItemLabel = Library:CreateLabel({
                Position = UDim2.fromOffset(6, 0);
                Size = UDim2.new(1, -12, 1, 0);
                TextSize = Library.FontSize;
                Text = tostring(Item);
                TextXAlignment = Enum.TextXAlignment.Left;
                ZIndex = 805;
                Parent = ItemButton;
            })
            Library:OnHighlight(ItemButton, ItemButton,
                { BorderColor3 = 'AccentColor', ZIndex = 804 },
                { BorderColor3 = 'OutlineColor', ZIndex = 803 }
            )
            Library:ConnectTap(ItemButton, function()
                Menu:Close()
            end)
            table.insert(Menu.Items, { Item = Item; Frame = ItemButton; Label = ItemLabel })
            TotalHeight = TotalHeight + 20
        end
    end

    local MaxHeight = math.max(tonumber(Options.MaxHeight) or 240, 40)
    local VisibleHeight = math.min(TotalHeight, MaxHeight)
    Outer.Size = UDim2.fromOffset(Menu.Width + 2, VisibleHeight + 2)
    Scroll.CanvasSize = UDim2.new(0, 0, 0, TotalHeight)

    local StartX, StartY
    if typeof(Position) == 'UDim2' then
        StartX, StartY = Position.X.Offset, Position.Y.Offset
    elseif typeof(Position) == 'Vector2' then
        StartX, StartY = Position.X, Position.Y
    elseif type(Position) == 'table' and tonumber(Position.X) and tonumber(Position.Y) then
        StartX, StartY = tonumber(Position.X), tonumber(Position.Y)
    else
        local Point = Library:GetPointerPoint()
        StartX, StartY = Point.X + 2, Point.Y + 2
    end
    Menu.X = StartX
    Menu.Y = StartY
    Menu:Show()

    Menu.OutsideConnection = InputService.InputBegan:Connect(function(Input)
        if not Menu.Visible then
            return
        end
        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        if Library:IsPointOverFrame(Library:GetPointerPoint(Input), Outer) then
            return
        end
        Menu:Close()
    end)

    return Menu
end

function Library:CreateToast(Config)
    if type(Config) == 'string' then
        return Library:Notify(Config)
    end
    Config = Config or {}
    local Text = Config.Text or Config.Message or Config.Title or ''
    return Library:Notify(tostring(Text), tonumber(Config.Duration or Config.Time))
end

function Library:RegisterComponent(Name, Component)
    if type(Name) ~= 'string' or Component == nil then
        return
    end
    Library.Components[Name] = Component
end

function Library:GetComponents(Name)
    if Name ~= nil then
        return Library.Components[Name]
    end
    return Library.Components
end

function Library:GetWindows()
    return Library.Windows
end

function Library:CreateComponent(TypeName, Config)
    local Registered = Library.Components[TypeName]
    if type(Registered) == 'function' then
        return Registered(Config, Library)
    elseif type(Registered) == 'table' and type(Registered.Create) == 'function' then
        return Registered:Create(Config)
    end
    Config = Config or {}
    if TypeName == 'Section' then
        return Library:CreateSection(Config)
    elseif TypeName == 'MiniWindow' then
        return Library:CreateMiniWindow(Config)
    elseif TypeName == 'FloatingWindow' then
        return Library:CreateFloatingWindow(Config)
    elseif TypeName == 'Modal' or TypeName == 'Confirm' or TypeName == 'Alert' then
        return Library:CreateModal(Config)
    elseif TypeName == 'ContextMenu' then
        return Library:CreateContextMenu(Config)
    elseif TypeName == 'Toast' or TypeName == 'Notification' then
        return Library:CreateToast(Config)
    elseif TypeName == 'Indicator' then
        return Library:CreateIndicator(Config)
    end
end

function Library:Destroy()
    Library:Unload()
end

function Library:SetKeybindMode(Mode)
    assert(Mode == 'All' or Mode == 'Active' or Mode == 'Toggled',
        "SetKeybindMode: Mode must be 'All', 'Active', or 'Toggled'")
    Library.KeybindMode = Mode
    Library:RefreshKeybinds()
end

function Library:RefreshKeybinds()
    for _, kp in ipairs(Library.KeyPickerList) do
        if not kp.NoUI then
            pcall(function() kp:Update() end)
        end
    end
    if #Library.KeyPickerList == 0 and Library.KeybindCountLabel then
        Library.KeybindCountLabel.Text = '[0 / 0]'
    end
end

function Library:SetWatermarkVisibility(Bool)
    if Library.Unloaded or not Library.Watermark then
        return
    end

    Library.Watermark.Visible = Bool;

    if Library.WatermarkToggle and Library.WatermarkToggle.TextLabel then
        local Text = Bool and 'Hide Watermark' or 'Show Watermark'
        if Library.WatermarkToggle.TextLabel.Text ~= Text then
            Library.WatermarkToggle.TextLabel.Text = Text
        end
    end
end;

function Library:SetWatermarkPosition(X, Y)
    if Library.Unloaded or not Library.Watermark then
        return
    end

    local NewX, NewY = tonumber(X), tonumber(Y)
    if not NewX or not NewY then
        return
    end

    Library.Watermark.Position = UDim2.fromOffset(NewX, NewY)
end

function Library:GetWatermarkPosition()
    if Library.Unloaded or not Library.Watermark then
        return
    end

    return Library.Watermark.Position.X.Offset, Library.Watermark.Position.Y.Offset
end

function Library:SetWatermark(Text, Info)
    if Library.Unloaded or not Library.Watermark then
        return
    end

    Library.WatermarkTitle = tostring(Text or '')
    Library.WatermarkText.Text = Library.WatermarkTitle;
    if type(Info) == 'table' and Library.SetWatermarkInfo then
        Library:SetWatermarkInfo(Info)
        return
    end
    if Library.FitWatermark then
        Library:FitWatermark()
    else
        local X, Y = Library:GetTextBounds(Text, Library.Font, Library.FontSize);
        Library.Watermark.Size = UDim2.new(0, X + 15, 0, (Y * 1.5) + 3);
    end

    if not Library.WatermarkShown then
        Library.WatermarkShown = true
        Library:SetWatermarkVisibility(true)
    end
end;
function Library:SetNotificationSoundVolume(Value)
    Library.NotificationSoundVolume = math.clamp(tonumber(Value) or 0.25, 0, 1)
end

function Library:SetNotificationSound(Value)
    Library.NotificationSoundEnabled = Value ~= false

    if not Library.NotificationSoundEnabled then
        for _, Sound in next, Library.Sounds or {} do
            pcall(function()
                Sound:Stop()
                Sound:Destroy()
            end)
        end
        Library.Sounds = {}
    end
end

function Library:PlayNotificationSound()
    if Library.Unloaded or Library.NotificationSoundEnabled == false then
        return
    end

    pcall(function()
        for _, OldSound in next, Library.Sounds do
            pcall(function()
                OldSound:Stop()
                OldSound:Destroy()
            end)
        end
        Library.Sounds = {}

        local Sound = Instance.new('Sound')
        Sound.Name = 'LinoriaNotification'
        Sound.SoundId = Library.NotificationSoundId
        Sound.Volume = Library.NotificationSoundVolume
        Sound.Parent = SoundService
        table.insert(Library.Sounds, Sound)

        SoundService:PlayLocalSound(Sound)

        Library:Delay(6, function()
            if Sound.Parent then
                Sound:Destroy()
            end
        end)
    end)
end

function Library:Notify(Text, Time)
    if Library.Unloaded then
        return
    end

    if Library.SilentLoad or Library.NotificationsSuppressed or Library.NotifyConfig.Enabled == false then
        return
    end

    Library:PlayNotificationSound()

    local cfg     = Library.NotifyConfig
    local barSide = cfg.BarSide   or 'Left'    
    local align   = cfg.Alignment or 'Left'    
    local transparency = math.clamp(tonumber(cfg.Transparency) or 0, 0, 1)
    local ModernNotify = Library:GetSkinOption('NotificationStyle', 'Default') == 'Modern'

    local NotifyTextSize = ModernNotify and math.max(Library.FontSize - 2, 9) or Library.FontSize
    local XSize, YSize = Library:GetTextBounds(Text, Library.Font, NotifyTextSize)
    if ModernNotify then
        YSize = math.max(YSize + 10, 26)
    else
        YSize = YSize + 7
    end

    local BAR_THIN  = 3   
    local BAR_THICK = 3   

    local innerPosX  = (barSide == 'Left')   and 1 or 1
    local innerPosY  = (barSide == 'Top')    and BAR_THICK or 1
    local innerSizeW = (barSide == 'Left' or barSide == 'Right') and -2 or -2
    local innerSizeH = (barSide == 'Top' or barSide == 'Bottom') and -(BAR_THICK + 1) or -2

    local labelPosX  = (barSide == 'Left')  and BAR_THIN + 2 or 4
    local labelSizeW = (barSide == 'Left' or barSide == 'Right') and -(BAR_THIN + 4) or -4

    local outerAnchor = Vector2.new(0, 0)
    local outerPosX   = 0
    if align == 'Center' then
        outerAnchor = Vector2.new(0.5, 0)
        outerPosX   = 0  
    elseif align == 'Right' then
        outerAnchor = Vector2.new(1, 0)
        outerPosX   = 0
    end

    local NotifyOuter = Library:Create('Frame', {
        BackgroundTransparency = 1;
        AnchorPoint = outerAnchor;
        BorderColor3 = Color3.new(0, 0, 0);
        Position     = (align == 'Center')
            and UDim2.new(0.5, 0, 0, 0)
            or  (align == 'Right' and UDim2.new(1, 0, 0, 0) or UDim2.new(0, 0, 0, 0));
        Size = UDim2.new(0, 0, 0, YSize);
        ClipsDescendants = true;
        ZIndex = 100;
        Parent = Library.NotificationArea;
    });
    local NotifyScale = Library:Create('UIScale', {
        Scale = 1;
        Parent = NotifyOuter;
    });
    if ModernNotify then
        Library:SetCorner(NotifyOuter, UDim.new(1, 0))
    end
    local NotifyInner = Library:Create('Frame', {
        BackgroundColor3 = ModernNotify and GetRoleColor('WindowColor') or Library.MainColor;
        BackgroundTransparency = transparency;
        BorderSizePixel = 0;
        Size = UDim2.new(1, 0, 1, 0);
        ZIndex = 101;
        Parent = NotifyOuter;
    });
    if ModernNotify then
        Library:SetCorner(NotifyInner, UDim.new(1, 0))
    end
    Library:AddToRegistry(NotifyInner, {
        BackgroundColor3 = function()
            if Library:GetSkinOption('NotificationStyle', 'Default') == 'Modern' then
                return GetRoleColor('WindowColor')
            end
            return Library.MainColor
        end;
        BorderColor3 = 'OutlineColor';
    }, true);
    local InnerFrame = Library:Create('Frame', {
        BackgroundColor3 = Color3.new(1, 1, 1);
        BorderSizePixel = 0;
        Position = UDim2.new(0, innerPosX, 0, innerPosY);
        Size     = UDim2.new(1, innerSizeW, 1, innerSizeH);
        BackgroundTransparency = ModernNotify and 1 or transparency;
        ZIndex = 102;
        Parent = NotifyInner;
    });
    local Gradient = Library:Create('UIGradient', {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Library:GetDarkerColor(Library.MainColor)),
            ColorSequenceKeypoint.new(1, Library.MainColor),
        });
        Rotation = -90;
        Enabled = not ModernNotify;
        Parent = InnerFrame;
    });
    Library:AddToRegistry(Gradient, {
        Color = function()
            return ColorSequence.new({
                ColorSequenceKeypoint.new(0, Library:GetDarkerColor(Library.MainColor)),
                ColorSequenceKeypoint.new(1, Library.MainColor),
            });
        end
    });
    local LowerText = tostring(Text):lower()
    local IsKillNotice = LowerText:find('kill', 1, true) ~= nil or LowerText:find('eliminat', 1, true) ~= nil
    local NotifyIconBadge = Library:Create('Frame', {
        BackgroundColor3 = Library.BackgroundColor:Lerp(Library.FontColor, 0.14);
        BorderSizePixel = 0;
        AnchorPoint = Vector2.new(0, 0.5);
        Position = UDim2.new(0, 5, 0.5, 0);
        Size = UDim2.fromOffset(16, 16);
        ClipsDescendants = true;
        Visible = ModernNotify;
        ZIndex = 103;
        Parent = NotifyOuter;
    });
    if ModernNotify then
        Library:SetCorner(NotifyIconBadge, UDim.new(1, 0))
    end
    Library:AddToRegistry(NotifyIconBadge, {
        BackgroundColor3 = function()
            return Library.BackgroundColor:Lerp(Library.FontColor, 0.14)
        end
    }, true);
    local NotifyIcon = Library:CreateIcon(IsKillNotice and 'skull' or 'clock', {
        AnchorPoint = Vector2.new(0.5, 0.5);
        Position = UDim2.new(0.5, 0, 0.5, 0);
        Size = UDim2.fromOffset(9, 9);
        Visible = ModernNotify;
        ZIndex = 104;
        TextSize = 9;
        Parent = NotifyIconBadge;
    }, IsKillNotice and '☠' or '◷');
    Library:AddToRegistry(NotifyIcon, {
        TextColor3 = function()
            if IsKillNotice then
                return Library.RiskColor
            end
            return Library.FontColor:Lerp(Library.BackgroundColor, 0.1)
        end
    }, true);
    if ModernNotify then
        labelPosX = 28
        labelSizeW = -40
    end
    local NotifyLabel = Library:CreateLabel({
        Position = UDim2.new(0, labelPosX, 0, 0);
        Size     = UDim2.new(1, labelSizeW, 1, 0);
        Text     = Text;
        TextXAlignment = (align == 'Center')
            and Enum.TextXAlignment.Center
            or  Enum.TextXAlignment.Left;
        TextSize = NotifyTextSize;
        TextTransparency = transparency;
        ZIndex   = 103;
        Parent   = InnerFrame;
    });
    local AccentBar = Library:Create('Frame', {
        BackgroundColor3 = Library.AccentColor;
        BackgroundTransparency = transparency;
        BorderSizePixel  = 0;
        ZIndex           = 104;
        Parent           = NotifyOuter;
    });
    if barSide == 'Left' then
        AccentBar.Position = UDim2.new(0, -1, 0, -1)
        AccentBar.Size     = UDim2.new(0, BAR_THIN, 1, 2)
    elseif barSide == 'Right' then
        AccentBar.Position = UDim2.new(1, -BAR_THIN + 1, 0, -1)
        AccentBar.Size     = UDim2.new(0, BAR_THIN, 1, 2)
    elseif barSide == 'Top' then
        AccentBar.Position = UDim2.new(0, -1, 0, -1)
        AccentBar.Size     = UDim2.new(1, 2, 0, BAR_THICK)
    elseif barSide == 'Bottom' then
        AccentBar.Position = UDim2.new(0, -1, 1, -BAR_THICK + 1)
        AccentBar.Size     = UDim2.new(1, 2, 0, BAR_THICK)
    end

    Library:AddToRegistry(AccentBar, {
        BackgroundColor3 = 'AccentColor';
    }, true);
    if ModernNotify then
        AccentBar.Visible = false
    end
    local barExtra = (barSide == 'Left' or barSide == 'Right') and BAR_THIN or 0
    local minWidth = math.max(tonumber(cfg.MinWidth) or 120, 1)
    local maxWidth = math.max(tonumber(cfg.MaxWidth) or 420, minWidth)
    local fixedWidth = tonumber(cfg.Width)
    local finalWidth = fixedWidth and math.max(fixedWidth, minWidth)
        or math.ceil(math.clamp(XSize + (ModernNotify and 42 or 12) + barExtra, minWidth, maxWidth))
    if ModernNotify and Library:AnimationsEnabled() then
        NotifyScale.Scale = 0.96
        Library:Tween(NotifyScale, Library:GetAnimationDuration(0.2), { Scale = 1 }, Library:GetAnimationStyle(nil, Enum.EasingStyle.Quint), Enum.EasingDirection.Out)
    end
    pcall(NotifyOuter.TweenSize, NotifyOuter,
        UDim2.new(0, finalWidth, 0, YSize), 'Out', 'Quad', 0.4, true);
    Library:Delay(Time or 5, function()
        if not NotifyOuter.Parent then
            return
        end

        pcall(NotifyOuter.TweenSize, NotifyOuter,
            UDim2.new(0, 0, 0, YSize), 'Out', 'Quad', 0.4, true);
        Library:Delay(0.45, function()
            NotifyOuter:Destroy();
        end)
    end);
end;

function Library:SetNotifyConfig(Options)
    for Key, Value in next, Options or {} do
        Library.NotifyConfig[Key] = Value
    end

    if Library.UpdateNotifAlignment then
        Library.UpdateNotifAlignment()
    end
end

function Library:SetSilentLoad(Value)
    Library.SilentLoad = Value and true or false
    Library.NotificationsSuppressed = Library.SilentLoad
    Library.Silent = Library.SilentLoad

    if Library.SilentLoad and Library.Toggled then
        Library:Toggle()
    end
end

function Library:SetAutoLoad(Value, Source)
    Library.AutoLoad = Value and true or false
    if type(Source) == 'string' and Source ~= '' then
        Library.AutoLoadSource = Source
    end

    local Queue = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
    if not Queue then
        return
    end
    if not Library.AutoLoad then
        pcall(Queue, '')
        return
    end
    if Library.AutoLoadSource == '' then
        return
    end
    pcall(Queue, Library.AutoLoadSource)
end

function Library:SetWindowSize(Width, Height)
    if Library.Unloaded or not Library.MainFrame then
        return
    end

    local NewWidth = tonumber(Width)
    local NewHeight = tonumber(Height)
    if not NewWidth or not NewHeight then
        return
    end

    local Camera = workspace.CurrentCamera
    local Viewport = Camera and Camera.ViewportSize or Vector2.new(1920, 1080)
    NewWidth = math.clamp(NewWidth, 320, math.max(Viewport.X - 20, 320))
    NewHeight = math.clamp(NewHeight, 240, math.max(Viewport.Y - 20, 240))

    Library.MainFrame.Size = UDim2.fromOffset(NewWidth, NewHeight)
    Library.WindowSize = {
        Width = NewWidth;
        Height = NewHeight;
    }
end

function Library:CreateWindow(...)
    if Library.Unloaded then
        return
    end

    local Arguments = { ... }
    local Config = { AnchorPoint = Vector2.zero }

    if type(...) == 'table' then
        Config = ...;
    else
        Config.Title = Arguments[1]
        Config.AutoShow = Arguments[2] or false;
    end

    if type(Config.Title) ~= 'string' then Config.Title = 'No title' end
    if type(Config.ShowCustomCursor) == 'boolean' then Library.ShowCustomCursor = Config.ShowCustomCursor end
    if type(Config.MenuFadeTime) ~= 'number' then Config.MenuFadeTime = 0.2 end
    local WindowDefaults = Library.WindowDefaults or {}
    local TabLayout = NormalizeTabLayout(Config.TabLayout or Config.TabStyle or Config.TabPosition) or NormalizeTabLayout(WindowDefaults.TabLayout) or 'Left'
    local TabSidebarWidth = math.clamp(tonumber(Config.TabSidebarWidth) or tonumber(WindowDefaults.TabSidebarWidth) or 110, 64, 260)
    local TabPadding = tonumber(Config.TabPadding)
    if not TabPadding then TabPadding = tonumber(WindowDefaults.TabPadding) or 0 end
    local TabButtonStyle = NormalizeTabButtonStyle(Config.TabButtonStyle) or NormalizeTabButtonStyle(Library.TabButtonStyle) or NormalizeTabButtonStyle(WindowDefaults.TabButtonStyle) or 'Default'

    if typeof(Config.Size) ~= 'UDim2' and Library.WindowSize and Library.WindowSize.Width and Library.WindowSize.Height then
        Config.Size = UDim2.fromOffset(Library.WindowSize.Width, Library.WindowSize.Height)
    end
    if typeof(Config.Size) ~= 'UDim2' then Config.Size = UDim2.fromOffset(530, 640) end
    if typeof(Config.Position) ~= 'UDim2' then Config.Position = UDim2.fromOffset(175, 50) end

    if InputService.TouchEnabled then
        local vp = workspace.CurrentCamera.ViewportSize
        local maxWidth = math.min(Config.Size.X.Offset, vp.X - 20)
      
        local maxHeight = math.min(Config.Size.Y.Offset, vp.Y - 60)
        Config.Size = UDim2.fromOffset(maxWidth, maxHeight)
    end

    if Config.Center then
        Config.AnchorPoint = Vector2.new(0.5, 0.5)
        Config.Position = UDim2.fromScale(0.5, 0.5)
    end

    local Window = {
        Tabs = {};
        ChromeOptions = {};
    };

    local function WindowOption(Key, Default)
        local Overrides = Window.ChromeOptions
        if type(Overrides) == 'table' and Overrides[Key] ~= nil then
            return Overrides[Key]
        end
        return Library:GetSkinOption(Key, Default)
    end

    local Outer = Library:Create('Frame', {
        AnchorPoint = Config.AnchorPoint,
        BackgroundColor3 = Color3.new(0, 0, 0);
        BorderSizePixel = 0;
        Position = Config.Position,
        Size = Config.Size,
        Visible = false;
        ZIndex = 1;
        Parent = ScreenGui;
    });
    local WindowScale = Library:Create('UIScale', {
        Name = 'WindowScale';
        Scale = 1;
        Parent = Outer;
    })
    Library:MakeDraggable(Outer, 25, true);

    Library.MainFrame = Outer
    Library.WindowSize = {
        Width = Config.Size.X.Offset;
        Height = Config.Size.Y.Offset;
    }

    local ResizeGrip = nil
    do
        ResizeGrip = Library:Create('TextButton', {
            Name = 'ResizeGrip';
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            AnchorPoint = Vector2.new(1, 1);
            Position = UDim2.new(1, 0, 1, 0);
            Size = UDim2.fromOffset(18, 18);
            Text = '';
            AutoButtonColor = false;
            Visible = Config.Resizable ~= false;
            ZIndex = 10;
            Parent = Outer;
        })

        local Resizing = false
        local ResizeStart = nil
        local StartSize = nil

        ResizeGrip.InputBegan:Connect(function(Input)
            if Window.Resizable == false or Library.Locked or Outer:GetAttribute('LibraryLocked') then
                return
            end
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                Resizing = true
                ResizeStart = Input.Position
                StartSize = Outer.AbsoluteSize
            end
        end)

        Library:TrackedConnect(InputService.InputChanged, function(Input)
            if not Resizing then
                return
            end
            if Input.UserInputType ~= Enum.UserInputType.MouseMovement and Input.UserInputType ~= Enum.UserInputType.Touch then
                return
            end

            local Delta = Input.Position - ResizeStart
            Library:SetWindowSize(StartSize.X + Delta.X, StartSize.Y + Delta.Y)
        end)

        Library:TrackedConnect(InputService.InputEnded, function(Input)
            if not Resizing then
                return
            end
            if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                return
            end

            Resizing = false
            Library:AttemptSave()
        end)
    end

    local Inner = Library:Create('Frame', {
        Name = "Inner",
        BackgroundColor3 = GetRoleColor('WindowColor');
        BorderColor3 = Library.OutlineColor;
        BorderMode = Enum.BorderMode.Inset;
        Position = UDim2.new(0, 1, 0, 1);
        Size = UDim2.new(1, -2, 1, -2);
        ZIndex = 1;
        Parent = Outer;
    });
    Library:AddToRegistry(Inner, {
        BackgroundColor3 = 'WindowColor';
        BorderColor3 = 'OutlineColor';
    });
    Library:MarkOutlinePair(Outer, Inner)
    local WindowLabel = Library:CreateLabel({
        Position = UDim2.new(0, 0, 0, 0);
        Size = UDim2.new(1, 0, 0, 25);
        Text = Config.Title or '';
        RichText = true; 
        TextXAlignment = Enum.TextXAlignment.Center;
        ZIndex = 1;
        Parent = Inner;
    });
    local MapNameLabel = Library:CreateLabel({
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -7, 0, 0),
        Size = UDim2.new(0, 0, 0, 25),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = 'Loading...',
        TextColor3 = Library.AccentColor,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 1,
        Parent = Inner;
    });
    Library:AddToRegistry(MapNameLabel, {
        TextColor3 = 'AccentColor';
    });
    task.spawn(function()
        local success, info = pcall(function()
            return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
        end)
        if success and info and info.Name then
            MapNameLabel.Text = info.Name
        else
            MapNameLabel.Text = game.Name or "Unknown Map"
        end
    end)


    local function GetSidebarBackdropColor()
        return GetRoleColor('SidebarColor')
    end
    local TabBarOuter = Library:Create('Frame', {
        BackgroundColor3 = GetRoleColor('TabBarColor');
        BorderColor3 = Library.OutlineColor;
        Position = UDim2.new(0, 8, 0, 25);
        Size = UDim2.new(1, -16, 0, 29);
        ZIndex = 1;
        Parent = Inner;
    });
    Library:AddToRegistry(TabBarOuter, {
        BackgroundColor3 = GetSidebarBackdropColor;
        BorderColor3 = 'OutlineColor';
    });
    local TabBarInner = Library:Create('ScrollingFrame', {
        BackgroundColor3 = GetRoleColor('TabBarColor');
        BorderColor3 = Color3.new(0, 0, 0);
        BorderMode = Enum.BorderMode.Inset;
        Size = UDim2.new(1, 0, 1, 0);
        CanvasSize = UDim2.new(0, 0, 0, 0);
        CanvasPosition = Vector2.new(0, 0);
        ScrollingDirection = Enum.ScrollingDirection.X;
        ElasticBehavior = Enum.ElasticBehavior.Never;
        TopImage = '';
        BottomImage = '';
        ScrollBarThickness = Library.TabScrollBarThickness;
        ScrollBarImageColor3 = Library.AccentColor;
        ZIndex = 1;
        Parent = TabBarOuter;
    });
    TabBarInner:SetAttribute('TabScroll', true)
    Library:AddToRegistry(TabBarInner, {
        BackgroundColor3 = GetSidebarBackdropColor;
        ScrollBarImageColor3 = 'AccentColor';
    });
    Library:MakeWheelScrollable(TabBarInner)
    local TabArea = Library:Create('Frame', {
        BackgroundTransparency = 1;
        Position = UDim2.new(0, 4, 0, 4);
        Size = UDim2.new(1, -8, 1, -10);
        ZIndex = 1;
        Parent = TabBarInner;
    });
    local TabListLayout = Library:Create('UIListLayout', {
        Padding = UDim.new(0, TabPadding);
        FillDirection = Enum.FillDirection.Horizontal;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Parent = TabArea;
    });
    local ApplyTabOverflow
    local RequestTabOverflow
    TabListLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
        if RequestTabOverflow then
            RequestTabOverflow()
        end
    end)
    TabBarInner:GetPropertyChangedSignal('AbsoluteSize'):Connect(function()
        if RequestTabOverflow then
            RequestTabOverflow()
        end
    end)
    local MainSectionOuter = Library:Create('Frame', {
        BackgroundColor3 = GetRoleColor('PanelColor');
        BorderColor3 = Library.OutlineColor;
        Position = UDim2.new(0, 8, 0, 58);
        Size = UDim2.new(1, -16, 1, -66);
        ZIndex = 1;
        Parent = Inner;
    });
    Library:AddToRegistry(MainSectionOuter, {
        BackgroundColor3 = 'PanelColor';
        BorderColor3 = 'OutlineColor';
    });
    local MainSectionInner = Library:Create('Frame', {
        BackgroundColor3 = GetRoleColor('PanelColor');
        BorderColor3 = Color3.new(0, 0, 0);
        BorderMode = Enum.BorderMode.Inset;
        Position = UDim2.new(0, 0, 0, 0);
        Size = UDim2.new(1, 0, 1, 0);
        ZIndex = 1;
        Parent = MainSectionOuter;
    });
    Library:AddToRegistry(MainSectionInner, {
        BackgroundColor3 = 'PanelColor';
    });
    local     TabContainer = Library:Create('Frame', {
        BackgroundColor3 = GetRoleColor('WindowColor');
        BorderColor3 = Library.OutlineColor;
        Position = UDim2.new(0, 8, 0, 8);
        Size = UDim2.new(1, -16, 1, -16);
        ZIndex = 2;
        Parent = MainSectionInner;
    });
    Library:AddToRegistry(TabContainer, {
        BackgroundColor3 = 'WindowColor';
        BorderColor3 = 'OutlineColor';
    });

    local Chrome = {
        Sections = {};
        SectionLabels = {};
        SidebarHeaderHeight = 0;
        ContentOffset = 0;
    }
    local SidebarDivider = Library:Create('Frame', {
        Name = 'SidebarDivider';
        BackgroundColor3 = Library.OutlineColor;
        BorderSizePixel = 0;
        Position = UDim2.new(0, TabSidebarWidth, 0, 0);
        Size = UDim2.new(0, 1, 1, 0);
        Visible = false;
        ZIndex = 3;
        Parent = Inner;
    });
    Library:AddToRegistry(SidebarDivider, {
        BackgroundColor3 = function()
            return GetRoleColor('SidebarDividerColor')
        end;
    });
    Chrome.SidebarDivider = SidebarDivider
    local TopBarHeight = 25
    local UpdatingSearch = false
    local ApplyTabFilter

    local function SetDynamicColor(Object, Property, Getter)
        local Data = Library.RegistryMap[Object]
        if Data then
            Data.Properties[Property] = Getter
        end
        Object[Property] = Getter()
    end

    local function CreateChromeIcon(Parent, Fallback, SizeValue)
        return Library:CreateIcon('', {
            Name = 'Icon';
            BackgroundTransparency = 1;
            AnchorPoint = Vector2.new(0, 0.5);
            Position = UDim2.new(0, 0, 0.5, 0);
            Size = UDim2.fromOffset(SizeValue, SizeValue);
            TextSize = SizeValue;
            Visible = false;
            ZIndex = 6;
            Parent = Parent;
        }, Fallback)
    end

    local TopBrand = Library:Create('Frame', {
        Name = 'Brand';
        BackgroundTransparency = 1;
        Position = UDim2.new(0, 14, 0, 0);
        Size = UDim2.new(0, 220, 0, 25);
        Visible = false;
        ZIndex = 4;
        Parent = Inner;
    });
    local TopBrandIcon = CreateChromeIcon(TopBrand, '✦', 16);
    local TopBrandLabel = Library:CreateLabel({
        BackgroundTransparency = 1;
        Position = UDim2.new(0, 24, 0, 0);
        Size = UDim2.new(1, -24, 1, 0);
        Text = '';
        TextSize = Library.FontSize + 1;
        TextXAlignment = Enum.TextXAlignment.Left;
        ZIndex = 5;
        Parent = TopBrand;
    });

    local SidebarHeader = Library:Create('Frame', {
        Name = 'SidebarHeader';
        BackgroundTransparency = 1;
        Position = UDim2.new(0, 0, 0, 0);
        Size = UDim2.new(1, 0, 0, 0);
        Visible = false;
        ZIndex = 6;
        Parent = TabBarOuter;
    });
    local SidebarBrand = Library:Create('Frame', {
        Name = 'Brand';
        BackgroundTransparency = 1;
        Position = UDim2.new(0, 12, 0, 0);
        Size = UDim2.new(1, -24, 0, 38);
        Visible = false;
        ZIndex = 6;
        Parent = SidebarHeader;
    });
    local SidebarBrandIcon = CreateChromeIcon(SidebarBrand, '⚡', 16);
    local SidebarBrandLabel = Library:CreateLabel({
        BackgroundTransparency = 1;
        Position = UDim2.new(0, 24, 0, 0);
        Size = UDim2.new(1, -24, 1, 0);
        Text = '';
        TextSize = Library.FontSize + 1;
        TextXAlignment = Enum.TextXAlignment.Left;
        ZIndex = 6;
        Parent = SidebarBrand;
    });
    local function GetSearchBackdropColor()
        return ResolveSkinColor(WindowOption('SearchBackgroundColor', 'MainColor'), Library.MainColor)
    end
    local SidebarSearchBox = Library:Create('Frame', {
        Name = 'SidebarSearch';
        BackgroundColor3 = GetSearchBackdropColor();
        BorderSizePixel = 0;
        Position = UDim2.new(0, 10, 0, 5);
        Size = UDim2.new(1, -20, 0, 28);
        Visible = false;
        ZIndex = 6;
        Parent = SidebarHeader;
    });
    Library:AddToRegistry(SidebarSearchBox, { BackgroundColor3 = GetSearchBackdropColor });
    Library:SetCorner(SidebarSearchBox, UDim.new(0, 6));
    local SidebarSearchIcon = Library:CreateIcon('search', {
        Name = 'SearchIcon';
        BackgroundTransparency = 1;
        AnchorPoint = Vector2.new(0, 0.5);
        Position = UDim2.new(0, 10, 0.5, 0);
        Size = UDim2.fromOffset(13, 13);
        TextSize = 13;
        ZIndex = 7;
        Parent = SidebarSearchBox;
    }, '⌕');
    local SidebarSearchInput = Library:Create('TextBox', {
        Name = 'SearchInput';
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 28, 0, 0);
        Size = UDim2.new(1, -36, 1, 0);
        Text = '';
        PlaceholderText = 'Search...';
        PlaceholderColor3 = Library.FontColor:Lerp(Library.BackgroundColor, 0.4);
        TextColor3 = Library.FontColor;
        TextSize = Library.FontSize - 1;
        TextXAlignment = Enum.TextXAlignment.Left;
        ClearTextOnFocus = false;
        ZIndex = 7;
        Parent = SidebarSearchBox;
    });
    Library:AddToRegistry(SidebarSearchInput, {
        TextColor3 = 'FontColor';
        PlaceholderColor3 = function()
            return Library.FontColor:Lerp(Library.BackgroundColor, 0.4)
        end;
    });

    local TopSearchBox = Library:Create('Frame', {
        Name = 'TopSearch';
        BackgroundColor3 = GetSearchBackdropColor();
        BorderSizePixel = 0;
        AnchorPoint = Vector2.new(1, 0.5);
        Position = UDim2.new(1, -14, 0, 22);
        Size = UDim2.new(0, 150, 0, 24);
        Visible = false;
        ZIndex = 4;
        Parent = Inner;
    });
    Library:AddToRegistry(TopSearchBox, { BackgroundColor3 = GetSearchBackdropColor });
    Library:SetCorner(TopSearchBox, UDim.new(0, 7));
    local TopSearchIcon = Library:CreateIcon('search', {
        Name = 'SearchIcon';
        BackgroundTransparency = 1;
        AnchorPoint = Vector2.new(0, 0.5);
        Position = UDim2.new(0, 8, 0.5, 0);
        Size = UDim2.fromOffset(12, 12);
        TextSize = 12;
        ZIndex = 7;
        Parent = TopSearchBox;
    }, '⌕');
    local TopSearchInput = Library:Create('TextBox', {
        Name = 'SearchInput';
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 24, 0, 0);
        Size = UDim2.new(1, -30, 1, 0);
        Text = '';
        PlaceholderText = 'Search';
        PlaceholderColor3 = Library.FontColor:Lerp(Library.BackgroundColor, 0.4);
        TextColor3 = Library.FontColor;
        TextSize = Library.FontSize - 1;
        TextXAlignment = Enum.TextXAlignment.Left;
        ClearTextOnFocus = false;
        ZIndex = 7;
        Parent = TopSearchBox;
    });
    Library:AddToRegistry(TopSearchInput, {
        TextColor3 = 'FontColor';
        PlaceholderColor3 = function()
            return Library.FontColor:Lerp(Library.BackgroundColor, 0.4)
        end;
    });

    local SidebarProfile = Library:Create('Frame', {
        Name = 'Profile';
        BackgroundTransparency = 1;
        AnchorPoint = Vector2.new(0, 1);
        Position = UDim2.new(0, 0, 1, 0);
        Size = UDim2.new(1, 0, 0, 44);
        Visible = false;
        ZIndex = 7;
        Parent = TabBarOuter;
    });
    local SidebarProfileDivider = Library:Create('Frame', {
        Name = 'Divider';
        BackgroundColor3 = Library.OutlineColor;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 6, 0, 0);
        Size = UDim2.new(1, -12, 0, 1);
        ZIndex = 7;
        Parent = SidebarProfile;
    });
    Library:AddToRegistry(SidebarProfileDivider, {
        BackgroundColor3 = function()
            return GetRoleColor('SidebarDividerColor')
        end
    });
    local SidebarProfileAvatar = Library:Create('Frame', {
        Name = 'Avatar';
        BackgroundColor3 = Library.MainColor;
        BorderSizePixel = 0;
        Position = UDim2.fromOffset(6, 9);
        Size = UDim2.fromOffset(28, 28);
        ClipsDescendants = true;
        ZIndex = 8;
        Parent = SidebarProfile;
    });
    Library:AddToRegistry(SidebarProfileAvatar, { BackgroundColor3 = 'MainColor' });
    Library:SetCorner(SidebarProfileAvatar, UDim.new(1, 0));
    local SidebarProfileImage = Library:Create('ImageLabel', {
        Name = 'Image';
        BackgroundTransparency = 1;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 0, 0, 0);
        Size = UDim2.new(1, 0, 1, 0);
        Image = '';
        ScaleType = Enum.ScaleType.Crop;
        ZIndex = 9;
        Parent = SidebarProfileAvatar;
    });
    local SidebarProfileNameRow = Library:Create('Frame', {
        Name = 'NameRow';
        BackgroundTransparency = 1;
        Position = UDim2.new(0, 42, 0, 7);
        Size = UDim2.new(1, -48, 0, 16);
        ZIndex = 8;
        Parent = SidebarProfile;
    });
    Library:Create('UIListLayout', {
        Padding = UDim.new(0, 4);
        FillDirection = Enum.FillDirection.Horizontal;
        VerticalAlignment = Enum.VerticalAlignment.Center;
        SortOrder = Enum.SortOrder.LayoutOrder;
        Parent = SidebarProfileNameRow;
    });
    local SidebarProfileName = Library:CreateLabel({
        Name = 'DisplayName';
        LayoutOrder = 1;
        Size = UDim2.new(0, 0, 1, 0);
        AutomaticSize = Enum.AutomaticSize.X;
        AnchorPoint = Vector2.new(0, 0);
        Text = '';
        TextSize = Library.FontSize;
        TextXAlignment = Enum.TextXAlignment.Left;
        ZIndex = 8;
        Parent = SidebarProfileNameRow;
    });
    local SidebarProfileBadge = Library:CreateIcon('badge-check', {
        Name = 'Badge';
        LayoutOrder = 2;
        BackgroundTransparency = 1;
        Size = UDim2.fromOffset(11, 11);
        TextSize = 11;
        Visible = false;
        ZIndex = 8;
        Parent = SidebarProfileNameRow;
    }, '✓');
    local SidebarProfileTag = Library:CreateLabel({
        Name = 'Username';
        Position = UDim2.new(0, 42, 0, 23);
        Size = UDim2.new(1, -48, 0, 13);
        Text = '';
        TextSize = math.max(Library.FontSize - 2, 8);
        TextXAlignment = Enum.TextXAlignment.Left;
        ZIndex = 8;
        Parent = SidebarProfile;
    });
    local ProfileWaitQueued = false
    local function ResolveSidebarProfile()
        local Player = LocalPlayer or Players.LocalPlayer
        if not Player then
            if not ProfileWaitQueued then
                ProfileWaitQueued = true
                task.spawn(function()
                    local Ok, Waited = pcall(function()
                        return Players:WaitForChild('LocalPlayer', 5)
                    end)
                    ProfileWaitQueued = false
                    if Ok and Waited and SidebarProfile.Visible then
                        ResolveSidebarProfile()
                    end
                end)
            end
            return
        end
        local SuccessName, Username = pcall(function() return Player.Name end)
        local SuccessDisplay, DisplayName = pcall(function() return Player.DisplayName end)
        local SuccessId, UserId = pcall(function() return Player.UserId end)
        if not SuccessName or type(Username) ~= 'string' then
            Username = 'Player'
        end
        if not SuccessDisplay or type(DisplayName) ~= 'string' or DisplayName == '' then
            DisplayName = Username
        end
        local OverrideDisplay = WindowOption('ProfileDisplayName')
        local OverrideUser = WindowOption('ProfileUsername')
        if type(OverrideDisplay) == 'string' and OverrideDisplay ~= '' then
            DisplayName = OverrideDisplay
        end
        if type(OverrideUser) == 'string' and OverrideUser ~= '' then
            Username = OverrideUser
        end
        SidebarProfileName.Text = tostring(DisplayName)
        SidebarProfileTag.Text = '@' .. tostring(Username)
        local OverrideAvatar = WindowOption('ProfileAvatar')
        if type(OverrideAvatar) == 'string' and OverrideAvatar ~= '' then
            SidebarProfileImage.Image = OverrideAvatar
        elseif SuccessId and tonumber(UserId) then
            SidebarProfileImage.Image = 'rbxthumb://type=AvatarHeadShot&id=' .. tostring(UserId) .. '&w=150&h=150'
        end
    end

    local TopTabHeader = Library:Create('Frame', {
        Name = 'ActiveTabHeader';
        BackgroundTransparency = 1;
        AnchorPoint = Vector2.new(0.5, 0);
        Position = UDim2.new(0.5, 0, 0, 0);
        Size = UDim2.new(0, 120, 0, 25);
        Visible = false;
        ZIndex = 4;
        Parent = Inner;
    });
    local TopTabHeaderIcon = CreateChromeIcon(TopTabHeader, '◎', 14);
    local TopTabHeaderLabel = Library:CreateLabel({
        BackgroundTransparency = 1;
        Position = UDim2.new(0, 22, 0, 0);
        Size = UDim2.new(1, -22, 1, 0);
        Text = '';
        TextSize = Library.FontSize + 1;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextYAlignment = Enum.TextYAlignment.Center;
        ZIndex = 5;
        Parent = TopTabHeader;
    });

    local ContentHeader = Library:Create('Frame', {
        Name = 'ActiveTabHeader';
        BackgroundColor3 = Library.MainColor;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 8, 0, 6);
        Size = UDim2.new(0, 110, 0, 26);
        Visible = false;
        ZIndex = 5;
        Parent = MainSectionInner;
    });
    Library:AddToRegistry(ContentHeader, { BackgroundColor3 = 'MainColor' });
    Library:SetCorner(ContentHeader, UDim.new(0, 7));
    local ContentHeaderIcon = CreateChromeIcon(ContentHeader, '◎', 14);
    local ContentHeaderLabel = Library:CreateLabel({
        BackgroundTransparency = 1;
        Position = UDim2.new(0, 28, 0, 0);
        Size = UDim2.new(1, -34, 1, 0);
        Text = '';
        TextSize = Library.FontSize;
        TextXAlignment = Enum.TextXAlignment.Left;
        TextYAlignment = Enum.TextYAlignment.Center;
        ZIndex = 6;
        Parent = ContentHeader;
    });
    local HeaderDivider = Library:Create('Frame', {
        Name = 'TopBarDivider';
        BackgroundColor3 = Library.OutlineColor;
        BorderSizePixel = 0;
        Position = UDim2.new(0, 0, 0, 0);
        Size = UDim2.new(1, 0, 0, 1);
        Visible = false;
        ZIndex = 3;
        Parent = MainSectionInner;
    });
    Library:AddToRegistry(HeaderDivider, {
        BackgroundColor3 = function()
            return GetRoleColor('SidebarDividerColor')
        end
    });
    SetDynamicColor(SidebarSearchIcon, 'TextColor3', function()
        return Library.FontColor:Lerp(Library.BackgroundColor, 0.45)
    end)
    SetDynamicColor(TopSearchIcon, 'TextColor3', function()
        return Library.FontColor:Lerp(Library.BackgroundColor, 0.45)
    end)
    SetDynamicColor(SidebarProfileBadge, 'TextColor3', function()
        return ResolveSkinColor(WindowOption('ProfileBadgeColor'), Library.AccentColor)
    end)
    SetDynamicColor(SidebarProfileTag, 'TextColor3', function()
        return Library.FontColor:Lerp(Library.BackgroundColor, 0.42)
    end)

    Chrome.TopBrand = TopBrand;
    Chrome.SidebarDivider = SidebarDivider;
    Chrome.TopBrandIcon = TopBrandIcon;
    Chrome.TopBrandLabel = TopBrandLabel;
    Chrome.SidebarHeader = SidebarHeader;
    Chrome.SidebarBrand = SidebarBrand;
    Chrome.SidebarBrandIcon = SidebarBrandIcon;
    Chrome.SidebarBrandLabel = SidebarBrandLabel;
    Chrome.SidebarSearch = SidebarSearchBox;
    Chrome.SidebarSearchInput = SidebarSearchInput;
    Chrome.TopSearch = TopSearchBox;
    Chrome.TopSearchInput = TopSearchInput;
    Chrome.TopTabHeader = TopTabHeader;
    Chrome.TopTabHeaderIcon = TopTabHeaderIcon;
    Chrome.TopTabHeaderLabel = TopTabHeaderLabel;
    Chrome.ContentHeader = ContentHeader;
    Chrome.ContentHeaderIcon = ContentHeaderIcon;
    Chrome.ContentHeaderLabel = ContentHeaderLabel;
    Chrome.HeaderDivider = HeaderDivider;
    Chrome.SidebarProfile = SidebarProfile;
    Chrome.SidebarProfileDivider = SidebarProfileDivider;
    Chrome.SidebarProfileAvatar = SidebarProfileAvatar;
    Chrome.SidebarProfileImage = SidebarProfileImage;
    Chrome.SidebarProfileName = SidebarProfileName;
    Chrome.SidebarProfileBadge = SidebarProfileBadge;
    Chrome.SidebarProfileTag = SidebarProfileTag;
    Chrome.SidebarProfileHeight = 0;

    local function HandleSearchChanged(Source)
        if UpdatingSearch or not ApplyTabFilter then
            return
        end
        UpdatingSearch = true
        local Text = tostring(Source.Text or '')
        for _, Box in next, { SidebarSearchInput, TopSearchInput } do
            if Box ~= Source and Box.Text ~= Text then
                Box.Text = Text
            end
        end
        UpdatingSearch = false
        ApplyTabFilter(Text)
    end
    SidebarSearchInput:GetPropertyChangedSignal('Text'):Connect(function()
        HandleSearchChanged(SidebarSearchInput)
    end)
    TopSearchInput:GetPropertyChangedSignal('Text'):Connect(function()
        HandleSearchChanged(TopSearchInput)
    end)

    Window.TabBar = TabBarOuter
    Window.TabBarInner = TabBarInner
    Window.TabArea = TabArea
    Window.TabListLayout = TabListLayout
    Window.TabContainer = TabContainer
    Window.MainSection = MainSectionOuter
    Window.MainSectionInner = MainSectionInner
    Window.Chrome = Chrome
    Window.TabLayout = TabLayout
    Window.TabSidebarWidth = TabSidebarWidth
    Window.TabButtonStyle = TabButtonStyle
    Window.TabPadding = TabPadding
    Window.SectionMap = {}
    Window.TabOrderCount = 0
    Window.TabFilter = ''

    local UpdatingTabLayout = false
    local OverflowQueued = false

    local function IsSidebarLayout()
        return TabLayout == 'LeftSidebar' or TabLayout == 'RightSidebar'
    end

    local function IsBelowLayout()
        return TabLayout == 'Below' or TabLayout == 'BelowLeft' or TabLayout == 'BelowRight'
    end

    local function SetFramePosition(Object, Value)
        local Old = Object.Position
        if Old.X.Scale ~= Value.X.Scale or Old.X.Offset ~= Value.X.Offset or Old.Y.Scale ~= Value.Y.Scale or Old.Y.Offset ~= Value.Y.Offset then
            Object.Position = Value
        end
    end

    local function SetFrameSize(Object, Value)
        local Old = Object.Size
        if Old.X.Scale ~= Value.X.Scale or Old.X.Offset ~= Value.X.Offset or Old.Y.Scale ~= Value.Y.Scale or Old.Y.Offset ~= Value.Y.Offset then
            Object.Size = Value
        end
    end

    local function SetCanvasSize(Object, Value)
        local Old = Object.CanvasSize
        if Old.X.Scale ~= Value.X.Scale or Old.X.Offset ~= Value.X.Offset or Old.Y.Scale ~= Value.Y.Scale or Old.Y.Offset ~= Value.Y.Offset then
            Object.CanvasSize = Value
        end
    end

    local function SetListPadding(Value)
        local Current = TabListLayout.Padding
        if not Current or Current.Scale ~= 0 or Current.Offset ~= Value then
            TabListLayout.Padding = UDim.new(0, Value)
        end
    end

    local function CreateSectionEntry(SectionName)
        local SectionFrame = Library:Create('Frame', {
            Name = 'Section_' .. tostring(SectionName);
            BackgroundTransparency = 1;
            Size = UDim2.new(1, 0, 0, 20);
            Visible = false;
            ZIndex = 1;
            Parent = TabArea;
        })
        local SectionLabel = Library:CreateLabel({
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 7, 0, 4);
            Size = UDim2.new(1, -12, 0, 14);
            Text = tostring(SectionName):upper();
            TextSize = math.max(Library.FontSize - 3, 9);
            TextXAlignment = Enum.TextXAlignment.Left;
            ZIndex = 2;
            Parent = SectionFrame;
        })
        local SectionData = Library.RegistryMap[SectionLabel]
        if SectionData then
            SectionData.Properties.TextColor3 = function()
                return Library.FontColor:Lerp(Library.BackgroundColor, 0.58)
            end
        end
        SectionLabel.TextColor3 = Library.FontColor:Lerp(Library.BackgroundColor, 0.58)
        local Entry = { Name = SectionName; Frame = SectionFrame; Label = SectionLabel; Tabs = {} }
        Window.SectionMap[SectionName] = Entry
        table.insert(Chrome.SectionLabels, Entry)
        return Entry
    end

    local function RefreshSidebarSections()
        local Sidebar = IsSidebarLayout()
        local HasSections = Sidebar and type(WindowOption('SidebarSections')) == 'table'
        local Ordered = {}
        for _, T in next, Window.Tabs do
            table.insert(Ordered, T)
        end
        table.sort(Ordered, function(A, B)
            local OA = A.CustomOrder or A.OrderIndex or 0
            local OB = B.CustomOrder or B.OrderIndex or 0
            if OA == OB then
                return (A.OrderIndex or 0) < (B.OrderIndex or 0)
            end
            return OA < OB
        end)
        local VisibleSections = {}
        for _, Entry in next, Chrome.SectionLabels do
            Entry.Tabs = {}
        end
        local Order = 0
        for _, T in next, Ordered do
            local Section = HasSections and Library:GetSidebarSection(T.Name) or nil
            if Section then
                local Entry = Window.SectionMap[Section]
                if not Entry then
                    Entry = CreateSectionEntry(Section)
                end
                if not VisibleSections[Section] then
                    VisibleSections[Section] = Entry
                    Order = Order + 1
                    Entry.Frame.LayoutOrder = Order
                end
                table.insert(Entry.Tabs, T)
                T.Section = Section
            elseif T.Section then
                T.Section = nil
            end
            Order = Order + 1
            if T.Button then
                T.Button.LayoutOrder = Order
            end
        end
        for _, Entry in next, Chrome.SectionLabels do
            local AnyVisible = false
            if HasSections and VisibleSections[Entry.Name] == Entry then
                for _, T in next, Entry.Tabs do
                    if T.Button and T.Button.Visible ~= false then
                        AnyVisible = true
                        break
                    end
                end
            end
            if Entry.Frame.Visible ~= AnyVisible then
                Entry.Frame.Visible = AnyVisible
            end
        end
    end

    local function IsFlushSidebar()
        return WindowOption('SidebarFlush', false) == true and IsSidebarLayout()
    end

    local function ApplySidebarGeometry()
        local T = TopBarHeight or 25
        local TopStart = T > 0 and T + 4 or 4
        local Edge = TopStart + 8
        local Flush = IsFlushSidebar()
        local Divider = Flush and WindowOption('SidebarDivider', false) == true and 1 or 0
        if Flush then
            if TabLayout == 'LeftSidebar' then
                SetFramePosition(TabBarOuter, UDim2.new(0, 0, 0, 0))
                SetFrameSize(TabBarOuter, UDim2.new(0, TabSidebarWidth, 1, 0))
                SetFramePosition(MainSectionOuter, UDim2.new(0, TabSidebarWidth + Divider, 0, 0))
                SetFrameSize(MainSectionOuter, UDim2.new(1, -(TabSidebarWidth + Divider), 1, 0))
                SidebarDivider.Position = UDim2.new(0, TabSidebarWidth, 0, 0)
            else
                SetFramePosition(TabBarOuter, UDim2.new(1, -TabSidebarWidth, 0, 0))
                SetFrameSize(TabBarOuter, UDim2.new(0, TabSidebarWidth, 1, 0))
                SetFramePosition(MainSectionOuter, UDim2.new(0, 0, 0, 0))
                SetFrameSize(MainSectionOuter, UDim2.new(1, -(TabSidebarWidth + Divider), 1, 0))
                SidebarDivider.Position = UDim2.new(1, -(TabSidebarWidth + 1), 0, 0)
            end
            SidebarDivider.Visible = Divider > 0
            return
        end
        SidebarDivider.Visible = false
        if TabLayout == 'LeftSidebar' then
            SetFramePosition(TabBarOuter, UDim2.new(0, 8, 0, TopStart))
            SetFrameSize(TabBarOuter, UDim2.new(0, TabSidebarWidth, 1, -Edge))
            SetFramePosition(MainSectionOuter, UDim2.new(0, 8 + TabSidebarWidth + 4, 0, TopStart))
            SetFrameSize(MainSectionOuter, UDim2.new(1, -(TabSidebarWidth + 20), 1, -Edge))
        elseif TabLayout == 'RightSidebar' then
            SetFramePosition(TabBarOuter, UDim2.new(1, -(8 + TabSidebarWidth), 0, TopStart))
            SetFrameSize(TabBarOuter, UDim2.new(0, TabSidebarWidth, 1, -Edge))
            SetFramePosition(MainSectionOuter, UDim2.new(0, 8, 0, TopStart))
            SetFrameSize(MainSectionOuter, UDim2.new(1, -(TabSidebarWidth + 20), 1, -Edge))
        end
    end

    ApplyTabOverflow = function()
        if UpdatingTabLayout or not TabListLayout or not TabArea or not TabBarInner then
            return
        end
        local Sidebar = IsSidebarLayout()
        if Sidebar then
            if TabListLayout.FillDirection ~= Enum.FillDirection.Vertical then
                TabListLayout.FillDirection = Enum.FillDirection.Vertical
            end
            if TabListLayout.HorizontalAlignment ~= Enum.HorizontalAlignment.Center then
                TabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
            end
            if TabListLayout.VerticalAlignment ~= Enum.VerticalAlignment.Top then
                TabListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
            end
            SetListPadding(math.max(TabPadding or 0, 4))
            local Inset = tonumber(WindowOption('SidebarInset', 4)) or 4
            Inset = math.clamp(Inset, 0, 32)
            SetFramePosition(TabArea, UDim2.fromOffset(Inset, 4))
            SetFrameSize(TabArea, UDim2.new(1, -Inset * 2, 1, -8))
            local ContentHeight = TabListLayout.AbsoluteContentSize.Y or 0
            SetCanvasSize(TabBarInner, UDim2.fromOffset(0, ContentHeight + 8))
            local ViewHeight = TabBarInner.AbsoluteSize.Y or 0
            local MaxY = math.max(ContentHeight + 8 - ViewHeight, 0)
            local CurrentY = math.clamp(TabBarInner.CanvasPosition.Y, 0, MaxY)
            if TabBarInner.CanvasPosition.Y ~= CurrentY then
                TabBarInner.CanvasPosition = Vector2.new(0, CurrentY)
            end
            return
        end

        if TabListLayout.FillDirection ~= Enum.FillDirection.Horizontal then
            TabListLayout.FillDirection = Enum.FillDirection.Horizontal
        end
        if TabListLayout.HorizontalAlignment ~= Enum.HorizontalAlignment.Left then
            TabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
        end
        local Style = NormalizeTabButtonStyle(TabButtonStyle) or 'Default'
        local WantVerticalAlign = Style == 'Pill' and Enum.VerticalAlignment.Center or Enum.VerticalAlignment.Top
        if TabListLayout.VerticalAlignment ~= WantVerticalAlign then
            TabListLayout.VerticalAlignment = WantVerticalAlign
        end
        SetListPadding(math.max(TabPadding or 0, Style == 'Pill' and 6 or 0))
        local ContentWidth = TabListLayout.AbsoluteContentSize.X
        local ViewWidth = TabBarInner.AbsoluteSize.X
        if not ViewWidth or ViewWidth <= 0 then
            ViewWidth = Outer.Size.X.Offset - 16
        end
        local Available = math.max(ViewWidth - 8, 0)
        local Offset = 0
        if ContentWidth < Available then
            if TabLayout == 'Center' or TabLayout == 'Below' then
                Offset = (Available - ContentWidth) / 2
            elseif TabLayout == 'Right' or TabLayout == 'BelowRight' then
                Offset = Available - ContentWidth
            end
        end
        local AreaWidth = math.max(Available, ContentWidth)
        local YOffset = Style == 'Pill' and 3 or 4
        local HeightOffset = Style == 'Pill' and -6 or -8
        SetFramePosition(TabArea, UDim2.new(0, 4 + Offset, 0, YOffset))
        SetFrameSize(TabArea, UDim2.new(0, AreaWidth, 1, HeightOffset))
        SetCanvasSize(TabBarInner, UDim2.fromOffset(ContentWidth + 8, 0))
    end

    RequestTabOverflow = function()
        if OverflowQueued then
            return
        end
        OverflowQueued = true
        task.defer(function()
            OverflowQueued = false
            if ApplyTabOverflow then
                ApplyTabOverflow()
            end
        end)
    end

    local function ApplyTabLayout()
        local Sidebar = IsSidebarLayout()
        local T = TopBarHeight or 25
        local TopStart = T > 0 and T + 4 or 4
        local TopBarTop = T > 0 and T or 4
        UpdatingTabLayout = true
        local HeaderHeight = Sidebar and (Chrome.SidebarHeaderHeight or 0) or 0
        local ProfileHeight = Sidebar and (Chrome.SidebarProfileHeight or 0) or 0
        SidebarHeader.Visible = HeaderHeight > 0
        SidebarProfile.Visible = ProfileHeight > 0
        if TabBarInner.Position.Y.Offset ~= HeaderHeight or TabBarInner.Position.X.Offset ~= 0 then
            TabBarInner.Position = UDim2.new(0, 0, 0, HeaderHeight)
        end
        if TabBarInner.Size.Y.Offset ~= -(HeaderHeight + ProfileHeight) then
            TabBarInner.Size = UDim2.new(1, 0, 1, -(HeaderHeight + ProfileHeight))
        end
        local Flush = IsFlushSidebar()
        local ShowBorder = Library.Outlines ~= false
        TabBarOuter:SetAttribute('LibraryBorderSize', Flush and 0 or nil)
        MainSectionOuter:SetAttribute('LibraryBorderSize', Flush and 0 or nil)
        TabBarOuter.BorderSizePixel = Flush and 0 or (ShowBorder and 1 or 0)
        MainSectionOuter.BorderSizePixel = Flush and 0 or (ShowBorder and 1 or 0)
        if Sidebar then
            ApplySidebarGeometry()
        else
            SidebarDivider.Visible = false
            if IsBelowLayout() then
                SetFramePosition(TabBarOuter, UDim2.new(0, 8, 1, -37))
                SetFrameSize(TabBarOuter, UDim2.new(1, -16, 0, 29))
                SetFramePosition(MainSectionOuter, UDim2.new(0, 8, 0, TopStart))
                SetFrameSize(MainSectionOuter, UDim2.new(1, -16, 1, -(TopStart + 41)))
            else
                SetFramePosition(TabBarOuter, UDim2.new(0, 8, 0, TopBarTop))
                SetFrameSize(TabBarOuter, UDim2.new(1, -16, 0, 29))
                SetFramePosition(MainSectionOuter, UDim2.new(0, 8, 0, TopBarTop + 33))
                SetFrameSize(MainSectionOuter, UDim2.new(1, -16, 1, -(TopBarTop + 41)))
            end
        end

        if Sidebar then
            if TabBarInner.ScrollingDirection ~= Enum.ScrollingDirection.Y then
                TabBarInner.ScrollingDirection = Enum.ScrollingDirection.Y
            end
            if TabBarInner.CanvasPosition.X ~= 0 then
                TabBarInner.CanvasPosition = Vector2.new(0, TabBarInner.CanvasPosition.Y)
            end
        else
            if TabBarInner.ScrollingDirection ~= Enum.ScrollingDirection.X then
                TabBarInner.ScrollingDirection = Enum.ScrollingDirection.X
            end
            if TabBarInner.CanvasPosition.Y ~= 0 then
                TabBarInner.CanvasPosition = Vector2.new(TabBarInner.CanvasPosition.X, 0)
            end
        end

        for _, Tab in next, Window.Tabs do
            if Tab.ResizeButton then
                Tab.ResizeButton()
            end
        end
        RefreshSidebarSections()
        UpdatingTabLayout = false
        ApplyTabOverflow()
    end

    local function FindActiveTab()
        for _, Tab in next, Window.Tabs do
            if Tab.Active then
                return Tab
            end
        end
        return nil
    end

    local function UpdateActiveTabHeader(Tab)
        local Mode = WindowOption('ActiveTabHeader')
        local ShowTop = Mode == 'TopBar' and TopBarHeight > 0
        local ShowContent = Mode == 'Content'
        if not ShowTop and not ShowContent then
            TopTabHeader.Visible = false
            ContentHeader.Visible = false
            return
        end
        Tab = Tab or Window.ActiveTab or FindActiveTab()
        if not Tab then
            TopTabHeader.Visible = false
            ContentHeader.Visible = false
            return
        end
        TopTabHeader.Visible = ShowTop
        ContentHeader.Visible = ShowContent
        local Name = Tab.Name
        local Uppercase = WindowOption('ActiveTabHeaderUppercase', false) == true
        local Display = Uppercase and Name:upper() or Name
        local IconName = nil
        local IconFallback = nil
        if Tab then
            IconName = Tab.Icon
            if not IconName or IconName == '' then
                IconName, IconFallback = Library:GetSkinIcon('TabIcons', Tab.Name)
            else
                local _, SkinFallback = Library:GetSkinIcon('TabIcons', Tab.Name)
                IconFallback = Tab.IconFallback or SkinFallback
            end
        end
        local HasIcon = type(IconName) == 'string' and IconName ~= ''
        local FontSize = Library.FontSize + 1
        local HeaderFontName = WindowOption('ActiveTabHeaderFont')
        local HeaderFont = type(HeaderFontName) == 'string' and ResolveFont(HeaderFontName) or Library.Font
        TopTabHeaderLabel.Font = HeaderFont
        ContentHeaderLabel.Font = HeaderFont
        local TextWidth = Library:GetTextBounds(Display, HeaderFont, FontSize)
        local Align = WindowOption('ActiveTabHeaderAlign', 'Center')
        if ShowTop then
            local Width = math.ceil(TextWidth + (HasIcon and 24 or 0) + 14)
            TopTabHeader.Size = UDim2.new(0, Width, 0, TopBarHeight)
            if Align == 'Left' then
                local Left = 0
                if IsFlushSidebar() then
                    Left = TabSidebarWidth + (WindowOption('SidebarDivider', false) == true and 1 or 0)
                end
                Left = Left + (tonumber(WindowOption('ActiveTabHeaderInset', 14)) or 14)
                TopTabHeader.AnchorPoint = Vector2.new(0, 0)
                TopTabHeader.Position = UDim2.new(0, Left, 0, 0)
            else
                TopTabHeader.AnchorPoint = Vector2.new(0.5, 0)
                TopTabHeader.Position = UDim2.new(0.5, 0, 0, 0)
            end
            TopTabHeaderIcon.Visible = HasIcon
            if HasIcon then
                TopTabHeaderIcon.Position = UDim2.new(0, 0, 0.5, 0)
                Library:SetIcon(TopTabHeaderIcon, IconName, IconFallback or '•')
            end
            TopTabHeaderLabel.Text = Display
            TopTabHeaderLabel.Position = UDim2.new(0, HasIcon and 22 or 0, 0, 0)
            TopTabHeaderLabel.Size = UDim2.new(1, HasIcon and -22 or 0, 1, 0)
            TopTabHeaderLabel.TextXAlignment = (HasIcon or Align == 'Left') and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
        end
        if ShowContent then
            local Width = math.ceil(TextWidth + (HasIcon and 26 or 0) + 20)
            local HeaderHeight = tonumber(WindowOption('ContentHeaderHeight', 26)) or 26
            local HeaderInset = tonumber(WindowOption('ContentHeaderInset', 8)) or 8
            local HeaderRadius = tonumber(WindowOption('ContentHeaderCornerRadius', 7)) or 7
            ContentHeader.Position = UDim2.new(0, HeaderInset, 0, 6)
            ContentHeader.Size = UDim2.new(0, Width, 0, HeaderHeight)
            Library:SetCorner(ContentHeader, UDim.new(0, HeaderRadius))
            ContentHeaderIcon.Visible = HasIcon
            if HasIcon then
                ContentHeaderIcon.Position = UDim2.new(0, 9, 0.5, 0)
                Library:SetIcon(ContentHeaderIcon, IconName, IconFallback or '•')
            end
            ContentHeaderLabel.Text = Display
            ContentHeaderLabel.Position = UDim2.new(0, HasIcon and 28 or 9, 0, 0)
            ContentHeaderLabel.Size = UDim2.new(1, HasIcon and -34 or -18, 1, 0)
            ContentHeaderLabel.TextXAlignment = Enum.TextXAlignment.Left
        end
    end

    local function ApplyChrome()
        local T = tonumber(WindowOption('TopBarHeight', 25))
        if not T then
            T = 25
        end
        if T < 0 then
            T = 0
        end
        TopBarHeight = T
        Window.TopBarHeight = T
        local ShowHeaderDivider = WindowOption('TopBarDivider', false) == true and T > 0
        HeaderDivider.Visible = ShowHeaderDivider
        if ShowHeaderDivider then
            HeaderDivider.Position = UDim2.new(0, 0, 0, T - 1)
            HeaderDivider.Size = UDim2.new(1, 0, 0, 1)
        end
        local ShowTitleOpt = WindowOption('ShowTitle', true) ~= false
        local ShowMapOpt = WindowOption('ShowMapName', true) ~= false
        WindowLabel.Visible = ShowTitleOpt
        MapNameLabel.Visible = ShowMapOpt
        local TitleHeight = T > 0 and T or 25
        WindowLabel.Position = UDim2.new(0, 0, 0, 0)
        WindowLabel.Size = UDim2.new(1, 0, 0, TitleHeight)
        MapNameLabel.Position = UDim2.new(1, -7, 0, 0)
        MapNameLabel.Size = UDim2.new(0, 0, 0, TitleHeight)

        local BrandTitle = WindowOption('BrandTitle', false) == true
        local BrandText = WindowOption('BrandText')
        if BrandTitle then
            BrandText = WindowLabel.Text
        end
        local BrandIcon = WindowOption('BrandIcon')
        local BrandPosition = WindowOption('BrandPosition') or 'TopLeft'
        local BrandFallback = WindowOption('BrandFallback') or '✦'
        local HasBrand = BrandTitle or (type(BrandText) == 'string' and BrandText ~= '') or (type(BrandIcon) == 'string' and BrandIcon ~= '')
        local TopBrandVisible = HasBrand and BrandPosition ~= 'Sidebar' and T > 0
        local SidebarBrandVisible = HasBrand and BrandPosition == 'Sidebar'
        TopBrand.Visible = TopBrandVisible
        SidebarBrand.Visible = SidebarBrandVisible
        if HasBrand then
            local BrandLabelText = tostring(BrandText or '')
            local BrandTextSize = tonumber(WindowOption('BrandSize')) or (Library.FontSize + 1)
            local BrandIconSize = tonumber(WindowOption('BrandIconSize')) or 16
            local BrandFontName = WindowOption('BrandFont')
            for _, Part in next, { { TopBrand; TopBrandIcon; TopBrandLabel }; { SidebarBrand; SidebarBrandIcon; SidebarBrandLabel } } do
                local Frame, Icon, Label = Part[1], Part[2], Part[3]
                Label.Text = BrandLabelText
                Label.TextSize = BrandTextSize
                Label.TextTruncate = Enum.TextTruncate.AtEnd
                if type(BrandFontName) == 'string' then
                    Label.Font = ResolveFont(BrandFontName)
                else
                    Label.Font = Library.Font
                end
                local HasBrandIcon = type(BrandIcon) == 'string' and BrandIcon ~= ''
                Icon.Visible = HasBrandIcon
                Icon.Size = UDim2.fromOffset(BrandIconSize, BrandIconSize)
                Icon.TextSize = BrandIconSize
                if HasBrandIcon then
                    Library:SetIcon(Icon, BrandIcon, BrandFallback)
                    Icon.Position = UDim2.new(0, 0, 0.5, 0)
                    Label.Position = UDim2.new(0, BrandIconSize + 8, 0, 0)
                    Label.Size = UDim2.new(1, -(BrandIconSize + 8), 1, 0)
                else
                    Label.Position = UDim2.new(0, 0, 0, 0)
                    Label.Size = UDim2.new(1, 0, 1, 0)
                end
                if Frame == SidebarBrand and BrandLabelText ~= '' then
                    local FitInset = tonumber(WindowOption('SidebarBrandInset', 12)) or 12
                    local FitWidth = TabSidebarWidth - FitInset * 2 - (HasBrandIcon and (BrandIconSize + 8) or 0)
                    if FitWidth > 8 then
                        local TextWidth = Library:GetTextBounds(BrandLabelText, Label.Font, BrandTextSize)
                        if type(TextWidth) == 'number' and TextWidth > FitWidth then
                            Label.TextSize = math.max(9, math.floor(BrandTextSize * FitWidth / TextWidth))
                        end
                    end
                end
                SetDynamicColor(Label, 'TextColor3', function()
                    return ResolveSkinColor(WindowOption('BrandColor'), Library.FontColor)
                end)
                SetDynamicColor(Icon, 'TextColor3', function()
                    local C = WindowOption('BrandIconColor')
                    if C == nil then
                        C = WindowOption('BrandColor')
                    end
                    if C == nil then
                        C = 'AccentColor'
                    end
                    return ResolveSkinColor(C, Library.AccentColor)
                end)
            end
        end
        if TopBrandVisible then
            local TopBrandInset = tonumber(WindowOption('TopBrandInset', 14)) or 14
            TopBrand.Position = UDim2.new(0, TopBrandInset, 0, 0)
            TopBrand.Size = UDim2.new(0, 220, 0, T)
        end
        local BrandHeight = tonumber(WindowOption('SidebarBrandHeight', 38)) or 38
        local BrandInset = tonumber(WindowOption('SidebarBrandInset', 12)) or 12
        local SearchInset = tonumber(WindowOption('SidebarSearchInset', 10)) or 10

        local SearchPosition = WindowOption('SearchPosition')
        local SearchPlaceholder = WindowOption('SearchPlaceholder')
        local SidebarSearchVisible = SearchPosition == 'Sidebar'
        local TopSearchVisible = SearchPosition == 'TopBar' and T > 0
        SidebarSearchBox.Visible = SidebarSearchVisible
        TopSearchBox.Visible = TopSearchVisible
        local Placeholder = type(SearchPlaceholder) == 'string' and SearchPlaceholder or 'Search...'
        if SidebarSearchInput.PlaceholderText ~= Placeholder then
            SidebarSearchInput.PlaceholderText = Placeholder
        end
        if TopSearchInput.PlaceholderText ~= Placeholder then
            TopSearchInput.PlaceholderText = Placeholder
        end
        if TopSearchVisible then
            local SearchWidth = tonumber(WindowOption('TopSearchWidth', 150)) or 150
            local SearchHeight = tonumber(WindowOption('TopSearchHeight', 24)) or 24
            local SearchRight = tonumber(WindowOption('TopSearchRight', 14)) or 14
            TopSearchBox.AnchorPoint = Vector2.new(1, 0.5)
            TopSearchBox.Position = UDim2.new(1, -SearchRight, 0, T / 2)
            TopSearchBox.Size = UDim2.new(0, SearchWidth, 0, SearchHeight)
        end
        local SearchRadius = tonumber(WindowOption('TopSearchCornerRadius', 7)) or 7
        Library:SetCorner(TopSearchBox, UDim.new(0, math.clamp(SearchRadius, 0, 24)))

        local HeaderHeight = 0
        local RowY = 0
        if SidebarBrandVisible then
            SidebarBrand.Position = UDim2.new(0, BrandInset, 0, 0)
            SidebarBrand.Size = UDim2.new(1, -BrandInset * 2, 0, BrandHeight)
            RowY = RowY + BrandHeight
        end
        if SidebarSearchVisible then
            SidebarSearchBox.Position = UDim2.new(0, SearchInset, 0, RowY + 5)
            SidebarSearchBox.Size = UDim2.new(1, -SearchInset * 2, 0, 28)
            RowY = RowY + 38
        end
        if RowY > 0 then
            HeaderHeight = RowY + 4
        end
        Chrome.SidebarHeaderHeight = HeaderHeight
        SidebarHeader.Size = UDim2.new(1, 0, 0, HeaderHeight)

        local ShowProfile = WindowOption('SidebarProfile', false) == true and SidebarBrandVisible and IsSidebarLayout()
        local ProfileHeight = 0
        SidebarProfile.Visible = ShowProfile
        if ShowProfile then
            ResolveSidebarProfile()
            ProfileHeight = math.clamp(tonumber(WindowOption('SidebarProfileHeight', 44)) or 44, 24, 72)
            local ProfileInset = tonumber(WindowOption('SidebarProfileInset')) or SearchInset
            local AvatarSize = 28
            SidebarProfile.Size = UDim2.new(1, 0, 0, ProfileHeight)
            SidebarProfileDivider.Position = UDim2.new(0, ProfileInset, 0, 0)
            SidebarProfileDivider.Size = UDim2.new(1, -ProfileInset * 2, 0, 1)
            SidebarProfileAvatar.Position = UDim2.new(0, ProfileInset, 0, 9)
            SidebarProfileAvatar.Size = UDim2.fromOffset(AvatarSize, AvatarSize)
            SidebarProfileNameRow.Position = UDim2.new(0, ProfileInset + AvatarSize + 8, 0, 7)
            SidebarProfileNameRow.Size = UDim2.new(1, -(ProfileInset * 2 + AvatarSize + 8), 0, 16)
            SidebarProfileTag.Position = UDim2.new(0, ProfileInset + AvatarSize + 8, 0, 23)
            SidebarProfileTag.Size = UDim2.new(1, -(ProfileInset * 2 + AvatarSize + 8), 0, 13)
            local ProfileFontName = WindowOption('ProfileNameFont')
            SidebarProfileName.Font = type(ProfileFontName) == 'string' and ResolveFont(ProfileFontName) or Library.Font
            SidebarProfileName.TextSize = math.max(Library.FontSize, 8)
            SidebarProfileTag.TextSize = math.max(Library.FontSize - 2, 8)
            local BadgeOn = WindowOption('ProfileBadge', true) ~= false
            SidebarProfileBadge.Visible = BadgeOn
            if BadgeOn then
                Library:SetIcon(SidebarProfileBadge, WindowOption('ProfileBadgeIcon') or 'badge-check', '✓')
            end
        end
        Chrome.SidebarProfileHeight = ProfileHeight

        SetDynamicColor(TopTabHeaderLabel, 'TextColor3', function()
            return ResolveSkinColor(WindowOption('ActiveTabHeaderColor'), Library.FontColor)
        end)
        SetDynamicColor(TopTabHeaderIcon, 'TextColor3', function()
            return ResolveSkinColor(WindowOption('ActiveTabHeaderIconColor'), Library.AccentColor)
        end)
        SetDynamicColor(ContentHeaderLabel, 'TextColor3', function()
            return ResolveSkinColor(WindowOption('ActiveTabHeaderColor'), Library.FontColor)
        end)
        SetDynamicColor(ContentHeaderIcon, 'TextColor3', function()
            return ResolveSkinColor(WindowOption('ActiveTabHeaderIconColor'), Library.AccentColor)
        end)

        local Mode = WindowOption('ActiveTabHeader')
        local Flush = IsFlushSidebar()
        local Top = 8 + (Mode == 'Content' and 34 or 0)
        if Flush then
            if T > 0 then
                Top = T + 4
            elseif Mode == 'Content' then
                local HeaderTop = 6
                local HeaderSize = tonumber(WindowOption('ContentHeaderHeight', 26)) or 26
                Top = HeaderTop + HeaderSize + 6
            else
                Top = 4
            end
        end
        Chrome.ContentOffset = Top - 8
        TabContainer.Position = UDim2.new(0, 8, 0, Top)
        TabContainer.Size = UDim2.new(1, -16, 1, -(Top + 8))

        ApplyTabLayout()
        UpdateActiveTabHeader()
    end

    local FilterRestore = {}

    local function SearchMatches(Text, Filter)
        if type(Text) ~= 'string' or Text == '' then
            return false
        end
        return Text:lower():find(Filter, 1, true) ~= nil
    end

    local function BuildSearchIndex()
        local Index = {}
        for _, Component in next, Library.ComponentHandles or {} do
            if Component and not Component.Destroyed then
                local Groupbox = Component.Groupbox
                local Texts = nil
                local Text = Component.Text
                if type(Text) == 'string' and Text ~= '' then
                    Texts = { Text }
                end
                local Label = Component.Label
                if Label and type(Label.Text) == 'string' and Label.Text ~= '' and Label.Text ~= Text then
                    Texts = Texts or {}
                    table.insert(Texts, Label.Text)
                end
                local Depth = 0
                while Groupbox and Texts and Depth < 8 do
                    local Entry = Index[Groupbox]
                    if not Entry then
                        Entry = {}
                        Index[Groupbox] = Entry
                    end
                    for _, Value in next, Texts do
                        table.insert(Entry, Value)
                    end
                    Groupbox = Groupbox.ParentGroupbox
                    Depth = Depth + 1
                end
            end
        end
        return Index
    end

    local function SearchEntryMatches(Name, Object, Filter, Index)
        if SearchMatches(Name, Filter) then
            return true
        end
        if Object and Object.Label and SearchMatches(Object.Label.Text, Filter) then
            return true
        end
        local Parts = Object and Index[Object]
        if Parts then
            for _, Text in next, Parts do
                if SearchMatches(Text, Filter) then
                    return true
                end
            end
        end
        return false
    end

    local function GroupboxMatchesFilter(Groupbox, Filter, Index)
        if not Groupbox then
            return false
        end
        local Name = Groupbox.Name
        if Name == nil then
            Name = Groupbox.Label and Groupbox.Label.Text
        end
        return SearchEntryMatches(Name and tostring(Name) or '', Groupbox, Filter, Index)
    end

    local function TabboxMatchesFilter(Tabbox, Filter, Index)
        if not Tabbox then
            return false
        end
        if SearchMatches(Tabbox.Name and tostring(Tabbox.Name), Filter) then
            return true
        end
        for _, BoxTab in next, Tabbox.Tabs or {} do
            if GroupboxMatchesFilter(BoxTab, Filter, Index) then
                return true
            end
        end
        return false
    end

    local function TabMatchesContent(Tab, Filter, Index)
        for _, Groupbox in next, Tab.Groupboxes or {} do
            if GroupboxMatchesFilter(Groupbox, Filter, Index) then
                return true
            end
        end
        for _, SubTab in next, Tab.SubTabs or {} do
            for _, Groupbox in next, SubTab.Groupboxes or {} do
                if GroupboxMatchesFilter(Groupbox, Filter, Index) then
                    return true
                end
            end
            for _, Tabbox in next, SubTab.Tabboxes or {} do
                if TabboxMatchesFilter(Tabbox, Filter, Index) then
                    return true
                end
            end
        end
        for _, Tabbox in next, Tab.Tabboxes or {} do
            if TabboxMatchesFilter(Tabbox, Filter, Index) then
                return true
            end
        end
        return false
    end

    local function RestoreFilteredObjects()
        for Object, Prev in next, FilterRestore do
            Object.Visible = Prev
        end
        for Object in next, FilterRestore do
            FilterRestore[Object] = nil
        end
    end

    local function SetFilteredHidden(Object, Hidden)
        if not Object then
            return
        end
        if Hidden then
            if FilterRestore[Object] == nil then
                FilterRestore[Object] = Object.Visible
            end
            if Object.Visible then
                Object.Visible = false
            end
        elseif FilterRestore[Object] ~= nil then
            Object.Visible = FilterRestore[Object]
            FilterRestore[Object] = nil
        end
    end

    local function FilterTabGroupboxes(Tab, Filter, Index, ShowAll)
        for _, Groupbox in next, Tab.Groupboxes or {} do
            if ShowAll then
                SetFilteredHidden(Groupbox.Outer, false)
            else
                SetFilteredHidden(Groupbox.Outer, not GroupboxMatchesFilter(Groupbox, Filter, Index))
            end
        end
        for _, SubTab in next, Tab.SubTabs or {} do
            for _, Groupbox in next, SubTab.Groupboxes or {} do
                if ShowAll then
                    SetFilteredHidden(Groupbox.Outer, false)
                else
                    SetFilteredHidden(Groupbox.Outer, not GroupboxMatchesFilter(Groupbox, Filter, Index))
                end
            end
            for _, Tabbox in next, SubTab.Tabboxes or {} do
                if ShowAll then
                    SetFilteredHidden(Tabbox.Frame, false)
                else
                    SetFilteredHidden(Tabbox.Frame, not TabboxMatchesFilter(Tabbox, Filter, Index))
                end
            end
        end
        for _, Tabbox in next, Tab.Tabboxes or {} do
            if ShowAll then
                SetFilteredHidden(Tabbox.Frame, false)
            else
                SetFilteredHidden(Tabbox.Frame, not TabboxMatchesFilter(Tabbox, Filter, Index))
            end
        end
    end

    ApplyTabFilter = function(Text)
        local Filter = tostring(Text or ''):lower()
        Filter = Filter:match('^%s*(.-)%s*$') or Filter
        local PreviousFilter = Window.TabFilter or ''
        Window.TabFilter = Filter
        local Ordered = {}
        for _, Tab in next, Window.Tabs do
            table.insert(Ordered, Tab)
        end
        table.sort(Ordered, function(A, B)
            local OA = A.CustomOrder or A.OrderIndex or 0
            local OB = B.CustomOrder or B.OrderIndex or 0
            if OA == OB then
                return (A.OrderIndex or 0) < (B.OrderIndex or 0)
            end
            return OA < OB
        end)

        RestoreFilteredObjects()

        local Index = Filter ~= '' and BuildSearchIndex() or nil
        local Matching = {}
        local MatchingSet = {}
        for _, Tab in next, Ordered do
            local NameMatch = Filter ~= '' and SearchMatches(Tab.Name, Filter)
            local Match = Filter == '' or NameMatch or TabMatchesContent(Tab, Filter, Index)
            Tab.FilterMatch = Match
            Tab.FilterNameMatch = NameMatch
            if Match then
                table.insert(Matching, Tab)
                MatchingSet[Tab] = true
            end
        end

        local HasMatches = #Matching > 0
        local Filtering = Filter ~= '' and HasMatches
        for _, Tab in next, Ordered do
            local Visible = (not Filtering) or MatchingSet[Tab] == true
            if Tab.Button and Tab.Button.Visible ~= Visible then
                Tab.Button.Visible = Visible
            end
        end
        if Filtering then
            for _, Tab in next, Ordered do
                FilterTabGroupboxes(Tab, Filter, Index, Tab.FilterNameMatch == true)
            end
        end

        local ActiveTab = FindActiveTab()
        if Filter ~= '' then
            if Window.PreFilterTab == nil then
                Window.PreFilterTab = ActiveTab
            end
            if HasMatches then
                if not (ActiveTab and MatchingSet[ActiveTab]) then
                    local Target = Matching[1]
                    if Target and Target.ShowTab then
                        Window.FilterAutoTab = Target
                        Target:ShowTab()
                    end
                elseif Window.FilterAutoTab and ActiveTab ~= Window.FilterAutoTab then
                    Window.FilterAutoTab = nil
                end
            else
                Window.FilterAutoTab = nil
            end
        elseif PreviousFilter ~= '' then
            local Restore = Window.PreFilterTab
            local AutoTab = Window.FilterAutoTab
            Window.PreFilterTab = nil
            Window.FilterAutoTab = nil
            if Restore and Restore.ShowTab and Window.Tabs[Restore.Name] == Restore and ActiveTab ~= Restore then
                if AutoTab == nil or ActiveTab == AutoTab then
                    Restore:ShowTab()
                end
            end
        end

        Library:RefreshGroupboxJoins()
        RefreshSidebarSections()
        ApplyTabOverflow()
        return Window
    end

    function Window:ApplyChrome()
        ApplyChrome()
        return Window
    end

    function Window:SetChromeOptions(Options)
        if type(Options) ~= 'table' then
            return self
        end
        Library:ValidateSkin('WindowChrome', Options)
        Window.ChromeOptions = Window.ChromeOptions or {}
        for Key, Value in next, Options do
            Window.ChromeOptions[Key] = Value
        end
        if Window.ApplyChrome then
            Window:ApplyChrome()
        end
        return self
    end

    function Window:GetChromeOptions()
        return Window.ChromeOptions or {}
    end

    function Window:ResetChromeOptions()
        Window.ChromeOptions = {}
        if Window.ApplyChrome then
            Window:ApplyChrome()
        end
        return self
    end

    function Window:UpdateActiveTabHeader(Tab)
        UpdateActiveTabHeader(Tab)
        return Window
    end

    function Window:SetTabFilter(Text)
        local Filter = Text ~= nil and tostring(Text) or ''
        UpdatingSearch = true
        for _, Box in next, { SidebarSearchInput, TopSearchInput } do
            if Box.Text ~= Filter then
                Box.Text = Filter
            end
        end
        UpdatingSearch = false
        return ApplyTabFilter(Filter)
    end

    function Window:GetTabFilter()
        return Window.TabFilter or ''
    end

    function Window:SetTabLayout(Style)
        local NewLayout = NormalizeTabLayout(Style)
        if not NewLayout then
            return Window
        end
        TabLayout = NewLayout
        Window.TabLayout = NewLayout
        ApplyTabLayout()
        return Window
    end

    function Window:SetTabStyle(Style)
        return Window:SetTabLayout(Style)
    end

    function Window:GetTabLayout()
        return TabLayout
    end

    function Window:SetTabSidebarWidth(Width)
        local NewWidth = tonumber(Width)
        if not NewWidth then
            return Window
        end
        local Clamped = math.clamp(NewWidth, 64, 260)
        if Clamped == TabSidebarWidth then
            return Window
        end
        TabSidebarWidth = Clamped
        Window.TabSidebarWidth = Clamped
        if IsSidebarLayout() then
            ApplySidebarGeometry()
        end
        return Window
    end

    function Window:GetTabSidebarWidth()
        return TabSidebarWidth
    end

    function Window:SetTabButtonStyle(Style)
        local NewStyle = NormalizeTabButtonStyle(Style)
        if not NewStyle then
            return Window
        end
        TabButtonStyle = NewStyle
        Window.TabButtonStyle = NewStyle
        ApplyTabLayout()
        return Window
    end

    function Window:GetTabButtonStyle()
        return TabButtonStyle
    end

    function Window:SetTabPadding(Padding)
        local NewPadding = tonumber(Padding)
        if not NewPadding then
            return Window
        end
        TabPadding = math.max(NewPadding, 0)
        Window.TabPadding = TabPadding
        ApplyTabLayout()
        return Window
    end

    function Window:GetTabPadding()
        return TabPadding
    end

    function Window:SetWindowTitle(Title)
        WindowLabel.Text = Title;
        if Library.GetSkinOption and WindowOption('BrandTitle', false) == true and Window.ApplyChrome then
            Window:ApplyChrome();
        end
    end;
    function Window:AddTab(Name, Icon, IconFallback)
        if type(Name) == 'table' then
            local TabConfig = Name
            Name = TabConfig.Name or TabConfig.Text or 'Tab'
            Icon = TabConfig.Icon or Icon
            IconFallback = TabConfig.IconFallback or IconFallback
        end
        Name = tostring(Name or 'Tab')
        local Tab = {
            Name = Name;
            Groupboxes = {};
            Tabboxes = {};
            SubTabs = {};
            SubTabList = {};
            Active = false;
            Hovered = false;
        };

        local HasCustomIcon = Icon ~= nil and Icon ~= false and Icon ~= ''
        if not HasCustomIcon then
            local SkinIconName, SkinIconFallback = Library:GetSkinIcon('TabIcons', Name)
            if SkinIconName then
                Icon = SkinIconName
                IconFallback = SkinIconFallback
                Tab.SkinIcon = true
            end
        end
        Tab.CustomIcon = HasCustomIcon
        Tab.IconFallback = IconFallback

        Window.TabOrderCount = (Window.TabOrderCount or 0) + 1
        Tab.OrderIndex = Window.TabOrderCount

        local TabButtonWidth = Library:GetTextBounds(Name, Library.Font, Library.FontSize + 2);
        local TabButton = Library:Create('Frame', {
            BackgroundColor3 = GetRoleColor('TabButtonColor');
            BorderColor3 = Library.OutlineColor;
            Size = UDim2.new(0, TabButtonWidth + 8 + 4, 1, 0);
            LayoutOrder = Tab.OrderIndex;
            ZIndex = 1;
            Parent = TabArea;
        });
        Library:AddToRegistry(TabButton, {
            BackgroundColor3 = 'TabButtonColor';
            BorderColor3 = 'OutlineColor';
        });
        local TabButtonLabel = Library:CreateLabel({
            Position = UDim2.new(0, 0, 0, 0);
            Size = UDim2.new(1, 0, 1, -1);
            Text = Name;
            ZIndex = 1;
            Parent = TabButton;
        });
        local function ResolveTabColor(Value)
            if type(Value) == 'function' then
                return Value()
            elseif type(Value) == 'string' then
                if RoleColorAliases[Value] and not (Library.SkinColors and Library.SkinColors[Value]) then
                    Value = RoleColorAliases[Value]
                end
                return Library[Value]
            end
            return Value
        end

        local function ApplyTabVisual()
            local Sidebar = TabLayout == 'LeftSidebar' or TabLayout == 'RightSidebar'
            local Style = NormalizeTabButtonStyle(TabButtonStyle) or 'Default'
            local Active = Tab.Active == true
            local Hovering = Tab.Hovered == true
            local Value, Transparency
            if Style == 'Flat' and not Sidebar then
                Value = 'TabButtonColor'
                Transparency = 1
            elseif Sidebar then
                if Active then
                    Value = function() return Library:GetSidebarActiveColor() end
                elseif Hovering then
                    Value = function() return Library:GetTabHoverColor() end
                else
                    Value = 'TabButtonColor'
                end
                Transparency = 0
            elseif Style == 'Pill' then
                if Active then
                    Value = function() return Library:GetSidebarActiveColor() end
                elseif Hovering then
                    Value = function() return Library:GetTabHoverColor() end
                else
                    Value = 'MainColor'
                end
                Transparency = 0
            else
                if Active then
                    Value = 'MainColor'
                elseif Hovering then
                    Value = function() return Library:GetTabHoverColor() end
                else
                    Value = 'TabButtonColor'
                end
                Transparency = 0
            end
            local Data = Library.RegistryMap[TabButton]
            if Data then
                Data.Properties.BackgroundColor3 = Value
            end
            local TargetBackground = ResolveTabColor(Value) or Library.BackgroundColor
            if Library.AnimationsEnabled() then
                Library:Tween(TabButton, Library:GetAnimationDuration(0.16), { BackgroundColor3 = TargetBackground }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            else
                TabButton.BackgroundColor3 = TargetBackground
            end
            TabButton.BackgroundTransparency = Transparency
            local Indicator = Tab.Indicator
            if Indicator then
                local IndicatorEnabled = WindowOption('TabIndicator', true) ~= false
                local ShowIndicator = Active and IndicatorEnabled and not (Style == 'Pill' and not Sidebar)
                Indicator.Visible = ShowIndicator
                if Sidebar then
                    if TabLayout == 'RightSidebar' then
                        Indicator.Position = UDim2.new(1, -6, 0.5, -7)
                    else
                        Indicator.Position = UDim2.new(0, 3, 0.5, -7)
                    end
                    Indicator.Size = UDim2.fromOffset(3, 14)
                elseif IsBelowLayout() or WindowOption('TabIndicatorSide') == 'Bottom' then
                    Indicator.Position = UDim2.new(0, 0, 1, -2)
                    Indicator.Size = UDim2.new(1, 0, 0, 2)
                else
                    Indicator.Position = UDim2.new(0, 0, 0, 0)
                    Indicator.Size = UDim2.new(1, 0, 0, 2)
                end
                Library:SetCorner(Indicator, UDim.new(1, 0))
            end
            local LabelData = Library.RegistryMap[TabButtonLabel]
            if LabelData then
                LabelData.Properties.TextColor3 = function()
                    local C = Tab.Active and WindowOption('TabTextActiveColor') or WindowOption('TabTextInactiveColor')
                    return ResolveSkinColor(C, Library.FontColor)
                end
            end
            local TargetLabelColor = ResolveSkinColor(Active and WindowOption('TabTextActiveColor') or WindowOption('TabTextInactiveColor'), Library.FontColor)
            if Library.AnimationsEnabled() then
                Library:Tween(TabButtonLabel, Library:GetAnimationDuration(0.16), { TextColor3 = TargetLabelColor }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            else
                TabButtonLabel.TextColor3 = TargetLabelColor
            end
            if Tab.IconObject then
                Tab.IconObject.Position = UDim2.new(0, Sidebar and 10 or 4, 0.5, 0)
                local IconData = Library.RegistryMap[Tab.IconObject]
                if IconData then
                    IconData.Properties.TextColor3 = function()
                        local C = Tab.Active and WindowOption('TabIconActiveColor') or WindowOption('TabIconInactiveColor')
                        return ResolveSkinColor(C, Library.FontColor)
                    end
                end
                local TargetIconColor = ResolveSkinColor(Active and WindowOption('TabIconActiveColor') or WindowOption('TabIconInactiveColor'), Library.FontColor)
                if Library.AnimationsEnabled() then
                    Library:Tween(Tab.IconObject, Library:GetAnimationDuration(0.16), { TextColor3 = TargetIconColor }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                else
                    Tab.IconObject.TextColor3 = TargetIconColor
                end
            end
        end

        local function ResizeTabButton(HasIcon)
            local Sidebar = TabLayout == 'LeftSidebar' or TabLayout == 'RightSidebar'
            local Style = NormalizeTabButtonStyle(TabButtonStyle) or 'Default'
            local DisplayName = Name
            if WindowOption('TabUppercase', false) == true then
                DisplayName = DisplayName:upper()
            end
            if TabButtonLabel.Text ~= DisplayName then
                TabButtonLabel.Text = DisplayName
            end
            if Sidebar then
                local TabHeight = tonumber(WindowOption('SidebarTabHeight', 32)) or 32
                TabButton.Size = UDim2.new(1, 0, 0, math.clamp(TabHeight, 20, 48))
                TabButton:SetAttribute('LibraryTabNoBorder', true)
                TabButton.BorderSizePixel = 0
                TabButton:SetAttribute('NoCorner', nil)
                local OffsetRadius = 4
                local SkinRadius = tonumber(WindowOption('SidebarTabCornerRadius'))
                if SkinRadius then
                    OffsetRadius = math.clamp(SkinRadius, 0, 24)
                else
                    local BaseRadius = Library.CornerRadius
                    if typeof(BaseRadius) == 'UDim' then
                        if BaseRadius.Scale and BaseRadius.Scale > 0 then
                            OffsetRadius = 10
                        else
                            OffsetRadius = math.clamp(BaseRadius.Offset + 4, 4, 16)
                        end
                    end
                end
                Library:SetCorner(TabButton, UDim.new(0, OffsetRadius))
                TabButtonLabel.TextXAlignment = Enum.TextXAlignment.Left
                TabButtonLabel.TextSize = math.max(Library.FontSize, 8)
                local LabelX = HasIcon and 28 or 12
                TabButtonLabel.Position = UDim2.new(0, LabelX, 0, 0)
                TabButtonLabel.Size = UDim2.new(1, -LabelX - 4, 1, -1)
                Tab.ButtonWidth = 0
            else
                local Extra = Style == 'Pill' and 22 or 12
                local Width = Library:GetTextBounds(DisplayName, Library.Font, Library.FontSize + 2) + Extra + (HasIcon and 16 or 0)
                local HeightOffset = Style == 'Pill' and -4 or 0
                TabButton.Size = UDim2.new(0, Width, 1, HeightOffset)
                Tab.ButtonWidth = Width
                if Style == 'Flat' then
                    TabButton:SetAttribute('LibraryTabNoBorder', true)
                    TabButton.BorderSizePixel = 0
                    TabButton:SetAttribute('NoCorner', true)
                    Library:SetCorner(TabButton, 0)
                elseif Style == 'Pill' then
                    TabButton:SetAttribute('LibraryTabNoBorder', true)
                    TabButton.BorderSizePixel = 0
                    TabButton:SetAttribute('NoCorner', nil)
                    Library:SetCorner(TabButton, UDim.new(1, 0))
                else
                    TabButton:SetAttribute('LibraryTabNoBorder', nil)
                    if Library.Outlines == false then
                        TabButton:SetAttribute('LibraryBorderSize', 1)
                        TabButton.BorderSizePixel = 0
                    else
                        TabButton:SetAttribute('LibraryBorderSize', nil)
                        TabButton.BorderSizePixel = 1
                    end
                    TabButton:SetAttribute('NoCorner', nil)
                    Library:SetCorner(TabButton, Library.CornerRadius)
                end
                TabButtonLabel.TextXAlignment = Enum.TextXAlignment.Center
                TabButtonLabel.TextSize = Library.FontSize + 2
                if HasIcon then
                    TabButtonLabel.Position = UDim2.new(0, 16, 0, 0)
                    TabButtonLabel.Size = UDim2.new(1, -16, 1, -1)
                else
                    TabButtonLabel.Position = UDim2.new(0, 0, 0, 0)
                    TabButtonLabel.Size = UDim2.new(1, 0, 1, -1)
                end
            end
            ApplyTabVisual()
            if TabListLayout and TabListLayout.ApplyLayout then
                TabListLayout:ApplyLayout()
            end
            if not UpdatingTabLayout and ApplyTabOverflow then
                ApplyTabOverflow()
            end
        end
        Tab.Button = TabButton
        Tab.Label = TabButtonLabel
        Library:AttachHeaderIcon(Tab, TabButton, TabButtonLabel, {
            X = 4;
            Size = 14;
            Shift = true;
            ZIndex = 3;
            Icon = Icon;
            IconFallback = IconFallback;
            OnChange = function(Self, IconObject, HasIcon)
                ResizeTabButton(HasIcon)
                if Tab.Active then
                    UpdateActiveTabHeader(Tab)
                end
            end;
        })
        local TabIndicator = Library:Create('Frame', {
            BackgroundColor3 = Library.AccentColor;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 0, 0, 0);
            Size = UDim2.new(1, 0, 0, 2); 
            Visible = false; 
            ZIndex = 4;
            Parent = TabButton;
        });
        Library:AddToRegistry(TabIndicator, { BackgroundColor3 = 'AccentColor' });
        Tab.Indicator = TabIndicator
        Tab.ResizeButton = function()
            ResizeTabButton(Tab.IconObject ~= nil)
        end
        function Tab:ApplyVisualStyle()
            ApplyTabVisual()
            return Tab
        end
        pcall(function()
            TabButton.MouseEnter:Connect(function()
                if not Tab.Active and not Tab.Hovered then
                    Tab.Hovered = true
                    ApplyTabVisual()
                end
            end)
            TabButton.MouseLeave:Connect(function()
                if Tab.Hovered then
                    Tab.Hovered = false
                    ApplyTabVisual()
                end
            end)
        end)

        local Blocker = Library:Create('Frame', {
            BackgroundTransparency = 1;
            Size = UDim2.new(0, 0, 0, 0);
            Visible = false;
            Parent = TabButton;
        });
        local TabFrame = Library:Create('Frame', {
            Name = 'TabFrame',
            BackgroundTransparency = 1;
            Position = UDim2.new(0, 0, 0, 0);
            Size = UDim2.new(1, 0, 1, 0);
            Visible = false;
            ZIndex = 2;
            Parent = TabContainer;
        });
        local TabFrameScale = Library:Create('UIScale', {
            Name = 'TabFrameScale';
            Scale = 1;
            Parent = TabFrame;
        });
        local LeftSide = Library:Create('ScrollingFrame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.new(0, 8 - 1, 0, 8 - 1);
            Size = UDim2.new(0.5, -12 + 2, 1, -16);
            CanvasSize = UDim2.new(0, 0, 0, 0);
            BottomImage = '';
            TopImage = '';
            ScrollBarThickness = Library.ScrollBarThickness;
            ScrollBarImageColor3 = Library.AccentColor;
            ZIndex = 2;
            Parent = TabFrame;
        });
        local RightSide = Library:Create('ScrollingFrame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.new(0.5, 4 + 1, 0, 8 - 1);
            Size = UDim2.new(0.5, -12 + 2, 1, -16);
            CanvasSize = UDim2.new(0, 0, 0, 0);
            BottomImage = '';
            TopImage = '';
            ScrollBarThickness = Library.ScrollBarThickness;
            ScrollBarImageColor3 = Library.AccentColor;
            ZIndex = 2;
            Parent = TabFrame;
        });
        Library:AddToRegistry(RightSide, { ScrollBarImageColor3 = 'AccentColor' })
        local MiddleSide = Library:Create('ScrollingFrame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.new(1 / 3, 3, 0, 8 - 1);
            Size = UDim2.new(1 / 3, -10, 1, -16);
            CanvasSize = UDim2.new(0, 0, 0, 0);
            BottomImage = '';
            TopImage = '';
            ScrollBarThickness = Library.ScrollBarThickness;
            ScrollBarImageColor3 = Library.AccentColor;
            Visible = false;
            ZIndex = 2;
            Parent = TabFrame;
        });
        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 8);
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            HorizontalAlignment = Enum.HorizontalAlignment.Center;
            Parent = LeftSide;
        });
        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 8);
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            HorizontalAlignment = Enum.HorizontalAlignment.Center;
            Parent = RightSide;
        });
        Library:Create('UIListLayout', {
            Padding = UDim.new(0, 8);
            FillDirection = Enum.FillDirection.Vertical;
            SortOrder = Enum.SortOrder.LayoutOrder;
            HorizontalAlignment = Enum.HorizontalAlignment.Center;
            Parent = MiddleSide;
        });
        for _, Side in next, { LeftSide, MiddleSide, RightSide } do
            Side:WaitForChild('UIListLayout'):GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
                Side.CanvasSize = UDim2.fromOffset(0, Side.UIListLayout.AbsoluteContentSize.Y);
            end);
            Library:AddToRegistry(Side, { ScrollBarImageColor3 = 'AccentColor' })
        end;

        function Tab:EnableMiddleColumn()
            if Tab.ActiveSubTab then
                return Tab.ActiveSubTab:EnableMiddleColumn()
            end
            MiddleSide.Visible = true
            LeftSide.Position = UDim2.new(0, 8 - 1, 0, 8 - 1)
            LeftSide.Size = UDim2.new(1 / 3, -10, 1, -16)
            RightSide.Position = UDim2.new(2 / 3, 1, 0, 8 - 1)
            RightSide.Size = UDim2.new(1 / 3, -10, 1, -16)
            Library:ApplyGroupboxJoin(BaseSides)
        end

        function Tab:ShowTab()
            for _, OtherTab in next, Window.Tabs do
                OtherTab:HideTab();
            end;

            Blocker.BackgroundTransparency = 0;
            Tab.Active = true;
            Window.ActiveTab = Tab;
            ApplyTabVisual();
            TabFrame.Visible = true;
            if Library.AnimationsEnabled() then
                local Duration = Library:GetAnimationDuration(0.22)
                local TabStyleEasing = Library:GetAnimationStyle(nil, Enum.EasingStyle.Quint)
                TabFrame.Position = UDim2.new(0, 0, 0, 8)
                TabFrameScale.Scale = 0.985
                Library:Tween(TabFrame, Duration, { Position = UDim2.new(0, 0, 0, 0) }, TabStyleEasing, Enum.EasingDirection.Out)
                Library:Tween(TabFrameScale, Duration, { Scale = 1 }, TabStyleEasing, Enum.EasingDirection.Out)
            else
                TabFrame.Position = UDim2.new(0, 0, 0, 0)
                TabFrameScale.Scale = 1
            end
            UpdateActiveTabHeader(Tab);
            Library:ScrollIntoView(TabBarInner, TabButton)
        end;
        function Tab:HideTab()
            Blocker.BackgroundTransparency = 1;
            Tab.Active = false;
            if Window.ActiveTab == Tab then
                Window.ActiveTab = nil
            end
            ApplyTabVisual();
            TabFrame.Visible = false;
        end;
        function Tab:SetLayoutOrder(Position)
            Tab.CustomOrder = Position
            TabButton.LayoutOrder = Position;
            if TabListLayout and TabListLayout.ApplyLayout then
                TabListLayout:ApplyLayout();
            end
            if RefreshSidebarSections then
                RefreshSidebarSections()
            end
            if ApplyTabOverflow then
                ApplyTabOverflow();
            end
            return Tab;
        end;
        local BaseSides = { LeftSide, RightSide, MiddleSide }

        local SubTabBar = Library:Create('Frame', {
            BackgroundColor3 = Library.BackgroundColor;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(8, 4);
            Size = UDim2.new(1, -16, 0, 22);
            Visible = false;
            ZIndex = 3;
            Parent = TabFrame;
        })
        Library:AddToRegistry(SubTabBar, { BackgroundColor3 = 'BackgroundColor' })
        local SubTabButtons = Library:Create('ScrollingFrame', {
            BackgroundTransparency = 1;
            BorderSizePixel = 0;
            Position = UDim2.fromOffset(2, 2);
            Size = UDim2.new(1, -4, 1, -4);
            CanvasSize = UDim2.new(0, 0, 0, 0);
            CanvasPosition = Vector2.new(0, 0);
            ScrollingDirection = Enum.ScrollingDirection.X;
            ElasticBehavior = Enum.ElasticBehavior.Never;
            TopImage = '';
            BottomImage = '';
            ScrollBarThickness = Library.SubTabScrollBarThickness;
            ScrollBarImageColor3 = Library.AccentColor;
            ZIndex = 4;
            Parent = SubTabBar;
        })
        SubTabButtons:SetAttribute('SubTabScroll', true)
        Library:AddToRegistry(SubTabButtons, { ScrollBarImageColor3 = 'AccentColor' })
        Library:MakeWheelScrollable(SubTabButtons)
        local SubTabLayout = Library:Create('UIListLayout', {
            FillDirection = Enum.FillDirection.Horizontal;
            SortOrder = Enum.SortOrder.LayoutOrder;
            Padding = UDim.new(0, 3);
            Parent = SubTabButtons;
        })
        SubTabLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
            SubTabButtons.CanvasSize = UDim2.fromOffset(SubTabLayout.AbsoluteContentSize.X + 4, 0)
        end)

        local function CreateSubPage()
            local Page = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Position = UDim2.fromOffset(0, 28);
                Size = UDim2.new(1, 0, 1, -28);
                Visible = false;
                ZIndex = 2;
                Parent = TabFrame;
            })
            local Sides = {}
            Sides[1] = Library:Create('ScrollingFrame', {
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Position = UDim2.new(0, 7, 0, 7);
                Size = UDim2.new(0.5, -10, 1, -14);
                CanvasSize = UDim2.new(0, 0, 0, 0);
                BottomImage = '';
                TopImage = '';
                ScrollBarThickness = Library.ScrollBarThickness;
                ScrollBarImageColor3 = Library.AccentColor;
                ZIndex = 2;
                Parent = Page;
            })
            Sides[3] = Library:Create('ScrollingFrame', {
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Position = UDim2.new(1 / 3, 3, 0, 7);
                Size = UDim2.new(1 / 3, -10, 1, -14);
                CanvasSize = UDim2.new(0, 0, 0, 0);
                BottomImage = '';
                TopImage = '';
                ScrollBarThickness = Library.ScrollBarThickness;
                ScrollBarImageColor3 = Library.AccentColor;
                Visible = false;
                ZIndex = 2;
                Parent = Page;
            })
            Sides[2] = Library:Create('ScrollingFrame', {
                BackgroundTransparency = 1;
                BorderSizePixel = 0;
                Position = UDim2.new(0.5, 3, 0, 7);
                Size = UDim2.new(0.5, -10, 1, -14);
                CanvasSize = UDim2.new(0, 0, 0, 0);
                BottomImage = '';
                TopImage = '';
                ScrollBarThickness = Library.ScrollBarThickness;
                ScrollBarImageColor3 = Library.AccentColor;
                ZIndex = 2;
                Parent = Page;
            })
            for _, Side in next, Sides do
                Library:Create('UIListLayout', {
                    Padding = UDim.new(0, 8);
                    FillDirection = Enum.FillDirection.Vertical;
                    SortOrder = Enum.SortOrder.LayoutOrder;
                    HorizontalAlignment = Enum.HorizontalAlignment.Center;
                    Parent = Side;
                })
                Side:WaitForChild('UIListLayout'):GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
                    Side.CanvasSize = UDim2.fromOffset(0, Side.UIListLayout.AbsoluteContentSize.Y);
                end)
                Library:AddToRegistry(Side, { ScrollBarImageColor3 = 'AccentColor' })
            end
            Library:ApplyGroupboxJoin(Sides)
            return Page, Sides
        end

        local function BuildSubGroupbox(Sides, Store, Info)
            Info = Info or {}
            local Groupbox = {}
            local BoxOuter = Library:Create('Frame', {
                BackgroundColor3 = GetRoleColor('GroupboxColor');
                BorderColor3 = Library.OutlineColor;
                BorderMode = Enum.BorderMode.Inset;
                Size = UDim2.new(1, 0, 0, 507 + 2);
                ZIndex = 2;
                Parent = Sides[Info.Side] or Sides[2];
            });
            Library:AddToRegistry(BoxOuter, {
                BackgroundColor3 = 'GroupboxColor';
                BorderColor3 = 'OutlineColor';
            });
            local BoxInner = Library:Create('Frame', {
                BackgroundColor3 = GetRoleColor('GroupboxColor');
                BorderSizePixel = 0;
                Size = UDim2.new(1, -2, 1, -2);
                Position = UDim2.new(0, 1, 0, 1);
                ZIndex = 4;
                Parent = BoxOuter;
            });
            Library:AddToRegistry(BoxInner, { BackgroundColor3 = 'GroupboxColor' });
            local Highlight = Library:Create('Frame', {
                BackgroundColor3 = Library.AccentColor;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 0, 2);
                ZIndex = 5;
                Parent = BoxInner;
            });
            Library:AddToRegistry(Highlight, { BackgroundColor3 = 'AccentColor' });
            Groupbox.Highlight = Highlight;
            local GroupboxLabel = Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 18);
                Position = UDim2.new(0, 4, 0, 2);
                TextSize = Library.FontSize;
                Text = Info.Name;
                TextXAlignment = Enum.TextXAlignment.Left;
                ZIndex = 5;
                Parent = BoxInner;
            });
            local Container = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Position = UDim2.new(0, 4, 0, 20);
                Size = UDim2.new(1, -4, 1, -20);
                ZIndex = 1;
                Parent = BoxInner;
            });
            Library:Create('UIListLayout', {
                FillDirection = Enum.FillDirection.Vertical;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Parent = Container;
            });
            function Groupbox:Resize()
                local Size = 0;
                for _, Element in next, Groupbox.Container:GetChildren() do
                    if Element:IsA('GuiObject') and Element.Visible then
                        Size = Size + Element.Size.Y.Offset;
                    end
                end
                BoxOuter.Size = UDim2.new(1, 0, 0, (Groupbox.HeaderHeight or 20) + Size + 2 + 2);
            end
            Groupbox.Container = Container;
            setmetatable(Groupbox, BaseGroupbox);
            Library:SetupGroupboxIcon(Groupbox, BoxOuter, BoxInner, GroupboxLabel, Info)
            Library:UpdateGroupboxSkin(Groupbox)
            Groupbox:AddBlank(3);
            Groupbox:Resize();
            Store[Info.Name] = Groupbox;
            Library:ApplyGroupboxJoin(Sides);
            Library:RunStyleHooks(Groupbox, 'Groupbox', { Info = Info })
            return Groupbox;
        end

        function Tab:AddGroupbox(Info)
            if type(Info) == 'string' then
                Info = { Name = Info }
            end
            Info = Info or {}
            if Tab.ActiveSubTab then
                return Tab.ActiveSubTab:AddGroupbox(Info)
            end
            local Groupbox = {};
            local BoxOuter = Library:Create('Frame', {
                BackgroundColor3 = GetRoleColor('GroupboxColor');
                BorderColor3 = Library.OutlineColor;
                BorderMode = Enum.BorderMode.Inset;
                Size = UDim2.new(1, 0, 0, 507 + 2);
                ZIndex = 2;
                Parent = (Info.Side == 3 and MiddleSide) or (Info.Side == 1 and LeftSide) or RightSide;
            });
            Library:AddToRegistry(BoxOuter, {
                BackgroundColor3 = 'GroupboxColor';
                BorderColor3 = 'OutlineColor';
            });
            local BoxInner = Library:Create('Frame', {
                BackgroundColor3 = GetRoleColor('GroupboxColor');
                BorderColor3 = Color3.new(0, 0, 0);
                Size = UDim2.new(1, -2, 1, -2);
                Position = UDim2.new(0, 1, 0, 1);
                ZIndex = 4;
                Parent = BoxOuter;
            });
            Library:AddToRegistry(BoxInner, {
                BackgroundColor3 = 'GroupboxColor';
            });
            local Highlight = Library:Create('Frame', {
                BackgroundColor3 = Library.AccentColor;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 0, 2);
                ZIndex = 5;
                Parent = BoxInner;
            });
            Library:AddToRegistry(Highlight, {
                BackgroundColor3 = 'AccentColor';
            });
            Groupbox.Highlight = Highlight;
            local GroupboxLabel = Library:CreateLabel({
                Size = UDim2.new(1, 0, 0, 18);
                Position = UDim2.new(0, 4, 0, 2);
                TextSize = Library.FontSize;
                Text = Info.Name;
                TextXAlignment = Enum.TextXAlignment.Left;
                ZIndex = 5;
                Parent = BoxInner;
            });
            local Container = Library:Create('Frame', {
                BackgroundTransparency = 1;
                Position = UDim2.new(0, 4, 0, 20);
                Size = UDim2.new(1, -4, 1, -20);
                ZIndex = 1;
                Parent = BoxInner;
            });
            Library:Create('UIListLayout', {
                FillDirection = Enum.FillDirection.Vertical;
                SortOrder = Enum.SortOrder.LayoutOrder;
                Parent = Container;
            });
            function Groupbox:Resize()
                local Size = 0;
                for _, Element in next, Groupbox.Container:GetChildren() do
                    if Element:IsA('GuiObject') and Element.Visible then
                        Size = Size + Element.Size.Y.Offset;
                    end;
                end;

                BoxOuter.Size = UDim2.new(1, 0, 0, (Groupbox.HeaderHeight or 20) + Size + 2 + 2);
            end;

            Groupbox.Container = Container;
            setmetatable(Groupbox, BaseGroupbox);
            Library:SetupGroupboxIcon(Groupbox, BoxOuter, BoxInner, GroupboxLabel, Info)
            Library:UpdateGroupboxSkin(Groupbox)
            Groupbox:AddBlank(3);
            Groupbox:Resize();

            Tab.Groupboxes[Info.Name] = Groupbox;
            Library:ApplyGroupboxJoin(BaseSides);
            Library:RunStyleHooks(Groupbox, 'Groupbox', { Tab = Tab; Info = Info })

            return Groupbox;
        end;

        function Tab:AddLeftGroupbox(Name, Icon, IconFallback)
            if type(Name) == 'table' then
                Name.Side = 1
                return Tab:AddGroupbox(Name)
            end
            return Tab:AddGroupbox({ Side = 1; Name = Name; Icon = Icon; IconFallback = IconFallback });
        end;

        function Tab:AddRightGroupbox(Name, Icon, IconFallback)
            if type(Name) == 'table' then
                Name.Side = 2
                return Tab:AddGroupbox(Name)
            end
            return Tab:AddGroupbox({ Side = 2; Name = Name; Icon = Icon; IconFallback = IconFallback });
        end;

        function Tab:AddMiddleGroupbox(Name, Icon, IconFallback)
            if type(Name) == 'table' then
                Name.Side = 3
                return Tab:AddGroupbox(Name)
            end
            return Tab:AddGroupbox({ Side = 3; Name = Name; Icon = Icon; IconFallback = IconFallback });
        end

        function Tab:AddSection(Name, Config)
            local SectionConfig = {}
            for Key, Value in next, Config or {} do
                SectionConfig[Key] = Value
            end
            SectionConfig.Title = SectionConfig.Title or Name
            return Library:CreateSection(SectionConfig)
        end;

        local BuildTabbox

        function Tab:AddSubTab(Name, Icon, IconFallback)
            if type(Name) == 'table' then
                local SubConfig = Name
                Name = SubConfig.Name or SubConfig.Text or 'Tab'
                Icon = SubConfig.Icon or Icon
                IconFallback = SubConfig.IconFallback or IconFallback
            end
            Name = tostring(Name or 'Tab')
            local SubTab = {
                Name = Name;
                Type = 'SubTab';
                Groupboxes = {};
                Tabboxes = {};
            }
            SubTab.Page, SubTab.Sides = CreateSubPage()

            local NameWidth = Library:GetTextBounds(Name, Library.Font, Library.FontSize)
            local Button = Library:Create('Frame', {
                BackgroundColor3 = Library.MainColor;
                BorderSizePixel = 0;
                Size = UDim2.fromOffset(NameWidth + 16, 18);
                ZIndex = 5;
                Parent = SubTabButtons;
            })
            Library:AddToRegistry(Button, { BackgroundColor3 = 'MainColor' })
            local Indicator = Library:Create('Frame', {
                BackgroundColor3 = Library.AccentColor;
                BorderSizePixel = 0;
                Size = UDim2.new(1, 0, 0, 2);
                Visible = false;
                ZIndex = 7;
                Parent = Button;
            })
            Library:AddToRegistry(Indicator, { BackgroundColor3 = 'AccentColor' })
            local ButtonLabel = Library:CreateLabel({
                Size = UDim2.new(1, 0, 1, 0);
                Text = Name;
                TextSize = Library.FontSize - 1;
                TextXAlignment = Enum.TextXAlignment.Center;
                ZIndex = 6;
                Parent = Button;
            })
            SubTab.Label = ButtonLabel
            Library:AttachHeaderIcon(SubTab, Button, ButtonLabel, {
                X = 3;
                Size = 12;
                Shift = true;
                ZIndex = 9;
                Icon = Icon;
                IconFallback = IconFallback;
                OnChange = function(Self, IconObject, HasIcon)
                    Button.Size = UDim2.fromOffset(NameWidth + 16 + (HasIcon and 15 or 0), 18)
                end;
            })

            function SubTab:EnableMiddleColumn()
                SubTab.Sides[3].Visible = true
                SubTab.Sides[1].Position = UDim2.new(0, 7, 0, 7)
                SubTab.Sides[1].Size = UDim2.new(1 / 3, -10, 1, -14)
                SubTab.Sides[2].Position = UDim2.new(2 / 3, 1, 0, 7)
                SubTab.Sides[2].Size = UDim2.new(1 / 3, -10, 1, -14)
                Library:ApplyGroupboxJoin(SubTab.Sides)
            end

            function SubTab:AddGroupbox(Info)
                if type(Info) == 'string' then
                    Info = { Name = Info }
                end
                Info = Info or {}
                return BuildSubGroupbox(SubTab.Sides, SubTab.Groupboxes, Info)
            end
            function SubTab:AddLeftGroupbox(GroupName, Icon, IconFallback)
                if type(GroupName) == 'table' then
                    GroupName.Side = 1
                    return SubTab:AddGroupbox(GroupName)
                end
                return SubTab:AddGroupbox({ Side = 1; Name = GroupName; Icon = Icon; IconFallback = IconFallback })
            end
            function SubTab:AddRightGroupbox(GroupName, Icon, IconFallback)
                if type(GroupName) == 'table' then
                    GroupName.Side = 2
                    return SubTab:AddGroupbox(GroupName)
                end
                return SubTab:AddGroupbox({ Side = 2; Name = GroupName; Icon = Icon; IconFallback = IconFallback })
            end
            function SubTab:AddMiddleGroupbox(GroupName, Icon, IconFallback)
                if type(GroupName) == 'table' then
                    GroupName.Side = 3
                    return SubTab:AddGroupbox(GroupName)
                end
                return SubTab:AddGroupbox({ Side = 3; Name = GroupName; Icon = Icon; IconFallback = IconFallback })
            end
            function SubTab:AddSection(Name, Config)
                local SectionConfig = {}
                for Key, Value in next, Config or {} do
                    SectionConfig[Key] = Value
                end
                SectionConfig.Title = SectionConfig.Title or Name
                return Library:CreateSection(SectionConfig)
            end

            function SubTab:AddTabbox(Info)
                if type(Info) == 'string' then
                    Info = { Name = Info }
                end
                Info = Info or {}
                return BuildTabbox(SubTab.Sides, SubTab.Tabboxes, Info)
            end
            function SubTab:AddLeftTabbox(GroupName)
                if type(GroupName) == 'table' then
                    GroupName.Side = 1
                    return SubTab:AddTabbox(GroupName)
                end
                return SubTab:AddTabbox({ Side = 1; Name = GroupName })
            end
            function SubTab:AddRightTabbox(GroupName)
                if type(GroupName) == 'table' then
                    GroupName.Side = 2
                    return SubTab:AddTabbox(GroupName)
                end
                return SubTab:AddTabbox({ Side = 2; Name = GroupName })
            end
            function SubTab:AddMiddleTabbox(GroupName)
                if type(GroupName) == 'table' then
                    GroupName.Side = 3
                    return SubTab:AddTabbox(GroupName)
                end
                return SubTab:AddTabbox({ Side = 3; Name = GroupName })
            end

            function SubTab:Show()
                for _, Other in next, Tab.SubTabList do
                    Other.Page.Visible = false
                    Other.Button.BackgroundColor3 = Library.MainColor
                    Other.Indicator.Visible = false
                    if Library.RegistryMap[Other.Button] then
                        Library.RegistryMap[Other.Button].Properties.BackgroundColor3 = 'MainColor'
                    end
                end
                Tab.ActiveSubTab = SubTab
                SubTabBar.Visible = true
                SubTab.Page.Visible = true
                SubTab.Page.ZIndex = 3
                Button.BackgroundColor3 = Library.BackgroundColor
                Indicator.Visible = true
                if Library.RegistryMap[Button] then
                    Library.RegistryMap[Button].Properties.BackgroundColor3 = 'BackgroundColor'
                end
                for _, Side in next, BaseSides do
                    Side.Visible = false
                end
                Library:ScrollIntoView(SubTabButtons, Button)
            end

            Library:ConnectTap(Button, function()
                SubTab:Show()
            end)
            Library:AddFocusable(Button, { Activate = function() SubTab:Show() end })

            SubTab.Button = Button
            SubTab.Indicator = Indicator
            Tab.SubTabs[Name] = SubTab
            table.insert(Tab.SubTabList, SubTab)

            if #Tab.SubTabList == 1 then
                SubTab:Show()
            end

            return SubTab
        end

        BuildTabbox = function(ParentSides, Store, Info)
            if type(Info) == 'string' then
                Info = { Name = Info }
            end
            Info = Info or {}
            local Tabbox = {
                Name = Info.Name;
                Tabs = {};
                Visible = true;
            };

            local BoxOuter = Library:Create('Frame', {
                BackgroundColor3 = GetRoleColor('GroupboxColor');
                BorderColor3 = Library.OutlineColor;
                BorderMode = Enum.BorderMode.Inset;
                Size = UDim2.new(1, 0, 0, 0);
                ZIndex = 2;
                Parent = ParentSides[Info.Side] or ParentSides[2];
            });
            Library:AddToRegistry(BoxOuter, {
                BackgroundColor3 = 'GroupboxColor';
                BorderColor3 = 'OutlineColor';
            });
            local BoxInner = Library:Create('Frame', {
                BackgroundColor3 = GetRoleColor('GroupboxColor');
                BorderColor3 = Color3.new(0, 0, 0);
                Size = UDim2.new(1, -2, 1, -2);
                Position = UDim2.new(0, 1, 0, 1);
                ZIndex = 4;
                Parent = BoxOuter;
            });
            Library:AddToRegistry(BoxInner, {
                BackgroundColor3 = 'GroupboxColor';
            });
            local TabBarList, TabboxButtons = Library:CreateTabBoxBar(BoxInner)
            function Tabbox:AddTab(Name, Icon, IconFallback)
                if type(Name) == 'table' then
                    local TabConfig = Name
                    Name = TabConfig.Name or TabConfig.Text or 'Tab'
                    Icon = TabConfig.Icon or Icon
                    IconFallback = TabConfig.IconFallback or IconFallback
                end
                Name = tostring(Name or 'Tab')
                local Tab = { Name = Name };
                local Button = Library:Create('Frame', {
                    BackgroundColor3 = Library.MainColor;
                    BorderColor3 = Color3.new(0, 0, 0);
                    Size = UDim2.new(0, 0, 1, -1);
                    LayoutOrder = #TabBarList.Buttons + 1;
                    ZIndex = 6;
                    Parent = TabboxButtons;
                });
                Library:AddToRegistry(Button, {
                    BackgroundColor3 = 'MainColor';
                });
                local TabHighlight = Library:Create('Frame', {
                    BackgroundColor3 = Library.AccentColor;
                    BorderSizePixel = 0;
                    Size = UDim2.new(1, 0, 0, 2);
                    Visible = false;
                    ZIndex = 10;
                    Parent = Button;
                });
                Library:AddToRegistry(TabHighlight, {
                    BackgroundColor3 = 'AccentColor';
                });
                local ButtonLabel = Library:CreateLabel({
                    Size = UDim2.new(1, 0, 1, 0);
                    TextSize = Library.FontSize;
                    Text = Name;
                    TextXAlignment = Enum.TextXAlignment.Center;
                    ZIndex = 7;
                    Parent = Button;
                });
                table.insert(TabBarList.Buttons, Button)
                table.insert(TabBarList.Labels, ButtonLabel)
                Tab.Button = Button
                Tab.Label = ButtonLabel
                Library:AttachHeaderIcon(Tab, Button, ButtonLabel, {
                    X = 3;
                    Size = 12;
                    Shift = true;
                    ZIndex = 9;
                    Icon = Icon;
                    IconFallback = IconFallback;
                    OnChange = function()
                        TabBarList:LayoutButtons()
                    end;
                })
                local Block = Library:Create('Frame', {
                    BackgroundColor3 = Library.BackgroundColor;
                    BorderSizePixel = 0;
                    Position = UDim2.new(0, 0, 1, 0);
                    Size = UDim2.new(1, 0, 0, 1);
                    Visible = false;
                    ZIndex = 9;
                    Parent = Button;
                });
                Library:AddToRegistry(Block, {
                    BackgroundColor3 = 'BackgroundColor';
                });
                local Container = Library:Create('Frame', {
                    BackgroundTransparency = 1;
                    Position = UDim2.new(0, 4, 0, 20);
                    Size = UDim2.new(1, -4, 1, -20);
                    ZIndex = 1;
                    Visible = false;
                    Parent = BoxInner;
                });
                Library:Create('UIListLayout', {
                    FillDirection = Enum.FillDirection.Vertical;
                    SortOrder = Enum.SortOrder.LayoutOrder;
                    Parent = Container;
                });
                function Tab:Show()
                    for _, Tab in next, Tabbox.Tabs do
                        Tab:Hide();
                    end;

                    Container.Visible = true;
                    Block.Visible = true;
                    TabHighlight.Visible = true;
                    Tabbox.ActiveTab = Tab

                    Button.BackgroundColor3 = Library.BackgroundColor;
                    Library.RegistryMap[Button].Properties.BackgroundColor3 = 'BackgroundColor';

                    Tab:Resize();
                    Library:ScrollIntoView(TabboxButtons, Button)
                end;
                function Tab:Hide()
                    Container.Visible = false;
                    Block.Visible = false;
                    TabHighlight.Visible = false;

                    Button.BackgroundColor3 = Library.MainColor;
                    Library.RegistryMap[Button].Properties.BackgroundColor3 = 'MainColor';
                end;
                function Tab:Resize()
                    TabBarList:LayoutButtons()

                    if (not Container.Visible) or (not Tabbox.Visible) then
                        return;
                    end;

                    local Size = 0;

                    for _, Element in next, Tab.Container:GetChildren() do
                        if Element:IsA('GuiObject') and Element.Visible then
                            Size = Size + Element.Size.Y.Offset;
                        end;
                    end;

                    BoxOuter.Size = UDim2.new(1, 0, 0, 20 + Size + 2 + 2);
                end;
                Library:ConnectTap(Button, function()
                    if Library:MouseIsOverOpenedFrame() then
                        return
                    end
                    Tab:Show();
                    Tab:Resize();
                end);

                Library:AddFocusable(Button, {
                    Activate = function()
                        Tab:Show();
                        Tab:Resize();
                    end;
                })

                Tab.Container = Container;
                Tabbox.Tabs[Name] = Tab;

                setmetatable(Tab, BaseGroupbox);

                Tab:AddBlank(3);
                Tab:Resize();

                if CountGuiChildren(TabboxButtons) == 1 then
                    Tab:Show();
                end;

                return Tab;
            end;

            function Tabbox:SetVisible(Bool)
                Tabbox.Visible = Bool
                BoxOuter.Visible = Bool
                if not Bool then
                    BoxOuter.Size = UDim2.new(1, 0, 0, 0)
                elseif Tabbox.ActiveTab then
                    Tabbox.ActiveTab:Show()
                end
                Library:ApplyGroupboxJoin(ParentSides)
            end

            Tabbox.Frame = BoxOuter
            Tabbox.Inner = BoxInner
            Tabbox.Buttons = TabboxButtons
            Tabbox.Bar = TabBarList
            function Tabbox:SetCornerRadius(Radius)
                self.CornerRadius = Radius
                Library:SetCorner(BoxOuter, Radius)
                Library:SetCorner(BoxInner, Radius)
                return self
            end
            function Tabbox:GetCornerRadius()
                return self.CornerRadius
            end
            Store[Info.Name or ''] = Tabbox;
            Library:ApplyGroupboxJoin(ParentSides);
            Library:RunStyleHooks(Tabbox, 'Groupbox', { Info = Info; Tabbox = true })

            return Tabbox;
        end;

        function Tab:AddTabbox(Info)
            if type(Info) == 'string' then
                Info = { Name = Info }
            end
            Info = Info or {}
            local ParentSides = (Tab.ActiveSubTab and Tab.ActiveSubTab.Sides) or BaseSides
            return BuildTabbox(ParentSides, Tab.Tabboxes, Info)
        end

        function Tab:AddLeftTabbox(Name)
            return Tab:AddTabbox({ Name = Name, Side = 1; });
        end;

        function Tab:AddRightTabbox(Name)
            return Tab:AddTabbox({ Name = Name, Side = 2; });
        end;

        function Tab:AddMiddleTabbox(Name)
            return Tab:AddTabbox({ Name = Name, Side = 3; });
        end;

        Library:ConnectTap(TabButton, function()
            Tab:ShowTab();
        end);

        table.insert(Library.TabButtonList, { Button = TabButton; Name = Name; Tab = Tab; })
        Library:AddFocusable(TabButton, {
            Activate = function()
                Tab:ShowTab()
            end;
        })
        if CountGuiChildren(TabContainer) == 1 then
            Tab:ShowTab();
        end;
        Tab.Frame = TabFrame
        Tab.Blocker = Blocker
        Tab.LeftSide = LeftSide
        Tab.RightSide = RightSide
        Tab.MiddleSide = MiddleSide
        Tab.Sides = BaseSides
        Library:ApplyGroupboxJoin(BaseSides)
        Tab.SubTabBar = SubTabBar
        Tab.SubTabButtons = SubTabButtons
        Tab.Window = Window
        Window.Tabs[Name] = Tab;
        ApplyTabLayout();
        Library:RunStyleHooks(Tab, 'Tab', { Window = Window; Name = Name })
        return Tab;
    end;

    local ModalElement = Library:Create('TextButton', {
        BackgroundTransparency = 1;
        Size = UDim2.new(0, 0, 0, 0);
        Visible = true;
        Text = '';
        Modal = false;
        Parent = ScreenGui;
    });
    local WindowToggleToken = 0
    local function ResetWindowAnimationPosition()
        if Window.AnimBasePosition then
            Outer.Position = Window.AnimBasePosition
            Window.AnimBasePosition = nil
        end
        WindowScale.Scale = 1
    end
    local function PlayWindowShowAnimation()
        WindowToggleToken = WindowToggleToken + 1
        local Token = WindowToggleToken
        local Animated = Library.AnimationsEnabled()
        if not Animated then
            ResetWindowAnimationPosition()
            return
        end
        local Base = Window.AnimBasePosition or Outer.Position
        Window.AnimBasePosition = Base
        WindowScale.Scale = 0.94
        Outer.Position = UDim2.new(Base.X.Scale, Base.X.Offset, Base.Y.Scale, Base.Y.Offset + 10)
        local Duration = Library:GetAnimationDuration(0.24)
        local ShowStyle = Library:GetAnimationStyle(nil, Enum.EasingStyle.Quint)
        Library:Tween(WindowScale, Duration, { Scale = 1 }, ShowStyle, Enum.EasingDirection.Out)
        Library:Tween(Outer, Duration, { Position = Base }, ShowStyle, Enum.EasingDirection.Out)
        task.delay(Duration, function()
            if WindowToggleToken == Token and Library.Toggled then
                Outer.Position = Base
                WindowScale.Scale = 1
                Window.AnimBasePosition = nil
            end
        end)
    end
    local function PlayWindowHideAnimation()
        WindowToggleToken = WindowToggleToken + 1
        local Token = WindowToggleToken
        local Animated = Library.AnimationsEnabled()
        if not Animated then
            ResetWindowAnimationPosition()
            Outer.Visible = false
            return
        end
        local Base = Window.AnimBasePosition or Outer.Position
        Window.AnimBasePosition = Base
        local Duration = Library:GetAnimationDuration(0.16)
        local HideStyle = Library:GetAnimationStyle(nil, Enum.EasingStyle.Quad)
        Library:Tween(WindowScale, Duration, { Scale = 0.95 }, HideStyle, Enum.EasingDirection.In)
        Library:Tween(Outer, Duration, { Position = UDim2.new(Base.X.Scale, Base.X.Offset, Base.Y.Scale, Base.Y.Offset + 6) }, HideStyle, Enum.EasingDirection.In)
        task.delay(Duration, function()
            if WindowToggleToken == Token and not Library.Toggled then
                Outer.Visible = false
                Outer.Position = Base
                Window.AnimBasePosition = nil
                WindowScale.Scale = 1
            end
        end)
    end
    function Library:Toggle()
        if Library.Unloaded then
            return
        end

        Library.Toggled = not Library.Toggled;
        ModalElement.Modal = Library.Toggled;
        if Library.Toggled then
            Outer.Visible = true
            PlayWindowShowAnimation()
        else
            Library:CloseOpenedFrames()
            PlayWindowHideAnimation()
        end
        if Library.Toggled and Library.UseCustomCursor ~= false and Library.ShowCustomCursor ~= false then
            task.spawn(function()
                local State = InputService.MouseIconEnabled;

                local Cursor = Drawing.new('Triangle');
                Cursor.Thickness = 1;
                Cursor.Filled = true;
                Cursor.Visible = true;

                local CursorOutline = Drawing.new('Triangle');
                CursorOutline.Thickness = 1;
                CursorOutline.Filled = false;
                CursorOutline.Color = Color3.new(0, 0, 0);
                CursorOutline.Visible = true;

                while not Library.Unloaded and Library.Toggled and Library.UseCustomCursor ~= false and Library.ShowCustomCursor ~= false and ScreenGui.Parent do
                    InputService.MouseIconEnabled = false;

                    local mPos = InputService:GetMouseLocation();

                    Cursor.Color = Library.AccentColor;

                    Cursor.PointA = Vector2.new(mPos.X, mPos.Y);
                    Cursor.PointB = Vector2.new(mPos.X + 16, mPos.Y + 6);
                    Cursor.PointC = Vector2.new(mPos.X + 6, mPos.Y + 16);
                    CursorOutline.PointA = Cursor.PointA;
                    CursorOutline.PointB = Cursor.PointB;
                    CursorOutline.PointC = Cursor.PointC;

                    RenderStepped:Wait();
                end;

                InputService.MouseIconEnabled = Library.Unloaded and true or State;

                Cursor:Remove();
                CursorOutline:Remove();
            end);
        end;
        if Library.UseBlur then
            if Library.Toggled then
                Library.BlurEffect.Enabled = true
                if Library.AnimationsEnabled() then
                    Library.BlurEffect.Size = 0
                    Library:Tween(Library.BlurEffect, Library:GetAnimationDuration(0.24), { Size = Library.BlurSize }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                else
                    Library.BlurEffect.Size = Library.BlurSize
                end
            elseif Library.AnimationsEnabled() then
                Library:Tween(Library.BlurEffect, Library:GetAnimationDuration(0.18), { Size = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                task.delay(Library:GetAnimationDuration(0.18), function()
                    if not Library.Toggled then
                        Library.BlurEffect.Enabled = false
                        Library.BlurEffect.Size = 0
                    end
                end)
            else
                Library.BlurEffect.Size = 0
                Library.BlurEffect.Enabled = false
            end
        else
            Library.BlurEffect.Size = 0
            Library.BlurEffect.Enabled = false
        end
    end

    Library:GiveSignal(InputService.InputBegan:Connect(function(Input, Processed)
        if Library.Controller.Picking or Library:IsWarningOpen() then
            return
        end

        if Library.ControllerMenuKey and Library:IsGamepadInput(Input) and Input.KeyCode and Input.KeyCode.Name == Library.ControllerMenuKey then
            task.spawn(Library.Toggle)
            return
        end

        if Input.UserInputType == Enum.UserInputType.Touch and Library.Toggled then
            return
        end

        if type(Library.ToggleKeybind) == 'table' and Library.ToggleKeybind.Type == 'KeyPicker' then
            if Library:MatchesInput(Library.ToggleKeybind.Value, Input) then
                task.spawn(Library.Toggle)
            end
        elseif type(Library.ToggleKeybind) == 'string' then
            if Library:MatchesInput(Library.ToggleKeybind, Input) then
                task.spawn(Library.Toggle)
            end
        elseif Input.UserInputType == Enum.UserInputType.Keyboard and (Input.KeyCode == Enum.KeyCode.RightControl or (Input.KeyCode == Enum.KeyCode.RightShift and (not Processed))) then
            task.spawn(Library.Toggle)
        end
    end))

    Library:GiveSignal(InputService.InputBegan:Connect(function(Input)
        if not Library.Toggled or Library.Controller.Picking or Library:IsWarningOpen() or InputService:GetFocusedTextBox() then
            return
        end
        if not Library:IsGamepadInput(Input) then
            return
        end

        if Input.KeyCode == Enum.KeyCode.ButtonA then
            Library:ActivateControllerFocus()
        elseif Input.KeyCode == Enum.KeyCode.ButtonB then
            Library:CloseOpenedFrames()
            Library:SetControllerFocus(nil)
        elseif Input.KeyCode == Enum.KeyCode.ButtonY then
            Library:SecondaryControllerFocus()
        end
    end))

    if Config.AutoShow and not Library.SilentLoad then task.spawn(Library.Toggle) end

    Window.Title = Config.Title
    Window.Frame = Outer
    Window.Outer = Outer
    Window.Inner = Inner
    Window.TitleLabel = WindowLabel
    Window.MapNameLabel = MapNameLabel
    Window.ResizeGrip = ResizeGrip
    Window.Destroyed = false
    Window.Collapsed = false
    Window.Maximized = false
    Window.Locked = false
    Window.Draggable = true
    Window.Resizable = Config.Resizable ~= false
    Window.Transparency = 0
    Window.CornerRadius = Library.CornerRadius

    function Window:SetVisible(Bool)
        if Bool == false then
            if Outer.Visible then
                if Library.Toggled then
                    Library:Toggle()
                else
                    Outer.Visible = false
                end
            end
        elseif not Outer.Visible then
            if not Library.Toggled then
                Library:Toggle()
            else
                Outer.Visible = true
            end
        end
        return Window
    end

    function Window:Show()
        return Window:SetVisible(true)
    end

    function Window:Hide()
        return Window:SetVisible(false)
    end

    function Window:Toggle()
        if Outer.Visible then
            return Window:Hide()
        end
        return Window:Show()
    end

    function Window:SetTitle(Title)
        Window:SetWindowTitle(Title)
        return Window
    end

    Library:AttachHeaderIcon(Window, Inner, nil, {
        X = 6;
        Size = 14;
        Shift = false;
        AnchorPoint = Vector2.new(0, 0);
        Position = UDim2.new(0, 6, 0, 5);
        ZIndex = 3;
        Icon = Config.Icon;
        IconFallback = Config.IconFallback;
        IconColor = Config.IconColor;
    })

    function Window:Collapse()
        if Window.Collapsed or Window.Destroyed then
            return Window
        end
        Window.Collapsed = true
        Window.CollapsedSize = Window.CollapsedSize or Outer.Size
        TabBarOuter.Visible = false
        MainSectionOuter.Visible = false
        MapNameLabel.Visible = false
        Outer.Size = UDim2.fromOffset(Outer.Size.X.Offset, 25)
        if ResizeGrip then
            ResizeGrip.Visible = false
        end
        return Window
    end

    function Window:Expand()
        if not Window.Collapsed or Window.Destroyed then
            return Window
        end
        Window.Collapsed = false
        TabBarOuter.Visible = true
        MainSectionOuter.Visible = true
        MapNameLabel.Visible = true
        if Window.CollapsedSize then
            Outer.Size = Window.CollapsedSize
        end
        if ResizeGrip then
            ResizeGrip.Visible = Window.Resizable ~= false
        end
        return Window
    end

    function Window:ToggleCollapse()
        if Window.Collapsed then
            return Window:Expand()
        end
        return Window:Collapse()
    end

    function Window:Minimize()
        return Window:Collapse()
    end

    function Window:Maximize()
        if Window.Maximized or Window.Destroyed then
            return Window
        end
        if Window.Collapsed then
            Window:Expand()
        end
        Window.Maximized = true
        Window.RestorePosition = Window.RestorePosition or Outer.Position
        Window.RestoreSize = Window.RestoreSize or Outer.Size
        local Camera = workspace.CurrentCamera
        local Viewport = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
        local Origin, BottomInset = GetPanelInset(Library.ScreenGui)
        local Width = math.max(Viewport.X - Origin.X - BottomInset.X - 16, 320)
        local Height = math.max(Viewport.Y - Origin.Y - BottomInset.Y - 16, 240)
        Outer.Position = UDim2.fromOffset(8, 8)
        Library:SetWindowSize(Width, Height)
        return Window
    end

    function Window:Restore()
        if Window.Destroyed then
            return Window
        end
        if Window.Collapsed then
            Window:Expand()
        end
        if Window.Maximized then
            Window.Maximized = false
            if Window.RestorePosition then
                Outer.Position = Window.RestorePosition
            end
            if Window.RestoreSize then
                Library:SetWindowSize(Window.RestoreSize.X.Offset, Window.RestoreSize.Y.Offset)
            end
        end
        return Window
    end

    function Window:SetPosition(X, Y)
        if typeof(X) == 'UDim2' then
            Outer.Position = X
        else
            local NewX, NewY = tonumber(X), tonumber(Y)
            if NewX and NewY then
                Outer.Position = UDim2.fromOffset(NewX, NewY)
            end
        end
        Window.Maximized = false
        return Window
    end

    function Window:GetPosition()
        return Outer.Position.X.Offset, Outer.Position.Y.Offset
    end

    function Window:SetSize(Width, Height)
        if typeof(Width) == 'UDim2' then
            Library:SetWindowSize(Width.X.Offset, Width.Y.Offset)
        else
            Library:SetWindowSize(tonumber(Width) or Outer.Size.X.Offset, tonumber(Height) or Outer.Size.Y.Offset)
        end
        Window.Maximized = false
        return Window
    end

    function Window:GetSize()
        return Outer.Size
    end

    function Window:Center()
        local Camera = workspace.CurrentCamera
        local Viewport = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
        local Origin, BottomInset = GetPanelInset(Library.ScreenGui)
        local Width, Height = Outer.Size.X.Offset, Outer.Size.Y.Offset
        if Width <= 0 then
            Width = Outer.AbsoluteSize.X
        end
        if Height <= 0 then
            Height = Outer.AbsoluteSize.Y
        end
        local AreaW = Viewport.X - Origin.X - BottomInset.X
        local AreaH = Viewport.Y - Origin.Y - BottomInset.Y
        Outer.Position = UDim2.fromOffset(math.max((AreaW - Width) / 2, 0), math.max((AreaH - Height) / 2, 0))
        Window.Centered = true
        return Window
    end

    function Window:SetTransparency(Value)
        local T = math.clamp(tonumber(Value) or 0, 0, 1)
        Window.Transparency = T
        Inner.BackgroundTransparency = T
        TabContainer.BackgroundTransparency = T
        MainSectionInner.BackgroundTransparency = T
        return Window
    end

    function Window:GetTransparency()
        return Window.Transparency or 0
    end

    function Window:Lock()
        Window.Locked = true
        Library.Locked = true
        Outer:SetAttribute('LibraryLocked', true)
        return Window
    end

    function Window:Unlock()
        Window.Locked = false
        Library.Locked = false
        Outer:SetAttribute('LibraryLocked', nil)
        return Window
    end

    function Window:SetLocked(Bool)
        if Bool then
            return Window:Lock()
        end
        return Window:Unlock()
    end

    function Window:SetDraggable(Bool)
        Window.Draggable = Bool ~= false
        Outer:SetAttribute('LibraryLocked', not Window.Draggable)
        if ResizeGrip then
            ResizeGrip.Visible = Window.Resizable ~= false and Window.Draggable and not Window.Collapsed
        end
        return Window
    end

    function Window:SetResizable(Bool)
        Window.Resizable = Bool ~= false
        if ResizeGrip then
            ResizeGrip.Visible = Window.Resizable and Window.Draggable and not Window.Collapsed
        end
        return Window
    end

    function Window:SetCornerRadius(Radius)
        Window.CornerRadius = Radius
        local Flush = IsFlushSidebar()
        for _, Frame in next, { Outer, Inner } do
            Library:SetCorner(Frame, Radius)
        end
        for _, Frame in next, { TabBarOuter, MainSectionOuter, MainSectionInner, TabContainer } do
            Library:SetCorner(Frame, Flush and 0 or Radius)
        end
        return Window
    end

    function Window:GetCornerRadius()
        return Window.CornerRadius
    end

    function Window:Pin()
        Window.Pinned = true
        Outer:SetAttribute('LibraryPinned', true)
        return Window
    end

    function Window:Unpin()
        Window.Pinned = false
        Outer:SetAttribute('LibraryPinned', nil)
        return Window
    end

    function Window:SetPinned(Bool)
        if Bool then
            return Window:Pin()
        end
        return Window:Unpin()
    end

    function Window:Focus()
        Library:CloseOpenedFrames()
        return Window
    end

    function Window:BringToFront()
        if Outer.Parent then
            Outer.Parent = ScreenGui
        end
        return Window
    end

    function Window:Destroy()
        if Window.Destroyed then
            return Window
        end
        Window.Destroyed = true
        Window:Hide()
        if Library.MainFrame == Outer then
            Library.MainFrame = nil
        end
        for Index = #Library.Windows, 1, -1 do
            if Library.Windows[Index] == Window then
                table.remove(Library.Windows, Index)
            end
        end
        Outer:Destroy()
        return Window
    end

    local SkinWindowRadius = tonumber(WindowOption('WindowCornerRadius', nil))
    if SkinWindowRadius then
        Window:SetCornerRadius(SkinWindowRadius)
        Window.SkinCorner = true
    end
    ApplyChrome()
    Library:RunStyleHooks(Window, 'Window', { Config = Config })
    table.insert(Library.Windows, Window)
    Window.Holder = Outer;
    return Window;
end;

local function OnPlayerChange()
    local PlayerList = GetPlayersString();
    for _, Value in next, Options do
        if Value.Type == 'Dropdown' and Value.SpecialType == 'Player' then
            Value:SetValues(PlayerList);
        end;
    end;
end;

Library:TrackedConnect(Players.PlayerAdded, OnPlayerChange);
Library:TrackedConnect(Players.PlayerRemoving, OnPlayerChange);

function Library:RefreshMobileButtons()
    if Library.ApplyMobileVisuals then
        for _, Button in next, Library.MobileButtons or {} do
            Library.ApplyMobileVisuals(Button)
        end
    end
end

function Library:SetMobileLocked(Value)
    Library.MobileConfig.Locked = Value and true or false
    Library.Locked = Library.MobileConfig.Locked
    if Library.MobileLockButton then
        Library.MobileLockButton.Btn.Text = Library.MobileConfig.Locked and 'Unlock UI' or 'Lock UI'
    end
end

function Library:GetMobileButton(Name)
    for _, Button in next, Library.MobileButtons or {} do
        if Button.Name == Name then
            return Button
        end
    end
end

function Library:SetMobileButtonPosition(Name, X, Y)
    local NewX = tonumber(X)
    local NewY = tonumber(Y)
    if not NewX or not NewY then
        return
    end

    Library.MobileConfig.Positions[Name] = { X = NewX; Y = NewY }
    local Button = Library:GetMobileButton(Name)
    if Button then
        Button.Outer.Position = UDim2.fromOffset(NewX, NewY)
    end
end

function Library:SetMobileButtonSize(Width, Height)
    local NewWidth = tonumber(Width)
    local NewHeight = tonumber(Height)

    if NewWidth then
        Library.MobileConfig.Width = math.clamp(NewWidth, 24, 400)
    end
    if NewHeight then
        Library.MobileConfig.Height = math.clamp(NewHeight, 16, 200)
    end

    Library:RefreshMobileButtons()
end

function Library:SetMobileTransparency(Value)
    Library.MobileConfig.Transparency = math.clamp(tonumber(Value) or 0, 0, 1)
    Library:RefreshMobileButtons()
end

function Library:SetMobileInvisible(Value)
    Library.MobileConfig.Invisible = Value and true or false
    Library:RefreshMobileButtons()
end

function Library:SetMobileClickMode(Mode)
    if Mode == 'Once' or Mode == 'Twice' or Mode == 'Hold' then
        Library.MobileConfig.ClickMode = Mode
    end
end

function Library:SetMobileHoldTime(Value)
    Library.MobileConfig.HoldTime = math.clamp(tonumber(Value) or 0.5, 0.05, 10)
end

if InputService.TouchEnabled then
    local MobileGui = Instance.new("ScreenGui")
    MobileGui.Name = "LinoriaMobileUI"
    MobileGui.DisplayOrder = 3000
    MobileGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    ProtectGui(MobileGui)
    MobileGui.Parent = CoreGui
    Library.MobileGui = MobileGui

    Library.MobileButtons = {}

    local function ApplyMobileVisuals(Button)
        local Config = Library.MobileConfig
        local Transparency = Config.Invisible and 1 or Config.Transparency

        Button.Outer.Size = UDim2.fromOffset(Config.Width, Config.Height)
        local Saved = Config.Positions[Button.Name]
        if Saved then
            Button.Outer.Position = UDim2.fromOffset(Saved.X, Saved.Y)
        end

        local Modern = Library:GetSkinOption('ComponentStyle', 'Default') == 'Modern'
        local Radius = Modern and 8 or Library.CornerRadius
        Library:SetCorner(Button.Outer, Radius)
        Library:SetCorner(Button.Accent, Radius)
        Library:SetCorner(Button.Inner, Modern and 7 or Library.CornerRadius)
        Button.Outer.BackgroundTransparency = Transparency
        Button.Accent.BackgroundTransparency = Transparency
        Button.Inner.BackgroundTransparency = Transparency
        Button.Gradient.BackgroundTransparency = Modern and 1 or Transparency
        Button.Btn.TextTransparency = Transparency
        Button.Btn.TextSize = Modern and math.max(Library.FontSize - 1, 9) or math.max(Library.FontSize - 1, 8)
        if Modern then
            Button.Btn.Font = ResolveFont('GothamBold')
        else
            Button.Btn.Font = Library.Font
        end
        Button.Accent.BackgroundColor3 = Library.AccentColor
    end

    Library.ApplyMobileVisuals = ApplyMobileVisuals

    local function CreateMobileButton(Name, Text, IsFirst)
        local Saved = Library.MobileConfig.Positions[Name]
        local DefaultPos = IsFirst and UDim2.fromOffset(10, 10) or UDim2.fromOffset(10, 10 + Library.MobileConfig.Height + 10)
        local Outer = Library:Create('Frame', {
            Name = Name .. 'Outer',
            BackgroundColor3 = Library.OutlineColor,
            BorderSizePixel = 0,
            Position = Saved and UDim2.fromOffset(Saved.X, Saved.Y) or DefaultPos,
            Size = UDim2.fromOffset(Library.MobileConfig.Width, Library.MobileConfig.Height),
            ZIndex = 300,
            Parent = MobileGui,
            Active = true,
        })
        Library:AddToRegistry(Outer, { BackgroundColor3 = 'OutlineColor' })

        local Accent = Library:Create('Frame', {
            Name = Name .. 'Accent',
            BackgroundColor3 = Library.AccentColor,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 301,
            Parent = Outer,
        })
        Library:AddToRegistry(Accent, { BackgroundColor3 = 'AccentColor' })

        local Inner = Library:Create('Frame', {
            Name = Name .. 'Inner',
            BackgroundColor3 = Library:GetDarkerColor(Library.MainColor),
            BorderSizePixel = 0,
            Position = UDim2.new(0, 1, 0, 1),
            Size = UDim2.new(1, -2, 1, -2),
            ZIndex = 302,
            Parent = Accent,
        })
        Library:AddToRegistry(Inner, { BackgroundColor3 = function()
            if Library:GetSkinOption('ComponentStyle', 'Default') == 'Modern' then
                return GetRoleColor('GroupboxColor')
            end
            return Library:GetDarkerColor(Library.MainColor)
        end })

        local Gradient = Library:Create('Frame', {
            Name = Name .. 'Gradient',
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 303,
            Parent = Inner,
        })
        Library:Create('UIGradient', {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.90),
                NumberSequenceKeypoint.new(1, 1.0)
            }),
            Rotation = 90,
            Parent = Gradient,
        })

        local Btn = Library:Create('TextButton', {
            Name = Name .. 'Btn',
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Font = Library.Font,
            Text = Text,
            TextColor3 = Library.FontColor,
            TextSize = Library.FontSize - 1,
            ZIndex = 304,
            Parent = Inner,
            Active = true,
        })
        Library:AddToRegistry(Btn, { TextColor3 = 'FontColor' })

        local Button = {
            Name = Name;
            Outer = Outer;
            Accent = Accent;
            Inner = Inner;
            Gradient = Gradient;
            Btn = Btn;
            IsFirst = IsFirst;
        }

        table.insert(Library.MobileButtons, Button)
        ApplyMobileVisuals(Button)

        return Button
    end

    local function BindMobileButtonAction(Button, ClickAction)
        local Outer = Button.Outer
        local Btn = Button.Btn
        local Dragging = false
        local DragInput = nil
        local DragStart = nil
        local StartPos = nil
        local HasMoved = false
        local Holding = false
        local HoldToken = nil
        local HoldTimer = nil
        local EndConnection = nil

        Library:OnUnload(function()
            Holding = false
            Dragging = false
            HasMoved = false
            HoldToken = nil
            DragInput = nil
            StartPos = nil
            if HoldTimer then
                pcall(task.cancel, HoldTimer)
                HoldTimer = nil
            end
            if EndConnection then
                EndConnection:Disconnect()
                EndConnection = nil
            end
        end)

        Btn.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                Dragging = true
                HasMoved = false
                Holding = true
                DragStart = Input.Position
                StartPos = Outer.Position
                DragInput = Input

                local Token = {}
                HoldToken = Token
                HoldTimer = task.delay(Library.MobileConfig.HoldTime, function()
                    HoldTimer = nil
                    if not Library.Unloaded and Holding and not HasMoved and HoldToken == Token and Library.MobileConfig.ClickMode == 'Hold' then
                        HoldToken = nil
                        ClickAction()
                    end
                end)

                if EndConnection then
                    EndConnection:Disconnect()
                end

                EndConnection = Input.Changed:Connect(function()
                    if Input.UserInputState == Enum.UserInputState.End then
                        Holding = false
                        Dragging = false
                        HoldToken = nil
                        if HoldTimer then
                            pcall(task.cancel, HoldTimer)
                            HoldTimer = nil
                        end
                        if EndConnection then
                            EndConnection:Disconnect()
                            EndConnection = nil
                        end

                        if HasMoved then
                            if not Library.MobileConfig.Locked then
                                Library:SetMobileButtonPosition(Button.Name, Outer.Position.X.Offset, Outer.Position.Y.Offset)
                                Library:AttemptSave()
                            end
                            return
                        end

                        local Mode = Library.MobileConfig.ClickMode
                        if Mode == 'Once' then
                            ClickAction()
                        elseif Mode == 'Twice' then
                            if tick() - (Button.LastClick or 0) <= 0.4 then
                                Button.LastClick = 0
                                ClickAction()
                            else
                                Button.LastClick = tick()
                            end
                        end
                    end
                end)
            end
        end)

        Library:TrackedConnect(InputService.InputChanged, function(Input)
            if Input == DragInput and Dragging then
                local Delta = Input.Position - DragStart
                if Delta.Magnitude > 3 then
                    HasMoved = true
                end
                if (not Library.MobileConfig.Locked) and HasMoved then
                    Outer.Position = UDim2.new(
                        StartPos.X.Scale, StartPos.X.Offset + Delta.X,
                        StartPos.Y.Scale, StartPos.Y.Offset + Delta.Y
                    )
                end
            end
        end)
    end

    local ToggleButton = CreateMobileButton('Toggle', 'Toggle UI', true)
    local LockButton = CreateMobileButton('Lock', 'Lock UI', false)
    Library.MobileLockButton = LockButton

    BindMobileButtonAction(ToggleButton, function()
        Library:Toggle()
    end)

    BindMobileButtonAction(LockButton, function()
        local Locked = not Library.MobileConfig.Locked
        Library:SetMobileLocked(Locked)

        local Toggles = getgenv().Toggles
        local LockToggle = Toggles and Toggles['MobileLocked']
        if LockToggle and LockToggle.Value ~= Locked then
            LockToggle:SetValue(Locked)
        end

        Library:AttemptSave()
    end)

    Library:RefreshMobileButtons()
    Library:SetMobileLocked(Library.MobileConfig.Locked)
end

getgenv().Library = Library
return Library
