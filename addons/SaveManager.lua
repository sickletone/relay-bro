
local httpService = game:GetService('HttpService')

local SaveManager = {} do
	SaveManager.Folder = 'LinoriaLibSettings'
	SaveManager.Ignore = {}
	SaveManager.Timers = {}
	SaveManager.Parser = {
		Toggle = {
			Save = function(idx, object) 
				return { type = 'Toggle', idx = idx, value = object.Value } 
			end,
			Load = function(idx, data)
				if Toggles[idx] then 
					Toggles[idx]:SetValue(data.value)
				end
			end,
		},
		Slider = {
			Save = function(idx, object)
				return { type = 'Slider', idx = idx, value = tostring(object.Value) }
			end,
			Load = function(idx, data)
				if Options[idx] then 
					Options[idx]:SetValue(data.value)
				end
			end,
		},
		Dropdown = {
			Save = function(idx, object)
				return { type = 'Dropdown', idx = idx, value = object.Value, mutli = object.Multi }
			end,
			Load = function(idx, data)
				if Options[idx] then 
					Options[idx]:SetValue(data.value)
				end
			end,
		},
		ColorPicker = {
			Save = function(idx, object)
				local Stops = nil
				if type(object.GetGradientStops) == 'function' then
					Stops = {}
					for Index, Stop in next, object:GetGradientStops() do
						Stops[Index] = { position = Stop.Position, color = Stop.Color:ToHex() }
					end
				end

				return { type = 'ColorPicker', idx = idx, value = object.Value:ToHex(), transparency = object.Transparency, gradient = Stops, selected = object.SelectedStop, mode = object.Mode }
			end,
			Load = function(idx, data)
				if not Options[idx] then
					return
				end

				local LoadedStops = 0
				if type(data.gradient) == 'table' and type(Options[idx].SetGradientStops) == 'function' then
					local Stops = {}
					for _, Stop in next, data.gradient do
						if type(Stop) == 'table' and tonumber(Stop.position) and type(Stop.color) == 'string' then
							local Color = Color3.fromHex(Stop.color)
							table.insert(Stops, { Position = tonumber(Stop.position), Color = Color })
						end
					end
					if #Stops >= 2 then
						Options[idx]:SetGradientStops(Stops)
						LoadedStops = #Stops
						if tonumber(data.selected) then
							Options[idx].SelectedStop = math.clamp(math.floor(tonumber(data.selected)), 1, LoadedStops)
						end
					end
				end

				if type(Options[idx].SetMode) == 'function' then
					local Mode = data.mode
					if Mode ~= 'Solid' and Mode ~= 'Gradient' then
						Mode = (LoadedStops >= 2) and 'Gradient' or 'Solid'
					end
					Options[idx]:SetMode(Mode)
				end

				Options[idx]:SetValueRGB(Color3.fromHex(data.value), Options[idx].HasTransparency and data.transparency or 0)
			end,
		},
		KeyPicker = {
			Save = function(idx, object)
				return { type = 'KeyPicker', idx = idx, mode = object.Mode, key = object.Value }
			end,
			Load = function(idx, data)
				if Options[idx] then 
					Options[idx]:SetValue({ data.key, data.mode })
				end
			end,
		},

		Input = {
			Save = function(idx, object)
				return { type = 'Input', idx = idx, text = object.Value }
			end,
			Load = function(idx, data)
				if Options[idx] and type(data.text) == 'string' then
					Options[idx]:SetValue(data.text)
				end
			end,
		},
		Curve = {
			Save = function(idx, object)
				return { type = 'Curve', idx = idx, value = object.Value }
			end,
			Load = function(idx, data)
				if Options[idx] and type(data.value) == 'table' then
					Options[idx]:SetValue(data.value)
				end
			end,
		},
	}

	function SaveManager:SetIgnoreIndexes(list)
		for _, key in next, list do
			self.Ignore[key] = true
		end
	end

	function SaveManager:SetFolder(folder)
		self.Folder = folder;
		self:BuildFolderTree()
	end

	function SaveManager:Save(name)
		if (not name) then
			return false, 'no config file is selected'
		end

		local fullPath = self.Folder .. '/settings/' .. name .. '.json'

		local data = {
			objects = {};
			window = self.Library and self.Library.WindowSize and {
				width = self.Library.WindowSize.Width;
				height = self.Library.WindowSize.Height;
			} or nil;
			mobile = self.Library and {
				width = self.Library.MobileConfig.Width;
				height = self.Library.MobileConfig.Height;
				transparency = self.Library.MobileConfig.Transparency;
				invisible = self.Library.MobileConfig.Invisible;
				locked = self.Library.MobileConfig.Locked;
				clickMode = self.Library.MobileConfig.ClickMode;
				holdTime = self.Library.MobileConfig.HoldTime;
				positions = self.Library.MobileConfig.Positions;
			} or nil;
			watermark = self.Library and self.Library.Watermark and {
				x = self.Library.Watermark.Position.X.Offset;
				y = self.Library.Watermark.Position.Y.Offset;
			} or nil;
		}

		for idx, toggle in next, Toggles do
			if self.Ignore[idx] then continue end

			table.insert(data.objects, self.Parser[toggle.Type].Save(idx, toggle))
		end

		for idx, option in next, Options do
			if not self.Parser[option.Type] then continue end
			if self.Ignore[idx] then continue end

			table.insert(data.objects, self.Parser[option.Type].Save(idx, option))
		end	

		local success, encoded = pcall(httpService.JSONEncode, httpService, data)
		if not success then
			return false, 'failed to encode data'
		end

		writefile(fullPath, encoded)
		return true
	end

	function SaveManager:Load(name)
		if (not name) then
			return false, 'no config file is selected'
		end

		local file = self.Folder .. '/settings/' .. name .. '.json'
		if not isfile(file) then return false, 'invalid file' end

		local success, decoded = pcall(httpService.JSONDecode, httpService, readfile(file))
		if not success or type(decoded) ~= 'table' then return false, 'decode error' end

		local lib = self.Library
		local objects = type(decoded.objects) == 'table' and decoded.objects or {}

		local batching = lib and type(lib.BeginConfigLoad) == 'function'
		if batching then
			lib:BeginConfigLoad()
		end

		local loadSuccess = pcall(function()
			if lib and type(decoded.window) == 'table' then
				lib:SetWindowSize(tonumber(decoded.window.width), tonumber(decoded.window.height))
			end
			if lib and type(decoded.watermark) == 'table' then
				lib:SetWatermarkPosition(tonumber(decoded.watermark.x), tonumber(decoded.watermark.y))
			end
			if lib and type(decoded.mobile) == 'table' then
				local mobile = decoded.mobile
				if tonumber(mobile.width) then lib:SetMobileButtonSize(mobile.width, nil) end
				if tonumber(mobile.height) then lib:SetMobileButtonSize(nil, mobile.height) end
				if tonumber(mobile.transparency) then lib:SetMobileTransparency(mobile.transparency) end
				if mobile.invisible ~= nil then lib:SetMobileInvisible(mobile.invisible) end
				if type(mobile.clickMode) == 'string' then lib:SetMobileClickMode(mobile.clickMode) end
				if tonumber(mobile.holdTime) then lib:SetMobileHoldTime(mobile.holdTime) end
				if mobile.locked ~= nil then lib:SetMobileLocked(mobile.locked) end
				if type(mobile.positions) == 'table' then
					for name, position in next, mobile.positions do
						if type(position) == 'table' then
							lib:SetMobileButtonPosition(name, position.X, position.Y)
						end
					end
				end
			end

			if lib then
				for _, option in next, objects do
					if option.idx == 'SilentLoad' then
						lib:SetSilentLoad(option.value)
					elseif option.idx == 'AutoLoad' then
						lib:SetAutoLoad(option.value)
					end
				end
			end

			for _, option in next, objects do
				local Parser = self.Parser[option.type]
				if Parser then
					pcall(Parser.Load, option.idx, option)
				end
			end
		end)

		if batching then
			lib:EndConfigLoad()
		end

		if not loadSuccess then
			return false, 'load error'
		end

		return true
	end

	function SaveManager:IgnoreThemeSettings()
		self:SetIgnoreIndexes({ 
			"BackgroundColor", "MainColor", "AccentColor", "OutlineColor", "FontColor", "RiskColor", -- themes
			"ThemeManager_ThemeList", 'ThemeManager_CustomThemeList', 'ThemeManager_CustomThemeName', -- themes
		})
	end

	function SaveManager:BuildFolderTree()
		local paths = {
			self.Folder,
			self.Folder .. '/themes',
			self.Folder .. '/settings'
		}

		for i = 1, #paths do
			local str = paths[i]
			if not isfolder(str) then
				makefolder(str)
			end
		end
	end

	function SaveManager:RefreshConfigList()
		local list = listfiles(self.Folder .. '/settings')

		local out = {}
		for i = 1, #list do
			local file = list[i]
			if file:sub(-5) == '.json' then
				-- i hate this but it has to be done ...

				local pos = file:find('.json', 1, true)
				local start = pos

				local char = file:sub(pos, pos)
				while char ~= '/' and char ~= '\\' and char ~= '' do
					pos = pos - 1
					char = file:sub(pos, pos)
				end

				if char == '/' or char == '\\' then
					table.insert(out, file:sub(pos + 1, start - 1))
				end
			end
		end
		
		return out
	end

	function SaveManager:Delay(Seconds, Callback)
		local Timer
		Timer = task.delay(Seconds, function()
			self.Timers[Timer] = nil
			if not self.Library or self.Library.Unloaded then
				return
			end
			Callback()
		end)
		self.Timers[Timer] = true
		return Timer
	end

	function SaveManager:CancelTimers()
		for Timer in next, self.Timers do
			pcall(task.cancel, Timer)
		end
		self.Timers = {}
	end

	function SaveManager:SetLibrary(library)
		self.Library = library

		if library then
			library.SaveManager = self

			if library.OnUnload then
				library:OnUnload(function()
					self:CancelTimers()
					self.Library = nil
					self.AutoloadLabel = nil

					if library.SaveManager == self then
						library.SaveManager = nil
					end
					if getgenv().SaveManager == self then
						getgenv().SaveManager = nil
					end
				end)
			end
		end
	end

	function SaveManager:LoadAutoloadConfig()
		if isfile(self.Folder .. '/settings/autoload.txt') then
			local name = readfile(self.Folder .. '/settings/autoload.txt')

			local success, err = self:Load(name)
			if not success and not SILENT then
				return self.Library:Notify('failed to load autoload config: ' .. err)
			end
			if not SILENT then
				self.Library:Notify(string.format('auto loaded config %q', name))
			end
		end
	end


	function SaveManager:BuildConfigSection(tab)
		assert(self.Library, 'Must set SaveManager.Library')

		local section = tab:AddRightGroupbox('configuration')
		local lib = self.Library

		section:AddInput('SaveManager_ConfigName',    { Text = 'config name' })
		section:AddDropdown('SaveManager_ConfigList', { Text = 'config list', Values = self:RefreshConfigList(), AllowNull = true })

		section:AddDivider()

		-- create config | load config
		section:AddButton('create config', function()
			local name = Options.SaveManager_ConfigName.Value
			if name:gsub(' ', '') == '' then
				return lib:Notify('invalid config name (empty)', 2)
			end
			local success, err = self:Save(name)
			if not success then return lib:Notify('failed to save config: ' .. err) end
			lib:Notify(string.format('created config %q', name))
			Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
			Options.SaveManager_ConfigList:SetValue(nil)
		end):AddButton('load config', function()
			local name = Options.SaveManager_ConfigList.Value
			local success, err = self:Load(name)
			if not success then return lib:Notify('failed to load config: ' .. err) end
			lib:Notify(string.format('loaded config %q', name))
		end)

		-- overwrite config | delete config (both use the warning popup)
		local overwriteBtn, deleteBtn

		overwriteBtn = section:AddButton('overwrite config', function()
			local name = Options.SaveManager_ConfigList.Value
			if not name then return lib:Notify('no config selected') end

			lib:ShowWarning({
				Title = 'Overwrite config',
				Text = string.format('Do you wish to proceed? The config %q will be overwritten and this action cannot be reverted.', name),
				ConfirmText = 'Overwrite',
				CancelText = 'Cancel',
				OnConfirm = function()
					local success, err = self:Save(name)
					if not success then return lib:Notify('failed to overwrite config: ' .. err) end
					lib:Notify(string.format('overwrote config %q', name))
				end,
			})
		end)

		deleteBtn = overwriteBtn:AddButton('delete config', function()
			local name = Options.SaveManager_ConfigList.Value
			if not name then return lib:Notify('no config selected') end

			lib:ShowWarning({
				Title = 'Delete config',
				Text = string.format('Do you wish to proceed? The config %q will be deleted and this action cannot be reverted.', name),
				ConfirmText = 'Delete',
				CancelText = 'Cancel',
				OnConfirm = function()
					local path = self.Folder .. '/settings/' .. name .. '.json'
					if isfile(path) then
						delfile(path)
						lib:Notify(string.format('deleted config %q', name))
					else
						lib:Notify('config file not found')
					end
					Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
					Options.SaveManager_ConfigList:SetValue(nil)
				end,
			})
		end)

		-- The SubButton (deleteBtn) sizes itself from overwriteBtn.Outer.AbsoluteSize,
		task.defer(function()
			if not self.Library or self.Library.Unloaded then
				return
			end
			if deleteBtn and deleteBtn.Outer and overwriteBtn and overwriteBtn.Outer then
				local w = overwriteBtn.Outer.AbsoluteSize.X
				local h = overwriteBtn.Outer.AbsoluteSize.Y
				if w > 0 then
					deleteBtn.Outer.Size = UDim2.fromOffset(w - 2, h)
				end
			end
		end)

		-- refresh list
		section:AddButton('refresh list', function()
			Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
			Options.SaveManager_ConfigList:SetValue(nil)
		end)

		-- set autoload | remove autoload
		section:AddButton('set autoload', function()
			local name = Options.SaveManager_ConfigList.Value
			if not name then return end
			writefile(self.Folder .. '/settings/autoload.txt', name)
			SaveManager.AutoloadLabel:SetText('current autoload config: ' .. name)
			lib:Notify(string.format('set %q to auto load', name))
		end):AddButton('remove autoload', function()
			if isfile(self.Folder .. '/settings/autoload.txt') then
				delfile(self.Folder .. '/settings/autoload.txt')
			end
			SaveManager.AutoloadLabel:SetText('current autoload config: none')
			lib:Notify('removed autoload')
		end)

		SaveManager.AutoloadLabel = section:AddLabel('current autoload config: none', true)

		if isfile(self.Folder .. '/settings/autoload.txt') then
			local name = readfile(self.Folder .. '/settings/autoload.txt')
			SaveManager.AutoloadLabel:SetText('current autoload config: ' .. name)
		end

		SaveManager:SetIgnoreIndexes({ 'SaveManager_ConfigList', 'SaveManager_ConfigName' })
	end

	SaveManager:BuildFolderTree()
end
getgenv().SaveManager = SaveManager;
return SaveManager
