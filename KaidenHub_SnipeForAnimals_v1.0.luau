--[[
    Kaiden Hub - Snipe For Animals
    Auto shoot, auto train, upgrades, pets, rewards, codes and events on the Kaiden WindUI shell.
    Self-tuning Auto Shoot, Auto Redeem Codes, labelled event helpers, extra themes and tools.
--]]
task.defer(function()
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "Kaiden Hub",
			Text = "Script is loading. This may take a few seconds...",
			Duration = 5,
		})
	end)
end)

local genv
genv = getgenv and getgenv() or _G

KaidenCopyToClipboard = function(arg)
	local str = tostring(arg or "")
	local v

	if typeof(setclipboard) == "function" then
		v = setclipboard
	elseif typeof(setrbxclipboard) == "function" then
		v = setrbxclipboard
	else
		v = nil
	end

	if v then
		return (pcall(v, str))
	end
	return false
end

local kaidenRuntime, WindUI, Window
local Tabs, UI_BUILD_DELAY = nil, 0.08

do
	genv.__KaidenSFARuntime = genv.__KaidenSFARuntime or { running = false, windui = nil, window = nil, alive = false }
	kaidenRuntime = genv.__KaidenSFARuntime

	if kaidenRuntime.running and kaidenRuntime.alive then
		local windui = kaidenRuntime.windui

		if windui and type(windui.Notify) == "function" then
			pcall(function()
				windui:Notify({ Title = "Fail", Content = "Script already running!", Icon = "ban", Duration = 2.5 })
			end)
		end

		return
	end

	kaidenRuntime.running = true
	kaidenRuntime.alive = true

	-- Executor capability report (shown in the UNC / sUNC tab)
	local function fn17()
		local str2 = "Unknown executor"

		pcall(function()
			if type(identifyexecutor) == "function" then
				local v10, v11 = identifyexecutor()
				str2 = tostring(v10 or str2)

				if v11 and tostring(v11) ~= "" then
					str2 = str2 .. " " .. tostring(v11)
				end
			end
		end)

		local hasRequest = type(request) == "function" or type(http_request) == "function" or type(syn) == "table" and type(syn.request) == "function"
		local hasFiles = type(readfile) == "function" and type(writefile) == "function" and type(makefolder) == "function" and type(isfile) == "function" and type(isfolder) == "function" and type(delfile) == "function"

		local tbl3 = {
			{ name = "HTTP requests", ok = hasRequest, features = { "Discord live information", "Compatibility report sending" } },
			{ name = "File storage", ok = hasFiles, features = { "Save / load / delete configs", "Auto Load Config", "UI size saving" } },
			{ name = "Clipboard", ok = type(setclipboard) == "function", features = { "Copy Discord invite and report" } },
			{ name = "Dynamic code loading", ok = type(loadstring) == "function", features = { "WindUI loading" } },
			{ name = "Executor identification", ok = str2 ~= "Unknown executor", features = { "Executor name detection" } },
		}

		local tbl13 = {}
		local tbl14 = {}
		local tbl15 = {}
		local n2 = 0

		for _, v11 in ipairs(tbl3) do
			if v11.ok then
				n2 = n2 + 1
			else
				table.insert(tbl14, v11.name)

				for _, feature in ipairs(v11.features) do
					if not tbl15[feature] then
						tbl15[feature] = true
						table.insert(tbl13, feature)
					end
				end
			end
		end

		return {
			executor = str2,
			score = math.floor(n2 / #tbl3 * 100 + 0.5),
			checks = tbl3,
			missing = tbl14,
			unsupported = tbl13,
		}
	end

	local v10 = fn17()

	local function fn18()
		pcall(function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")

			if not ReplicatedStorage:FindFirstChild("GetIcons") then
				local remoteFunction = Instance.new("RemoteFunction")
				remoteFunction.Name = "GetIcons"

				remoteFunction.OnClientInvoke = function()
					return { Icons = {} }
				end

				remoteFunction.Parent = ReplicatedStorage
			end
		end)

		local request_2

		if typeof(http_request) == "function" then
			request_2 = http_request
		elseif typeof(request) == "function" then
			request_2 = request
		elseif typeof(syn) == "table" and typeof(syn.request) == "function" then
			request_2 = syn.request
		else
			request_2 = nil
		end

		local urls = {
			"https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
			"https://fastly.jsdelivr.net/gh/Footagesus/WindUI@main/dist/main.lua",
			"https://cdn.jsdelivr.net/gh/Footagesus/WindUI@main/dist/main.lua",
			"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
		}

		local cachePath = "Kaiden/WindUI_cache.lua"
		local function tryReadCache()
			if typeof(isfile) == "function" and typeof(readfile) == "function" then
				local ok, content = pcall(readfile, cachePath)
				if ok and typeof(content) == "string" and #content > 400 then
					return content
				end
				local ok2, content2 = pcall(readfile, "WindUI.lua")
				if ok2 and typeof(content2) == "string" and #content2 > 400 then
					return content2
				end
			end
			return nil
		end

		local function tryWriteCache(src)
			if typeof(writefile) == "function" and typeof(src) == "string" and #src > 400 then
				pcall(function()
					if typeof(isfolder) == "function" and typeof(makefolder) == "function" and not isfolder("Kaiden") then
						makefolder("Kaiden")
					end
					writefile(cachePath, src)
				end)
			end
		end

		local function compileSource(src)
			if typeof(src) ~= "string" or #src < 400 then
				return nil
			end
			local str2 = src:gsub("WaitForChild%(\"GetIcons\",%s*%d+%)", "FindFirstChild(\"GetIcons\")"):gsub("local d=b%(game:GetService\"ReplicatedStorage\":WaitForChild%(\"GetIcons\",99999%):InvokeServer%(%)%)", "local d={Icons={}}")
			str2 = str2:gsub("d=ak%.AddSignal%(ar%.UIElements%.ContainerFrame%.ChildAdded,%s*function%(%)%s*b%.Visible=false%s*d:Disconnect%(%)%s*end%)", "d=ak.AddSignal(ar.UIElements.ContainerFrame.ChildAdded,function(c) if c~=b and c.ClassName~='UIListLayout' and c.ClassName~='UIPadding' then b.Visible=false b.Size=UDim2.new(1,0,0,0) if d then d:Disconnect() end end end)\nif #ar.Elements>0 or #ar.UIElements.ContainerFrame:GetChildren()>3 then b.Visible=false b.Size=UDim2.new(1,0,0,0) end")
			local chunk, err = loadstring(str2)
			if chunk then
				return chunk
			end
			return nil
		end

		local chunk = nil

		for _, url in ipairs(urls) do
			for attempt = 1, 2 do
				local body = nil
				if request_2 then
					local ok, res = pcall(request_2, {
						Url = url,
						Method = "GET",
						Headers = { ["User-Agent"] = "Mozilla/5.0 (Windows NT 10.0; Win64; x64)" },
					})
					if ok and typeof(res) == "table" and (res.Body or res.body) then
						local b = res.Body or res.body
						if typeof(b) == "string" and #b > 400 then
							body = b
						end
					end
				end

				if not body then
					local ok, res = pcall(function()
						return game:HttpGet(url)
					end)
					if ok and typeof(res) == "string" and #res > 400 then
						body = res
					end
				end

				if body then
					chunk = compileSource(body)
					if chunk then
						tryWriteCache(body)
						break
					end
				end

				if attempt < 2 then
					task.wait(0.15)
				end
			end
			if chunk then
				break
			end
		end

		if not chunk then
			local cached = tryReadCache()
			if cached then
				chunk = compileSource(cached)
			end
		end

		if not chunk then
			error("WindUI source could not be downloaded")
		end

		return chunk()
	end

	WindUI = fn18()
	kaidenRuntime.windui = WindUI

	WindUI:AddTheme({
		Name = "Kaiden",
		Accent = "#0A84FF",
		Dialog = "#0B1424",
		Outline = "#1E90FF",
		Text = "#EAF4FF",
		Placeholder = "#6F8FB5",
		Background = "#070D18",
		Button = "#12305A",
		Icon = "#4FB0FF",
	})

	WindUI:AddTheme({
		Name = "Lunar Abyss",
		Accent = WindUI:Gradient({
			["0"] = { Color = Color3.fromHex("#0D0D1A"), Transparency = 0 },
			["50"] = { Color = Color3.fromHex("#1A1A33"), Transparency = 0 },
			["100"] = { Color = Color3.fromHex("#2E2E5C"), Transparency = 0 },
		}, { Rotation = 90 }),
		Dialog = WindUI:Gradient({
			["0"] = { Color = Color3.fromHex("#101026"), Transparency = 0 },
			["50"] = { Color = Color3.fromHex("#1A1A3D"), Transparency = 0 },
			["100"] = { Color = Color3.fromHex("#333366"), Transparency = 0 },
		}, { Rotation = 90 }),
		Outline = WindUI:Gradient({
			["0"] = { Color = Color3.fromHex("#2E2E5C"), Transparency = 0 },
			["50"] = { Color = Color3.fromHex("#404080"), Transparency = 0 },
			["100"] = { Color = Color3.fromHex("#5050A0"), Transparency = 0 },
		}, { Rotation = 90 }),
		Text = WindUI:Gradient({
			["0"] = { Color = Color3.fromHex("#A0A0FF"), Transparency = 0 },
			["50"] = { Color = Color3.fromHex("#C0C0FF"), Transparency = 0 },
			["100"] = { Color = Color3.fromHex("#E0E0FF"), Transparency = 0 },
		}, { Rotation = 90 }),
		Placeholder = WindUI:Gradient({
			["0"] = { Color = Color3.fromHex("#6060A0"), Transparency = 0 },
			["50"] = { Color = Color3.fromHex("#8080C0"), Transparency = 0 },
			["100"] = { Color = Color3.fromHex("#A0A0E0"), Transparency = 0 },
		}, { Rotation = 90 }),
		Background = WindUI:Gradient({
			["0"] = { Color = Color3.fromHex("#0A0A1A"), Transparency = 0 },
			["50"] = { Color = Color3.fromHex("#1A1A33"), Transparency = 0 },
			["100"] = { Color = Color3.fromHex("#2E2E5C"), Transparency = 0 },
		}, { Rotation = 90 }),
		Button = WindUI:Gradient({
			["0"] = { Color = Color3.fromHex("#404080"), Transparency = 0 },
			["50"] = { Color = Color3.fromHex("#5050A0"), Transparency = 0 },
			["100"] = { Color = Color3.fromHex("#6060C0"), Transparency = 0 },
		}, { Rotation = 90 }),
		Icon = WindUI:Gradient({
			["0"] = { Color = Color3.fromHex("#6060C0"), Transparency = 0 },
			["50"] = { Color = Color3.fromHex("#8080E0"), Transparency = 0 },
			["100"] = { Color = Color3.fromHex("#A0A0FF"), Transparency = 0 },
		}, { Rotation = 90 }),
	})

	-- Extra multi-colour gradient themes (rainbow style, different palettes)
	do
		local function gradient(colors, rotation)
			local n = #colors
			local keys = {}

			for i, color in ipairs(colors) do
				local key = tostring(n == 1 and 0 or math.floor((i - 1) / (n - 1) * 100 + 0.5))
				keys[key] = { Color = color, Transparency = 0 }
			end

			return WindUI:Gradient(keys, { Rotation = rotation })
		end

		local function colorsFrom(hexes, darken)
			local out = {}

			for i, hex in ipairs(hexes) do
				local color = Color3.fromHex(hex)

				if darken and darken > 0 then
					color = color:Lerp(Color3.new(0, 0, 0), darken)
				end

				out[i] = color
			end

			return out
		end

		local palettes = {
			{ "Sunset Blaze", { "#FF512F", "#F09819", "#FFD200", "#FF5E62" } },
			{ "Ocean Waves", { "#00C6FF", "#0072FF", "#00F5A0", "#00D4FF" } },
			{ "Cotton Candy", { "#FF9A9E", "#FBC2EB", "#A18CD1", "#84FAB0" } },
			{ "Toxic Neon", { "#39FF14", "#CCFF00", "#00FFC6", "#00FF85" } },
			{ "Crimson Fire", { "#FF1E1E", "#FF4500", "#FF8C00", "#D10000" } },
			{ "Aurora", { "#00FFA3", "#03E1FF", "#DC1FFF", "#00FFA3" } },
			{ "Galaxy", { "#7F00FF", "#E100FF", "#00C9FF", "#FF00A8" } },
			{ "Golden Hour", { "#F7971E", "#FFD200", "#FFF176", "#FF8008" } },
			{ "Cherry Blossom", { "#FF758C", "#FF7EB3", "#FFB6D5", "#FF4D8D" } },
			{ "Emerald Forest", { "#11998E", "#38EF7D", "#A8E063", "#56AB2F" } },
			{ "Arctic Ice", { "#74EBD5", "#9FACE6", "#CFDEF3", "#4FC3F7" } },
			{ "Cyber Pink", { "#FF00CC", "#7A5CFF", "#00F0FF", "#FF0080" } },
			{ "Lava Lamp", { "#FF0844", "#FFB199", "#FF6A00", "#EE0979" } },
			{ "Mint Rush", { "#00F260", "#0575E6", "#21D4FD", "#B721FF" } },
		}

		for _, entry in ipairs(palettes) do
			local name, hexes = entry[1], entry[2]

			pcall(function()
				WindUI:AddTheme({
					Name = name,
					Accent = gradient(colorsFrom(hexes, 0), 0),
					Outline = gradient(colorsFrom(hexes, 0), 0),
					Icon = gradient(colorsFrom(hexes, 0), 0),
					Button = gradient(colorsFrom(hexes, 0.45), 0),
					Dialog = gradient(colorsFrom(hexes, 0.85), 90),
					Background = gradient(colorsFrom(hexes, 0.9), 90),
					Text = Color3.fromHex("#F5F7FF"),
					Placeholder = Color3.fromHex("#9AA3B8"),
				})
			end)
		end
	end

	local function fn19(arg, arg2, arg3)
		local n2 = #arg
		if n2 <= 1 then
			return string.format("<font color=\"rgb(%d,%d,%d)\">%s</font>", math.floor(arg2.R * 255), math.floor(arg2.G * 255), math.floor(arg2.B * 255), arg)
		end
		local n3 = n2 - 1
		local str2 = ""

		for i = 1, n2 do
			local n4 = (i - 1) / n3
			str2 ..= string.format("<font color=\"rgb(%d,%d,%d)\">%s</font>", math.floor(arg2.R * 255 + (arg3.R * 255 - arg2.R * 255) * n4), math.floor(arg2.G * 255 + (arg3.G * 255 - arg2.G * 255) * n4), math.floor(arg2.B * 255 + (arg3.B * 255 - arg2.B * 255) * n4), arg:sub(i, i))
		end

		return str2
	end

	do
		local popupDone = false
		local popup = nil

		local function acceptInvite()
			local copied = false
			pcall(function()
				copied = KaidenCopyToClipboard("https://discord.gg/yb6vhVpKc2")
			end)
			if copied then
				WindUI:Notify({
					Title = "Success",
					Content = "Discord invite link copied to your clipboard paste it on your browser",
					Duration = 2.5,
				})
			else
				WindUI:Notify({ Title = "Discord", Content = "https://discord.gg/yb6vhVpKc2", Duration = 6 })
			end
		end

		popup = WindUI:Popup({
			Title = "Before we start",
			Icon = "circle-alert",
			Content = "Would you like to join our Discord server? I believe you'll have a lot of fun!",
			Buttons = {
				{
					Title = "Sure",
					Icon = "arrow-right",
					Variant = "Primary",
					Callback = function()
						if popupDone then
							return
						end
						popupDone = true
						acceptInvite()
					end,
				},
				{
					Title = "Fuck no",
					Icon = "x",
					Variant = "Secondary",
					Callback = function()
						popupDone = true
					end,
				},
			},
		})

		-- nobody clicked within 10 seconds: press "Sure" for them (no countdown is shown)
		task.delay(10, function()
			if popupDone then
				return
			end
			popupDone = true
			pcall(acceptInvite)
			if popup then
				pcall(function()
					popup:Close()
				end)
				pcall(function()
					popup:Destroy()
				end)
			end
		end)
	end

	local color = Color3.fromRGB
	local color2 = Color3.fromHex

	local kaidenWin = {}
	do
		local uis = game:GetService("UserInputService")
		local camera = workspace.CurrentCamera
		local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
		local mobile = uis.TouchEnabled and not uis.KeyboardEnabled
		kaidenWin.uis = uis
		kaidenWin.w = mobile and math.clamp(math.floor(viewport.X * 0.62), 480, 620) or 620
		kaidenWin.h = mobile and math.clamp(math.floor(viewport.Y * 0.74), 300, 440) or 440
	end

	Window = WindUI:CreateWindow({
		Title = fn19("Kaiden Hub - Snipe For Animals", Color3.fromRGB(0, 140, 255), color(140, 225, 255)),
		Author = "discord.gg/yb6vhVpKc2",
		Theme = "Kaiden",
		Size = UDim2.fromOffset(kaidenWin.w, kaidenWin.h),
		MinSize = Vector2.new(460, 300),
		MaxSize = Vector2.new(1000, 700),
		Resizable = true,
		AutoScale = true,
		Folder = "Kaiden_SFA",
		SideBarWidth = 190,
		Enabled = true,
		Draggable = true,
		OnlyMobile = false,
		ScrollBarEnabled = true,
		Icon = "crosshair",
		BackgroundImageTransparency = 0.6,
		User = { Enabled = true, Anonymous = false },
		OpenButton = {
			Title = "Open Menu",
			CornerRadius = UDim.new(1, 0),
			StrokeThickness = 2,
			Enabled = true,
			Draggable = true,
			OnlyMobile = false,
			Color = ColorSequence.new(Color3.fromHex("#0A84FF"), Color3.fromHex("#00D4FF")),
		},
	})

	kaidenRuntime.window = Window

	Window:Tag({ Title = "v1.0", Icon = "rocket", Color = Color3.fromRGB(0, 140, 255) })


	do
		local HttpService = game:GetService("HttpService")
		local TweenService = game:GetService("TweenService")
		local sizeFile = "Kaiden_SFA/window_size.json"
		local minW, minH, maxW, maxH = 460, 300, 1000, 700
		local state = { open = true, saved = nil, scale = nil, changedAt = 0, ready = false }

		local function offsets(v)
			if typeof(v) == "UDim2" then
				return v.X.Offset, v.Y.Offset
			elseif typeof(v) == "Vector2" then
				return v.X, v.Y
			end
			return nil, nil
		end

		local function currentSize()
			local ok, w, h = pcall(function()
				local main = Window.UIElements and Window.UIElements.Main
				if main then
					return offsets(main.Size)
				end
				return nil, nil
			end)
			if ok and w and h then
				return w, h
			end
			local ok2, w2, h2 = pcall(function()
				return offsets(WindUI:GetWindowSize())
			end)
			if ok2 and w2 and h2 then
				return w2, h2
			end
			return nil, nil
		end

		local function persist()
			pcall(function()
				if type(writefile) ~= "function" then
					return
				end
				if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder("Kaiden_SFA") then
					makefolder("Kaiden_SFA")
				end
				writefile(sizeFile, HttpService:JSONEncode({
					w = state.saved and state.saved.X or nil,
					h = state.saved and state.saved.Y or nil,
					scale = state.scale,
				}))
			end)
		end

		local function applySize(w, h)
			w = math.clamp(w, minW, maxW)
			h = math.clamp(h, minH, maxH)
			pcall(function()
				Window:SetSize(UDim2.fromOffset(w, h))
			end)
		end

		pcall(function()
			if type(isfile) == "function" and type(readfile) == "function" and isfile(sizeFile) then
				local data = HttpService:JSONDecode(readfile(sizeFile))
				if type(data) == "table" then
					if tonumber(data.w) and tonumber(data.h) then
						state.saved = Vector2.new(math.clamp(data.w, minW, maxW), math.clamp(data.h, minH, maxH))
					end
					if tonumber(data.scale) then
						state.scale = math.clamp(data.scale, 0.6, 1.4)
					end
				end
			end
		end)

		if state.saved then
			applySize(state.saved.X, state.saved.Y)
		end
		-- UI scale slider was removed; any saved scale is ignored
		state.scale = nil

		-- remember the size the player chose (taken when they let go of the resize handle)
		kaidenWin.uis.InputEnded:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			task.delay(0.25, function()
				if not state.open or os.clock() - state.changedAt < 1.2 then
					return
				end
				local w, h = currentSize()
				if not w or not h or w < minW - 2 or h < minH - 2 or w > maxW + 2 or h > maxH + 2 then
					return
				end
				if state.saved and math.abs(state.saved.X - w) < 2 and math.abs(state.saved.Y - h) < 2 then
					return
				end
				state.saved = Vector2.new(w, h)
				persist()
			end)
		end)

		-- put the remembered size back every time the menu is reopened
		pcall(function()
			Window:OnClose(function()
				state.open = false
				state.changedAt = os.clock()
			end)
			Window:OnOpen(function()
				state.open = true
				state.changedAt = os.clock()
				if not state.saved then
					return
				end
				task.defer(applySize, state.saved.X, state.saved.Y)
				task.delay(0.4, function()
					if state.open and state.saved then
						applySize(state.saved.X, state.saved.Y)
					end
				end)
			end)
		end)

		kaidenRuntime.uiSize = {
			state = state,
			minW = minW,
			minH = minH,
			maxW = maxW,
			maxH = maxH,
			defaultW = kaidenWin.w,
			defaultH = kaidenWin.h,
			apply = applySize,
			persist = persist,
		}
	end

	local function fn20()
		local v13 = Window:Section({
			Title = "Info",
			Opened = true,
			Icon = "info",
			Box = true,
			BoxBorder = true,
			IconColor = Color3.fromRGB(120, 190, 255),
		})
		task.wait(UI_BUILD_DELAY)

		local discordTab = v13:Tab({ Title = "Discord", Icon = "messages-square" })
		task.wait(UI_BUILD_DELAY)
		local compatTab = v13:Tab({ Title = "UNC / sUNC", Icon = "badge-check" })
		task.wait(UI_BUILD_DELAY)
		local mainTab = Window:Tab({ Title = "Main", Icon = "house" })
		task.wait(UI_BUILD_DELAY)
		local farmTab = Window:Tab({ Title = "Farm", Icon = "crosshair" })
		task.wait(UI_BUILD_DELAY)
		local upgradesTab = Window:Tab({ Title = "Upgrades", Icon = "trending-up" })
		task.wait(UI_BUILD_DELAY)
		local petsTab = Window:Tab({ Title = "Pets", Icon = "paw-print" })
		task.wait(UI_BUILD_DELAY)
		local rewardsTab = Window:Tab({ Title = "Rewards", Icon = "gift" })
		task.wait(UI_BUILD_DELAY)
		local eventsTab = Window:Tab({ Title = "Events", Icon = "snowflake" })
		task.wait(UI_BUILD_DELAY)
		local keybindTab = Window:Tab({ Title = "Keybinds", Icon = "keyboard" })
		task.wait(UI_BUILD_DELAY)
		local settingsTab = Window:Tab({ Title = "Settings", Icon = "settings" })
		task.wait(UI_BUILD_DELAY)
		local creditsTab = Window:Tab({ Title = "Credits", Icon = "info" })
		task.wait(UI_BUILD_DELAY)
		task.wait(UI_BUILD_DELAY)

		local tbl3 = {
			Discord = discordTab,
			Compatibility = compatTab,
			Main = mainTab,
			Farm = farmTab,
			Upgrades = upgradesTab,
			Pets = petsTab,
			Rewards = rewardsTab,
			Events = eventsTab,
			Keybinds = keybindTab,
			Settings = settingsTab,
			Credits = creditsTab,
		}

		local function fixEmptyTab(tab)
			if not tab or typeof(tab) ~= "table" or typeof(tab.UIElements) ~= "table" then
				return
			end
			local container = tab.UIElements.ContainerFrame
			if not container or typeof(container) ~= "Instance" or not container:IsA("ScrollingFrame") then
				return
			end

			local function checkAndHide()
				local hasElements = (tab.Elements and #tab.Elements > 0)
				for _, child in ipairs(container:GetChildren()) do
					if child:IsA("GuiObject") and child.ClassName ~= "UIListLayout" and child.ClassName ~= "UIPadding" then
						local tl = child:FindFirstChildWhichIsA("TextLabel", true)
						local isPlaceholder = tl and string.find(string.lower(tl.Text), "empty")
						if not isPlaceholder then
							hasElements = true
							break
						end
					end
				end

				if hasElements then
					for _, child in ipairs(container:GetChildren()) do
						if child:IsA("Frame") then
							local tl = child:FindFirstChildWhichIsA("TextLabel", true)
							if tl and string.find(string.lower(tl.Text), "empty") then
								child.Visible = false
								child.Size = UDim2.new(1, 0, 0, 0)
							end
						end
					end
				end
			end

			checkAndHide()
			container.ChildAdded:Connect(function()
				task.defer(checkAndHide)
			end)
		end

		for _, tab in pairs(tbl3) do
			fixEmptyTab(tab)
		end

		task.defer(function()
			local mainBar = Window and typeof(Window.UIElements) == "table" and Window.UIElements.MainBar
			if mainBar and typeof(mainBar) == "Instance" then
				mainBar.DescendantAdded:Connect(function(descendant)
					if descendant:IsA("TextLabel") and string.find(string.lower(descendant.Text), "empty") then
						local parentFrame = descendant.Parent
						if parentFrame and parentFrame:IsA("Frame") and parentFrame.Parent and parentFrame.Parent:IsA("ScrollingFrame") then
							local scroller = parentFrame.Parent
							local hasContent = false
							for _, c in ipairs(scroller:GetChildren()) do
								if c ~= parentFrame and c:IsA("GuiObject") and c.ClassName ~= "UIListLayout" and c.ClassName ~= "UIPadding" then
									hasContent = true
									break
								end
							end
							if hasContent then
								parentFrame.Visible = false
								parentFrame.Size = UDim2.new(1, 0, 0, 0)
							end
						end
					end
				end)
			end
		end)

		return tbl3
	end

	Tabs = fn20()
	game:GetService("RunService").Heartbeat:Wait()

	local HttpService2 = game:GetService("HttpService")
	local str2 = "yb6vhVpKc2"
	local str3 = "https://discord.gg/" .. str2
	local str4 = "https://discord.com/api/v10/invites/" .. str2 .. "?with_counts=true&with_expiration=true"

	local v11 = Tabs.Discord:Paragraph({
		Title = "Kaiden Hub Community",
		Desc = "Loading Discord information...",
		Image = "messages-square",
		ImageSize = 42,
	})

	local function fn22(arg)
		return KaidenCopyToClipboard(arg)
	end

	local function fn23()
		local ok, result = pcall(function()
			return HttpService2:JSONDecode(game:HttpGet(str4))
		end)

		if ok and type(result) == "table" and type(result.guild) == "table" then
			return result
		end
		return nil
	end

	local function fn24(arg, arg2)
		if arg then
			local guild = arg.guild
			local flag6 = type(guild.icon) == "string"

			if flag6 then
				local str5 = "/" .. guild.icon .. ".png?size=1024"
				flag6 = "https://cdn.discordapp.com/icons/" .. tostring(guild.id) .. str5
			end

			local str5 = flag6 or "messages-square"

			pcall(function()
				v11:SetTitle(tostring(guild.name or "Kaiden Hub Community"))
				v11:SetDesc("<font color=\"#22C55E\"><b>LIVE</b></font>  Kaiden Hub community server" .. "\nMembers: " .. tostring(arg.approximate_member_count or "?") .. "  |  Online: " .. tostring(arg.approximate_presence_count or "?") .. "\n<font color=\"#94A3B8\">discord.gg/" .. str2 .. "</font>")
				v11:SetImage(str5, 42)
			end)

			if arg2 then
				WindUI:Notify({
					Title = "Discord",
					Content = "Community information updated",
					Icon = "refresh-cw",
					Duration = 2,
				})
			end

			return true
		end

		pcall(function()
			v11:SetTitle("Kaiden Hub Community")
			v11:SetDesc("Live Discord information is unavailable.\n" .. str3)
			v11:SetImage("wifi-off", 34)
		end)

		if arg2 then
			WindUI:Notify({
				Title = "Discord",
				Content = "Could not refresh Discord information",
				Icon = "triangle-alert",
				Duration = 2,
			})
		end

		return false
	end

	local function fn25(arg)
		task.spawn(function()
			fn24(fn23(), arg)
		end)
	end

	Tabs.Discord:Button({
		Title = "Copy Discord Invite",
		Icon = "copy",
		Callback = function()
			if fn22(str3) then
				WindUI:Notify({ Title = "Discord", Content = "Invite copied to clipboard", Icon = "check", Duration = 2 })
			else
				WindUI:Notify({ Title = "Discord", Content = str3, Icon = "link", Duration = 4 })
			end
		end,
	})

	task.wait(UI_BUILD_DELAY)

	Tabs.Discord:Button({
		Title = "Refresh Discord Info",
		Icon = "refresh-cw",
		Callback = function()
			fn25(true)
		end,
	})

	local str5 = tostring(genv.KAIDEN_COMPATIBILITY_REPORT_ENDPOINT or "")
	local tbl3 = {}

	for _, check in ipairs(v10.checks) do
		table.insert(tbl3, (check.ok and "[PASS] " or "[FAIL] ") .. check.name)
	end

	Tabs.Compatibility:Paragraph({
		Title = "Executor: " .. v10.executor,
		Desc = "Compatibility: " .. tostring(v10.score) .. "%\n" .. table.concat(tbl3, "\n"),
		Image = v10.score == 100 and "badge-check" or "triangle-alert",
		ImageSize = 38,
	})

	task.wait(UI_BUILD_DELAY)

	Tabs.Compatibility:Paragraph({
		Title = "Feature Support",
		Desc = #v10.unsupported == 0 and "No unsupported script features were detected." or "These features may not work:\n- " .. table.concat(v10.unsupported, "\n- "),
		Image = #v10.unsupported == 0 and "circle-check" or "list-x",
		ImageSize = 34,
	})

	local function kaidenSendCompatibilityReport(arg, arg2)
		if v10.score >= 100 and not arg2 then
			return true
		end
		local request_2 = type(request) == "function" and request or type(http_request) == "function" and http_request or type(syn) == "table" and type(syn.request) == "function" and syn.request
		if type(request_2) ~= "function" or str5 == "" then
			return false
		end
		local tbl4 = {}
		local embeds = {}

		local tbl5 = {
			title = arg2 and "Anonymous Compatibility Test" or "Anonymous Compatibility Report",
			description = arg2 and "This report was manually triggered by the script owner." or "An executor compatibility problem was detected during startup.",
			color = 16753920,
		}

		local fields = {}
		local tbl6 = { name = "Executor", value = "`" .. v10.executor .. "`", inline = true }
		local tbl7 = { name = "Compatibility", value = "`" .. tostring(v10.score) .. "%`", inline = true }

		local tbl8 = {
			name = "Missing APIs",
			value = #v10.missing > 0 and table.concat(v10.missing, "\n") or "None",
			inline = false,
		}

		local tbl9 = {
			name = "Affected features",
			value = #v10.unsupported > 0 and table.concat(v10.unsupported, "\n") or "None",
			inline = false,
		}

		fields[1] = tbl6
		fields[2] = tbl7
		fields[3] = tbl8
		fields[4] = tbl9
		tbl5.fields = fields
		embeds[1] = tbl5
		tbl4.embeds = embeds

		local ok, result = pcall(request_2, {
			Url = str5,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService2:JSONEncode(tbl4),
		})

		local flag6 = ok and type(result) == "table"

		if flag6 then
			flag6 = tonumber(result.StatusCode or result.Status or result.status_code)
		end

		flag6 = flag6 or nil
		ok = ok and (flag6 == nil or flag6 >= 200 and flag6 < 300)

		if arg then
			WindUI:Notify({
				Title = "Compatibility",
				Content = ok and "Anonymous compatibility report sent" or "Compatibility report could not be sent",
				Icon = ok and "check" or "x",
				Duration = 3,
			})
		end

		return ok
	end

	genv.__KaidenSendCompatibilityReport = kaidenSendCompatibilityReport

	task.defer(function()
		WindUI:Notify({
			Title = "Compatibility Test",
			Content = tostring(v10.score) .. "% compatible (open the UNC / sUNC tab for more information)",
			Icon = v10.score == 100 and "badge-check" or "triangle-alert",
			Duration = 5,
		})

		if v10.score < 100 then
			task.spawn(kaidenSendCompatibilityReport, false)
		end

		task.spawn(function()
			local v12 = nil

			for i = 1, 8 do
				v12 = fn23()
				if not v12 then
					task.wait(1.5)
					continue
				end
				break
			end

			fn24(v12, false)
		end)
	end)

end

pcall(function()
	Tabs.Main:Select()
end)

local HttpService = game:GetService("HttpService")
local ApplyAutoLoadConfig = nil


--======================================================================
-- Snipe For Animals: auto shoot, auto train, upgrades, pets, rewards and
-- events (Kaiden WindUI shell)
--======================================================================
do
	local Players = game:GetService("Players")
	local Workspace = game:GetService("Workspace")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local CollectionService = game:GetService("CollectionService")
	local VirtualUser = game:GetService("VirtualUser")
	local UserInputService = game:GetService("UserInputService")
	local HttpService = game:GetService("HttpService")

	local LocalPlayer = Players.LocalPlayer

	local GREEN, BLUE, AMBER, SLATE, RED = "#22C55E", "#60A5FA", "#F59E0B", "#94A3B8", "#EF4444"
	local VERSION = "v1.0"

	---------------------------------------------------------------- helpers
	local function alive()
		return kaidenRuntime.alive
	end

	local conns = {}
	local KB = {}
	local SFA = nil

	local function hold(connection)
		conns[#conns + 1] = connection
		return connection
	end

	local function notify(title, content, icon, duration)
		pcall(function()
			WindUI:Notify({ Title = title, Content = content, Icon = icon or "info", Duration = duration or 3 })
		end)
	end

	local function row(label, value)
		return string.format('<font color="%s">%s</font>  <b>%s</b>', SLATE, label, tostring(value))
	end

	local function tag(label, color)
		return string.format('<font color="%s"><b>%s</b></font>', color, label)
	end

	local function guiParent()
		local ok, parent = pcall(function()
			return (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
		end)

		return ok and parent or nil
	end

	local function loop(interval, fn, name)
		task.spawn(function()
			while alive() do
				local ok, err = pcall(fn)

				if not ok then
					warn("[Kaiden SFA] " .. name .. ": " .. tostring(err))
					task.wait(1)
				end

				task.wait(interval)
			end
		end)
	end

	---------------------------------------------------------------- features, keybinds and floating buttons
	-- Every toggle / action of the hub is registered here. A feature can get a keyboard key,
	-- or the word "Button" for a small draggable on-screen button (made for phones and tablets).
	do
		local BIND_FILE = "Kaiden_SFA/keybinds.json"

		local features, featureList = {}, {}
		local prefs = { show = true, scale = 1, notify = true }
		local savedBinds = {}
		local fileLoaded = false
		local bindText = {} -- id -> "F" / "Button"
		local keyIds = {} -- KeyCode -> { ids }
		local positions = {} -- id -> { x = fraction of the screen, y = fraction }
		local floaters = {} -- id -> { button, stroke, pad }
		local floatGui = nil
		local keyNames = {}
		local drag = nil

		local ON_COLOR, OFF_COLOR = Color3.fromRGB(10, 132, 255), Color3.fromRGB(11, 20, 36)
		local ON_TEXT, OFF_TEXT = Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 185, 225)
		local ON_LINE, OFF_LINE = Color3.fromRGB(79, 176, 255), Color3.fromRGB(30, 144, 255)

		pcall(function()
			for _, item in ipairs(Enum.KeyCode:GetEnumItems()) do
				keyNames[item.Name:lower()] = item
			end

			local digits = { "Zero", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine" }

			for i, name in ipairs(digits) do
				keyNames[tostring(i - 1)] = keyNames[name:lower()]
			end

			local aliases = { ctrl = "leftcontrol", shift = "leftshift", alt = "leftalt", enter = "return", del = "delete" }

			for alias, target in pairs(aliases) do
				keyNames[alias] = keyNames[target]
			end
		end)

		local function parseBind(text)
			local low = text:lower()

			if low == "" or low == "none" or low == "off" then
				return nil
			end

			-- floating on-screen buttons were removed: only real keys are accepted now

			return keyNames[low]
		end

		local function saveBinds()
			if type(writefile) ~= "function" then
				return
			end

			pcall(function()
				if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder("Kaiden_SFA") then
					makefolder("Kaiden_SFA")
				end

				writefile(BIND_FILE, HttpService:JSONEncode({
					binds = bindText,
					pos = positions,
					show = prefs.show,
					scale = prefs.scale,
					notify = prefs.notify,
				}))
			end)
		end

		local function loadBinds()
			if type(readfile) ~= "function" or type(isfile) ~= "function" then
				return
			end

			local ok, data = pcall(function()
				if isfile(BIND_FILE) then
					return HttpService:JSONDecode(readfile(BIND_FILE))
				end
			end)

			if not ok or type(data) ~= "table" then
				return
			end

			fileLoaded = true

			if type(data.binds) == "table" then
				for id, text in pairs(data.binds) do
					if type(id) == "string" and type(text) == "string" then
						savedBinds[id] = text
					end
				end
			end

			if type(data.pos) == "table" then
				for id, p in pairs(data.pos) do
					if type(p) == "table" and tonumber(p.x) and tonumber(p.y) then
						positions[id] = { x = p.x, y = p.y }
					end
				end
			end

			if data.show == false then
				prefs.show = false
			end

			if tonumber(data.scale) then
				prefs.scale = math.clamp(data.scale, 0.7, 1.4)
			end

			if data.notify == false then
				prefs.notify = false
			end
		end

		loadBinds()

		local function viewport()
			local cam = Workspace.CurrentCamera
			return cam and cam.ViewportSize or Vector2.new(1280, 720)
		end

		local function ensureFloatGui()
			if floatGui and floatGui.Parent then
				return floatGui
			end

			local gui = Instance.new("ScreenGui")
			gui.Name = "KaidenSFA_Buttons"
			gui.ResetOnSpawn = false
			gui.IgnoreGuiInset = true
			gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			gui.DisplayOrder = 60
			gui.Enabled = prefs.show

			local parent = guiParent() or LocalPlayer:FindFirstChild("PlayerGui")

			if not parent then
				return nil
			end

			gui.Parent = parent
			floatGui = gui

			return gui
		end

		local function defaultPosition(index)
			local view = viewport()
			local rowHeight = 40 * prefs.scale
			local perColumn = math.max(1, math.floor((view.Y - 140) / rowHeight))
			local col = math.floor((index - 1) / perColumn)
			local row = (index - 1) % perColumn

			return 8 + col * 104 * prefs.scale, 96 + row * rowHeight
		end

		local function clampPosition(x, y, button)
			local view = viewport()
			local size = button.AbsoluteSize
			local w = size.X > 0 and size.X or 80
			local h = size.Y > 0 and size.Y or 30

			return math.clamp(x, 0, math.max(0, view.X - w)), math.clamp(y, 0, math.max(0, view.Y - h))
		end

		local function paintFloater(def)
			local f = floaters[def.id]

			if not f then
				return
			end

			local on = def.kind == "toggle" and def.value == true

			f.button.BackgroundColor3 = on and ON_COLOR or OFF_COLOR
			f.button.BackgroundTransparency = on and 0.05 or 0.15
			f.button.TextColor3 = on and ON_TEXT or OFF_TEXT
			f.stroke.Color = on and ON_LINE or OFF_LINE
			f.stroke.Transparency = on and 0.1 or 0.55
		end

		local function sizeFloater(f)
			f.button.Size = UDim2.fromOffset(0, math.floor(30 * prefs.scale))
			f.button.TextSize = math.floor(12 * prefs.scale + 0.5)
			f.pad.PaddingLeft = UDim.new(0, math.floor(11 * prefs.scale))
			f.pad.PaddingRight = UDim.new(0, math.floor(11 * prefs.scale))
			f.min.MinSize = Vector2.new(math.floor(58 * prefs.scale), math.floor(30 * prefs.scale))
		end

		local function placeFloater(def, index)
			local f = floaters[def.id]

			if not f then
				return
			end

			local view = viewport()
			local saved = positions[def.id]
			local x, y

			if saved then
				x, y = saved.x * view.X, saved.y * view.Y
			else
				x, y = defaultPosition(index)
			end

			x, y = clampPosition(x, y, f.button)
			f.button.Position = UDim2.fromOffset(x, y)
		end

		local function floaterIndex(id)
			local n = 0

			for _, def in ipairs(featureList) do
				if floaters[def.id] then
					n = n + 1
				end

				if def.id == id then
					return n
				end
			end

			return n + 1
		end

		local function removeFloater(id)
			local f = floaters[id]

			if f then
				pcall(function()
					f.button:Destroy()
				end)

				floaters[id] = nil
			end

			if drag and drag.id == id then
				drag = nil
			end
		end

		local triggerFeature

		local function createFloater(def)
			if floaters[def.id] then
				return
			end

			local gui = ensureFloatGui()

			if not gui then
				return
			end

			local button = Instance.new("TextButton")
			button.Name = "KaidenSFA_Btn_" .. def.id
			button.AutoButtonColor = false
			button.AutomaticSize = Enum.AutomaticSize.X
			button.Font = Enum.Font.GothamBold
			button.Text = def.short or def.title
			button.BorderSizePixel = 0
			button.ZIndex = 2

			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 10)
			corner.Parent = button

			local line = Instance.new("UIStroke")
			line.Thickness = 1.5
			line.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			line.Parent = button

			local pad = Instance.new("UIPadding")
			pad.Parent = button

			local min = Instance.new("UISizeConstraint")
			min.Parent = button

			button.Parent = gui

			local f = { button = button, stroke = line, pad = pad, min = min }
			floaters[def.id] = f

			sizeFloater(f)
			placeFloater(def, floaterIndex(def.id))
			paintFloater(def)

			button.InputBegan:Connect(function(input)
				local t = input.UserInputType

				if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then
					return
				end

				local pos = button.Position
				drag = { id = def.id, startMouse = input.Position, startX = pos.X.Offset, startY = pos.Y.Offset, moved = false }
			end)
		end

		hold(UserInputService.InputChanged:Connect(function(input)
			if not drag then
				return
			end

			local t = input.UserInputType

			if t ~= Enum.UserInputType.MouseMovement and t ~= Enum.UserInputType.Touch then
				return
			end

			local f = floaters[drag.id]

			if not f then
				drag = nil
				return
			end

			local dx, dy = input.Position.X - drag.startMouse.X, input.Position.Y - drag.startMouse.Y

			if not drag.moved and (math.abs(dx) > 6 or math.abs(dy) > 6) then
				drag.moved = true
			end

			if drag.moved then
				local x, y = clampPosition(drag.startX + dx, drag.startY + dy, f.button)
				f.button.Position = UDim2.fromOffset(x, y)
			end
		end))

		hold(UserInputService.InputEnded:Connect(function(input)
			if not drag then
				return
			end

			local t = input.UserInputType

			if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then
				return
			end

			local current = drag
			drag = nil

			local f = floaters[current.id]

			if current.moved then
				if f then
					local view = viewport()
					local pos = f.button.Position

					positions[current.id] = { x = pos.X.Offset / view.X, y = pos.Y.Offset / view.Y }
					saveBinds()
				end
			else
				triggerFeature(features[current.id])
			end
		end))

		triggerFeature = function(def)
			if not def then
				return
			end

			if def.kind == "toggle" then
				local on = not def.value

				def.value = on

				local ok, err = pcall(def.set, on)

				if not ok then
					warn("[Kaiden SFA] " .. def.id .. ": " .. tostring(err))
				end

				if def.el then
					pcall(function()
						def.el:Set(on)
					end)
				end

				paintFloater(def)

				if prefs.notify then
					notify(def.title, on and "ON" or "OFF", on and "toggle-right" or "toggle-left", 1.2)
				end
			else
				task.spawn(function()
					local ok, err = pcall(def.run)

					if not ok then
						warn("[Kaiden SFA] " .. def.id .. ": " .. tostring(err))
					end
				end)

				local f = floaters[def.id]

				if f then
					f.button.BackgroundColor3 = ON_COLOR

					task.delay(0.25, function()
						paintFloater(def)
					end)
				end

				if prefs.notify then
					notify(def.title, "Triggered", "play", 1.2)
				end
			end
		end

		local function removeKeyId(id)
			for key, ids in pairs(keyIds) do
				for i = #ids, 1, -1 do
					if ids[i] == id then
						table.remove(ids, i)
					end
				end

				if #ids == 0 then
					keyIds[key] = nil
				end
			end
		end

		-- text: a key name (F, G, RightShift, 5 ...), or empty to clear
		local function applyBind(id, text, silent, noSave)
			local def = features[id]

			if not def then
				return
			end

			text = tostring(text or "")
			text = (text:gsub("^%s+", ""))
			text = (text:gsub("%s+$", ""))

			removeKeyId(id)
			removeFloater(id)
			bindText[id] = nil

			local parsed = parseBind(text)

			if parsed == "button" then
				bindText[id] = "Button"
				createFloater(def)
			elseif parsed then
				bindText[id] = parsed.Name
				keyIds[parsed] = keyIds[parsed] or {}
				table.insert(keyIds[parsed], id)
			elseif text ~= "" and not silent then
				notify("Keybinds", "Unknown key: " .. text, "triangle-alert", 3)
			end

			if not noSave then
				saveBinds()
			end
		end

		hold(UserInputService.InputBegan:Connect(function(input, processed)
			if processed or input.UserInputType ~= Enum.UserInputType.Keyboard then
				return
			end

			local ids = keyIds[input.KeyCode]

			if ids then
				local copy = table.clone(ids)

				for _, id in ipairs(copy) do
					triggerFeature(features[id])
				end
			end
		end))

		local function refreshFloaters()
			for _, def in ipairs(featureList) do
				local f = floaters[def.id]

				if f then
					sizeFloater(f)
					placeFloater(def, floaterIndex(def.id))
					paintFloater(def)
				end
			end
		end

		pcall(function()
			local cam = Workspace.CurrentCamera

			if cam then
				hold(cam:GetPropertyChangedSignal("ViewportSize"):Connect(refreshFloaters))
			end
		end)

		local function registerFeature(def)
			features[def.id] = def
			featureList[#featureList + 1] = def

			if savedBinds[def.id] then
				applyBind(def.id, savedBinds[def.id], true, true)
			elseif def.defaultBind and not fileLoaded then
				-- first run: this feature gets its default floating button
				applyBind(def.id, def.defaultBind, true, false)
			end
		end

		local function addToggle(tab, def)
			def.kind = "toggle"
			def.value = def.default == true

			registerFeature(def)

			def.el = tab:Toggle({
				Title = def.title,
				Desc = def.desc,
				Icon = def.icon,
				Flag = def.flag,
				Default = def.default == true,
				Callback = function(value)
					def.value = value == true
					def.set(def.value)
					paintFloater(def)
				end,
			})

			return def.el
		end

		local function addAction(tab, def)
			def.kind = "action"

			registerFeature(def)

			def.el = tab:Button({
				Title = def.title,
				Desc = def.desc,
				Icon = def.icon,
				Callback = function()
					task.spawn(def.run)
				end,
			})

			return def.el
		end

		KB.addToggle, KB.addAction = addToggle, addAction
		KB.featureList = featureList
		KB.prefs = prefs
		KB.bindText = bindText
		KB.refreshFloaters = refreshFloaters
		KB.saveBinds = saveBinds
		KB.applyBind = applyBind

		KB.setFeature = function(id, value)
			local def = features[id]

			if not def or def.kind ~= "toggle" then
				return
			end

			def.value = value == true
			pcall(def.set, def.value)

			if def.el then
				pcall(function()
					def.el:Set(def.value)
				end)
			end

			paintFloater(def)
		end

		KB.resetPositions = function()
			for key in pairs(positions) do
				positions[key] = nil
			end
		end

		KB.setShow = function(show)
			prefs.show = show

			if floatGui then
				floatGui.Enabled = show
			end
		end

		KB.destroy = function()
			if floatGui then
				pcall(function()
					floatGui:Destroy()
				end)

				floatGui = nil
			end
		end
	end

	---------------------------------------------------------------- game logic
	-- Everything the hub automates lives in this function so its locals stay separate from the UI.
	local function buildBackend()
		local Players = game:GetService("Players")
		local Workspace = game:GetService("Workspace")
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local CollectionService = game:GetService("CollectionService")

		local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

		local lastWarnTimes = {}
		local function reportError(tag, err)
		    local msg = tostring(err)
		    local key = tag .. ":" .. msg
		    local now = os.clock()
		    if lastWarnTimes[key] and (now - lastWarnTimes[key]) < 5 then
		        return
		    end
		    lastWarnTimes[key] = now
		    warn("[Kaiden SFA][" .. tag .. "] " .. msg)
		end


		local Shared = ReplicatedStorage:WaitForChild("Shared", 15)
		assert(Shared, "Shared folder not found")
		local Remotes = ReplicatedStorage:WaitForChild("Remotes", 15)
		assert(Remotes, "Remotes folder not found")
		local Client = LocalPlayer:WaitForChild("PlayerScripts", 20):WaitForChild("Client", 20)

		local AfkStation = require(Shared:WaitForChild("AfkStation", 20))
		local AnimalIndex = require(Shared:WaitForChild("AnimalIndex", 20))
		local Clock = require(Shared:WaitForChild("Clock", 20))
		local Eggs = require(Shared:WaitForChild("Eggs", 20))
		local Farm = require(Shared:WaitForChild("Farm", 20))
		local GunShop = require(Shared:WaitForChild("GunShop", 20))
		local Herd = require(Shared:WaitForChild("Herd", 20))
		local Pets = require(Shared:WaitForChild("Pets", 20))
		local Quests = require(Shared:WaitForChild("Quests", 20))
		local ScopeReach = require(Shared:WaitForChild("ScopeReach", 20))
		local WorldEvent = require(Shared:WaitForChild("WorldEvent", 20))

		local Inventory = require(Client:WaitForChild("Inventory", 20))
		local LuckySnipeSwitch = require(Client:WaitForChild("LuckySnipeSwitch", 20))
		local Scope = require(Client:WaitForChild("Scope", 20))
		local ShotCutscene = require(Client:WaitForChild("ShotCutscene", 20))

		local AfkBoost = Remotes:WaitForChild("AfkBoost", 20)
		local AfkLeave = Remotes:WaitForChild("AfkLeave", 20)
		local AfkUpgrade = Remotes:WaitForChild("AfkUpgrade", 20)
		local BountyRemote = Remotes:WaitForChild("Bounty", 20)
		local ClaimTrailRemote = Remotes:WaitForChild("ClaimTrail", 20)
		local EggAction = Remotes:WaitForChild("EggAction", 20)
		local EggState = Remotes:WaitForChild("EggState", 20)
		local FarmUpgrade = Remotes:WaitForChild("FarmUpgrade", 20)
		local FreeChestClaim = Remotes:WaitForChild("FreeChestClaim", 20)
		local GunShopBuy = Remotes:WaitForChild("GunShopBuy", 20)
		local GunShopEquip = Remotes:WaitForChild("GunShopEquip", 20)
		local HerdRefused = Remotes:WaitForChild("HerdRefused", 20)
		local HerdShoot = Remotes:WaitForChild("HerdShoot", 20)
		local ShotFx = Remotes:WaitForChild("ShotFx", 20)
		local ShotTarget = Remotes:WaitForChild("ShotTarget", 20)

		local trainCfg = {
		    Enabled = false,
		    AutoEnterStation = true,
		    PreferAdminStation = true,
		    AutoQTE = true,
		    MinTapDelay = 0.35,
		    MaxTapDelay = 0.90,
		    CheckInterval = 1.0,
		    DurationValue = 5,
		    DurationUnit = "Minutes"
		}

		local snipeCfg = {
		    Enabled = false,
		    AutoGoToLine = true,
		    MinCash = 0,
		    -- Auto-tuned speed: starts fast, backs off when the server says "Wait", speeds up again when it doesn't
		    ShotCooldown = 0.35,
		    MinCooldown = 0.25,
		    MaxCooldown = 0.90,
		    CheckInterval = 0.05,
		    DurationValue = 5,
		    DurationUnit = "Minutes"
		}

		local dummyCfg = {
		    Enabled = false,
		    CheckInterval = 1.0
		}

		local gunCfg = {
		    Enabled = false,
		    AutoEquip = true,
		    AutoMoveToShop = true,
		    CheckInterval = 1.5
		}

		local farmCfg = {
		    Enabled = false,
		    AutoMoveToBoard = true,
		    CheckInterval = 1.5
		}

		local bestPetsCfg = {
		    Enabled = false,
		    Cooldown = 1.0
		}

		local sellCfg = {
		    Enabled = false,
		    KeepMutations = false,
		    SellDelay = 0.15,
		    Cooldown = 1.5
		}

		local claimCfg = {
		    Enabled = false,
		    ClaimBounties = true,
		    ClaimIndexTrails = true,
		    ClaimFreeChest = true,
		    CheckInterval = 2.0
		}

		local codesCfg = {
		    Enabled = true
		}

		local eventCfg = {
		    Enabled = false,
		    FrostFlyers = true,
		    FrostAutoGoToLine = false,
		    FrostCooldown = 0.40,
		    SnowGlobe = true,
		    SnowGlobeHitBossYetis = true,
		    SnowGlobeDodge = true,
		    SnowGlobeCooldown = 0.18,
		    PollInterval = 0.05
		}

		local UNIT_MULTIPLIERS = {
		    Seconds = 1,
		    Minutes = 60,
		    Hours = 3600
		}

		local CONFIG_FOLDER = "Kaiden_SFA"
		local CONFIG_PATH = CONFIG_FOLDER .. "/SnipeForAnimals.json"

		-- sub options that are saved next to the main switches
		local OPTION_KEYS = {
		    { "snipe.AutoGoToLine", snipeCfg, "AutoGoToLine" },
		    { "train.AutoEnterStation", trainCfg, "AutoEnterStation" },
		    { "train.PreferAdminStation", trainCfg, "PreferAdminStation" },
		    { "train.AutoQTE", trainCfg, "AutoQTE" },
		    { "claim.ClaimBounties", claimCfg, "ClaimBounties" },
		    { "claim.ClaimIndexTrails", claimCfg, "ClaimIndexTrails" },
		    { "claim.ClaimFreeChest", claimCfg, "ClaimFreeChest" },
		    { "codes.AutoRedeem", codesCfg, "Enabled" },
		    { "event.FrostFlyers", eventCfg, "FrostFlyers" },
		    { "event.FrostAutoGoToLine", eventCfg, "FrostAutoGoToLine" },
		    { "event.SnowGlobe", eventCfg, "SnowGlobe" },
		    { "event.SnowGlobeHitBossYetis", eventCfg, "SnowGlobeHitBossYetis" },
		    { "event.SnowGlobeDodge", eventCfg, "SnowGlobeDodge" },
		}

		local function buildConfigPayload()
		    local options = {}
		    for _, entry in ipairs(OPTION_KEYS) do
		        options[entry[1]] = entry[2][entry[3]] == true
		    end
		    return {
		        AutoShoot = snipeCfg.Enabled == true,
		        ShootDuration = tonumber(snipeCfg.DurationValue) or 5,
		        ShootUnit = tostring(snipeCfg.DurationUnit or "Minutes"),
		        AutoTrain = trainCfg.Enabled == true,
		        TrainDuration = tonumber(trainCfg.DurationValue) or 5,
		        TrainUnit = tostring(trainCfg.DurationUnit or "Minutes"),
		        AutoDummyUpgrade = dummyCfg.Enabled == true,
		        AutoGunUpgrade = gunCfg.Enabled == true,
		        AutoFarmUpgrade = farmCfg.Enabled == true,
		        AutoBestPets = bestPetsCfg.Enabled == true,
		        AutoSell = sellCfg.Enabled == true,
		        KeepMutations = sellCfg.KeepMutations == true,
		        AutoClaim = claimCfg.Enabled == true,
		        AutoEvent = eventCfg.Enabled == true,
		        Options = options
		    }
		end

		local function saveConfig()
		    if type(writefile) ~= "function" then return false end
		    if type(isfolder) == "function" and type(makefolder) == "function" then
		        local okDir, hasDir = pcall(isfolder, CONFIG_FOLDER)
		        if okDir and not hasDir then
		            local okMake, errMake = pcall(makefolder, CONFIG_FOLDER)
		            if not okMake then
		                reportError("Config", errMake)
		            end
		        end
		    end
		    local okEnc, encoded = pcall(HttpService.JSONEncode, HttpService, buildConfigPayload())
		    if not okEnc then
		        reportError("Config", encoded)
		        return false
		    end
		    local okWrite, errWrite = pcall(writefile, CONFIG_PATH, encoded)
		    if not okWrite then
		        reportError("Config", errWrite)
		        return false
		    end
		    return true
		end

		local function loadConfig()
		    if type(readfile) ~= "function" then return end
		    if type(isfile) == "function" then
		        local okExists, exists = pcall(isfile, CONFIG_PATH)
		        if not okExists or not exists then return end
		    end
		    local okRead, raw = pcall(readfile, CONFIG_PATH)
		    if not okRead or type(raw) ~= "string" or raw == "" then
		        return
		    end
		    local okDec, data = pcall(HttpService.JSONDecode, HttpService, raw)
		    if not okDec then
		        reportError("Config", data)
		        return
		    end
		    if type(data) ~= "table" then return end

		    local function bool(value, apply)
		        if type(value) == "boolean" then apply(value) end
		    end
		    local function duration(value, apply)
		        if type(value) == "number" and value > 0 then apply(value) end
		    end
		    local function unit(value, apply)
		        if type(value) == "string" and UNIT_MULTIPLIERS[value] then apply(value) end
		    end

		    bool(data.AutoShoot, function(v) snipeCfg.Enabled = v end)
		    duration(data.ShootDuration, function(v) snipeCfg.DurationValue = v end)
		    unit(data.ShootUnit, function(v) snipeCfg.DurationUnit = v end)
		    bool(data.AutoTrain, function(v) trainCfg.Enabled = v end)
		    duration(data.TrainDuration, function(v) trainCfg.DurationValue = v end)
		    unit(data.TrainUnit, function(v) trainCfg.DurationUnit = v end)
		    bool(data.AutoDummyUpgrade, function(v) dummyCfg.Enabled = v end)
		    bool(data.AutoGunUpgrade, function(v) gunCfg.Enabled = v end)
		    bool(data.AutoFarmUpgrade, function(v) farmCfg.Enabled = v end)
		    bool(data.AutoBestPets, function(v) bestPetsCfg.Enabled = v end)
		    bool(data.AutoSell, function(v) sellCfg.Enabled = v end)
		    bool(data.KeepMutations, function(v) sellCfg.KeepMutations = v end)
		    bool(data.AutoClaim, function(v) claimCfg.Enabled = v end)
		    bool(data.AutoEvent, function(v) eventCfg.Enabled = v end)

		    if type(data.Options) == "table" then
		        for _, entry in ipairs(OPTION_KEYS) do
		            bool(data.Options[entry[1]], function(v) entry[2][entry[3]] = v end)
		        end
		    end
		end

		loadConfig()

		local rng = Random.new()
		local running = true
		local conns = {}
		local activeScheduleTask = nil
		local schedulePaused = false
		local inAdminStation = false

		local function getDurationSeconds(value, unit)
		    local mult = UNIT_MULTIPLIERS[unit] or 60
		    local num = tonumber(value) or 5
		    return math.max(1, math.floor(num * mult + 0.5))
		end

		local function isShootAllowed()
		    if not (running and snipeCfg.Enabled) then
		        return false
		    end
		    if schedulePaused then
		        return false
		    end
		    if trainCfg.Enabled then
		        return activeScheduleTask == "Auto Shoot"
		    end
		    return true
		end

		local function isTrainAllowed()
		    if not (running and trainCfg.Enabled) then
		        return false
		    end
		    if schedulePaused then
		        return false
		    end
		    if snipeCfg.Enabled then
		        return activeScheduleTask == "Auto Train"
		    end
		    return true
		end

		local function leaveAfkStation()
		    inAdminStation = false
		    if LocalPlayer:GetAttribute("AfkTraining") == true then
		        local ok, err = pcall(AfkLeave.FireServer, AfkLeave)
		        if not ok then
		            reportError("AutoTrain", err)
		        end
		    end
		end

		local function exitScopeIfActive()
		    if Scope and type(Scope.isActive) == "function" and Scope.isActive() then
		        local ok, err = pcall(Scope.exit)
		        if not ok then
		            reportError("AutoShoot", err)
		        end
		    end
		end

		local function applyActiveTask(taskName)
		    activeScheduleTask = taskName
		    if taskName == "Auto Shoot" then
		        leaveAfkStation()
		    elseif taskName == "Auto Train" then
		        exitScopeIfActive()
		    end
		end

		local schedGen = 0

		-- Auto Shoot and Auto Train take turns when both are on (each one runs for its own duration)
		local function rebuildSchedule()
		    schedGen = schedGen + 1
		    local gen = schedGen
		    local tasks = {}

		    if snipeCfg.Enabled then
		        table.insert(tasks, {
		            Name = "Auto Shoot",
		            Seconds = getDurationSeconds(snipeCfg.DurationValue, snipeCfg.DurationUnit)
		        })
		    end
		    if trainCfg.Enabled then
		        table.insert(tasks, {
		            Name = "Auto Train",
		            Seconds = getDurationSeconds(trainCfg.DurationValue, trainCfg.DurationUnit)
		        })
		    end

		    schedulePaused = false

		    if #tasks == 0 then
		        activeScheduleTask = nil
		        return
		    end

		    if #tasks == 1 then
		        applyActiveTask(tasks[1].Name)
		        return
		    end

		    task.spawn(function()
		        local index = 1
		        while running and schedGen == gen do
		            local current = tasks[index]
		            applyActiveTask(current.Name)

		            local untilAt = os.clock() + current.Seconds
		            while running and schedGen == gen and os.clock() < untilAt do
		                task.wait(0.25)
		            end
		            if not (running and schedGen == gen) then return end

		            if current.Name == "Auto Shoot" then
		                exitScopeIfActive()
		            else
		                leaveAfkStation()
		            end
		            index = index % #tasks + 1
		        end
		    end)
		end

		local function triggerTap(tapFrame)
		    if not (isTrainAllowed() and trainCfg.AutoQTE) then return end
		    if not (tapFrame and tapFrame.Name == "Tap") then return end

		    local delayTime = rng:NextNumber(trainCfg.MinTapDelay or 0.35, trainCfg.MaxTapDelay or 0.90)
		    task.delay(delayTime, function()
		        if not (isTrainAllowed() and trainCfg.AutoQTE) then return end
		        if not (tapFrame and tapFrame.Parent) then return end

		        local btn = tapFrame:FindFirstChild("Button")
		        if btn and btn:IsA("GuiButton") and btn.Active and type(firesignal) == "function" then
		            local ok, err = pcall(firesignal, btn.Activated)
		            if not ok then
		                reportError("AutoTrain", err)
		            end
		        else
		            local ok, err = pcall(AfkBoost.FireServer, AfkBoost)
		            if not ok then
		                reportError("AutoTrain", err)
		            end
		        end
		    end)
		end

		local function watchAfkGui(gui)
		    if not (gui and gui.Name == "AfkStation") then return end
		    for _, ch in ipairs(gui:GetChildren()) do
		        if ch.Name == "Tap" then
		            triggerTap(ch)
		        end
		    end
		    table.insert(conns, gui.ChildAdded:Connect(function(ch)
		        if ch.Name == "Tap" then
		            triggerTap(ch)
		        end
		    end))
		end

		local pg = LocalPlayer:WaitForChild("PlayerGui", 20)
		local existingAfkGui = pg:FindFirstChild("AfkStation")
		if existingAfkGui then
		    watchAfkGui(existingAfkGui)
		end
		table.insert(conns, pg.ChildAdded:Connect(watchAfkGui))

		local function getZoneCFrame(model)
		    if not (model and model.Parent) then return nil end
		    local origin = model:GetAttribute("Origin")
		    if typeof(origin) == "CFrame" then
		        return origin + Vector3.new(0, 3, 0)
		    end
		    local zone = model:FindFirstChild("Zone")
		    if zone then
		        if zone:IsA("BasePart") then
		            return zone.CFrame + Vector3.new(0, 3, 0)
		        elseif zone:IsA("Model") then
		            local ok, cf = pcall(zone.GetBoundingBox, zone)
		            if ok and cf then
		                return cf + Vector3.new(0, 3, 0)
		            elseif not ok then
		                reportError("AutoTrain", cf)
		            end
		        end
		    end
		    return nil
		end

		local function findBestStation()
		    if trainCfg.PreferAdminStation then
		        local admin = Workspace:FindFirstChild("AdminAfkStation")
		        if admin and not admin:GetAttribute("Leaving") then
		            local cf = getZoneCFrame(admin)
		            if cf then return cf, true end
		        end
		    end

		    local stations = Workspace:FindFirstChild("AfkStations")
		    if stations then
		        for _, st in ipairs(stations:GetChildren()) do
		            if st:GetAttribute("Owner") == LocalPlayer.UserId
		                and not st:GetAttribute("Admin")
		                and (st:GetAttribute("Level") or 0) > 0 then
		                local cf = getZoneCFrame(st)
		                if cf then return cf, false end
		            end
		        end
		    end
		    return nil, false
		end

		task.spawn(function()
		    while running do
		        if isTrainAllowed() and trainCfg.AutoEnterStation then
		            local char = LocalPlayer.Character
		            local hrp = char and char:FindFirstChild("HumanoidRootPart")
		            if hrp then
		                local targetCF, isAdmin = findBestStation()
		                local isTraining = LocalPlayer:GetAttribute("AfkTraining") == true

		                if isTraining and isAdmin and not inAdminStation then
		                    local ok, err = pcall(AfkLeave.FireServer, AfkLeave)
		                    if not ok then
		                        reportError("AutoTrain", err)
		                    end
		                    task.wait(0.8)
		                elseif not isTraining and targetCF then
		                    inAdminStation = isAdmin
		                    hrp.CFrame = targetCF
		                    task.wait(2.2)
		                end
		            end
		        end
		        task.wait(trainCfg.CheckInterval or 1.0)
		    end
		end)

		local lastShot = 0
		local backoffUntil = 0

		local lastRefusal = 0

		table.insert(conns, HerdRefused.OnClientEvent:Connect(function(_, reason)
		    if reason == "Wait" then
		        -- too fast for the server: slow the cooldown down a bit and pause very briefly
		        lastRefusal = os.clock()
		        snipeCfg.ShotCooldown = math.min(snipeCfg.MaxCooldown, snipeCfg.ShotCooldown + 0.08)
		        backoffUntil = os.clock() + 0.25
		    elseif reason == "Event" then
		        backoffUntil = os.clock() + 3.0
		    end
		end))

		local function standOnScopeLine()
		    local char = LocalPlayer.Character
		    local hrp = char and char:FindFirstChild("HumanoidRootPart")
		    if not hrp then return false end

		    local lines = ScopeReach.lines()
		    local zone = lines and lines[1]
		    if not zone then return false end

		    local pos, facing = ScopeReach.lineOf(zone)
		    if (hrp.Position - pos).Magnitude > 6 then
		        hrp.CFrame = CFrame.lookAt(pos + Vector3.new(0, 3, 0), pos + Vector3.new(0, 3, 0) + facing)
		        return true
		    end
		    return false
		end

		local function getTargetHitPos(model)
		    local hb = model:FindFirstChild("Hitbox")
		    if hb and hb:IsA("BasePart") then
		        return hb.Position
		    end
		    local ok, cf = pcall(model.GetBoundingBox, model)
		    return (ok and cf and cf.Position) or model:GetPivot().Position
		end

		local function findHighestValueTarget()
		    local herdView = Workspace:FindFirstChild("HerdView")
		    if not herdView then return nil end

		    local bestModel, bestId = nil, nil
		    local bestCash, bestOdds = -1, -1

		    for _, model in ipairs(herdView:GetChildren()) do
		        if model:IsA("Model") then
		            local herdId = model:GetAttribute("HerdId")
		            if herdId and Eggs.isAnimal(model.Name) then
		                local pos = model:GetPivot().Position
		                if ScopeReach.canShoot(LocalPlayer, pos.Z) then
		                    local cash = Eggs.petCash(model.Name) or 0
		                    if cash >= (snipeCfg.MinCash or 0) then
		                        local odds = Herd.catchOdds(model.Name, 1, nil) or 1
		                        if (cash > bestCash) or (cash == bestCash and odds > bestOdds) then
		                            bestModel = model
		                            bestId = herdId
		                            bestCash = cash
		                            bestOdds = odds
		                        end
		                    end
		                end
		            end
		        end
		    end

		    return bestModel, bestId
		end

		task.spawn(function()
		    while running do
		        local now = os.clock()
		        if isShootAllowed()
		            and now >= backoffUntil
		            and (now - lastShot) >= snipeCfg.ShotCooldown
		            and not WorldEvent.active()
		            and not ShotCutscene.isPlaying()
		            and not LocalPlayer:GetAttribute("AfkTraining") then

		            if snipeCfg.AutoGoToLine and not LocalPlayer:GetAttribute("OnScopeLine") then
		                if standOnScopeLine() then
		                    task.wait(0.35)
		                end
		            end

		            local model, herdId = findHighestValueTarget()
		            if model and herdId then
		                local hitPos = getTargetHitPos(model)
		                local useLucky = LuckySnipeSwitch.isOn()
		                -- no refusal for 8s: creep the cooldown back down towards the fastest safe speed
		                if (now - lastRefusal) > 8 then
		                    snipeCfg.ShotCooldown = math.max(snipeCfg.MinCooldown, snipeCfg.ShotCooldown - 0.01)
		                end
		                lastShot = os.clock()
		                local okFx, errFx = pcall(ShotFx.FireServer, ShotFx, hitPos)
		                if not okFx then
		                    reportError("AutoShoot", errFx)
		                end
		                local okShoot, errShoot = pcall(HerdShoot.FireServer, HerdShoot, herdId, useLucky)
		                if not okShoot then
		                    reportError("AutoShoot", errShoot)
		                end
		            end
		        end
		        task.wait(snipeCfg.CheckInterval or 0.2)
		    end
		end)

		task.spawn(function()
		    while running do
		        if dummyCfg.Enabled then
		            local curLevel = AfkStation.level(LocalPlayer)
		            local nextLevel = AfkStation.after(curLevel)
		            if nextLevel then
		                local money = LocalPlayer:GetAttribute("Money") or 0
		                if money >= nextLevel.Price then
		                    local ok, err = pcall(AfkUpgrade.FireServer, AfkUpgrade)
		                    if not ok then
		                        reportError("AutoDummyUpgrade", err)
		                    end
		                    task.wait(0.5)
		                end
		            end
		        end
		        task.wait(dummyCfg.CheckInterval or 1.0)
		    end
		end)

		local function findShopPad()
		    for _, inst in ipairs(CollectionService:GetTagged(GunShop.PadTag)) do
		        if inst:IsA("BasePart") and inst:IsDescendantOf(workspace) then
		            return inst
		        end
		    end
		    return nil
		end

		local function findBestAffordableUnowned()
		    local owned = GunShop.owned(LocalPlayer)
		    local money = LocalPlayer:GetAttribute("Money") or 0
		    local bestGun = nil

		    for _, raw in ipairs(GunShop.Guns) do
		        local gun = GunShop.ById[raw[1]]
		        if gun and not owned[gun.Id] then
		            local price = GunShop.price(LocalPlayer, gun)
		            if money >= price then
		                if not bestGun or gun.Order > bestGun.Order then
		                    bestGun = gun
		                end
		            end
		        end
		    end

		    return bestGun
		end

		task.spawn(function()
		    while running do
		        if gunCfg.Enabled then
		            local gun = findBestAffordableUnowned()
		            if gun then
		                local char = LocalPlayer.Character
		                local hrp = char and char:FindFirstChild("HumanoidRootPart")
		                local pad = findShopPad()
		                local savedCF = nil

		                local canBuy = true
		                if pad and hrp and (hrp.Position - pad.Position).Magnitude > (GunShop.ServerReach - 2) then
		                    if gunCfg.AutoMoveToShop and not LocalPlayer:GetAttribute("AfkTraining") then
		                        savedCF = hrp.CFrame
		                        hrp.CFrame = pad.CFrame + Vector3.new(0, 3.5, 0)
		                        task.wait(0.25)
		                    else
		                        canBuy = false
		                    end
		                end

		                if canBuy then
		                    local okBuy, errBuy = pcall(GunShopBuy.FireServer, GunShopBuy, gun.Id)
		                    if not okBuy then
		                        reportError("AutoGunUpgrade", errBuy)
		                    end
		                    task.wait(0.35)
		                    if gunCfg.AutoEquip and LocalPlayer:GetAttribute("GunId") ~= gun.Id then
		                        local okEq, errEq = pcall(GunShopEquip.FireServer, GunShopEquip, gun.Id)
		                        if not okEq then
		                            reportError("AutoGunUpgrade", errEq)
		                        end
		                    end
		                    if savedCF and hrp and hrp.Parent then
		                        task.wait(0.15)
		                        hrp.CFrame = savedCF
		                    end
		                end
		            end
		        end
		        task.wait(gunCfg.CheckInterval or 1.5)
		    end
		end)

		local function findMyFarm()
		    local farms = Workspace:FindFirstChild("Farms")
		    if not farms then return nil end
		    for _, farm in ipairs(farms:GetChildren()) do
		        if farm:IsA("Model") and farm:GetAttribute("Owner") == LocalPlayer.UserId then
		            return farm
		        end
		    end
		    return nil
		end

		local function getUpgradeScreen(farm)
		    local upg = farm and farm:FindFirstChild("Upgrade")
		    local screen = upg and upg:FindFirstChild("Screen")
		    return (screen and screen:IsA("BasePart")) and screen or nil
		end

		task.spawn(function()
		    while running do
		        if farmCfg.Enabled then
		            local farm = findMyFarm()
		            if farm then
		                local level = farm:GetAttribute("Level") or 1
		                local maxLevel = farm:GetAttribute("MaxLevel") or 1
		                if level < maxLevel then
		                    local nextPrice = Farm.Prices and Farm.Prices[level + 1]
		                    local money = LocalPlayer:GetAttribute("Money") or 0

		                    if type(nextPrice) == "number" and money >= nextPrice then
		                        local char = LocalPlayer.Character
		                        local hrp = char and char:FindFirstChild("HumanoidRootPart")
		                        local screen = getUpgradeScreen(farm)
		                        local savedCF = nil

		                        if farmCfg.AutoMoveToBoard
		                            and screen and hrp
		                            and not LocalPlayer:GetAttribute("AfkTraining")
		                            and (hrp.Position - screen.Position).Magnitude > 18 then
		                            savedCF = hrp.CFrame
		                            hrp.CFrame = screen.CFrame * CFrame.new(0, 0, -4) + Vector3.new(0, 2, 0)
		                            task.wait(0.25)
		                        end

		                        local okUpg, errUpg = pcall(FarmUpgrade.FireServer, FarmUpgrade)
		                        if not okUpg then
		                            reportError("AutoFarmUpgrade", errUpg)
		                        end

		                        if savedCF and hrp and hrp.Parent then
		                            task.wait(0.2)
		                            hrp.CFrame = savedCF
		                        end
		                        task.wait(0.5)
		                    end
		                end
		            end
		        end
		        task.wait(farmCfg.CheckInterval or 1.5)
		    end
		end)

		local lastEquipBestSent = 0

		local function needsEquipBest(state)
		    if type(state) ~= "table" or type(state.Pets) ~= "table" or #state.Pets == 0 then
		        return false
		    end

		    local maxSlots = math.max(state.MaxEquipped or 0, Eggs.maxEquipped(LocalPlayer))
		    if maxSlots <= 0 then
		        return false
		    end

		    local ranked = table.clone(state.Pets)
		    table.sort(ranked, Pets.byRank)

		    local targetCount = math.min(#ranked, maxSlots)
		    for i = 1, targetCount do
		        if not ranked[i].Equipped then
		            return true
		        end
		    end

		    return false
		end

		local function checkAndEquipBest(state)
		    if not (running and bestPetsCfg.Enabled) then return end
		    local now = os.clock()
		    if (now - lastEquipBestSent) < (bestPetsCfg.Cooldown or 1.0) then return end

		    if needsEquipBest(state or Inventory.state) then
		        lastEquipBestSent = now
		        local ok, err = pcall(EggAction.FireServer, EggAction, "EquipBest")
		        if not ok then
		            reportError("AutoBestPets", err)
		        end
		    end
		end

		local sellingPets = false
		local lastSellRun = 0

		local function getUnworthyIds(st)
		    if type(st) ~= "table" or type(st.Pets) ~= "table" or #st.Pets == 0 then
		        return {}
		    end

		    local maxSlots = math.max(st.MaxEquipped or 0, Eggs.maxEquipped(LocalPlayer))
		    if maxSlots <= 0 then
		        return {}
		    end

		    local ranked = table.clone(st.Pets)
		    table.sort(ranked, Pets.byRank)

		    local toSell = {}
		    for i = maxSlots + 1, #ranked do
		        local pet = ranked[i]
		        if not pet.Equipped and not pet.Limited then
		            if not sellCfg.KeepMutations or not pet.Mutation then
		                table.insert(toSell, pet.Id)
		            end
		        end
		    end

		    return toSell
		end

		local function trySellPets(state)
		    if not (running and sellCfg.Enabled) or sellingPets then return end
		    local now = os.clock()
		    if (now - lastSellRun) < (sellCfg.Cooldown or 1.5) then return end

		    local toSell = getUnworthyIds(state or Inventory.state)
		    if #toSell == 0 then return end

		    sellingPets = true
		    lastSellRun = now

		    task.spawn(function()
		        for _, id in ipairs(toSell) do
		            if not (running and sellCfg.Enabled) then break end
		            local ok, err = pcall(EggAction.FireServer, EggAction, "Sell", id)
		            if not ok then
		                reportError("AutoSell", err)
		            end
		            task.wait(sellCfg.SellDelay or 0.15)
		        end
		        sellingPets = false
		    end)
		end

		table.insert(conns, EggState.OnClientEvent:Connect(function(newState)
		    task.defer(checkAndEquipBest, newState)
		    task.defer(trySellPets, newState)
		end))

		table.insert(conns, LocalPlayer:GetAttributeChangedSignal("FarmLevel"):Connect(function()
		    task.delay(0.3, checkAndEquipBest)
		end))

		local chestTried = false

		local function checkBounties()
		    if not (running and claimCfg.Enabled and claimCfg.ClaimBounties) then return end
		    if (LocalPlayer:GetAttribute("ReachStage") or 1) < (Quests.UnlockStage or 1) then return end

		    local raw = LocalPlayer:GetAttribute(Quests.Attribute)
		    if type(raw) ~= "string" or raw == "" then return end

		    local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
		    if not ok then
		        reportError("AutoClaim", data)
		        return
		    end
		    if not (type(data) == "table" and type(data.Slots) == "table") then return end

		    local done = 0
		    for _, slot in pairs(data.Slots) do
		        if type(slot) == "table" and (slot.Got or 0) >= (slot.Goal or math.huge) then
		            done += 1
		        end
		    end

		    local claimed = data.Claimed or 0
		    if claimed < #Quests.Rewards and claimed < done then
		        local okRem, errRem = pcall(BountyRemote.FireServer, BountyRemote, "Reward", claimed + 1)
		        if not okRem then
		            reportError("AutoClaim", errRem)
		        end
		    end
		end

		local function checkIndexTrails()
		    if not (running and claimCfg.Enabled and claimCfg.ClaimIndexTrails) then return end
		    local claimable = AnimalIndex.claimable(LocalPlayer)
		    if type(claimable) ~= "table" then return end

		    for stageName, isReady in pairs(claimable) do
		        if isReady == true then
		            local ok, err = pcall(ClaimTrailRemote.FireServer, ClaimTrailRemote, stageName)
		            if not ok then
		                reportError("AutoClaim", err)
		            end
		            task.wait(0.25)
		        end
		    end
		end

		local function checkFreeChest()
		    if not (running and claimCfg.Enabled and claimCfg.ClaimFreeChest) then return end
		    if chestTried or LocalPlayer:GetAttribute("FreeChestClaimed") == true then return end
		    chestTried = true
		    local ok, err = pcall(FreeChestClaim.FireServer, FreeChestClaim)
		    if not ok then
		        reportError("AutoClaim", err)
		    end
		end

		table.insert(conns, LocalPlayer:GetAttributeChangedSignal(Quests.Attribute):Connect(function()
		    task.delay(0.2, checkBounties)
		end))
		table.insert(conns, LocalPlayer:GetAttributeChangedSignal(AnimalIndex.Attribute):Connect(function()
		    task.delay(0.2, checkIndexTrails)
		end))

		task.spawn(function()
		    while running do
		        if claimCfg.Enabled then
		            checkBounties()
		            checkIndexTrails()
		            checkFreeChest()
		        end
		        task.wait(claimCfg.CheckInterval or 2.0)
		    end
		end)

		local lastFrostShot = 0
		local lastGlobeShot = 0
		local lastStompKey = nil
		local lastDodgeMove = 0

		local cachedPlanRaw, cachedPlan = nil, nil
		local cachedActRaw, cachedAct = nil, nil
		local cachedYetiActRaw, cachedYetiAct = nil, nil

		local function decodeEventAttr(attrName, lastRaw, lastVal)
		    local raw = ReplicatedStorage:GetAttribute(attrName)
		    if raw == lastRaw then
		        return lastRaw, lastVal
		    end
		    if type(raw) ~= "string" or raw == "" then
		        return raw, nil
		    end
		    local ok, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
		    if not ok then
		        reportError("AutoEvent", decoded)
		        return raw, nil
		    end
		    return raw, type(decoded) == "table" and decoded or nil
		end

		local function pointInCircleXZ(x, z, cx, cz, r)
		    local dx, dz = x - cx, z - cz
		    return (dx * dx + dz * dz) <= (r * r)
		end

		local function pointInLaneXZ(x, z, lane, pad)
		    local x1, z1, x2, z2, width = lane[1], lane[2], lane[3], lane[4], lane[5]
		    if not (x1 and z1 and x2 and z2 and width) then return false end

		    local vx, vz = x2 - x1, z2 - z1
		    local lenSq = vx * vx + vz * vz
		    local halfW = (width * 0.5) + (pad or 0)

		    if lenSq < 1e-4 then
		        return pointInCircleXZ(x, z, x1, z1, halfW)
		    end

		    local t = ((x - x1) * vx + (z - z1) * vz) / lenSq
		    t = math.clamp(t, -0.15, 1.15)
		    local px, pz = x1 + vx * t, z1 + vz * t
		    return pointInCircleXZ(x, z, px, pz, halfW)
		end

		local function isPosSafeXZ(x, z, circles, lane, pad)
		    for _, c in ipairs(circles) do
		        if pointInCircleXZ(x, z, c[1], c[2], c[3] + pad) then
		            return false
		        end
		    end
		    if lane and pointInLaneXZ(x, z, lane, pad) then
		        return false
		    end
		    return true
		end

		local function stepSnowGlobeDodge(state)
		    if not eventCfg.SnowGlobeDodge then return end

		    local char = LocalPlayer.Character
		    local hrp = char and char:FindFirstChild("HumanoidRootPart")
		    local hum = char and char:FindFirstChildOfClass("Humanoid")
		    if not (hrp and hum and hum.Health > 0) then return end

		    local nowServer = Clock.now()
		    local stunUntil = LocalPlayer:GetAttribute("SnowGlobeStunUntil")
		    if type(stunUntil) == "number" and nowServer < stunUntil then return end

		    cachedPlanRaw, cachedPlan = decodeEventAttr("SnowGlobePlan", cachedPlanRaw, cachedPlan)
		    local act
		    if state == "Boss" then
		        cachedActRaw, cachedAct = decodeEventAttr("SnowGlobeAct", cachedActRaw, cachedAct)
		        act = cachedAct
		    else
		        cachedYetiActRaw, cachedYetiAct = decodeEventAttr("SnowGlobeYetiAct", cachedYetiActRaw, cachedYetiAct)
		        act = cachedYetiAct
		    end
		    if not act then return end

		    local myPos = hrp.Position

		    if act.Kind == "stomp" and type(act.From) == "table" and act.Hit and act.Speed and act.Max then
		        local actKey = tostring(act.N or act.Hit)
		        if lastStompKey ~= actKey and nowServer < (act.Hit + act.Max / act.Speed) then
		            local dx = myPos.X - act.From[1]
		            local dz = myPos.Z - act.From[2]
		            local dist = math.sqrt(dx * dx + dz * dz)
		            local eta = (act.Hit + dist / act.Speed) - nowServer
		            if eta <= 0.38 and eta >= -0.08 then
		                lastStompKey = actKey
		                hum.Jump = true
		            end
		        end
		        return
		    end

		    local circles = {}
		    local lane = nil
		    local soonest = math.huge

		    if type(act.Spots) == "table" and act.Hit and act.R and nowServer < act.Hit then
		        soonest = math.min(soonest, act.Hit - nowServer)
		        for _, s in ipairs(act.Spots) do
		            table.insert(circles, { s[1], s[2], act.R })
		        end
		    end

		    if type(act.Hits) == "table" and act.R then
		        for _, h in ipairs(act.Hits) do
		            local hitAt = h[1]
		            if hitAt and (hitAt - 1.6) <= nowServer and nowServer < hitAt then
		                soonest = math.min(soonest, hitAt - nowServer)
		                table.insert(circles, { h[2], h[3], act.R })
		            end
		        end
		    end

		    if act.Kind == "charge" and type(act.Lane) == "table" and act.Hit and nowServer < act.Hit then
		        lane = act.Lane
		        soonest = math.min(soonest, (act.Go or act.Hit) - nowServer)
		    end

		    if #circles == 0 and not lane then return end
		    if isPosSafeXZ(myPos.X, myPos.Z, circles, lane, 2.5) then return end

		    local cx, cz, maxR = myPos.X, myPos.Z, 55
		    if cachedPlan and type(cachedPlan.Centre) == "table" then
		        cx = cachedPlan.Centre[1]
		        cz = cachedPlan.Centre[3]
		        maxR = math.max(12, (cachedPlan.Radius or 60) - 7)
		    end

		    local bestX, bestZ, bestDistSq = nil, nil, math.huge
		    for _, stepR in ipairs({ 10, 18, 28, 40 }) do
		        for i = 0, 15 do
		            local ang = (i / 16) * math.pi * 2
		            local tx = myPos.X + math.cos(ang) * stepR
		            local tz = myPos.Z + math.sin(ang) * stepR

		            local dcx, dcz = tx - cx, tz - cz
		            if (dcx * dcx + dcz * dcz) <= (maxR * maxR) then
		                if isPosSafeXZ(tx, tz, circles, lane, 4.5) then
		                    local dSq = (tx - myPos.X) ^ 2 + (tz - myPos.Z) ^ 2
		                    if dSq < bestDistSq then
		                        bestDistSq = dSq
		                        bestX, bestZ = tx, tz
		                    end
		                end
		            end
		        end
		        if bestX then break end
		    end

		    if not bestX then return end

		    local safePos = Vector3.new(bestX, myPos.Y, bestZ)
		    if soonest <= 0.35 then
		        hrp.CFrame = CFrame.new(safePos) * hrp.CFrame.Rotation
		    elseif (os.clock() - lastDodgeMove) >= 0.12 then
		        lastDodgeMove = os.clock()
		        hum:MoveTo(safePos)
		    end
		end

		local function isAliveSnowGlobeYeti(model)
		    if not (model and model.Parent and model:IsA("Model")) then return false end
		    if model:GetAttribute("YetiId") == nil then return false end

		    local hp = model:FindFirstChild("Hp")
		    if not (hp and hp:IsA("BillboardGui") and hp.Enabled) then
		        return false
		    end

		    for _, part in ipairs(model:GetDescendants()) do
		        if part:IsA("BasePart") and part.CanQuery then
		            return true
		        end
		    end
		    return false
		end

		local function stepSnowGlobe(now)
		    if not eventCfg.SnowGlobe then return false end

		    local state = ReplicatedStorage:GetAttribute("SnowGlobeState")
		    if state ~= "Waves" and state ~= "Boss" then
		        return false
		    end

		    stepSnowGlobeDodge(state)

		    local stunUntil = LocalPlayer:GetAttribute("SnowGlobeStunUntil")
		    if type(stunUntil) == "number" and Clock.now() < stunUntil then
		        return true
		    end

		    if (now - lastGlobeShot) < (eventCfg.SnowGlobeCooldown or 0.18) then
		        return true
		    end

		    local hitRemote = Remotes:FindFirstChild("SnowGlobeHit")
		    local arena = Workspace:FindFirstChild("SnowGlobeLocal")
		    if not (hitRemote and arena) then
		        return true
		    end

		    if state == "Waves" or eventCfg.SnowGlobeHitBossYetis then
		        local targetId = nil
		        local bestPriority = -1

		        for _, model in ipairs(arena:GetChildren()) do
		            if isAliveSnowGlobeYeti(model) then
		                local id = model:GetAttribute("YetiId")
		                local prio = 1
		                if model.Name == "Bug" then
		                    prio = 3
		                elseif model:FindFirstChildWhichIsA("PointLight", true) then
		                    prio = 4
		                end
		                if prio > bestPriority then
		                    bestPriority = prio
		                    targetId = id
		                end
		            end
		        end

		        if targetId ~= nil then
		            lastGlobeShot = now
		            local okHit, errHit = pcall(hitRemote.FireServer, hitRemote, "Yeti", targetId)
		            if not okHit then
		                reportError("AutoEvent", errHit)
		            end
		            return true
		        end
		    end

		    if state == "Boss" then
		        local golem = arena:FindFirstChild("Golem") or arena:FindFirstChild("SnowGlobeGolem")
		        if golem or ReplicatedStorage:GetAttribute("SnowGlobeAct") ~= nil then
		            local hitCore = ReplicatedStorage:GetAttribute("SnowGlobeCore") == true
		                or ReplicatedStorage:GetAttribute("SnowGlobeDown") == true
		            lastGlobeShot = now
		            local okBoss, errBoss = pcall(hitRemote.FireServer, hitRemote, "Boss", hitCore)
		            if not okBoss then
		                reportError("AutoEvent", errBoss)
		            end
		        end
		    end

		    return true
		end

		local function stepFrostFlyers(now)
		    if not eventCfg.FrostFlyers then return end
		    if WorldEvent.active() or LocalPlayer:GetAttribute("AfkTraining") then return end

		    local tagged = CollectionService:GetTagged("ShotTarget")
		    if #tagged == 0 then return end

		    local bestPart = nil
		    for _, part in ipairs(tagged) do
		        if part:IsA("BasePart")
		            and part:IsDescendantOf(Workspace)
		            and part:GetAttribute("FlyerId") ~= nil
		            and ScopeReach.canShoot(LocalPlayer, part.Position.Z) then
		            bestPart = part
		            break
		        end
		    end

		    if not bestPart then return end

		    local gap = tonumber(bestPart:GetAttribute("ShotGap")) or (eventCfg.FrostCooldown or 0.40)
		    if (now - lastFrostShot) < gap then return end

		    if eventCfg.FrostAutoGoToLine and not LocalPlayer:GetAttribute("OnScopeLine") then
		        if standOnScopeLine() then
		            task.wait(0.5)
		        end
		    end

		    local hitPos = bestPart.Position
		    lastFrostShot = os.clock()
		    local okFx, errFx = pcall(ShotFx.FireServer, ShotFx, hitPos)
		    if not okFx then
		        reportError("AutoEvent", errFx)
		    end
		    local okTgt, errTgt = pcall(ShotTarget.FireServer, ShotTarget, bestPart, hitPos)
		    if not okTgt then
		        reportError("AutoEvent", errTgt)
		    end
		end

		task.spawn(function()
		    while running do
		        if eventCfg.Enabled then
		            local now = os.clock()
		            local inSnowGlobe = stepSnowGlobe(now)
		            if not inSnowGlobe then
		                stepFrostFlyers(now)
		            end
		        end
		        task.wait(eventCfg.PollInterval or 0.05)
		    end
		end)

		-- Codes -----------------------------------------------------------------
		-- Active codes as of December 8, 2026 (checked against several public code lists).
		-- Expired and not included: CRIMSON, 100KCCU. Add new ones here when the developer posts them.
		local CODE_LIST = {
		    { code = "WINTERISCOMING", reward = "2x Money (5 min)" },
		    { code = "R4NG3", reward = "2x Training (5 min)" },
		}
		local CODES_FILE = CONFIG_FOLDER .. "/redeemed_codes.json"
		local redeemedCodes = {}
		local redeemBusy = false

		pcall(function()
		    if type(isfile) == "function" and type(readfile) == "function" and isfile(CODES_FILE) then
		        local data = HttpService:JSONDecode(readfile(CODES_FILE))
		        if type(data) == "table" then
		            for code, done in pairs(data) do
		                if done == true then redeemedCodes[tostring(code)] = true end
		            end
		        end
		    end
		end)

		local function saveRedeemedCodes()
		    if type(writefile) ~= "function" then return end
		    pcall(function()
		        if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(CONFIG_FOLDER) then
		            makefolder(CONFIG_FOLDER)
		        end
		        writefile(CODES_FILE, HttpService:JSONEncode(redeemedCodes))
		    end)
		end

		-- The game's redeem remote is not known for certain, so it is looked up by name at runtime.
		local function findRedeemRemote()
		    for _, inst in ipairs(Remotes:GetDescendants()) do
		        if inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") then
		            local n = inst.Name:lower()
		            if n:find("redeem") or n:find("promo")
		                or (n:find("code") and not n:find("encode") and not n:find("decode")) then
		                return inst
		            end
		        end
		    end
		    return nil
		end

		-- returns: ok, sentCount | errorText
		local function redeemAllCodes(force)
		    if redeemBusy then return false, "Already redeeming" end
		    local remote = findRedeemRemote()
		    if not remote then
		        return false, "No redeem remote found in this game version"
		    end

		    redeemBusy = true
		    local sent = 0
		    for _, entry in ipairs(CODE_LIST) do
		        if force or not redeemedCodes[entry.code] then
		            local ok, res
		            if remote:IsA("RemoteFunction") then
		                ok, res = pcall(remote.InvokeServer, remote, entry.code)
		            else
		                ok, res = pcall(remote.FireServer, remote, entry.code)
		            end
		            if ok and res ~= false then
		                redeemedCodes[entry.code] = true
		                sent = sent + 1
		            else
		                reportError("Codes", ok and ("rejected " .. entry.code) or res)
		            end
		            task.wait(0.7)
		        end
		    end
		    saveRedeemedCodes()
		    redeemBusy = false
		    return true, sent
		end

		-- Manual tools (used by the buttons in the UI) ---------------------------
		local function goToScopeLineNow()
		    local moved = standOnScopeLine()
		    return moved and "Moved to the scope line." or "Already on the scope line (or no line found)."
		end

		local function goToStationNow()
		    local char = LocalPlayer.Character
		    local hrp = char and char:FindFirstChild("HumanoidRootPart")
		    if not hrp then return "No character found." end
		    local cf = findBestStation()
		    if not cf then return "No training station found." end
		    hrp.CFrame = cf
		    return "Moved to the training station."
		end

		local function equipBestNow()
		    local ok, err = pcall(EggAction.FireServer, EggAction, "EquipBest")
		    if not ok then
		        reportError("EquipBest", err)
		        return "Could not send the request."
		    end
		    return "Asked the game to equip your best pets."
		end

		local function resetShotSpeed()
		    snipeCfg.ShotCooldown = 0.35
		    return "Shot speed reset to 0.35s (it re-tunes by itself)."
		end

		local function tapExistingStation()
		    if not isTrainAllowed() then return end
		    local activeAfkGui = pg:FindFirstChild("AfkStation")
		    if activeAfkGui then
		        for _, ch in ipairs(activeAfkGui:GetChildren()) do
		            if ch.Name == "Tap" then
		                triggerTap(ch)
		            end
		        end
		    end
		end

		local function startAll()
		    if snipeCfg.Enabled or trainCfg.Enabled then
		        rebuildSchedule()
		    end
		    if bestPetsCfg.Enabled then
		        task.defer(checkAndEquipBest)
		    end
		    if sellCfg.Enabled then
		        task.defer(trySellPets)
		    end
		    if claimCfg.Enabled then
		        task.spawn(function()
		            checkBounties()
		            checkIndexTrails()
		            checkFreeChest()
		        end)
		    end
		    if codesCfg.Enabled then
		        task.spawn(function()
		            task.wait(3)
		            local ok, result = redeemAllCodes(false)
		            if ok and result > 0 then
		                notify("Codes", "Sent " .. result .. " code(s) to the game.", "ticket", 3)
		            end
		        end)
		    end
		end

		local function stopAll()
		    running = false
		    sellingPets = false
		    schedulePaused = false
		    activeScheduleTask = nil
		    schedGen = schedGen + 1
		    for i = #conns, 1, -1 do
		        local c = conns[i]
		        if c and c.Connected then pcall(c.Disconnect, c) end
		        conns[i] = nil
		    end
		end

		return {
		    snipeCfg = snipeCfg,
		    trainCfg = trainCfg,
		    dummyCfg = dummyCfg,
		    gunCfg = gunCfg,
		    farmCfg = farmCfg,
		    bestPetsCfg = bestPetsCfg,
		    sellCfg = sellCfg,
		    claimCfg = claimCfg,
		    eventCfg = eventCfg,
		    codesCfg = codesCfg,
		    codeList = CODE_LIST,
		    redeemCodes = redeemAllCodes,
		    goToScopeLine = goToScopeLineNow,
		    goToStation = goToStationNow,
		    equipBestNow = equipBestNow,
		    resetShotSpeed = resetShotSpeed,
		    shotSpeed = function() return snipeCfg.ShotCooldown end,
		    saveConfig = saveConfig,
		    rebuildSchedule = rebuildSchedule,
		    exitScopeIfActive = exitScopeIfActive,
		    leaveAfkStation = leaveAfkStation,
		    tapExistingStation = tapExistingStation,
		    checkAndEquipBest = checkAndEquipBest,
		    trySellPets = trySellPets,
		    checkBounties = checkBounties,
		    checkIndexTrails = checkIndexTrails,
		    checkFreeChest = checkFreeChest,
		    activeTask = function() return activeScheduleTask end,
		    start = startAll,
		    stop = stopAll,
		}
	end


	local okBackend, backendResult = pcall(buildBackend)

	if okBackend and type(backendResult) == "table" then
		SFA = backendResult
	else
		warn("[Kaiden SFA] game logic failed: " .. tostring(backendResult))
		task.defer(function()
			notify("Wrong game?", "Could not find the Snipe For Animals game files. Join Snipe For Animals and run the script again.", "triangle-alert", 8)
		end)
	end

	---------------------------------------------------------------- UI helpers
	local function section(tab, title)
		tab:Section({ Title = title, TextXAlignment = "Center", TextSize = 17, Opened = true })
	end

	local function toggleMenu()
		local ok = pcall(function()
			Window:Toggle()
		end)

		if not ok then
			pcall(function()
				if Window.Closed then
					Window:Open()
				else
					Window:Close()
				end
			end)
		end
	end

	local function compact(n)
		n = tonumber(n)

		if not n then
			return "?"
		end

		local units = { "", "K", "M", "B", "T", "Qa", "Qi" }
		local i = 1

		while n >= 1000 and i < #units do
			n = n / 1000
			i = i + 1
		end

		if i == 1 then
			return string.format("%d", math.floor(n))
		end

		return string.format("%.2f%s", n, units[i])
	end

	local function optToggle(tab, title, desc, cfg, key, icon, flag)
		tab:Toggle({
			Title = title,
			Desc = desc,
			Icon = icon,
			Flag = flag,
			Default = cfg[key] == true,
			Callback = function(value)
				cfg[key] = value == true

				if SFA then
					SFA.saveConfig()
				end
			end,
		})
	end

	local function durationControls(tab, label, cfg, flag)
		local box

		box = tab:Input({
			Title = label .. " Duration",
			Desc = "How long " .. label .. " runs before the other one takes over (only matters when both are on).",
			Type = "Input",
			Placeholder = "Enter number...",
			Value = tostring(cfg.DurationValue),
			Callback = function(text)
				local parsed = tonumber(text)

				if parsed and parsed > 0 then
					cfg.DurationValue = parsed
					SFA.rebuildSchedule()
					SFA.saveConfig()
				elseif box then
					pcall(function()
						box:Set(tostring(cfg.DurationValue))
					end)
				end
			end,
		})

		tab:Dropdown({
			Title = label .. " Time Unit",
			Desc = "Seconds, minutes or hours.",
			Flag = flag,
			Values = { "Seconds", "Minutes", "Hours" },
			Value = cfg.DurationUnit,
			Callback = function(unit)
				cfg.DurationUnit = unit
				SFA.rebuildSchedule()
				SFA.saveConfig()
			end,
		})
	end

	---------------------------------------------------------------- UI: Main
	section(Tabs.Main, "About")

	Tabs.Main:Paragraph({
		Title = "Objective",
		Desc = "Shoots the most valuable animals in range, trains your scope while you are away, buys upgrades, manages pets and claims rewards.",
		Image = "crosshair",
		ImageSize = 38,
	})

	task.wait(UI_BUILD_DELAY)

	Tabs.Main:Paragraph({
		Title = "Local & Security",
		Desc = "Everything runs locally in your executor. Settings, keybinds and the window size are stored in your executor's workspace folder.",
		Image = "shield-check",
		ImageSize = 34,
	})

	section(Tabs.Main, "Information")

	Tabs.Main:Paragraph({
		Title = "Version Info",
		Desc = "Script: " .. VERSION .. "\nUI Library: WindUI\nHub: Kaiden Hub\nFarm logic based on the Syntaxis Hub Snipe For Animals script",
		Image = "info",
		ImageSize = 34,
	})

	Tabs.Main:Paragraph({
		Title = "Features",
		Desc = table.concat({
			"Farm: Auto Shoot (self-tuning speed), Auto Train, Anti-AFK",
			"Upgrades: Auto Dummy, Auto Gun, Auto Farm upgrade",
			"Pets: Auto Best Pets, Auto Sell, Keep Mutations",
			"Rewards: Auto Claim bounties, index trails, free chest, Auto Redeem Codes",
			"Events: Auto Event for the Frost Event and the Snow Globe Event",
			"Keybinds: a key for every feature",
			"Tools: scope line / station teleports, FPS Boost, rejoin, debug info",
			"Settings: 14 new gradient themes, Next / Random theme, configs, UI size",
		}, "\n"),
		Image = "list-checks",
		ImageSize = 34,
	})

	section(Tabs.Main, "Live Status")

	local statusCard = Tabs.Main:Paragraph({
		Title = "Live Info",
		Desc = "Collecting data...",
		Image = "activity",
		ImageSize = 42,
	})

	local statusSig = nil
	local pingItem = nil

	pcall(function()
		pingItem = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]
	end)

	local function onOff(value)
		return value and tag("ON", GREEN) or tag("OFF", SLATE)
	end

	loop(1, function()
		local ping = 0

		if pingItem then
			pcall(function()
				ping = pingItem:GetValue()
			end)
		end

		local desc

		if SFA then
			local activeTask = SFA.activeTask()

			desc = table.concat({
				row("Ping", math.floor(ping or 0) .. " ms"),
				row("Players", #Players:GetPlayers() .. " / " .. tostring(Players.MaxPlayers)),
				row("Money", compact(LocalPlayer:GetAttribute("Money") or 0)),
				row("Active task", activeTask and tag(activeTask:upper(), BLUE) or tag("IDLE", SLATE)),
				row("Training", LocalPlayer:GetAttribute("AfkTraining") == true and tag("YES", GREEN) or tag("NO", SLATE)),
				row("On scope line", LocalPlayer:GetAttribute("OnScopeLine") == true and tag("YES", GREEN) or tag("NO", SLATE)),
				row("Shoot / Train", onOff(SFA.snipeCfg.Enabled) .. " / " .. onOff(SFA.trainCfg.Enabled)),
				row("Upgrades", onOff(SFA.dummyCfg.Enabled) .. " dummy  " .. onOff(SFA.gunCfg.Enabled) .. " gun  " .. onOff(SFA.farmCfg.Enabled) .. " farm"),
				row("Pets", onOff(SFA.bestPetsCfg.Enabled) .. " best  " .. onOff(SFA.sellCfg.Enabled) .. " sell"),
				row("Claim / Event", onOff(SFA.claimCfg.Enabled) .. " / " .. onOff(SFA.eventCfg.Enabled)),
			}, "\n")
		else
			desc = row("Status", tag("GAME FILES NOT FOUND", RED)) .. "\nJoin Snipe For Animals and run the script again."
		end

		if desc ~= statusSig then
			statusSig = desc

			pcall(function()
				statusCard:SetDesc(desc)
			end)
		end
	end, "status")

	section(Tabs.Main, "Quick Actions")

	local FARM_IDS = {
		"autoShoot", "autoTrain", "autoDummy", "autoGun", "autoFarmUpg",
		"autoBestPets", "autoSell", "keepMutations", "autoClaim", "autoCodes", "autoEvent",
	}

	KB.addAction(Tabs.Main, {
		id = "stopAll", group = "Main", short = "Stop All", title = "Turn Everything Off", icon = "power",
		desc = "Switches every automation off at once.",
		run = function()
			for _, id in ipairs(FARM_IDS) do
				KB.setFeature(id, false)
			end

			notify("Kaiden Hub", "Every automation is off.", "power", 2)
		end,
	})

	KB.addAction(Tabs.Main, {
		id = "toggleMenu", group = "Main", short = "Menu", title = "Toggle Menu", icon = "panel-left",
		desc = "Opens or closes this menu. Give it a key in the Keybinds tab, or use the Open Menu button.",
		run = toggleMenu,
	})

	KB.addAction(Tabs.Main, {
		id = "safeFarm", group = "Main", short = "Safe Farm", title = "Start Safe Farm", icon = "play",
		desc = "Turns on Auto Shoot, Auto Claim, Auto Redeem Codes, Auto Event and Anti-AFK.",
		run = function()
			for _, id in ipairs({ "autoShoot", "autoClaim", "autoCodes", "autoEvent", "antiAFK" }) do
				KB.setFeature(id, true)
			end

			notify("Kaiden Hub", "Safe farm started.", "play", 2)
		end,
	})

	Tabs.Main:Button({
		Title = "Unload Hub",
		Desc = "Closes the hub and stops every automation.",
		Icon = "log-out",
		Callback = function()
			pcall(function()
				Window:Destroy()
			end)
		end,
	})

	section(Tabs.Main, "Community")

	Tabs.Main:Button({
		Title = "Join Discord",
		Desc = "Copy the Kaiden Hub invite link.",
		Icon = "messages-square",
		Callback = function()
			local url = "https://discord.gg/yb6vhVpKc2"

			if KaidenCopyToClipboard(url) then
				notify("Discord", "Invite link copied to clipboard!", "check", 3)
			else
				notify("Discord", "Copy this link: " .. url, "link", 10)
			end
		end,
	})

	if SFA then
		local snipeCfg, trainCfg = SFA.snipeCfg, SFA.trainCfg
		local dummyCfg, gunCfg, farmCfg = SFA.dummyCfg, SFA.gunCfg, SFA.farmCfg
		local bestPetsCfg, sellCfg = SFA.bestPetsCfg, SFA.sellCfg
		local claimCfg, eventCfg = SFA.claimCfg, SFA.eventCfg

		---------------------------------------------------------------- UI: Farm
		section(Tabs.Farm, "Shooting")

		KB.addToggle(Tabs.Farm, {
			id = "autoShoot", group = "Farm", short = "Shoot", title = "Auto Shoot", icon = "crosshair", flag = "SFA_AutoShoot",
			desc = "Shoots the most valuable animal in range. Speed tunes itself to the server limit, nothing to adjust.",
			default = snipeCfg.Enabled,
			set = function(v)
				snipeCfg.Enabled = v

				if not v then
					SFA.exitScopeIfActive()
				end

				SFA.rebuildSchedule()
				SFA.saveConfig()
			end,
		})

		optToggle(Tabs.Farm, "Auto Go To Scope Line", "Walks to the scope line before shooting.", snipeCfg, "AutoGoToLine", "move-horizontal", "SFA_AutoGoToLine")

		task.wait(UI_BUILD_DELAY)

		section(Tabs.Farm, "Training")

		KB.addToggle(Tabs.Farm, {
			id = "autoTrain", group = "Farm", short = "Train", title = "Auto Train", icon = "dumbbell", flag = "SFA_AutoTrain",
			desc = "Automatically trains your scope for you.",
			default = trainCfg.Enabled,
			set = function(v)
				trainCfg.Enabled = v

				if not v then
					SFA.leaveAfkStation()
				end

				SFA.rebuildSchedule()
				SFA.saveConfig()

				if v then
					SFA.tapExistingStation()
				end
			end,
		})

		optToggle(Tabs.Farm, "Auto Enter Station", "Walks into your training station by itself.", trainCfg, "AutoEnterStation", "log-in", "SFA_AutoEnterStation")
		optToggle(Tabs.Farm, "Prefer Admin Station", "Uses the admin station when it is available.", trainCfg, "PreferAdminStation", "star", "SFA_PreferAdminStation")
		optToggle(Tabs.Farm, "Auto Tap", "Taps the training prompts for you.", trainCfg, "AutoQTE", "mouse-pointer-click", "SFA_AutoTap")

		durationControls(Tabs.Farm, "Train", trainCfg, "SFA_TrainUnit")

		task.wait(UI_BUILD_DELAY)

		section(Tabs.Farm, "Utility")

		local antiAfk = true

		hold(LocalPlayer.Idled:Connect(function()
			if antiAfk then
				pcall(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton2(Vector2.new())
				end)
			end
		end))

		KB.addToggle(Tabs.Farm, {
			id = "antiAFK", group = "Farm", short = "Anti-AFK", title = "Anti-AFK", icon = "clock", flag = "SFA_AntiAFK",
			desc = "Stops the game from kicking you for idling.", default = true,
			set = function(v)
				antiAfk = v
			end,
		})

		section(Tabs.Farm, "Tools")

		Tabs.Farm:Button({
			Title = "Go To Scope Line",
			Desc = "Teleports you to the scope line once.",
			Icon = "move-horizontal",
			Callback = function()
				notify("Tools", SFA.goToScopeLine(), "map-pin", 2)
			end,
		})

		Tabs.Farm:Button({
			Title = "Go To Training Station",
			Desc = "Teleports you into your best training station.",
			Icon = "dumbbell",
			Callback = function()
				notify("Tools", SFA.goToStation(), "map-pin", 2)
			end,
		})

		Tabs.Farm:Button({
			Title = "Show Shot Speed",
			Desc = "Shows the delay Auto Shoot is using right now.",
			Icon = "gauge",
			Callback = function()
				notify("Auto Shoot", string.format("Cooldown: %.2fs between shots", SFA.shotSpeed()), "gauge", 3)
			end,
		})

		Tabs.Farm:Button({
			Title = "Reset Shot Speed",
			Desc = "Puts Auto Shoot back to its fast starting speed.",
			Icon = "rotate-ccw",
			Callback = function()
				notify("Auto Shoot", SFA.resetShotSpeed(), "check", 3)
			end,
		})

		local fpsState = nil

		KB.addToggle(Tabs.Farm, {
			id = "fpsBoost", group = "Farm", short = "FPS", title = "FPS Boost", icon = "zap", flag = "SFA_FPSBoost",
			desc = "Lowers graphics quality and turns off particles, trails and beams. Turn it off to restore them.",
			default = false,
			set = function(v)
				local Lighting = game:GetService("Lighting")

				if v and not fpsState then
					fpsState = { quality = nil, shadows = Lighting.GlobalShadows, effects = {} }

					pcall(function()
						fpsState.quality = settings().Rendering.QualityLevel
						settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
					end)

					Lighting.GlobalShadows = false

					task.spawn(function()
						local state = fpsState

						for i, d in ipairs(Workspace:GetDescendants()) do
							if state ~= fpsState then
								return
							end

							if (d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam")) and d.Enabled then
								d.Enabled = false
								state.effects[#state.effects + 1] = d
							end

							if i % 400 == 0 then
								task.wait()
							end
						end
					end)
				elseif not v and fpsState then
					local state = fpsState
					fpsState = nil

					pcall(function()
						if state.quality then
							settings().Rendering.QualityLevel = state.quality
						end
					end)

					Lighting.GlobalShadows = state.shadows

					for _, effect in ipairs(state.effects) do
						pcall(function()
							effect.Enabled = true
						end)
					end
				end
			end,
		})

		Tabs.Farm:Button({
			Title = "Rejoin Server",
			Desc = "Rejoins the game. Your automation settings are loaded from the saved config.",
			Icon = "refresh-cw",
			Callback = function()
				local TeleportService = game:GetService("TeleportService")

				pcall(function()
					if #Players:GetPlayers() <= 1 then
						TeleportService:Teleport(game.PlaceId, LocalPlayer)
					else
						TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
					end
				end)
			end,
		})

		Tabs.Farm:Button({
			Title = "Copy Debug Info",
			Desc = "Copies your executor, game id and which automations are on. Handy for bug reports.",
			Icon = "clipboard-copy",
			Callback = function()
				local lines = {
					"Kaiden Hub " .. VERSION,
					"Executor: " .. (type(identifyexecutor) == "function" and tostring((identifyexecutor())) or "unknown"),
					"PlaceId: " .. tostring(game.PlaceId),
					"Shoot/Train/Event/Codes: " .. tostring(snipeCfg.Enabled) .. "/" .. tostring(trainCfg.Enabled) .. "/" .. tostring(eventCfg.Enabled) .. "/" .. tostring(SFA.codesCfg.Enabled),
					string.format("Shot cooldown: %.2fs", SFA.shotSpeed()),
				}

				if KaidenCopyToClipboard(table.concat(lines, "\n")) then
					notify("Debug", "Debug info copied!", "check", 2)
				else
					notify("Debug", table.concat(lines, " | "), "info", 10)
				end
			end,
		})

		---------------------------------------------------------------- UI: Upgrades
		section(Tabs.Upgrades, "Automatic Upgrades")

		KB.addToggle(Tabs.Upgrades, {
			id = "autoDummy", group = "Upgrades", short = "Dummy", title = "Auto Dummy Upgrade", icon = "target", flag = "SFA_AutoDummy",
			desc = "Automatically upgrades your training target.",
			default = dummyCfg.Enabled,
			set = function(v)
				dummyCfg.Enabled = v
				SFA.saveConfig()
			end,
		})

		KB.addToggle(Tabs.Upgrades, {
			id = "autoGun", group = "Upgrades", short = "Gun", title = "Auto Gun Upgrade", icon = "swords", flag = "SFA_AutoGun",
			desc = "Automatically buys and equips better guns.",
			default = gunCfg.Enabled,
			set = function(v)
				gunCfg.Enabled = v
				SFA.saveConfig()
			end,
		})

		KB.addToggle(Tabs.Upgrades, {
			id = "autoFarmUpg", group = "Upgrades", short = "Farm", title = "Auto Farm Upgrade", icon = "tractor", flag = "SFA_AutoFarmUpgrade",
			desc = "Automatically upgrades your farm size.",
			default = farmCfg.Enabled,
			set = function(v)
				farmCfg.Enabled = v
				SFA.saveConfig()
			end,
		})

		---------------------------------------------------------------- UI: Pets
		section(Tabs.Pets, "Pets")

		KB.addToggle(Tabs.Pets, {
			id = "autoBestPets", group = "Pets", short = "Best Pets", title = "Auto Best Pets", icon = "paw-print", flag = "SFA_AutoBestPets",
			desc = "Automatically equips your strongest pets.",
			default = bestPetsCfg.Enabled,
			set = function(v)
				bestPetsCfg.Enabled = v
				SFA.saveConfig()

				if v then
					task.defer(SFA.checkAndEquipBest)
				end
			end,
		})

		KB.addToggle(Tabs.Pets, {
			id = "autoSell", group = "Pets", short = "Sell", title = "Auto Sell", icon = "coins", flag = "SFA_AutoSell",
			desc = "Automatically sells your extra weaker pets.",
			default = sellCfg.Enabled,
			set = function(v)
				sellCfg.Enabled = v
				SFA.saveConfig()

				if v then
					task.defer(SFA.trySellPets)
				end
			end,
		})

		KB.addToggle(Tabs.Pets, {
			id = "keepMutations", group = "Pets", short = "Keep Mut.", title = "Keep Mutations", icon = "dna", flag = "SFA_KeepMutations",
			desc = "Prevents mutated pets from being sold.",
			default = sellCfg.KeepMutations,
			set = function(v)
				sellCfg.KeepMutations = v
				SFA.saveConfig()
			end,
		})

		Tabs.Pets:Button({
			Title = "Equip Best Pets Now",
			Desc = "Asks the game to equip your best pets once.",
			Icon = "star",
			Callback = function()
				notify("Pets", SFA.equipBestNow(), "star", 2)
			end,
		})

		---------------------------------------------------------------- UI: Rewards
		section(Tabs.Rewards, "Rewards")

		KB.addToggle(Tabs.Rewards, {
			id = "autoClaim", group = "Rewards", short = "Claim", title = "Auto Claim", icon = "gift", flag = "SFA_AutoClaim",
			desc = "Automatically claims bounties, trails and the free chest.",
			default = claimCfg.Enabled,
			set = function(v)
				claimCfg.Enabled = v
				SFA.saveConfig()

				if v then
					task.spawn(function()
						SFA.checkBounties()
						SFA.checkIndexTrails()
						SFA.checkFreeChest()
					end)
				end
			end,
		})

		optToggle(Tabs.Rewards, "Claim Bounties", "Claims finished bounty rewards.", claimCfg, "ClaimBounties", "scroll-text", "SFA_ClaimBounties")
		optToggle(Tabs.Rewards, "Claim Index Trails", "Claims animal index trail rewards.", claimCfg, "ClaimIndexTrails", "book-open", "SFA_ClaimTrails")
		optToggle(Tabs.Rewards, "Claim Free Chest", "Claims the free chest once.", claimCfg, "ClaimFreeChest", "package-open", "SFA_ClaimChest")

		section(Tabs.Rewards, "Codes")

		local codeLines = {}
		for _, entry in ipairs(SFA.codeList) do
			codeLines[#codeLines + 1] = entry.code .. "  -  " .. entry.reward
		end

		Tabs.Rewards:Paragraph({
			Title = "Active Codes (checked Dec 8, 2026)",
			Desc = table.concat(codeLines, "\n"),
			Image = "ticket",
			ImageSize = 34,
		})

		KB.addToggle(Tabs.Rewards, {
			id = "autoCodes", group = "Rewards", short = "Codes", title = "Auto Redeem Codes", icon = "ticket", flag = "SFA_AutoCodes",
			desc = "Redeems every code above once when the script starts.",
			default = SFA.codesCfg.Enabled,
			set = function(v)
				SFA.codesCfg.Enabled = v
				SFA.saveConfig()
			end,
		})

		KB.addAction(Tabs.Rewards, {
			id = "redeemCodes", group = "Rewards", short = "Redeem", title = "Redeem Codes Now", icon = "gift",
			desc = "Sends every code above to the game again.",
			run = function()
				local ok, result = SFA.redeemCodes(true)

				if ok then
					notify("Codes", "Sent " .. tostring(result) .. " code(s). Check your boosts in game.", "check", 3)
				else
					notify("Codes", tostring(result) .. ". Open the Shop and paste the codes instead.", "triangle-alert", 5)
				end
			end,
		})

		Tabs.Rewards:Button({
			Title = "Copy Codes",
			Desc = "Copies the codes so you can paste them in the Shop.",
			Icon = "copy",
			Callback = function()
				local names = {}

				for _, entry in ipairs(SFA.codeList) do
					names[#names + 1] = entry.code
				end

				if KaidenCopyToClipboard(table.concat(names, "\n")) then
					notify("Codes", "Codes copied to clipboard!", "check", 3)
				else
					notify("Codes", table.concat(names, ", "), "link", 10)
				end
			end,
		})

		---------------------------------------------------------------- UI: Events
		section(Tabs.Events, "Events")

		local eventCard = Tabs.Events:Paragraph({
			Title = "Live Event",
			Desc = "Checking...",
			Image = "activity",
			ImageSize = 34,
		})

		local eventSig = nil

		loop(1, function()
			local state = ReplicatedStorage:GetAttribute("SnowGlobeState")
			local desc

			if state == "Waves" or state == "Boss" then
				desc = row("Running now", tag("SNOW GLOBE EVENT", BLUE)) .. "\n" .. row("Stage", state)
			else
				local flyers = false

				for _, part in ipairs(CollectionService:GetTagged("ShotTarget")) do
					if part:GetAttribute("FlyerId") ~= nil then
						flyers = true
						break
					end
				end

				if flyers then
					desc = row("Running now", tag("FROST EVENT (FLYERS)", BLUE))
				else
					desc = row("Running now", tag("NO EVENT", SLATE))
				end
			end

			if desc ~= eventSig then
				eventSig = desc

				pcall(function()
					eventCard:SetDesc(desc)
				end)
			end
		end, "eventStatus")

		KB.addToggle(Tabs.Events, {
			id = "autoEvent", group = "Events", short = "Event", title = "Auto Event (all events)", icon = "snowflake", flag = "SFA_AutoEvent",
			desc = "Master switch for the Frost and Snow Globe helpers below. They only act while that event is running.",
			default = eventCfg.Enabled,
			set = function(v)
				eventCfg.Enabled = v
				SFA.saveConfig()
			end,
		})

		section(Tabs.Events, "Frost Event")

		optToggle(Tabs.Events, "Frost Event: Shoot Flyers", "Frost Event only. Shoots the flying targets that appear during the event.", eventCfg, "FrostFlyers", "wind", "SFA_FrostFlyers")
		optToggle(Tabs.Events, "Frost Event: Go To Scope Line", "Frost Event only. Walks to the scope line while shooting flyers.", eventCfg, "FrostAutoGoToLine", "move-horizontal", "SFA_FrostLine")

		section(Tabs.Events, "Snow Globe Event")

		optToggle(Tabs.Events, "Snow Globe Event: Auto Hit", "Snow Globe Event only. Hits yetis and bugs during the wave stage.", eventCfg, "SnowGlobe", "globe", "SFA_SnowGlobe")
		optToggle(Tabs.Events, "Snow Globe Event: Boss Fight", "Snow Globe Event only. Also hits the yetis and the boss during the boss stage.", eventCfg, "SnowGlobeHitBossYetis", "sword", "SFA_GlobeYetis")
		optToggle(Tabs.Events, "Snow Globe Event: Dodge", "Snow Globe Event only. Moves you out of attack circles and lanes.", eventCfg, "SnowGlobeDodge", "shield", "SFA_GlobeDodge")

		SFA.start()
	else
		section(Tabs.Farm, "Unavailable")

		Tabs.Farm:Paragraph({
			Title = "Game files not found",
			Desc = "Join Snipe For Animals and run the script again.",
			Image = "triangle-alert",
			ImageSize = 34,
		})
	end

	---------------------------------------------------------------- UI: Keybinds
	section(Tabs.Keybinds, "How it works")

	Tabs.Keybinds:Paragraph({
		Title = "Keys",
		Desc = "Type a key next to a feature (F, G, X, RightShift, 5 ...) and press it to use that feature.\nLeave it empty to clear.",
		Image = "keyboard",
		ImageSize = 38,
	})

	section(Tabs.Keybinds, "Options")

	Tabs.Keybinds:Toggle({
		Title = "Key Notifications",
		Desc = "Show a short message when a key is used.",
		Icon = "bell",
		Default = KB.prefs.notify,
		Callback = function(value)
			KB.prefs.notify = value == true
			KB.saveBinds()
		end,
	})

	local bindInputs = {}

	Tabs.Keybinds:Button({
		Title = "Clear All Keybinds",
		Desc = "Removes every keybind.",
		Icon = "trash-2",
		Callback = function()
			for _, d in ipairs(KB.featureList) do
				KB.applyBind(d.id, "", true, true)

				local input = bindInputs[d.id]

				if input then
					pcall(function()
						input:Set("")
					end)
				end
			end

			KB.saveBinds()
			notify("Keybinds", "All keybinds cleared.", "check", 2)
		end,
	})

	local lastGroup = nil

	for _, d in ipairs(KB.featureList) do
		if d.group ~= lastGroup then
			lastGroup = d.group
			section(Tabs.Keybinds, d.group)
		end

		bindInputs[d.id] = Tabs.Keybinds:Input({
			Title = d.title,
			Desc = d.kind == "toggle" and "Toggle" or "Action",
			Type = "Input",
			Placeholder = "Key",
			Value = KB.bindText[d.id] or "",
			Callback = function(text)
				KB.applyBind(d.id, text)
			end,
		})

		task.wait(UI_BUILD_DELAY)
	end


	---------------------------------------------------------------- UI: Credits
	section(Tabs.Credits, "Credits")

	Tabs.Credits:Paragraph({
		Title = "Development",
		Desc = "Hub and UI: Kaiden Hub " .. VERSION .. "\nFarm logic: based on the Syntaxis Hub Snipe For Animals script\nUI Library: WindUI by Footagesus",
		Image = "users",
		ImageSize = 38,
	})

	Tabs.Credits:Button({
		Title = "Copy WindUI GitHub",
		Desc = "The UI library this hub is built on.",
		Icon = "github",
		Callback = function()
			local url = "https://github.com/Footagesus/WindUI"

			if KaidenCopyToClipboard(url) then
				notify("Credits", "GitHub link copied to clipboard!", "check", 3)
			else
				notify("Credits", "Copy this link: " .. url, "link", 10)
			end
		end,
	})
	---------------------------------------------------------------- default spot of WindUI's "Open Menu" button
	-- It starts at the top centre of the screen, right on top of the game's HUD (computers left, timer).
	-- Best effort: it is found by its text, moved to the left edge and made a bit smaller.
	-- It can still be dragged by its move icon.
	local openButtonMoved = false

	local function relocateOpenButton()
		if openButtonMoved then
			return true
		end

		for _, root in ipairs({ guiParent(), game:GetService("CoreGui"), LocalPlayer:FindFirstChild("PlayerGui") }) do
			if root and not openButtonMoved then
				pcall(function()
					for _, d in ipairs(root:GetDescendants()) do
						if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text == "Open Menu" then
							local top, cur = d, d

							for _ = 1, 8 do
								local parent = cur.Parent

								if not parent or not parent:IsA("GuiObject") then
									break
								end

								cur = parent

								local size = cur.AbsoluteSize

								if size.X > 0 and size.X <= 420 and size.Y <= 120 then
									top = cur
								end
							end

							top.AnchorPoint = Vector2.new(0, 0.5)
							top.Position = UDim2.new(0, 10, 0.42, 0)

							if not top:FindFirstChild("KaidenScale") then
								local scale = Instance.new("UIScale")
								scale.Name = "KaidenScale"
								scale.Scale = 0.85
								scale.Parent = top
							end

							openButtonMoved = true

							return
						end
					end
				end)
			end
		end

		return openButtonMoved
	end

	for _, delay in ipairs({ 1.5, 4, 10 }) do
		task.delay(delay, function()
			if alive() then
				relocateOpenButton()
			end
		end)
	end

	---------------------------------------------------------------- cleanup (window destroyed)
	local function cleanup()
		kaidenRuntime.alive = false
		kaidenRuntime.running = false

		for _, c in ipairs(conns) do
			pcall(function()
				c:Disconnect()
			end)
		end

		if SFA then
			pcall(SFA.stop)
		end

		pcall(KB.destroy)
	end

	kaidenRuntime.cleanup = cleanup

	pcall(function()
		Window:OnDestroy(cleanup)
	end)
end


local function fn39()
	local function fn40(arg)
		if type(arg) ~= "string" then
			return nil
		end
		local match = arg:match("^%s*(.-)%s*$")
		if match == "" then
			return ""
		end

		if match:match("^%d+$") then
			return "rbxassetid://" .. match
		end

		if match:match("^rbxassetid://") or match:match("^https?://") then
			return match
		end
		return nil
	end

	local tbl7 = {}

	for k in pairs(WindUI:GetThemes()) do
		table.insert(tbl7, k)
	end

	table.sort(tbl7)

	local nowUsingTheme = "Kaiden"
	task.wait(UI_BUILD_DELAY)

	Tabs.Settings:Section({ Title = "Theme / Background", TextXAlignment = "Center", TextSize = 17, Opened = true })

	local themeDropdown = Tabs.Settings:Dropdown({
		Title = "Select Theme",
		Flag = "Settings_Theme",
		Values = tbl7,
		Value = "Kaiden",
		Callback = function(arg)
			nowUsingTheme = arg
		end,
	})

	Tabs.Settings:Button({
		Title = "Apply Theme",
		Callback = function()
			if nowUsingTheme then
				WindUI:SetTheme(nowUsingTheme)
				WindUI:Notify({ Title = "Theme Applied", Content = "Now using theme: " .. nowUsingTheme, Duration = 2 })
			else
				WindUI:Notify({ Title = "Error", Content = "No theme selected!", Icon = "x", Duration = 2 })
			end
		end,
	})

	local function useTheme(name)
		nowUsingTheme = name

		pcall(function()
			WindUI:SetTheme(name)
		end)

		if themeDropdown then
			pcall(function()
				themeDropdown:Select(name)
			end)
		end

		WindUI:Notify({ Title = "Theme Applied", Content = "Now using theme: " .. name, Icon = "palette", Duration = 2 })
	end

	Tabs.Settings:Button({
		Title = "Next Theme",
		Desc = "Switches to the next theme in the list.",
		Icon = "arrow-right",
		Callback = function()
			local index = table.find(tbl7, nowUsingTheme) or 0

			useTheme(tbl7[index % #tbl7 + 1])
		end,
	})

	Tabs.Settings:Button({
		Title = "Random Theme",
		Desc = "Picks a random theme.",
		Icon = "shuffle",
		Callback = function()
			useTheme(tbl7[math.random(1, #tbl7)])
		end,
	})

	local tbl8 = {
		["No Background"] = "rbxassetid://0",
		Main = "rbxassetid://82503368188240",
		Extra = "rbxassetid://75141440720375",
		["Extra 1"] = "rbxassetid://131127340766745",
		Furina = "rbxassetid://133222171266319",
		["Extra 2"] = "rbxassetid://103408204293875",
	}

	local main = tbl8["No Background"]

	Tabs.Settings:Dropdown({
		Title = "Select Background",
		Flag = "Settings_Background",
		Values = { "No Background", "Main", "Extra", "Extra 1", "Extra 2", "Furina" },
		Value = "No Background",
		Callback = function(arg)
			main = tbl8[arg]

			pcall(function()
				Window:SetBackgroundImage(main)
			end)
		end,
	})

	Tabs.Settings:Input({
		Title = "Background ID / URL",
		Flag = "Settings_CustomBackground",
		Type = "Input",
		Placeholder = "rbxassetid://1234567890 or https://...",
		Callback = function(arg)
			local v9 = fn40(tostring(arg or ""))

			if v9 == nil then
				WindUI:Notify({
					Title = "Invalid URL",
					Content = "Use rbxassetid://<id> or https:// URL",
					Icon = "alert-triangle",
					Duration = 2,
				})

				return
			end

			if v9 == "" then
				return
			end
			main = v9

			pcall(function()
				Window:SetBackgroundImage(main)
			end)
		end,
	})

	task.wait(UI_BUILD_DELAY)

	Tabs.Settings:Section({ Title = "UI Size", TextXAlignment = "Center", TextSize = 17, Opened = true })

	do
		local ui = kaidenRuntime.uiSize
		local presets = {
			Small = { 500, 330 },
			Medium = { 620, 440 },
			Large = { 760, 520 },
			["Extra Large"] = { 900, 600 },
		}

		Tabs.Settings:Dropdown({
			Title = "UI Size Preset",
			Flag = "Settings_UISizePreset",
			Values = { "Small", "Medium", "Large", "Extra Large" },
			Value = "Medium",
			Callback = function(choice)
				local size = presets[choice]
				if not ui or not size or not ui.state.ready then
					return
				end
				ui.state.saved = Vector2.new(size[1], size[2])
				ui.apply(size[1], size[2])
				ui.persist()
			end,
		})

		Tabs.Settings:Button({
			Title = "Reset UI Size",
			Callback = function()
				if not ui then
					return
				end
				ui.state.saved = nil
				ui.state.scale = nil
				ui.apply(ui.defaultW, ui.defaultH)
				pcall(function()
					Window:SetUIScale(1)
				end)
				ui.persist()
				WindUI:Notify({ Title = "UI Size", Content = "Window size was reset", Duration = 2 })
			end,
		})

		task.delay(1.5, function()
			if ui then
				ui.state.ready = true
			end
		end)
	end

	Tabs.Settings:Divider()
	task.wait(UI_BUILD_DELAY)

	Tabs.Settings:Section({ Title = "Keybind", TextXAlignment = "Center", TextSize = 17, Opened = true })

	Tabs.Settings:Keybind({
		Title = "Keybind",
		Flag = "Settings_MenuKeybind",
		Value = "H",
		Callback = function()
			Window:Toggle()
		end,
	})

	Tabs.Settings:Divider()
	task.wait(UI_BUILD_DELAY)

	Tabs.Settings:Section({ Title = "Configs", TextXAlignment = "Center", TextSize = 17, Opened = true })
	local configManager = Window.ConfigManager
	local str = "default"
	local v9 = nil
	local v10 = nil
	local v11 = nil
	local str2 = "KaidenAutoLoad"
	local flag7 = false
	local str5 = "default"

	local function fn41(arg)
		local str6 = tostring(arg or ""):match("^%s*(.-)%s*$"):gsub("%.json$", ""):gsub("[^%w_%-]", "_"):gsub("_+", "_"):sub(1, 48)

		if str6 == "" then
			str6 = "default"
		end

		return str6
	end

	local function fn46(arg, arg2)
		if type(arg) ~= "table" then
			return false
		end

		if type(arg.CustomData) ~= "table" then
			arg.CustomData = {}
		end

		arg.CustomData[str2] = flag7 and fn41(str5) == fn41(arg2)
		return true
	end

	local function fn50()
		local tbl9 = {}
		local tbl10 = {}
		if type(configManager) ~= "table" or type(configManager.AllConfigs) ~= "function" then
			return tbl9
		end

		local ok, result = pcall(function()
			return configManager:AllConfigs()
		end)

		if ok and type(result) == "table" then
			for k, v12 in pairs(result) do
				if type(v12) ~= "string" then
					v12 = nil

					if type(k) == "string" then
						v12 = k
					end
				end

				if v12 then
					v12 = v12:match("([^/\\]+)$") or v12
					local v13 = fn41(v12)

					if not tbl10[v13] then
						tbl10[v13] = true
						table.insert(tbl9, v13)
					end
				end
			end
		end

		table.sort(tbl9)
		return tbl9
	end

	local function fn51()
		return fn50()
	end

	local function fn52(arg)
		local path = type(configManager) == "table" and type(configManager.Path) == "string" and configManager.Path or "WindUI/Kaiden_SFA/config/"

		if not path:match("[/\\]$") then
			path ..= "/"
		end

		return path .. fn41(arg) .. ".json"
	end

	local function fn53()
		local path = type(configManager) == "table" and type(configManager.Path) == "string" and configManager.Path or "WindUI/Kaiden_SFA/config/"

		if not path:match("[/\\]$") then
			path ..= "/"
		end

		return path .. "_kaiden_autoload.txt"
	end

	local function fn54()
		local match = fn53():match("^(.*)[/\\][^/\\]+$")
		if not match or match == "" then
			return true
		end

		if type(isfolder) == "function" then
			local ok, result = pcall(isfolder, match)
			if ok and result then
				return true
			end
		end

		if type(makefolder) ~= "function" then
			return false
		end
		return pcall(makefolder, match)
	end

	local function fn55(arg)
		if type(readfile) ~= "function" then
			return nil
		end
		local v12 = fn52(arg)

		if type(isfile) == "function" then
			local ok, result = pcall(isfile, v12)
			if not ok or not result then
				return nil
			end
		end

		local ok, result = pcall(readfile, v12)
		if not ok or type(result) ~= "string" then
			return nil
		end
		local ok2, result2 = pcall(HttpService.JSONDecode, HttpService, result)
		return ok2 and type(result2) == "table" and result2 or nil
	end

	local function fn56(arg, arg2)
		if type(writefile) ~= "function" or type(arg2) ~= "table" then
			return false
		end
		local ok, result = pcall(HttpService.JSONEncode, HttpService, arg2)
		if not ok then
			return false
		end
		return pcall(writefile, fn52(arg), result)
	end

	local function fn57(arg)
		if type(arg) ~= "string" then
			return nil
		end
		local match, v12 = arg:match("^%s*([01])%s*\r?\n%s*(.-)%s*$")
		if not match then
			return nil
		end
		local v13 = fn41(v12)
		if match ~= "1" or v13 == "None" or v13 == "Disabled" then
			return false, "default"
		end
		return true, v13
	end

	local function fn58(arg)
		if type(readfile) ~= "function" then
			return nil
		end

		if type(isfile) == "function" then
			local ok, result = pcall(isfile, arg)
			if not ok or not result then
				return nil
			end
		end

		local ok, result = pcall(readfile, arg)
		if not ok then
			return nil
		end
		return fn57(result)
	end

	local function fn59()
		if type(writefile) ~= "function" then
			return false
		end

		if not fn54() then
			return false
		end
		local flag8 = flag7 == true
		local str6 = flag8 and fn41(str5) or "default"
		return pcall(writefile, fn53(), (flag8 and "1" or "0") .. "\n" .. str6)
	end

	local function fn60(arg)
		local v12 = fn41(arg)

		for _, v13 in ipairs(fn50()) do
			if fn41(v13) == v12 then
				return true
			end
		end

		return false
	end

	local function fn61()
		flag7 = false
		str5 = "default"
		local txt, v12 = fn58(fn53())
		local flag8 = false

		if txt ~= nil then
			if txt and fn60(v12) then
				flag7 = true
				str5 = fn41(v12)
				v9 = str5
			elseif txt then
				fn59()
			end

			if flag8 then
				fn59()
			end

			return flag7
		end

		for _, v13 in ipairs(fn50()) do
			local v14 = fn55(v13)
			local custom = v14 and v14.__custom

			if type(custom) == "table" and custom[str2] == true then
				flag7 = true
				str5 = fn41(v13)
				v9 = str5
				fn59()
				return true
			end
		end

		return false
	end

	local function fn62()
		local v12 = flag7 and fn41(str5) or nil
		local flag8 = v12 == nil or fn60(v12)

		for _, v13 in ipairs(fn50()) do
			local v14 = fn55(v13)

			if v14 then
				if type(v14.__custom) ~= "table" then
					v14.__custom = {}
				end

				v14.__custom[str2] = v12 ~= nil and fn41(v13) == v12
				fn56(v13, v14)
			end
		end

		return fn59() and flag8
	end

	fn61()

	local function fn63(arg)
		local v12 = fn41(arg)

		for _, v13 in ipairs(fn50()) do
			if v13 == v12 then
				return true
			end
		end

		return false
	end

	local function fn64()
		local tbl9 = { "None" }

		for _, v12 in ipairs(fn50()) do
			table.insert(tbl9, v12)
		end

		local str6 = "None"

		if flag7 and fn63(str5) then
			str6 = fn41(str5)
		elseif flag7 then
			flag7 = false
			str5 = "default"
			fn62()
		end

		if v11 then
			pcall(function()
				v11:Refresh(tbl9)
			end)

			pcall(function()
				v11:Select(str6)
			end)
		end
	end

	local function fn65(arg)
		local v12 = fn51()
		arg = arg or v9
		arg = arg and fn41(arg) or nil
		local flag8 = false

		for _, v13 in ipairs(v12) do
			if v13 == arg then
				flag8 = true
				break
			end
		end

		v9 = flag8 and arg or v12[1]

		if v10 then
			pcall(function()
				v10:Refresh(v12)
			end)

			pcall(function()
				v10:Select(v9)
			end)
		end
	end

	local function fn66(arg)
		if type(configManager) ~= "table" or type(configManager.CreateConfig) ~= "function" then
			return nil
		end

		local ok, result = pcall(function()
			return configManager:CreateConfig(fn41(arg))
		end)

		return ok and result or nil
	end

	local function fn67(arg)
		if not arg then
			return false, "Config manager is unavailable"
		end

		local ok, result = pcall(function()
			return arg:Save()
		end)

		if ok and result ~= false then
			return true
		end

		if type(writefile) ~= "function" or type(arg.Path) ~= "string" or type(configManager) ~= "table" or type(configManager.Parser) ~= "table" then
			return false, tostring(result)
		end

		if type(Window.PendingFlags) == "table" and type(arg.Register) == "function" then
			for k, pendingFlag in pairs(Window.PendingFlags) do
				pcall(function()
					arg:Register(k, pendingFlag)
				end)
			end
		end

		local tbl9 = {
			__version = tonumber(arg.Version) or 1.2,
			__elements = {},
			__autoload = arg.AutoLoad == true,
			__custom = type(arg.CustomData) == "table" and arg.CustomData or {},
		}

		local v12 = pairs
		local elements = arg.Elements or {}

		for k, element in v12(elements) do
			local flag8 = type(element) == "table" and configManager.Parser[element.__type] or nil

			if flag8 and type(flag8.Save) == "function" then
				local ok2, result2 = pcall(flag8.Save, element)

				if ok2 then
					local HttpService2 = game:GetService("HttpService")

					if pcall(HttpService2.JSONEncode, HttpService2, result2) then
						tbl9.__elements[tostring(k)] = result2
					end
				end
			end
		end

		local HttpService2 = game:GetService("HttpService")
		local ok2, result2 = pcall(HttpService2.JSONEncode, HttpService2, tbl9)
		if not ok2 then
			return false, tostring(result2)
		end
		local ok3, result3 = pcall(writefile, arg.Path, result2)
		return ok3, ok3 and nil or tostring(result3)
	end

	Tabs.Settings:Input({
		Title = "Config Name",
		Value = "default",
		Placeholder = "default",
		Callback = function(arg)
			str = fn41(arg)
		end,
	})

	v10 = Tabs.Settings:Dropdown({
		Title = "Selected Config",
		Values = fn51(),
		Value = v9,
		AllowNone = true,
		Callback = function(arg)
			if arg then
				v9 = fn41(arg)
			else
				v9 = nil
			end
		end,
	})

	local function fn68()
		local str6 = flag7 and fn63(str5) and fn41(str5) or "None"
		local tbl9 = { "None" }

		for _, v12 in ipairs(fn50()) do
			table.insert(tbl9, v12)
		end

		v11 = Tabs.Settings:Dropdown({
			Title = "Auto Load Config",
			Values = tbl9,
			Value = str6,
			AllowNone = false,
			Callback = function(arg)
				if type(arg) == "table" then
					arg = arg[1] or next(arg)
				end

				local str7 = tostring(arg or "None")

				if str7 == "None" or str7 == "Disabled" then
					flag7 = false
					str5 = "default"
				else
					flag7 = true
					str5 = fn41(str7)
				end

				if not fn62() and flag7 then
					flag7 = false
					str5 = "default"
					task.defer(fn64)

					WindUI:Notify({
						Title = "Config Error",
						Content = "Executor file storage is unavailable",
						Icon = "x",
						Duration = 2,
					})
				end
			end,
		})
	end

	fn68()

	Tabs.Settings:Button({
		Title = "Save Config",
		Callback = function()
			local v12 = fn41(str)
			local v13 = fn66(v12)
			local v14 = fn46(v13, v12)
			local v15, v16 = fn67(v13)

			if v15 then
				v9 = v12
				fn65(v12)
				fn64()

				WindUI:Notify({
					Title = "Config Saved",
					Content = v14 and v12 or v12 .. " (custom data could not be saved)",
					Icon = v14 and "check" or "triangle-alert",
					Duration = 2,
				})
			else
				WindUI:Notify({
					Title = "Config Error",
					Content = "Could not save config: " .. tostring(v16 or "unknown error"),
					Icon = "x",
					Duration = 3,
				})
			end
		end,
	})

	Tabs.Settings:Button({
		Title = "Load Selected Config",
		Callback = function()
			if not v9 then
				WindUI:Notify({ Title = "Config Error", Content = "No config selected", Icon = "x", Duration = 2 })
				return
			end
			local v12 = fn41(v9)
			local v13 = fn66(v12)
			local result = nil
			local flag8 = false

			if v13 then
				flag8, result = pcall(function()
					return v13:Load()
				end)
			end

			if flag8 and result ~= false then

				if nowUsingTheme then
					pcall(function()
						WindUI:SetTheme(nowUsingTheme)
					end)
				end

				WindUI:Notify({ Title = "Config Loaded", Content = v12, Icon = "check", Duration = 2 })
			else
				WindUI:Notify({ Title = "Config Error", Content = "Could not load config", Icon = "x", Duration = 2 })
			end
		end,
	})

	Tabs.Settings:Button({
		Title = "Delete Selected Config",
		Callback = function()
			if not v9 then
				WindUI:Notify({ Title = "Config Error", Content = "No config selected", Icon = "x", Duration = 2 })
				return
			end
			local v12 = fn41(v9)
			local v13 = fn66(v12)
			local flag8 = flag7 and fn41(str5) == v12
			local result = nil
			local flag9 = false

			if v13 then
				flag9, result = pcall(function()
					return v13:Delete()
				end)
			end

			if flag9 and result == true then
				v9 = nil
				fn65(nil)

				if flag8 then
					flag7 = false
					str5 = "default"
				end

				fn64()
				WindUI:Notify({ Title = "Config Deleted", Content = v12, Icon = "trash-2", Duration = 2 })
			else
				WindUI:Notify({ Title = "Config Error", Content = "Could not delete config", Icon = "x", Duration = 2 })
			end
		end,
	})

	Tabs.Settings:Button({
		Title = "Refresh Config List",
		Callback = function()
			fn65(v9)
			fn64()
		end,
	})

	ApplyAutoLoadConfig = function()
		if not flag7 then
			return false
		end
		local v12 = fn41(str5)

		if v12 == "None" or v12 == "Disabled" then
			flag7 = false
			str5 = "default"
			fn62()
			fn64()
			return false
		end

		local v13 = fn66(v12)
		local result = nil
		local flag8 = false

		if v13 then
			flag8, result = pcall(function()
				return v13:Load()
			end)
		end

		if flag8 and result ~= false then

			v9 = v12
			fn65(v12)

			if nowUsingTheme then
				pcall(function()
					WindUI:SetTheme(nowUsingTheme)
				end)
			end

			fn64()
			WindUI:Notify({ Title = "Config Auto Loaded", Content = v12, Icon = "check", Duration = 2 })
			return true
		end

		flag7 = false
		str5 = "default"
		fn62()
		fn64()
		WindUI:Notify({ Title = "Config Error", Content = "Auto-load config not found: " .. v12, Icon = "x", Duration = 2 })
		return false
	end

	fn65(v9)
	fn64()
end

task.wait(UI_BUILD_DELAY)
fn39()

task.spawn(function()
	game:GetService("RunService").Heartbeat:Wait()

	if not kaidenRuntime.alive then
		return
	end

	if ApplyAutoLoadConfig then
		ApplyAutoLoadConfig()
	end

	WindUI:Notify({
		Title = "Welcome user!",
		Content = "Enjoy unlimited fun with us ^^",
		Icon = "check",
		Duration = 1.5,
	})
end)
