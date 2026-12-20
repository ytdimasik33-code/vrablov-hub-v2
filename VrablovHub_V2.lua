-- Vrablov Hub V2 | Complete Build with Gear on Every Mini-Button + X-Jump Count & Remove + Speed Gear Hold + Camera & Engine Fix + Smart Noclip Restore

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local StatsService = game:GetService("Stats")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local guiParent = playerGui
pcall(function()
	local cg = game:GetService("CoreGui")
	local probe = Instance.new("Folder")
	probe.Parent = cg
	probe:Destroy()
	guiParent = cg
end)

for _, parentObj in ipairs({ guiParent, playerGui }) do
	pcall(function()
		for _, g in ipairs(parentObj:GetChildren()) do
			if g.Name == "VrablovHub" then g:Destroy() end
		end
	end)
end

if _G.VrablovAimConn then pcall(function() _G.VrablovAimConn:Disconnect() end) _G.VrablovAimConn = nil end
if _G.VrablovSpeedLockConn then pcall(function() _G.VrablovSpeedLockConn:Disconnect() end) _G.VrablovSpeedLockConn = nil end
if _G.VrablovSpeedCharConn then pcall(function() _G.VrablovSpeedCharConn:Disconnect() end) _G.VrablovSpeedCharConn = nil end
if _G.VrablovNoclipConn then pcall(function() _G.VrablovNoclipConn:Disconnect() end) _G.VrablovNoclipConn = nil end

local logEntries = {}
local onLogAdded = nil
local function pushLog(level, msg)
	local line = string.format("[%s] [%s] %s", os.date("%H:%M:%S"), level, tostring(msg))
	table.insert(logEntries, line)
	if #logEntries > 300 then table.remove(logEntries, 1) end
	if onLogAdded then pcall(onLogAdded, line) end
end

local function copyToClipboardSafe(txt)
	local ok, called = pcall(function()
		if setclipboard then setclipboard(txt) return true
		elseif toclipboard then toclipboard(txt) return true end
		return false
	end)
	return (ok and called == true)
end

local function readClipboardSafe()
	local ok, val = pcall(function()
		if getclipboard then return getclipboard() end
		return ""
	end)
	return (ok and type(val) == "string") and val or ""
end

local function safeRun(fn)
	local ok, err = pcall(fn)
	if not ok then
		warn("[VrablovHub]", tostring(err))
		pushLog("ERR", tostring(err))
	end
	return ok
end

local HOME_SAVE_FILE = "VrablovHub_HomeScripts.json"
local LANG_SAVE_FILE = "VrablovHub_Lang.txt"

local function hasFileIO()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

local LANGUAGES = {
	{ code = "ru", native = "Русский" },
	{ code = "en", native = "English" },
	{ code = "ja", native = "日本語" },
	{ code = "es", native = "Español" },
	{ code = "fr", native = "Français" },
	{ code = "de", native = "Deutsch" },
	{ code = "zh", native = "中文 (简体)" },
	{ code = "ko", native = "한국어" },
	{ code = "pt", native = "Português" },
	{ code = "ar", native = "العربية" },
}

local TRANSLATIONS = {
	en = {
		execRun="▶ Execute", execClear="🗑 Clear", execPaste="📋 Paste", execRunClip="📋 Execute Clipboard",
		homeAddBtn="+ Add Script", homeSearchPh="Search saved scripts...",
		searchPh="Search scripts", filterBtn="••• Filter", fVerified="Verified only", fUniversal="Universal only",
		srvHop="⚡ Server Hop", noclip="🚫 Noclip", fly="✈ Fly", infJump="🦘 Infinite Jump",
		xJumpLbl="⚡ X-Jump", antiJump="🚫 Anti-Jump", wallhop="🧗 Auto Wallhop", esp="👁 ESP",
		fullbright="💡 Fullbright", speedLbl="⚡ Speed", aimLbl="🎯 Aimbot", tpBtn="🌀 Teleport Forward",
		camFixLbl="📷 Fix Camera", engFixLbl="🛠 Engine Fix",
		miniAim="🎯 Aimbot", miniFly="✈ Fly", miniNoclip="🚫 Noclip", miniXjump="⚡ X-Jump", miniSpeed="⚡ Speed", miniTp="🌀 TP Forward", miniCam="📷 Cam Fix", miniEng="🛠 Eng Fix",
		jobCopy="📋 Copy JobId", jobJoin="🚀 Join JobId", jobCopied="✓ Copied", jobCopyFail="✗ Clipboard unavailable",
	},
	ru = {
		execRun="▶ Выполнить", execClear="🗑 Очистить", execPaste="📋 Вставить", execRunClip="📋 Выполнить из буфера обмена",
		homeAddBtn="+ Добавить скрипт", homeSearchPh="Поиск по сохранённым...",
		searchPh="Поиск скриптов", filterBtn="••• Фильтр", fVerified="Только проверенные", fUniversal="Только универсальные",
		srvHop="⚡ Server Hop", noclip="🚫 Noclip", fly="✈ Fly", infJump="🦘 Infinite Jump",
		xJumpLbl="⚡ X-прыжок", antiJump="🚫 Anti-Jump", wallhop="🧗 Auto Wallhop", esp="👁 ESP",
		fullbright="💡 Fullbright", speedLbl="⚡ Speed", aimLbl="🎯 Аимбот", tpBtn="🌀 Телепорт вперёд",
		camFixLbl="📷 Фикс камеры", engFixLbl="🛠 Фикс движка",
		miniAim="🎯 Аимбот", miniFly="✈ Полёт", miniNoclip="🚫 Noclip", miniXjump="⚡ X-прыжок", miniSpeed="⚡ Speed", miniTp="🌀 ТП вперёд", miniCam="📷 Фикс камеры", miniEng="🛠 Фикс движка",
		jobCopy="📋 Копировать JobId", jobJoin="🚀 Зайти по JobId", jobCopied="✓ Скопировано", jobCopyFail="✗ Буфер недоступен",
	},
}

local function loadSavedLang()
	if hasFileIO() then
		local ok, raw = pcall(function() return isfile(LANG_SAVE_FILE) and readfile(LANG_SAVE_FILE) or nil end)
		if ok and type(raw) == "string" then
			local code = raw:gsub("%s+", ""):lower()
			for _, l in ipairs(LANGUAGES) do
				if l.code == code then return code end
			end
		end
	end
	return "ru"
end

local currentLang = loadSavedLang()
local langRefreshCallbacks = {}

local function tr(key)
	local d = TRANSLATIONS[currentLang]
	if d and d[key] then return d[key] end
	if TRANSLATIONS.ru[key] then return TRANSLATIONS.ru[key] end
	return TRANSLATIONS.en[key] or key
end

local function setLanguage(newCode)
	currentLang = newCode
	if hasFileIO() then pcall(function() writefile(LANG_SAVE_FILE, tostring(newCode)) end) end
	for _, fn in ipairs(langRefreshCallbacks) do pcall(fn) end
end

local function saveHomeToDisk(tbl)
	if not hasFileIO() then return false end
	return pcall(function() writefile(HOME_SAVE_FILE, HttpService:JSONEncode(tbl)) end)
end

local function loadHomeFromDisk()
	if not hasFileIO() then return nil end
	local ok, raw = pcall(function() return isfile(HOME_SAVE_FILE) and readfile(HOME_SAVE_FILE) or nil end)
	if not ok or type(raw) ~= "string" or raw == "" then return nil end
	local dOk, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
	return (dOk and type(decoded) == "table") and decoded or nil
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VrablovHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999999
ScreenGui.Parent = guiParent

local function makeMovable(obj, handle)
	obj.Active = true
	handle.Active = true
	local dragging, activeInput, dragStart, startPos, moved = false, nil, Vector2.zero, obj.Position, false

	local function onChanged(input)
		if dragging and input == activeInput and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
			if delta.Magnitude > 6 then moved = true end
			obj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end

	handle.InputBegan:Connect(function(input)
		if not dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging, activeInput, moved = true, input, false
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			startPos = obj.Position
		end
	end)

	handle.InputChanged:Connect(onChanged)
	UserInputService.InputChanged:Connect(onChanged)

	UserInputService.InputEnded:Connect(function(input)
		if dragging and input == activeInput then
			dragging, activeInput = false, nil
			task.delay(0.06, function() moved = false end)
		end
	end)

	return function() return moved end
end

local OpenBtn = Instance.new("TextButton")
OpenBtn.Name = "OpenBtn"
OpenBtn.Size = UDim2.new(0, 48, 0, 48)
OpenBtn.Position = UDim2.new(0.5, -24, 0, 12)
OpenBtn.BackgroundColor3 = Color3.fromRGB(18, 22, 34)
OpenBtn.Text = "V"
OpenBtn.TextColor3 = Color3.fromRGB(0, 175, 255)
OpenBtn.TextSize = 24
OpenBtn.Font = Enum.Font.GothamBold
OpenBtn.AutoButtonColor = true
OpenBtn.ZIndex = 300
OpenBtn.Parent = ScreenGui
Instance.new("UICorner", OpenBtn).CornerRadius = UDim.new(1, 0)
local openStroke = Instance.new("UIStroke", OpenBtn)
openStroke.Color = Color3.fromRGB(45, 115, 255)
openStroke.Thickness = 2
local wasOpenDragged = makeMovable(OpenBtn, OpenBtn)

local MiniButtonsHolder = Instance.new("Frame")
MiniButtonsHolder.Name = "MiniButtonsHolder"
MiniButtonsHolder.Size = UDim2.new(1, 0, 1, 0)
MiniButtonsHolder.BackgroundTransparency = 1
MiniButtonsHolder.Active = false
MiniButtonsHolder.ZIndex = 240
MiniButtonsHolder.Parent = ScreenGui

local MainOverlay = Instance.new("Frame")
MainOverlay.Name = "MainOverlay"
MainOverlay.Size = UDim2.new(1, 0, 1, 0)
MainOverlay.BackgroundColor3 = Color3.fromRGB(10, 14, 22)
MainOverlay.BackgroundTransparency = 0.08
MainOverlay.BorderSizePixel = 0
MainOverlay.Visible = false
MainOverlay.Active = true
MainOverlay.ZIndex = 50
MainOverlay.Parent = ScreenGui

local TopNavPill = Instance.new("Frame", MainOverlay)
TopNavPill.Size = UDim2.new(0, 372, 0, 46)
TopNavPill.Position = UDim2.new(0.5, -186, 0, 10)
TopNavPill.BackgroundColor3 = Color3.fromRGB(18, 24, 36)
TopNavPill.BackgroundTransparency = 0.1
TopNavPill.ZIndex = 70
Instance.new("UICorner", TopNavPill).CornerRadius = UDim.new(1, 0)
Instance.new("UIStroke", TopNavPill).Color = Color3.fromRGB(60, 72, 95)

local LeftStatusPill = Instance.new("Frame", MainOverlay)
LeftStatusPill.Size = UDim2.new(0, 160, 0, 26)
LeftStatusPill.Position = UDim2.new(0, 14, 0, 62)
LeftStatusPill.BackgroundColor3 = Color3.fromRGB(18, 24, 36)
LeftStatusPill.ZIndex = 65
Instance.new("UICorner", LeftStatusPill).CornerRadius = UDim.new(1, 0)
Instance.new("UIStroke", LeftStatusPill).Color = Color3.fromRGB(55, 65, 85)

local PingFpsLbl = Instance.new("TextLabel", LeftStatusPill)
PingFpsLbl.Size = UDim2.new(1, -12, 1, 0)
PingFpsLbl.Position = UDim2.new(0, 6, 0, 0)
PingFpsLbl.BackgroundTransparency = 1
PingFpsLbl.Text = "📶 -- ms  ⚡ -- FPS"
PingFpsLbl.TextColor3 = Color3.fromRGB(220, 230, 245)
PingFpsLbl.Font = Enum.Font.GothamBold
PingFpsLbl.TextSize = 11
PingFpsLbl.ZIndex = 66

local RightStatusPill = Instance.new("Frame", MainOverlay)
RightStatusPill.Size = UDim2.new(0, 160, 0, 26)
RightStatusPill.Position = UDim2.new(1, -174, 0, 62)
RightStatusPill.BackgroundColor3 = Color3.fromRGB(18, 24, 36)
RightStatusPill.ZIndex = 65
Instance.new("UICorner", RightStatusPill).CornerRadius = UDim.new(1, 0)
Instance.new("UIStroke", RightStatusPill).Color = Color3.fromRGB(55, 65, 85)

local TimeLbl = Instance.new("TextLabel", RightStatusPill)
TimeLbl.Size = UDim2.new(1, -12, 1, 0)
TimeLbl.Position = UDim2.new(0, 6, 0, 0)
TimeLbl.BackgroundTransparency = 1
TimeLbl.Text = "🕒 --:--  ⏳ 0m"
TimeLbl.TextColor3 = Color3.fromRGB(220, 230, 245)
TimeLbl.Font = Enum.Font.GothamBold
TimeLbl.TextSize = 11
TimeLbl.ZIndex = 66

local startTimeTick = tick()
local frameAccum, frameCount = 0, 0
RunService.RenderStepped:Connect(function(dt)
	if not MainOverlay.Visible then return end
	frameAccum += dt
	frameCount += 1
	if frameAccum >= 0.5 then
		local fps = math.floor(frameCount / frameAccum + 0.5)
		frameAccum, frameCount = 0, 0
		local ping = 0
		pcall(function() ping = math.floor(StatsService.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
		PingFpsLbl.Text = string.format("📶 %d ms  ⚡ %d FPS", ping, fps)
		local elapsedMin = math.floor((tick() - startTimeTick) / 60)
		TimeLbl.Text = string.format("🕒 %s  ⏳ %dm", os.date("%H:%M"), elapsedMin)
	end
end)

local ContentArea = Instance.new("Frame", MainOverlay)
ContentArea.Size = UDim2.new(1, -28, 1, -104)
ContentArea.Position = UDim2.new(0, 14, 0, 94)
ContentArea.BackgroundTransparency = 1
ContentArea.ZIndex = 55

local pages, tabButtons = {}, {}
local function createPage(name)
	local p = Instance.new("Frame", ContentArea)
	p.Name = name
	p.Size = UDim2.new(1, 0, 1, 0)
	p.BackgroundTransparency = 1
	p.Visible = false
	p.ZIndex = 56
	pages[name] = p
	return p
end

local pageHome     = createPage("Home")
local pageScript   = createPage("Script")
local pageSaved    = createPage("Saved")
local pageSearch   = createPage("Search")
local pageConsole  = createPage("Console")
local pageSettings = createPage("Settings")

local function selectTab(name)
	for k, p in pairs(pages) do p.Visible = (k == name) end
	for k, btn in pairs(tabButtons) do
		local active = (k == name)
		btn.BackgroundTransparency = active and 0 or 1
		btn.TextColor3 = active and Color3.new(1, 1, 1) or Color3.fromRGB(205, 215, 235)
	end
end

local CloseTopBtn = Instance.new("TextButton", TopNavPill)
CloseTopBtn.Size = UDim2.new(0, 36, 0, 36)
CloseTopBtn.Position = UDim2.new(0, 6, 0.5, -18)
CloseTopBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 58)
CloseTopBtn.Text = "×"
CloseTopBtn.TextColor3 = Color3.fromRGB(220, 225, 240)
CloseTopBtn.Font = Enum.Font.GothamBold
CloseTopBtn.TextSize = 20
CloseTopBtn.ZIndex = 72
Instance.new("UICorner", CloseTopBtn).CornerRadius = UDim.new(1, 0)
CloseTopBtn.MouseButton1Click:Connect(function() MainOverlay.Visible = false end)

local tabDefs = {
	{ key = "Home",     icon = "🏠", x = 52 },
	{ key = "Script",   icon = "⚡", x = 104 },
	{ key = "Saved",    icon = "🎮", x = 156 },
	{ key = "Search",   icon = "☁", x = 208 },
	{ key = "Console",  icon = ">_", x = 260 },
	{ key = "Settings", icon = "⚙",  x = 312 },
}

for _, def in ipairs(tabDefs) do
	local b = Instance.new("TextButton", TopNavPill)
	b.Size = UDim2.new(0, 44, 0, 36)
	b.Position = UDim2.new(0, def.x, 0.5, -18)
	b.BackgroundColor3 = Color3.fromRGB(0, 125, 255)
	b.BackgroundTransparency = 1
	b.Text = def.icon
	b.TextColor3 = Color3.fromRGB(205, 215, 235)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 15
	b.ZIndex = 72
	Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
	tabButtons[def.key] = b
	b.MouseButton1Click:Connect(function() selectTab(def.key) end)
end

local noclipOn, flyOn, infJumpOn = false, false, false
local xJumpEnabled, xJumpMaxCount, xJumpAirUsed = false, 2, 0
local antiJumpOn, wallHopOn, espOn, fullbrightOn = false, false, false, false
local speedEnabled, speedValue, speedHoldLock = false, 32, true
local autoCamFixOn = false
local autoEngineFixOn = false
local teleportStuds = 12
local aimOn = false
local aimModes = { "Closest", "Farthest", "Random" }
local aimModeIndex = 1
local aimTargetMode = aimModes[aimModeIndex]

local noclipSavedCollide = {}

local function isAccessoryPart(part)
	return part:FindFirstAncestorOfClass("Accessory") ~= nil
end

local function applyNoclipState(enabled)
	if _G.VrablovNoclipConn then
		pcall(function() _G.VrablovNoclipConn:Disconnect() end)
		_G.VrablovNoclipConn = nil
	end

	local char = player.Character
	if enabled then
		table.clear(noclipSavedCollide)
		if char then
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") then
					noclipSavedCollide[p] = p.CanCollide
					if p.CanCollide then
						p.CanCollide = false
					end
				end
			end
		end
		_G.VrablovNoclipConn = RunService.Stepped:Connect(function()
			local curChar = player.Character
			if not curChar then return end
			for _, p in ipairs(curChar:GetDescendants()) do
				if p:IsA("BasePart") then
					if noclipSavedCollide[p] == nil then
						noclipSavedCollide[p] = p.CanCollide
					end
					if p.CanCollide then
						p.CanCollide = false
					end
				end
			end
		end)
	else
		if char then
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
					local prev = noclipSavedCollide[p]
					if prev ~= nil then
						p.CanCollide = prev
					elseif isAccessoryPart(p) then
						p.CanCollide = false
					end
				end
			end
		end
		table.clear(noclipSavedCollide)
	end
end

local function fixCameraNow()
	local cam = workspace.CurrentCamera
	if not cam then
		cam = Instance.new("Camera")
		cam.Name = "Camera"
		cam.Parent = workspace
		workspace.CurrentCamera = cam
	end
	cam.CameraType = Enum.CameraType.Custom
	cam.FieldOfView = 70
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum then
		cam.CameraSubject = hum
	elseif root then
		cam.CameraSubject = root
	end
	player.CameraMode = Enum.CameraMode.Classic
	player.CameraMinZoomDistance = 0.5
	player.CameraMaxZoomDistance = 400
	pushLog("OK", "Camera fixed")
end

local function fixEngineNow()
	local char = player.Character
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")

	if hum and hum.Health > 0 then
		hum.PlatformStand = false
		hum.Sit = false
		hum.AutoRotate = true
		if hum.UseJumpPower then
			if hum.JumpPower <= 0 then hum.JumpPower = 50 end
		else
			if hum.JumpHeight <= 0 then hum.JumpHeight = 7.2 end
		end
		local st = hum:GetState()
		if st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown then
			pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
		end
		if speedEnabled and not flyOn then
			hum.WalkSpeed = speedValue
		elseif hum.WalkSpeed <= 0 then
			hum.WalkSpeed = 16
		end
	end

	for _, obj in ipairs(char:GetDescendants()) do
		if obj:IsA("BasePart") then
			if not noclipOn then
				local prev = noclipSavedCollide[obj]
				if prev ~= nil then
					obj.CanCollide = prev
				elseif isAccessoryPart(obj) then
					obj.CanCollide = false
				elseif obj.Name ~= "HumanoidRootPart" then
					obj.CanCollide = true
				end
			end
			obj.Anchored = false
			obj.AssemblyAngularVelocity = Vector3.zero
			if obj.AssemblyLinearVelocity.Magnitude > 350 then
				obj.AssemblyLinearVelocity = Vector3.zero
			end
		elseif obj:IsA("BodyVelocity") or obj:IsA("BodyGyro") or obj:IsA("BodyPosition") or obj:IsA("LinearVelocity") or obj:IsA("AngularVelocity") then
			if not flyOn then
				pcall(function() obj:Destroy() end)
			end
		end
	end

	if root then
		root.Anchored = false
		root.AssemblyAngularVelocity = Vector3.zero
	end

	pcall(function()
		workspace.Gravity = 196.2
	end)

	pushLog("OK", "Engine fixed")
end

local function bindSpeedLockToHumanoid(hum)
	if _G.VrablovSpeedLockConn then
		pcall(function() _G.VrablovSpeedLockConn:Disconnect() end)
		_G.VrablovSpeedLockConn = nil
	end
	if not hum or not hum:IsA("Humanoid") then return end
	if speedEnabled and not flyOn and hum.WalkSpeed ~= speedValue then
		hum.WalkSpeed = speedValue
	end
	_G.VrablovSpeedLockConn = hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
		if speedEnabled and speedHoldLock and not flyOn and hum.Health > 0 and hum.WalkSpeed ~= speedValue then
			hum.WalkSpeed = speedValue
		end
	end)
end

local function bindSpeedCharacter(char)
	if not char then return end
	table.clear(noclipSavedCollide)
	local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 10)
	if hum then bindSpeedLockToHumanoid(hum) end
	if noclipOn then
		applyNoclipState(true)
	end
	if autoCamFixOn then
		task.defer(fixCameraNow)
	end
	if autoEngineFixOn then
		task.defer(fixEngineNow)
	end
end

if player.Character then
	task.spawn(bindSpeedCharacter, player.Character)
end
_G.VrablovSpeedCharConn = player.CharacterAdded:Connect(function(char)
	task.spawn(bindSpeedCharacter, char)
end)

local function executeLuaCode(srcText)
	local trimmed = tostring(srcText or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if trimmed == "" then pushLog("WARN", "Empty script"); return false end
	if not loadstring then pushLog("ERR", "loadstring unsupported"); return false end
	local fn, compileErr = loadstring(trimmed)
	if not fn then pushLog("ERR", "Compile: " .. tostring(compileErr)); return false end
	local ok, runErr = pcall(fn)
	if ok then pushLog("OK", "Executed"); return true end
	pushLog("ERR", "Runtime: " .. tostring(runErr))
	return false
end

local QUICK_HUBS = {
	{ name = "Infinite Yield", url = "https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source" },
	{ name = "Nameless Admin", url = "https://raw.githubusercontent.com/FilteringEnabled/NamelessAdmin/main/Source" },
}

local function runQuickHub(hub)
	pushLog("INFO", "Загрузка " .. hub.name .. "...")
	local ok, src = pcall(function() return game:HttpGet(hub.url) end)
	if not ok or type(src) ~= "string" or src == "" then
		pushLog("ERR", "Не удалось скачать " .. hub.name .. ": " .. tostring(src))
		return
	end
	executeLuaCode(src)
end

local savedScripts = loadHomeFromDisk() or {}
local rebuildSavedList = function() end
local editorBoxRef = nil

local function addSavedScriptEntry(scriptName, scriptCode)
	local cTxt = tostring(scriptCode or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if cTxt == "" then return false end
	local nTxt = tostring(scriptName or ""):gsub("^%s+", ""):gsub("%s+$", "")
	table.insert(savedScripts, { name = (nTxt ~= "" and nTxt or ("Script #" .. tostring(#savedScripts + 1))), code = cTxt })
	saveHomeToDisk(savedScripts)
	rebuildSavedList()
	return true
end

local function teleportForward()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local dir = root.CFrame.LookVector
	local flat = Vector3.new(dir.X, 0, dir.Z)
	if flat.Magnitude < 0.01 then flat = Vector3.new(0, 0, -1) end
	root.CFrame = root.CFrame + flat.Unit * math.clamp(teleportStuds, 1, 500)
end

-- === МЕНЮ НАСТРОЕК ДЛЯ КОНКРЕТНОЙ МИНИ-КНОПКИ (ПО ШЕСТЕРЁНКЕ СПРАВА) ===
local activeMiniMenu = nil
local function closeMiniMenu()
	if activeMiniMenu and activeMiniMenu.Parent then activeMiniMenu:Destroy() end
	activeMiniMenu = nil
end

local function openMiniButtonGear(miniContainer, kind)
	if activeMiniMenu and activeMiniMenu.Name == ("MiniGear_" .. tostring(miniContainer)) then
		closeMiniMenu()
		return
	end
	closeMiniMenu()

	local hasJumpField = (kind == "xjump")
	local hasSpeedField = (kind == "speed")
	local extraH = (hasJumpField or hasSpeedField) and 86 or 0
	local menu = Instance.new("Frame", ScreenGui)
	menu.Name = "MiniGear_" .. tostring(miniContainer)
	menu.Size = UDim2.new(0, 244, 0, 96 + extraH)
	menu.Position = UDim2.new(0.5, -122, 0.35, 0)
	menu.BackgroundColor3 = Color3.fromRGB(18, 24, 36)
	menu.ZIndex = 360
	Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 12)
	Instance.new("UIStroke", menu).Color = Color3.fromRGB(0, 125, 255)
	activeMiniMenu = menu

	local title = Instance.new("TextLabel", menu)
	title.Size = UDim2.new(1, -40, 0, 28)
	title.Position = UDim2.new(0, 12, 0, 6)
	title.BackgroundTransparency = 1
	title.Text = "⚙ Настройки кнопки"
	title.TextColor3 = Color3.fromRGB(160, 215, 255)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 12
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 361

	local closeB = Instance.new("TextButton", menu)
	closeB.Size = UDim2.new(0, 26, 0, 26)
	closeB.Position = UDim2.new(1, -32, 0, 7)
	closeB.BackgroundColor3 = Color3.fromRGB(36, 42, 58)
	closeB.Text = "×"
	closeB.TextColor3 = Color3.new(1, 1, 1)
	closeB.Font = Enum.Font.GothamBold
	closeB.TextSize = 15
	closeB.ZIndex = 362
	Instance.new("UICorner", closeB).CornerRadius = UDim.new(1, 0)
	closeB.MouseButton1Click:Connect(closeMiniMenu)

	local yOff = 40
	if hasJumpField then
		local jumpBox = Instance.new("TextBox", menu)
		jumpBox.Size = UDim2.new(1, -24, 0, 34)
		jumpBox.Position = UDim2.new(0, 12, 0, yOff)
		jumpBox.BackgroundColor3 = Color3.fromRGB(12, 16, 26)
		jumpBox.Text = (xJumpMaxCount == math.huge) and "inf" or tostring(xJumpMaxCount)
		jumpBox.PlaceholderText = "Кол-во X-прыжков (1..inf)"
		jumpBox.TextColor3 = Color3.new(1, 1, 1)
		jumpBox.Font = Enum.Font.Code
		jumpBox.TextSize = 12
		jumpBox.ZIndex = 361
		Instance.new("UICorner", jumpBox).CornerRadius = UDim.new(0, 8)
		jumpBox.FocusLost:Connect(function()
			local raw = jumpBox.Text:lower():gsub("%s+", "")
			if raw == "inf" or raw == "∞" then
				xJumpMaxCount = math.huge
				jumpBox.Text = "inf"
			else
				local n = tonumber(raw)
				xJumpMaxCount = math.max(1, math.floor(n or 2))
				jumpBox.Text = tostring(xJumpMaxCount)
			end
			xJumpAirUsed = 0
		end)
		yOff += 42
	elseif hasSpeedField then
		local spBox = Instance.new("TextBox", menu)
		spBox.Size = UDim2.new(1, -24, 0, 34)
		spBox.Position = UDim2.new(0, 12, 0, yOff)
		spBox.BackgroundColor3 = Color3.fromRGB(12, 16, 26)
		spBox.Text = tostring(speedValue)
		spBox.PlaceholderText = "Скорость (0..500)"
		spBox.TextColor3 = Color3.new(1, 1, 1)
		spBox.Font = Enum.Font.Code
		spBox.TextSize = 12
		spBox.ZIndex = 361
		Instance.new("UICorner", spBox).CornerRadius = UDim.new(0, 8)
		spBox.FocusLost:Connect(function()
			local n = tonumber(spBox.Text)
			if n then speedValue = math.clamp(n, 0, 500) end
			spBox.Text = tostring(speedValue)
			speedEnabled = true
			if player.Character then bindSpeedCharacter(player.Character) end
			for _, fn in ipairs(langRefreshCallbacks) do pcall(fn) end
		end)
		yOff += 42

		local holdBtn = Instance.new("TextButton", menu)
		holdBtn.Size = UDim2.new(1, -24, 0, 32)
		holdBtn.Position = UDim2.new(0, 12, 0, yOff)
		holdBtn.BackgroundColor3 = speedHoldLock and Color3.fromRGB(36, 110, 62) or Color3.fromRGB(80, 38, 48)
		holdBtn.Text = speedHoldLock and "🔒 Удержание скорости: ВКЛ" or "🔓 Удержание скорости: ВЫКЛ"
		holdBtn.TextColor3 = Color3.new(1, 1, 1)
		holdBtn.Font = Enum.Font.GothamBold
		holdBtn.TextSize = 11
		holdBtn.ZIndex = 361
		Instance.new("UICorner", holdBtn).CornerRadius = UDim.new(0, 8)
		holdBtn.MouseButton1Click:Connect(function()
			speedHoldLock = not speedHoldLock
			holdBtn.BackgroundColor3 = speedHoldLock and Color3.fromRGB(36, 110, 62) or Color3.fromRGB(80, 38, 48)
			holdBtn.Text = speedHoldLock and "🔒 Удержание скорости: ВКЛ" or "🔓 Удержание скорости: ВЫКЛ"
		end)
		yOff += 40
	end

	local removeBtn = Instance.new("TextButton", menu)
	removeBtn.Size = UDim2.new(1, -24, 0, 36)
	removeBtn.Position = UDim2.new(0, 12, 0, yOff)
	removeBtn.BackgroundColor3 = Color3.fromRGB(120, 32, 46)
	removeBtn.Text = "🗑 Убрать эту кнопочку"
	removeBtn.TextColor3 = Color3.new(1, 1, 1)
	removeBtn.Font = Enum.Font.GothamBold
	removeBtn.TextSize = 12
	removeBtn.ZIndex = 361
	Instance.new("UICorner", removeBtn).CornerRadius = UDim.new(1, 0)
	removeBtn.MouseButton1Click:Connect(function()
		if miniContainer and miniContainer.Parent then miniContainer:Destroy() end
		closeMiniMenu()
		pushLog("INFO", "Мини-кнопка удалена: " .. kind)
	end)
end

-- === НЕЗАВИСИМЫЕ МИНИ-КНОПКИ С ШЕСТЕРЁНКОЙ СПРАВА ===
local miniCount = 0
local miniContainersByKind = {}
local toggleHandlers = {}

local function spawnMiniButton(kind)
	miniCount += 1
	local holder = Instance.new("Frame", MiniButtonsHolder)
	holder.Name = "MiniHolder_" .. kind .. "_" .. tostring(miniCount)
	holder.Size = UDim2.new(0, 166, 0, 38)
	holder.Position = UDim2.new(0.5, -83, 0.25, 0)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 245

	local btn = Instance.new("TextButton", holder)
	btn.Size = UDim2.new(1, -42, 1, 0)
	btn.BackgroundColor3 = Color3.fromRGB(20, 26, 38)
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.ZIndex = 246
	Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
	local stroke = Instance.new("UIStroke", btn)
	stroke.Color = Color3.fromRGB(0, 125, 255)
	stroke.Thickness = 1.5

	local gear = Instance.new("TextButton", holder)
	gear.Size = UDim2.new(0, 38, 1, 0)
	gear.Position = UDim2.new(1, -38, 0, 0)
	gear.BackgroundColor3 = Color3.fromRGB(30, 38, 56)
	gear.Text = "⚙"
	gear.TextColor3 = Color3.fromRGB(220, 232, 255)
	gear.Font = Enum.Font.GothamBold
	gear.TextSize = 15
	gear.ZIndex = 247
	Instance.new("UICorner", gear).CornerRadius = UDim.new(1, 0)
	Instance.new("UIStroke", gear).Color = Color3.fromRGB(65, 80, 110)

	miniContainersByKind[kind] = miniContainersByKind[kind] or {}
	table.insert(miniContainersByKind[kind], holder)

	local wasDragged = makeMovable(holder, btn)
	local function refreshLabel()
		if not holder.Parent then return end
		if kind == "tp" then
			btn.Text = tr("miniTp") .. " (" .. tostring(teleportStuds) .. ")"
			return
		end
		if kind == "camfix" then
			btn.Text = tr("miniCam") .. (autoCamFixOn and " [AUTO]" or "")
			btn.BackgroundColor3 = autoCamFixOn and Color3.fromRGB(0, 125, 255) or Color3.fromRGB(20, 26, 38)
			return
		end
		if kind == "engfix" then
			btn.Text = tr("miniEng") .. (autoEngineFixOn and " [AUTO]" or "")
			btn.BackgroundColor3 = autoEngineFixOn and Color3.fromRGB(0, 125, 255) or Color3.fromRGB(20, 26, 38)
			return
		end
		if kind == "speed" then
			btn.Text = tr("miniSpeed") .. " " .. tostring(speedValue) .. (speedEnabled and " [ON]" or " [OFF]")
			btn.BackgroundColor3 = speedEnabled and Color3.fromRGB(0, 125, 255) or Color3.fromRGB(20, 26, 38)
			return
		end
		local active = (kind == "aim" and aimOn)
			or (kind == "fly" and flyOn)
			or (kind == "noclip" and noclipOn)
			or (kind == "xjump" and xJumpEnabled)
		local base = (kind == "aim" and tr("miniAim"))
			or (kind == "fly" and tr("miniFly"))
			or (kind == "xjump" and tr("miniXjump"))
			or tr("miniNoclip")
		btn.Text = base .. (active and " [ON]" or " [OFF]")
		btn.BackgroundColor3 = active and Color3.fromRGB(0, 125, 255) or Color3.fromRGB(20, 26, 38)
	end
	refreshLabel()
	table.insert(langRefreshCallbacks, refreshLabel)

	btn.MouseButton1Click:Connect(function()
		if wasDragged() then return end
		if kind == "tp" then teleportForward(); return end
		if kind == "camfix" then fixCameraNow(); refreshLabel(); return end
		if kind == "engfix" then fixEngineNow(); refreshLabel(); return end
		if kind == "aim" then aimOn = not aimOn
		elseif kind == "fly" then flyOn = not flyOn
		elseif kind == "noclip" then
			noclipOn = not noclipOn
			applyNoclipState(noclipOn)
		elseif kind == "xjump" then xJumpEnabled = not xJumpEnabled xJumpAirUsed = 0
		elseif kind == "speed" then
			speedEnabled = not speedEnabled
			if speedEnabled and player.Character then bindSpeedCharacter(player.Character) end
		end
		if toggleHandlers[kind] then toggleHandlers[kind]() end
		refreshLabel()
	end)

	gear.MouseButton1Click:Connect(function()
		openMiniButtonGear(holder, kind)
	end)
end

local function removeMiniButton(kind)
	local list = miniContainersByKind[kind]
	if not list then return false end
	for i = #list, 1, -1 do
		local h = list[i]
		table.remove(list, i)
		if h and h.Parent then
			h:Destroy()
			pushLog("INFO", "Убрана мини-кнопка: " .. kind)
			return true
		end
	end
	return false
end

-- 1. РЕДАКТОР (ДОМИК)
safeRun(function()
	local editorScroll = Instance.new("ScrollingFrame", pageHome)
	editorScroll.Size = UDim2.new(1, 0, 1, -54)
	editorScroll.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
	editorScroll.BorderSizePixel = 0
	editorScroll.ScrollBarThickness = 5
	editorScroll.CanvasSize = UDim2.new(0, 0, 0, 400)
	editorScroll.ZIndex = 57
	Instance.new("UICorner", editorScroll).CornerRadius = UDim.new(0, 12)
	Instance.new("UIStroke", editorScroll).Color = Color3.fromRGB(40, 50, 72)

	local editorBox = Instance.new("TextBox", editorScroll)
	editorBox.Size = UDim2.new(1, -20, 1, -20)
	editorBox.Position = UDim2.new(0, 10, 0, 10)
	editorBox.BackgroundTransparency = 1
	editorBox.MultiLine = true
	editorBox.ClearTextOnFocus = false
	editorBox.Active = true
	editorBox.TextEditable = true
	editorBox.TextXAlignment = Enum.TextXAlignment.Left
	editorBox.TextYAlignment = Enum.TextYAlignment.Top
	editorBox.PlaceholderText = 'loadstring(game:HttpGet("..."))()'
	editorBox.Text = ""
	editorBox.TextColor3 = Color3.fromRGB(235, 240, 255)
	editorBox.Font = Enum.Font.Code
	editorBox.TextSize = 13
	editorBox.TextWrapped = true
	editorBox.ZIndex = 58
	editorBoxRef = editorBox

	local barScroll = Instance.new("ScrollingFrame", pageHome)
	barScroll.Size = UDim2.new(1, 0, 0, 46)
	barScroll.Position = UDim2.new(0, 0, 1, -46)
	barScroll.BackgroundTransparency = 1
	barScroll.ScrollBarThickness = 4
	barScroll.CanvasSize = UDim2.new(0, 1140, 0, 0)
	barScroll.ZIndex = 57

	local barLayout = Instance.new("UIListLayout", barScroll)
	barLayout.FillDirection = Enum.FillDirection.Horizontal
	barLayout.Padding = UDim.new(0, 8)
	barLayout.VerticalAlignment = Enum.VerticalAlignment.Center

	local function makeBarBtn(txt, w, bg)
		local b = Instance.new("TextButton", barScroll)
		b.Size = UDim2.new(0, w, 0, 36)
		b.BackgroundColor3 = bg or Color3.fromRGB(28, 34, 48)
		b.Text = txt
		b.TextColor3 = Color3.new(1, 1, 1)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 12
		b.ZIndex = 58
		Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
		Instance.new("UIStroke", b).Color = Color3.fromRGB(60, 72, 95)
		return b
	end

	local execB = makeBarBtn(tr("execRun"), 125, Color3.fromRGB(30, 38, 56))
	local clrB  = makeBarBtn(tr("execClear"), 115)
	local pstB  = makeBarBtn(tr("execPaste"), 115)
	local clipB = makeBarBtn(tr("execRunClip"), 215)
	local iyB   = makeBarBtn("⚡ Infinite Yield", 155, Color3.fromRGB(24, 44, 72))
	local naB   = makeBarBtn("🛡 Nameless Admin", 165, Color3.fromRGB(24, 44, 72))
	local addQ  = makeBarBtn("➕ В сохранённые", 160, Color3.fromRGB(0, 125, 255))

	execB.MouseButton1Click:Connect(function() executeLuaCode(editorBox.Text) end)
	clrB.MouseButton1Click:Connect(function() editorBox.Text = "" end)
	pstB.MouseButton1Click:Connect(function() editorBox.Text = readClipboardSafe() end)
	clipB.MouseButton1Click:Connect(function() executeLuaCode(readClipboardSafe()) end)
	iyB.MouseButton1Click:Connect(function() runQuickHub(QUICK_HUBS[1]) end)
	naB.MouseButton1Click:Connect(function() runQuickHub(QUICK_HUBS[2]) end)
	addQ.MouseButton1Click:Connect(function()
		local src = editorBox.Text ~= "" and editorBox.Text or readClipboardSafe()
		if addSavedScriptEntry("Quick #" .. tostring(#savedScripts + 1), src) then
			pushLog("OK", "Добавлено в сохранённые")
		else
			pushLog("WARN", "Нет кода для сохранения")
		end
	end)
end)

-- 2. ФУНКЦИИ + ШЕСТЕРЁНКИ + ТП ВПЕРЁД + ЛАГ 1С + ФИКС КАМЕРЫ + ФИКС ДВИЖКА
safeRun(function()
	local Scroll = Instance.new("ScrollingFrame", pageScript)
	Scroll.Size = UDim2.new(1, 0, 1, 0)
	Scroll.BackgroundTransparency = 1
	Scroll.BorderSizePixel = 0
	Scroll.ScrollBarThickness = 5
	Scroll.CanvasSize = UDim2.new(0, 0, 0, 880)
	Scroll.ZIndex = 57

	local grid = Instance.new("UIGridLayout", Scroll)
	grid.CellSize = UDim2.new(0.49, 0, 0, 48)
	grid.CellPadding = UDim2.new(0.02, 0, 0, 10)
	grid.SortOrder = Enum.SortOrder.LayoutOrder

	local activeGearPopup = nil
	local function closeGearPopup()
		if activeGearPopup and activeGearPopup.Parent then activeGearPopup:Destroy() end
		activeGearPopup = nil
	end

	local function openFeatureGear(kind)
		if activeGearPopup and activeGearPopup.Name == ("Gear_" .. kind) then closeGearPopup(); return end
		closeGearPopup()

		local extraH = (kind == "xjump" or kind == "aim") and 44 or (kind == "speed" and 86 or 0)
		local popup = Instance.new("Frame", pageScript)
		popup.Name = "Gear_" .. kind
		popup.Size = UDim2.new(0, 268, 0, 132 + extraH)
		popup.Position = UDim2.new(0.5, -134, 0, 18)
		popup.BackgroundColor3 = Color3.fromRGB(20, 26, 38)
		popup.ZIndex = 160
		Instance.new("UICorner", popup).CornerRadius = UDim.new(0, 12)
		Instance.new("UIStroke", popup).Color = Color3.fromRGB(0, 125, 255)
		activeGearPopup = popup

		local title = Instance.new("TextLabel", popup)
		title.Size = UDim2.new(1, -42, 0, 28)
		title.Position = UDim2.new(0, 12, 0, 6)
		title.BackgroundTransparency = 1
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Font = Enum.Font.GothamBold
		title.TextSize = 12
		title.TextColor3 = Color3.fromRGB(160, 215, 255)
		title.ZIndex = 161

		local closeB = Instance.new("TextButton", popup)
		closeB.Size = UDim2.new(0, 28, 0, 28)
		closeB.Position = UDim2.new(1, -34, 0, 6)
		closeB.BackgroundColor3 = Color3.fromRGB(36, 42, 58)
		closeB.Text = "×"
		closeB.TextColor3 = Color3.new(1, 1, 1)
		closeB.Font = Enum.Font.GothamBold
		closeB.TextSize = 16
		closeB.ZIndex = 162
		Instance.new("UICorner", closeB).CornerRadius = UDim.new(1, 0)
		closeB.MouseButton1Click:Connect(closeGearPopup)

		if kind == "xjump" then
			title.Text = "⚡ X-прыжок: сколько прыжков"
			local countBox = Instance.new("TextBox", popup)
			countBox.Size = UDim2.new(1, -24, 0, 32)
			countBox.Position = UDim2.new(0, 12, 0, 40)
			countBox.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
			countBox.Text = (xJumpMaxCount == math.huge) and "inf" or tostring(xJumpMaxCount)
			countBox.TextColor3 = Color3.new(1, 1, 1)
			countBox.Font = Enum.Font.Code
			countBox.TextSize = 12
			countBox.ZIndex = 161
			Instance.new("UICorner", countBox).CornerRadius = UDim.new(0, 8)
			countBox.FocusLost:Connect(function()
				local raw = countBox.Text:lower():gsub("%s+", "")
				if raw == "inf" or raw == "∞" then
					xJumpMaxCount = math.huge
					countBox.Text = "inf"
				else
					local n = tonumber(raw)
					xJumpMaxCount = math.max(1, math.floor(n or 2))
					countBox.Text = tostring(xJumpMaxCount)
				end
				xJumpAirUsed = 0
			end)
		elseif kind == "aim" then
			title.Text = "🎯 Аимбот: выбор игроков"
			local modeBtn = Instance.new("TextButton", popup)
			modeBtn.Size = UDim2.new(1, -24, 0, 32)
			modeBtn.Position = UDim2.new(0, 12, 0, 40)
			modeBtn.BackgroundColor3 = Color3.fromRGB(30, 38, 56)
			modeBtn.TextColor3 = Color3.new(1, 1, 1)
			modeBtn.Font = Enum.Font.GothamBold
			modeBtn.TextSize = 12
			modeBtn.ZIndex = 161
			Instance.new("UICorner", modeBtn).CornerRadius = UDim.new(0, 8)
			local function paintMode()
				local labels = { Closest = "По близости", Farthest = "По дальности", Random = "Рандом" }
				modeBtn.Text = "Режим: " .. (labels[aimTargetMode] or aimTargetMode)
			end
			paintMode()
			modeBtn.MouseButton1Click:Connect(function()
				aimModeIndex = (aimModeIndex % #aimModes) + 1
				aimTargetMode = aimModes[aimModeIndex]
				paintMode()
			end)
		elseif kind == "speed" then
			title.Text = "⚡ Speed: настройка и удержание"
			local spBox = Instance.new("TextBox", popup)
			spBox.Size = UDim2.new(1, -24, 0, 32)
			spBox.Position = UDim2.new(0, 12, 0, 40)
			spBox.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
			spBox.Text = tostring(speedValue)
			spBox.PlaceholderText = "Скорость (0..500)"
			spBox.TextColor3 = Color3.new(1, 1, 1)
			spBox.Font = Enum.Font.Code
			spBox.TextSize = 12
			spBox.ZIndex = 161
			Instance.new("UICorner", spBox).CornerRadius = UDim.new(0, 8)
			spBox.FocusLost:Connect(function()
				local n = tonumber(spBox.Text)
				if n then speedValue = math.clamp(n, 0, 500) end
				spBox.Text = tostring(speedValue)
				speedEnabled = true
				if player.Character then bindSpeedCharacter(player.Character) end
				if toggleHandlers["speed"] then toggleHandlers["speed"]() end
				for _, fn in ipairs(langRefreshCallbacks) do pcall(fn) end
			end)

			local holdBtn = Instance.new("TextButton", popup)
			holdBtn.Size = UDim2.new(1, -24, 0, 32)
			holdBtn.Position = UDim2.new(0, 12, 0, 78)
			holdBtn.BackgroundColor3 = speedHoldLock and Color3.fromRGB(36, 110, 62) or Color3.fromRGB(80, 38, 48)
			holdBtn.Text = speedHoldLock and "🔒 Удержание скорости: ВКЛ" or "🔓 Удержание скорости: ВЫКЛ"
			holdBtn.TextColor3 = Color3.new(1, 1, 1)
			holdBtn.Font = Enum.Font.GothamBold
			holdBtn.TextSize = 11
			holdBtn.ZIndex = 161
			Instance.new("UICorner", holdBtn).CornerRadius = UDim.new(0, 8)
			holdBtn.MouseButton1Click:Connect(function()
				speedHoldLock = not speedHoldLock
				holdBtn.BackgroundColor3 = speedHoldLock and Color3.fromRGB(36, 110, 62) or Color3.fromRGB(80, 38, 48)
				holdBtn.Text = speedHoldLock and "🔒 Удержание скорости: ВКЛ" or "🔓 Удержание скорости: ВЫКЛ"
			end)
		else
			title.Text = "⚙ Настройки функции"
		end

		local yBtns = 40 + extraH
		local addMiniB = Instance.new("TextButton", popup)
		addMiniB.Size = UDim2.new(1, -24, 0, 34)
		addMiniB.Position = UDim2.new(0, 12, 0, yBtns)
		addMiniB.BackgroundColor3 = Color3.fromRGB(0, 125, 255)
		addMiniB.Text = "➕ Добавить маленькую кнопку"
		addMiniB.TextColor3 = Color3.new(1, 1, 1)
		addMiniB.Font = Enum.Font.GothamBold
		addMiniB.TextSize = 12
		addMiniB.ZIndex = 161
		Instance.new("UICorner", addMiniB).CornerRadius = UDim.new(1, 0)
		addMiniB.MouseButton1Click:Connect(function()
			spawnMiniButton(kind)
			closeGearPopup()
		end)

		local rmMiniB = Instance.new("TextButton", popup)
		rmMiniB.Size = UDim2.new(1, -24, 0, 34)
		rmMiniB.Position = UDim2.new(0, 12, 0, yBtns + 40)
		rmMiniB.BackgroundColor3 = Color3.fromRGB(85, 28, 42)
		rmMiniB.Text = "➖ Убрать маленькую кнопку"
		rmMiniB.TextColor3 = Color3.new(1, 1, 1)
		rmMiniB.Font = Enum.Font.GothamBold
		rmMiniB.TextSize = 12
		rmMiniB.ZIndex = 161
		Instance.new("UICorner", rmMiniB).CornerRadius = UDim.new(1, 0)
		rmMiniB.MouseButton1Click:Connect(function()
			if not removeMiniButton(kind) then
				pushLog("WARN", "Нет мини-кнопки для: " .. kind)
			end
			closeGearPopup()
		end)
	end

	local function makeRowWithGear(key, kind, getter, setter, order)
		local holder = Instance.new("Frame", Scroll)
		holder.LayoutOrder = order
		holder.BackgroundTransparency = 1
		holder.ZIndex = 58

		local btn = Instance.new("TextButton", holder)
		btn.Size = UDim2.new(1, -46, 1, 0)
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 12
		btn.ZIndex = 59
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
		local st = Instance.new("UIStroke", btn)

		local gear = Instance.new("TextButton", holder)
		gear.Size = UDim2.new(0, 40, 1, 0)
		gear.Position = UDim2.new(1, -40, 0, 0)
		gear.BackgroundColor3 = Color3.fromRGB(30, 38, 56)
		gear.Text = "⚙"
		gear.TextColor3 = Color3.fromRGB(215, 228, 250)
		gear.Font = Enum.Font.GothamBold
		gear.TextSize = 16
		gear.ZIndex = 59
		Instance.new("UICorner", gear).CornerRadius = UDim.new(0, 10)
		Instance.new("UIStroke", gear).Color = Color3.fromRGB(60, 72, 95)

		local function paint()
			local on = getter()
			local suffix = (kind == "speed") and (" " .. tostring(speedValue)) or ""
			btn.Text = tr(key) .. suffix .. (on and " [ON]" or " [OFF]")
			btn.BackgroundColor3 = on and Color3.fromRGB(0, 125, 255) or Color3.fromRGB(24, 30, 44)
			btn.TextColor3 = Color3.new(1, 1, 1)
			st.Color = on and Color3.fromRGB(80, 175, 255) or Color3.fromRGB(52, 64, 88)
		end
		paint()
		table.insert(langRefreshCallbacks, paint)
		toggleHandlers[kind] = paint
		btn.MouseButton1Click:Connect(function()
			local nextVal = not getter()
			setter(nextVal)
			if kind == "noclip" then
				applyNoclipState(nextVal)
			elseif kind == "speed" and nextVal and player.Character then
				bindSpeedCharacter(player.Character)
			end
			paint()
		end)
		gear.MouseButton1Click:Connect(function() openFeatureGear(kind) end)
	end

	makeRowWithGear("aimLbl",     "aim",        function() return aimOn end,        function(v) aimOn = v end, 1)
	makeRowWithGear("fly",        "fly",        function() return flyOn end,       function(v) flyOn = v end, 2)
	makeRowWithGear("noclip",     "noclip",     function() return noclipOn end,    function(v) noclipOn = v end, 3)
	makeRowWithGear("xJumpLbl",   "xjump",      function() return xJumpEnabled end,function(v) xJumpEnabled = v xJumpAirUsed = 0 end, 4)
	makeRowWithGear("infJump",    "infjump",    function() return infJumpOn end,   function(v) infJumpOn = v end, 5)
	makeRowWithGear("antiJump",   "antijump",   function() return antiJumpOn end,  function(v) antiJumpOn = v end, 6)
	makeRowWithGear("wallhop",    "wallhop",    function() return wallHopOn end,   function(v) wallHopOn = v end, 7)
	makeRowWithGear("esp",        "esp",        function() return espOn end,       function(v) espOn = v end, 8)
	makeRowWithGear("fullbright", "fullbright", function() return fullbrightOn end,function(v) fullbrightOn = v end, 9)
	makeRowWithGear("speedLbl",   "speed",      function() return speedEnabled end,function(v) speedEnabled = v end, 10)

	local tpCard = Instance.new("Frame", Scroll)
	tpCard.LayoutOrder = 11
	tpCard.BackgroundColor3 = Color3.fromRGB(24, 30, 44)
	tpCard.ZIndex = 58
	Instance.new("UICorner", tpCard).CornerRadius = UDim.new(0, 10)

	local studsBox = Instance.new("TextBox", tpCard)
	studsBox.Size = UDim2.new(0.30, -8, 1, -10)
	studsBox.Position = UDim2.new(0, 6, 0, 5)
	studsBox.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
	studsBox.Text = tostring(teleportStuds)
	studsBox.TextColor3 = Color3.new(1, 1, 1)
	studsBox.Font = Enum.Font.GothamBold
	studsBox.TextSize = 12
	studsBox.ZIndex = 59
	Instance.new("UICorner", studsBox).CornerRadius = UDim.new(0, 8)
	studsBox.FocusLost:Connect(function()
		local n = tonumber(studsBox.Text)
		if n then teleportStuds = math.clamp(n, 1, 500) end
		studsBox.Text = tostring(teleportStuds)
	end)

	local tpBtn = Instance.new("TextButton", tpCard)
	tpBtn.Size = UDim2.new(0.70, -8, 1, -10)
	tpBtn.Position = UDim2.new(0.30, 2, 0, 5)
	tpBtn.BackgroundColor3 = Color3.fromRGB(0, 125, 255)
	tpBtn.Text = tr("tpBtn")
	tpBtn.TextColor3 = Color3.new(1, 1, 1)
	tpBtn.Font = Enum.Font.GothamBold
	tpBtn.TextSize = 12
	tpBtn.ZIndex = 59
	Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 8)
	tpBtn.MouseButton1Click:Connect(teleportForward)

	local lagBtn = Instance.new("TextButton", Scroll)
	lagBtn.LayoutOrder = 12
	lagBtn.BackgroundColor3 = Color3.fromRGB(48, 30, 38)
	lagBtn.Text = "💥 Лаг (1 сек)"
	lagBtn.TextColor3 = Color3.new(1, 1, 1)
	lagBtn.Font = Enum.Font.GothamBold
	lagBtn.TextSize = 12
	lagBtn.ZIndex = 59
	Instance.new("UICorner", lagBtn).CornerRadius = UDim.new(0, 10)
	Instance.new("UIStroke", lagBtn).Color = Color3.fromRGB(160, 75, 95)
	lagBtn.MouseButton1Click:Connect(function()
		local t0 = os.clock()
		while os.clock() - t0 < 1 do
			local _ = math.sqrt(math.random() * 10000)
		end
		pushLog("INFO", "Lag 1s executed")
	end)

	local camHolder = Instance.new("Frame", Scroll)
	camHolder.LayoutOrder = 13
	camHolder.BackgroundTransparency = 1
	camHolder.ZIndex = 58

	local camFixBtn = Instance.new("TextButton", camHolder)
	camFixBtn.Size = UDim2.new(1, -46, 1, 0)
	camFixBtn.BackgroundColor3 = Color3.fromRGB(24, 30, 44)
	camFixBtn.Text = tr("camFixLbl")
	camFixBtn.TextColor3 = Color3.new(1, 1, 1)
	camFixBtn.Font = Enum.Font.GothamBold
	camFixBtn.TextSize = 12
	camFixBtn.ZIndex = 59
	Instance.new("UICorner", camFixBtn).CornerRadius = UDim.new(0, 10)
	Instance.new("UIStroke", camFixBtn).Color = Color3.fromRGB(52, 64, 88)
	camFixBtn.MouseButton1Click:Connect(function()
		fixCameraNow()
		camFixBtn.Text = tr("camFixLbl") .. " ✓"
		task.delay(1.2, function()
			if camFixBtn.Parent then
				camFixBtn.Text = tr("camFixLbl") .. (autoCamFixOn and " [AUTO]" or "")
			end
		end)
	end)

	local camGear = Instance.new("TextButton", camHolder)
	camGear.Size = UDim2.new(0, 40, 1, 0)
	camGear.Position = UDim2.new(1, -40, 0, 0)
	camGear.BackgroundColor3 = Color3.fromRGB(30, 38, 56)
	camGear.Text = "⚙"
	camGear.TextColor3 = Color3.fromRGB(215, 228, 250)
	camGear.Font = Enum.Font.GothamBold
	camGear.TextSize = 16
	camGear.ZIndex = 59
	Instance.new("UICorner", camGear).CornerRadius = UDim.new(0, 10)
	Instance.new("UIStroke", camGear).Color = Color3.fromRGB(60, 72, 95)
	camGear.MouseButton1Click:Connect(function()
		autoCamFixOn = not autoCamFixOn
		camFixBtn.BackgroundColor3 = autoCamFixOn and Color3.fromRGB(0, 125, 255) or Color3.fromRGB(24, 30, 44)
		camFixBtn.Text = tr("camFixLbl") .. (autoCamFixOn and " [AUTO]" or "")
		if autoCamFixOn then fixCameraNow() end
	end)

	local engHolder = Instance.new("Frame", Scroll)
	engHolder.LayoutOrder = 14
	engHolder.BackgroundTransparency = 1
	engHolder.ZIndex = 58

	local engFixBtn = Instance.new("TextButton", engHolder)
	engFixBtn.Size = UDim2.new(1, -46, 1, 0)
	engFixBtn.BackgroundColor3 = Color3.fromRGB(24, 30, 44)
	engFixBtn.Text = tr("engFixLbl")
	engFixBtn.TextColor3 = Color3.new(1, 1, 1)
	engFixBtn.Font = Enum.Font.GothamBold
	engFixBtn.TextSize = 12
	engFixBtn.ZIndex = 59
	Instance.new("UICorner", engFixBtn).CornerRadius = UDim.new(0, 10)
	Instance.new("UIStroke", engFixBtn).Color = Color3.fromRGB(52, 64, 88)
	engFixBtn.MouseButton1Click:Connect(function()
		fixEngineNow()
		engFixBtn.Text = tr("engFixLbl") .. " ✓"
		task.delay(1.2, function()
			if engFixBtn.Parent then
				engFixBtn.Text = tr("engFixLbl") .. (autoEngineFixOn and " [AUTO]" or "")
			end
		end)
	end)

	local engGear = Instance.new("TextButton", engHolder)
	engGear.Size = UDim2.new(0, 40, 1, 0)
	engGear.Position = UDim2.new(1, -40, 0, 0)
	engGear.BackgroundColor3 = Color3.fromRGB(30, 38, 56)
	engGear.Text = "⚙"
	engGear.TextColor3 = Color3.fromRGB(215, 228, 250)
	engGear.Font = Enum.Font.GothamBold
	engGear.TextSize = 16
	engGear.ZIndex = 59
	Instance.new("UICorner", engGear).CornerRadius = UDim.new(0, 10)
	Instance.new("UIStroke", engGear).Color = Color3.fromRGB(60, 72, 95)
	engGear.MouseButton1Click:Connect(function()
		autoEngineFixOn = not autoEngineFixOn
		engFixBtn.BackgroundColor3 = autoEngineFixOn and Color3.fromRGB(0, 125, 255) or Color3.fromRGB(24, 30, 44)
		engFixBtn.Text = tr("engFixLbl") .. (autoEngineFixOn and " [AUTO]" or "")
		if autoEngineFixOn then fixEngineNow() end
	end)

	local function isGrounded(hum)
		if not hum then return false end
		local st = hum:GetState()
		return hum.FloorMaterial ~= Enum.Material.Air
			or st == Enum.HumanoidStateType.Running
			or st == Enum.HumanoidStateType.Landed
	end
	local lastJumpT = 0
	UserInputService.JumpRequest:Connect(function()
		if antiJumpOn or not player.Character then return end
		local char = player.Character
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if not hum or not root or hum.Health <= 0 then return end
		if isGrounded(hum) then xJumpAirUsed = 0 end
		if infJumpOn then hum:ChangeState(Enum.HumanoidStateType.Jumping); return end
		if xJumpEnabled and not isGrounded(hum) then
			local now = tick()
			if now - lastJumpT < 0.14 then return end
			if xJumpAirUsed < math.max(0, xJumpMaxCount - 1) then
				xJumpAirUsed += 1
				lastJumpT = now
				root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 55, root.AssemblyLinearVelocity.Z)
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end
	end)

	RunService.Heartbeat:Connect(function()
		local char = player.Character
		if not char then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if xJumpEnabled and hum and isGrounded(hum) then xJumpAirUsed = 0 end
		if speedEnabled and hum and not flyOn and hum.WalkSpeed ~= speedValue then
			hum.WalkSpeed = speedValue
		end
		if noclipOn ~= (_G.VrablovNoclipConn ~= nil) then
			applyNoclipState(noclipOn)
		end
		if fullbrightOn then
			Lighting.Brightness = 2
			Lighting.GlobalShadows = false
		end
		if autoCamFixOn then
			local cam = workspace.CurrentCamera
			if cam and hum and (cam.CameraType == Enum.CameraType.Scriptable or cam.CameraSubject ~= hum) then
				cam.CameraType = Enum.CameraType.Custom
				cam.CameraSubject = hum
			end
		end
		if autoEngineFixOn and hum and hum.Health > 0 then
			hum.PlatformStand = false
			hum.Sit = false
			hum.AutoRotate = true
		end
	end)
end)

-- 3. СОХРАНЁННЫЕ
safeRun(function()
	local topBar = Instance.new("Frame", pageSaved)
	topBar.Size = UDim2.new(1, 0, 0, 38)
	topBar.BackgroundTransparency = 1
	topBar.ZIndex = 57

	local searchSaved = Instance.new("TextBox", topBar)
	searchSaved.Size = UDim2.new(1, -170, 1, 0)
	searchSaved.BackgroundColor3 = Color3.fromRGB(20, 26, 38)
	searchSaved.PlaceholderText = "🔍 " .. tr("homeSearchPh")
	searchSaved.TextColor3 = Color3.new(1, 1, 1)
	searchSaved.Font = Enum.Font.Gotham
	searchSaved.TextSize = 13
	searchSaved.ZIndex = 58
	Instance.new("UICorner", searchSaved).CornerRadius = UDim.new(1, 0)

	local addBtn = Instance.new("TextButton", topBar)
	addBtn.Size = UDim2.new(0, 160, 1, 0)
	addBtn.Position = UDim2.new(1, -160, 0, 0)
	addBtn.BackgroundColor3 = Color3.fromRGB(28, 34, 48)
	addBtn.Text = tr("homeAddBtn")
	addBtn.TextColor3 = Color3.new(1, 1, 1)
	addBtn.Font = Enum.Font.GothamBold
	addBtn.TextSize = 12
	addBtn.ZIndex = 58
	Instance.new("UICorner", addBtn).CornerRadius = UDim.new(1, 0)

	local listScroll = Instance.new("ScrollingFrame", pageSaved)
	listScroll.Size = UDim2.new(1, 0, 1, -48)
	listScroll.Position = UDim2.new(0, 0, 0, 46)
	listScroll.BackgroundTransparency = 1
	listScroll.ScrollBarThickness = 5
	listScroll.ZIndex = 57
	local lay = Instance.new("UIListLayout", listScroll)
	lay.Padding = UDim.new(0, 8)

	rebuildSavedList = function()
		for _, c in ipairs(listScroll:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
		local q = searchSaved.Text:lower()
		local n = 0
		for _, e in ipairs(savedScripts) do
			if q == "" or e.name:lower():find(q, 1, true) then
				n += 1
				local card = Instance.new("Frame", listScroll)
				card.Size = UDim2.new(1, -6, 0, 54)
				card.BackgroundColor3 = Color3.fromRGB(20, 26, 38)
				card.ZIndex = 58
				Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

				local lbl = Instance.new("TextLabel", card)
				lbl.Size = UDim2.new(1, -280, 1, 0)
				lbl.Position = UDim2.new(0, 12, 0, 0)
				lbl.BackgroundTransparency = 1
				lbl.Text = "📄 " .. e.name
				lbl.TextColor3 = Color3.new(1, 1, 1)
				lbl.Font = Enum.Font.GothamBold
				lbl.TextSize = 13
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.ZIndex = 59

				local runB = Instance.new("TextButton", card)
				runB.Size = UDim2.new(0, 105, 0, 34)
				runB.Position = UDim2.new(1, -262, 0.5, -17)
				runB.BackgroundColor3 = Color3.fromRGB(30, 38, 56)
				runB.Text = "▶ Выполнить"
				runB.TextColor3 = Color3.new(1, 1, 1)
				runB.Font = Enum.Font.GothamBold
				runB.TextSize = 11
				runB.ZIndex = 59
				Instance.new("UICorner", runB).CornerRadius = UDim.new(1, 0)
				runB.MouseButton1Click:Connect(function() executeLuaCode(e.code) end)

				local openB = Instance.new("TextButton", card)
				openB.Size = UDim2.new(0, 140, 0, 34)
				openB.Position = UDim2.new(1, -148, 0.5, -17)
				openB.BackgroundColor3 = Color3.fromRGB(28, 34, 48)
				openB.Text = "🔗 В редактор"
				openB.TextColor3 = Color3.new(1, 1, 1)
				openB.Font = Enum.Font.GothamBold
				openB.TextSize = 11
				openB.ZIndex = 59
				Instance.new("UICorner", openB).CornerRadius = UDim.new(1, 0)
				openB.MouseButton1Click:Connect(function()
					if editorBoxRef then editorBoxRef.Text = e.code end
					selectTab("Home")
				end)
			end
		end
		listScroll.CanvasSize = UDim2.new(0, 0, 0, n * 62 + 10)
	end

	searchSaved:GetPropertyChangedSignal("Text"):Connect(rebuildSavedList)
	addBtn.MouseButton1Click:Connect(function()
		if editorBoxRef and editorBoxRef.Text ~= "" then
			addSavedScriptEntry("Script #" .. tostring(#savedScripts + 1), editorBoxRef.Text)
		end
	end)
	rebuildSavedList()
end)

-- 4. ПОИСК + БЕЙДЖИ
safeRun(function()
	local currentPage, lastQuery = 1, ""
	local filterVerified, filterUniversal = false, false

	local searchRow = Instance.new("Frame", pageSearch)
	searchRow.Size = UDim2.new(1, 0, 0, 38)
	searchRow.BackgroundTransparency = 1
	searchRow.ZIndex = 57

	local searchInput = Instance.new("TextBox", searchRow)
	searchInput.Size = UDim2.new(1, -130, 1, 0)
	searchInput.BackgroundColor3 = Color3.fromRGB(20, 26, 38)
	searchInput.PlaceholderText = "  🔍 " .. tr("searchPh")
	searchInput.TextColor3 = Color3.new(1, 1, 1)
	searchInput.Font = Enum.Font.Gotham
	searchInput.TextSize = 13
	searchInput.ClearTextOnFocus = false
	searchInput.ZIndex = 58
	Instance.new("UICorner", searchInput).CornerRadius = UDim.new(1, 0)

	local filterBtn = Instance.new("TextButton", searchRow)
	filterBtn.Size = UDim2.new(0, 120, 1, 0)
	filterBtn.Position = UDim2.new(1, -120, 0, 0)
	filterBtn.BackgroundColor3 = Color3.fromRGB(0, 125, 255)
	filterBtn.Text = tr("filterBtn")
	filterBtn.TextColor3 = Color3.new(1, 1, 1)
	filterBtn.Font = Enum.Font.GothamBold
	filterBtn.TextSize = 13
	filterBtn.ZIndex = 59
	Instance.new("UICorner", filterBtn).CornerRadius = UDim.new(1, 0)

	local pageBar = Instance.new("Frame", pageSearch)
	pageBar.Size = UDim2.new(1, 0, 0, 30)
	pageBar.Position = UDim2.new(0, 0, 0, 44)
	pageBar.BackgroundTransparency = 1
	pageBar.ZIndex = 57

	local prevBtn = Instance.new("TextButton", pageBar)
	prevBtn.Size = UDim2.new(0, 44, 1, 0)
	prevBtn.BackgroundColor3 = Color3.fromRGB(28, 34, 48)
	prevBtn.Text = "◀"
	prevBtn.TextColor3 = Color3.new(1, 1, 1)
	prevBtn.Font = Enum.Font.GothamBold
	prevBtn.ZIndex = 58
	Instance.new("UICorner", prevBtn).CornerRadius = UDim.new(1, 0)

	local pageNumLbl = Instance.new("TextLabel", pageBar)
	pageNumLbl.Size = UDim2.new(0, 120, 1, 0)
	pageNumLbl.Position = UDim2.new(0, 50, 0, 0)
	pageNumLbl.BackgroundColor3 = Color3.fromRGB(20, 26, 38)
	pageNumLbl.Text = "Страница 1"
	pageNumLbl.TextColor3 = Color3.fromRGB(130, 200, 255)
	pageNumLbl.Font = Enum.Font.GothamBold
	pageNumLbl.TextSize = 12
	pageNumLbl.ZIndex = 58
	Instance.new("UICorner", pageNumLbl).CornerRadius = UDim.new(1, 0)

	local nextBtn = Instance.new("TextButton", pageBar)
	nextBtn.Size = UDim2.new(0, 44, 1, 0)
	nextBtn.Position = UDim2.new(0, 176, 0, 0)
	nextBtn.BackgroundColor3 = Color3.fromRGB(28, 34, 48)
	nextBtn.Text = "▶"
	nextBtn.TextColor3 = Color3.new(1, 1, 1)
	nextBtn.Font = Enum.Font.GothamBold
	nextBtn.ZIndex = 58
	Instance.new("UICorner", nextBtn).CornerRadius = UDim.new(1, 0)

	local countLbl = Instance.new("TextLabel", pageSearch)
	countLbl.Size = UDim2.new(1, 0, 0, 20)
	countLbl.Position = UDim2.new(0, 4, 0, 77)
	countLbl.BackgroundTransparency = 1
	countLbl.Text = "Скриптов на странице: 0"
	countLbl.TextColor3 = Color3.fromRGB(160, 185, 220)
	countLbl.Font = Enum.Font.GothamBold
	countLbl.TextSize = 11
	countLbl.TextXAlignment = Enum.TextXAlignment.Left
	countLbl.ZIndex = 57

	local resultsScroll = Instance.new("ScrollingFrame", pageSearch)
	resultsScroll.Size = UDim2.new(1, 0, 1, -104)
	resultsScroll.Position = UDim2.new(0, 0, 0, 100)
	resultsScroll.BackgroundTransparency = 1
	resultsScroll.ScrollBarThickness = 5
	resultsScroll.ZIndex = 56
	local rGrid = Instance.new("UIGridLayout", resultsScroll)
	rGrid.CellSize = UDim2.new(0.49, 0, 0, 134)
	rGrid.CellPadding = UDim2.new(0.02, 0, 0, 10)

	local function doSearch(queryText, pageNum)
		local q = tostring(queryText or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if q == "" then return end
		lastQuery = q
		currentPage = math.max(1, tonumber(pageNum) or 1)
		pageNumLbl.Text = "Страница " .. tostring(currentPage)
		countLbl.Text = "Загрузка..."

		local url = "https://scriptblox.com/api/script/search?q=" .. HttpService:UrlEncode(q) .. "&max=20&page=" .. tostring(currentPage)
		local ok, body = pcall(function() return game:HttpGet(url) end)
		if not ok or type(body) ~= "string" then countLbl.Text = "Ошибка сети"; return end
		local dOk, decoded = pcall(function() return HttpService:JSONDecode(body) end)
		if not dOk or type(decoded) ~= "table" or not decoded.result or type(decoded.result.scripts) ~= "table" then
			countLbl.Text = "Ошибка API"; return
		end

		for _, c in ipairs(resultsScroll:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
		local shown = 0
		for _, item in ipairs(decoded.result.scripts) do
			local pass = true
			if filterVerified and not item.verified then pass = false end
			if filterUniversal and not item.isUniversal then pass = false end
			if pass and type(item.script) == "string" and #item.script > 0 then
				shown += 1
				local card = Instance.new("Frame", resultsScroll)
				card.BackgroundColor3 = Color3.fromRGB(24, 30, 44)
				card.ZIndex = 57
				Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

				local badge = Instance.new("TextLabel", card)
				badge.Size = UDim2.new(0, 112, 0, 20)
				badge.Position = UDim2.new(0, 10, 0, 8)
				badge.BackgroundColor3 = item.verified and Color3.fromRGB(0, 145, 95) or Color3.fromRGB(95, 72, 52)
				badge.Text = item.verified and "● Проверено" or "▲ Не проверено"
				badge.TextColor3 = Color3.new(1, 1, 1)
				badge.Font = Enum.Font.GothamBold
				badge.TextSize = 10
				badge.ZIndex = 58
				Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)

				local titleLbl = Instance.new("TextLabel", card)
				titleLbl.Size = UDim2.new(1, -20, 0, 24)
				titleLbl.Position = UDim2.new(0, 10, 0, 32)
				titleLbl.BackgroundTransparency = 1
				titleLbl.Text = tostring(item.title or "Script")
				titleLbl.TextColor3 = Color3.new(1, 1, 1)
				titleLbl.Font = Enum.Font.GothamBold
				titleLbl.TextSize = 13
				titleLbl.TextXAlignment = Enum.TextXAlignment.Left
				titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
				titleLbl.ZIndex = 58

				local runB = Instance.new("TextButton", card)
				runB.Size = UDim2.new(0.47, -10, 0, 32)
				runB.Position = UDim2.new(0, 10, 1, -42)
				runB.BackgroundColor3 = Color3.fromRGB(36, 44, 64)
				runB.Text = "▶ Выполнить"
				runB.TextColor3 = Color3.new(1, 1, 1)
				runB.Font = Enum.Font.GothamBold
				runB.TextSize = 11
				runB.ZIndex = 58
				Instance.new("UICorner", runB).CornerRadius = UDim.new(1, 0)
				runB.MouseButton1Click:Connect(function() executeLuaCode(item.script) end)

				local saveB = Instance.new("TextButton", card)
				saveB.Size = UDim2.new(0.47, -10, 0, 32)
				saveB.Position = UDim2.new(0.53, 0, 1, -42)
				saveB.BackgroundColor3 = Color3.fromRGB(28, 34, 48)
				saveB.Text = "••• Сохранить"
				saveB.TextColor3 = Color3.new(1, 1, 1)
				saveB.Font = Enum.Font.GothamBold
				saveB.TextSize = 11
				saveB.ZIndex = 58
				Instance.new("UICorner", saveB).CornerRadius = UDim.new(1, 0)
				saveB.MouseButton1Click:Connect(function()
					addSavedScriptEntry(tostring(item.title or "Script"), item.script)
					saveB.Text = "✓ Сохранено"
				end)
			end
		end
		countLbl.Text = string.format("Скриптов на странице: %d", shown)
		resultsScroll.CanvasSize = UDim2.new(0, 0, 0, math.ceil(shown / 2) * 144 + 16)
	end

	searchInput.FocusLost:Connect(function(enter) if enter then doSearch(searchInput.Text, 1) end end)
	prevBtn.MouseButton1Click:Connect(function() if currentPage > 1 then doSearch(lastQuery, currentPage - 1) end end)
	nextBtn.MouseButton1Click:Connect(function() doSearch(lastQuery, currentPage + 1) end)
	filterBtn.MouseButton1Click:Connect(function()
		filterVerified = not filterVerified
		filterBtn.Text = filterVerified and "✓ Проверено" or tr("filterBtn")
	end)
end)

-- 5. КОНСОЛЬ
safeRun(function()
	local clearLogB = Instance.new("TextButton", pageConsole)
	clearLogB.Size = UDim2.new(0, 130, 0, 34)
	clearLogB.BackgroundColor3 = Color3.fromRGB(28, 34, 48)
	clearLogB.Text = "🗑 Очистить"
	clearLogB.TextColor3 = Color3.new(1, 1, 1)
	clearLogB.Font = Enum.Font.GothamBold
	clearLogB.TextSize = 12
	clearLogB.ZIndex = 58
	Instance.new("UICorner", clearLogB).CornerRadius = UDim.new(1, 0)

	local logBox = Instance.new("TextLabel", pageConsole)
	logBox.Size = UDim2.new(1, 0, 1, -44)
	logBox.Position = UDim2.new(0, 0, 0, 42)
	logBox.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
	logBox.TextColor3 = Color3.fromRGB(210, 225, 245)
	logBox.Font = Enum.Font.Code
	logBox.TextSize = 12
	logBox.TextXAlignment = Enum.TextXAlignment.Left
	logBox.TextYAlignment = Enum.TextYAlignment.Top
	logBox.TextWrapped = true
	logBox.Text = ""
	logBox.ZIndex = 57
	Instance.new("UICorner", logBox).CornerRadius = UDim.new(0, 10)

	local function redrawLog() logBox.Text = table.concat(logEntries, "\n") end
	onLogAdded = redrawLog
	clearLogB.MouseButton1Click:Connect(function() table.clear(logEntries); redrawLog() end)
end)

-- 6. НАСТРОЙКИ / JOBID (БЕЗ КОПИРОВАНИЯ LUA)
safeRun(function()
	local jobVal = tostring(game.JobId ~= "" and game.JobId or "Local/Studio")
	local jobLbl = Instance.new("TextLabel", pageSettings)
	jobLbl.Size = UDim2.new(1, 0, 0, 38)
	jobLbl.BackgroundColor3 = Color3.fromRGB(20, 26, 38)
	jobLbl.Text = "  🌐 JobId: " .. jobVal
	jobLbl.TextColor3 = Color3.fromRGB(160, 215, 255)
	jobLbl.Font = Enum.Font.Code
	jobLbl.TextSize = 12
	jobLbl.TextXAlignment = Enum.TextXAlignment.Left
	jobLbl.ZIndex = 58
	Instance.new("UICorner", jobLbl).CornerRadius = UDim.new(0, 10)

	local copyJobB = Instance.new("TextButton", pageSettings)
	copyJobB.Size = UDim2.new(0, 200, 0, 38)
	copyJobB.Position = UDim2.new(0, 0, 0, 48)
	copyJobB.BackgroundColor3 = Color3.fromRGB(28, 34, 48)
	copyJobB.Text = tr("jobCopy")
	copyJobB.TextColor3 = Color3.new(1, 1, 1)
	copyJobB.Font = Enum.Font.GothamBold
	copyJobB.TextSize = 12
	copyJobB.ZIndex = 58
	Instance.new("UICorner", copyJobB).CornerRadius = UDim.new(0, 10)
	copyJobB.MouseButton1Click:Connect(function()
		local ok = copyToClipboardSafe(jobVal)
		copyJobB.Text = ok and tr("jobCopied") or tr("jobCopyFail")
		task.delay(1.5, function() copyJobB.Text = tr("jobCopy") end)
	end)

	local joinInp = Instance.new("TextBox", pageSettings)
	joinInp.Size = UDim2.new(1, -360, 0, 38)
	joinInp.Position = UDim2.new(0, 210, 0, 48)
	joinInp.BackgroundColor3 = Color3.fromRGB(20, 26, 38)
	joinInp.PlaceholderText = "Вставь JobId..."
	joinInp.TextColor3 = Color3.new(1, 1, 1)
	joinInp.Font = Enum.Font.Code
	joinInp.TextSize = 12
	joinInp.ZIndex = 58
	Instance.new("UICorner", joinInp).CornerRadius = UDim.new(0, 10)

	local joinB = Instance.new("TextButton", pageSettings)
	joinB.Size = UDim2.new(0, 140, 0, 38)
	joinB.Position = UDim2.new(1, -140, 0, 48)
	joinB.BackgroundColor3 = Color3.fromRGB(0, 125, 255)
	joinB.Text = tr("jobJoin")
	joinB.TextColor3 = Color3.new(1, 1, 1)
	joinB.Font = Enum.Font.GothamBold
	joinB.TextSize = 12
	joinB.ZIndex = 58
	Instance.new("UICorner", joinB).CornerRadius = UDim.new(0, 10)
	joinB.MouseButton1Click:Connect(function()
		local targetId = tostring(joinInp.Text or ""):gsub("%s+", "")
		if targetId == "" then pushLog("WARN", "JobId пустой"); return end
		local ok, err = pcall(function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, targetId, player)
		end)
		if ok then pushLog("OK", "Телепорт на JobId: " .. targetId)
		else pushLog("ERR", "Не удалось зайти по JobId: " .. tostring(err)) end
	end)

	local rejoinB = Instance.new("TextButton", pageSettings)
	rejoinB.Size = UDim2.new(0.49, -5, 0, 40)
	rejoinB.Position = UDim2.new(0, 0, 0, 98)
	rejoinB.BackgroundColor3 = Color3.fromRGB(28, 34, 48)
	rejoinB.Text = "🔄 Rejoin"
	rejoinB.TextColor3 = Color3.new(1, 1, 1)
	rejoinB.Font = Enum.Font.GothamBold
	rejoinB.TextSize = 12
	rejoinB.ZIndex = 58
	Instance.new("UICorner", rejoinB).CornerRadius = UDim.new(0, 10)
	rejoinB.MouseButton1Click:Connect(function() pcall(function() TeleportService:Teleport(game.PlaceId, player) end) end)

	local hopB = Instance.new("TextButton", pageSettings)
	hopB.Size = UDim2.new(0.49, -5, 0, 40)
	hopB.Position = UDim2.new(0.51, 5, 0, 98)
	hopB.BackgroundColor3 = Color3.fromRGB(0, 125, 255)
	hopB.Text = tr("srvHop")
	hopB.TextColor3 = Color3.new(1, 1, 1)
	hopB.Font = Enum.Font.GothamBold
	hopB.TextSize = 12
	hopB.ZIndex = 58
	Instance.new("UICorner", hopB).CornerRadius = UDim.new(0, 10)
	hopB.MouseButton1Click:Connect(function()
		local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
		local ok, body = pcall(function() return game:HttpGet(url) end)
		if ok then
			local dOk, dec = pcall(function() return HttpService:JSONDecode(body) end)
			if dOk and dec and dec.data then
				for _, s in ipairs(dec.data) do
					if s.id ~= game.JobId and (s.playing or 0) < (s.maxPlayers or 100) then
						pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, player) end)
						return
					end
				end
			end
		end
	end)

	local langB = Instance.new("TextButton", pageSettings)
	langB.Size = UDim2.new(1, 0, 0, 40)
	langB.Position = UDim2.new(0, 0, 0, 150)
	langB.BackgroundColor3 = Color3.fromRGB(24, 30, 44)
	langB.Text = "🌐 Язык: " .. currentLang:upper()
	langB.TextColor3 = Color3.new(1, 1, 1)
	langB.Font = Enum.Font.GothamBold
	langB.TextSize = 12
	langB.ZIndex = 58
	Instance.new("UICorner", langB).CornerRadius = UDim.new(0, 10)
	langB.MouseButton1Click:Connect(function()
		setLanguage(currentLang == "ru" and "en" or "ru")
		langB.Text = "🌐 Язык: " .. currentLang:upper()
	end)
end)

selectTab("Home")
OpenBtn.MouseButton1Click:Connect(function()
	if wasOpenDragged() then return end
	MainOverlay.Visible = not MainOverlay.Visible
end)
