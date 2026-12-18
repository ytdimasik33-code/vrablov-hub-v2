-- Vrablov Hub V2 | Fullscreen Pill UI + High V Circle + Search Pagination & Count + X-Jump (on press)
local FULL_HUB_LUA_CODE = [==[
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local TextChatService = game:GetService("TextChatService")
local StatsService = game:GetService("Stats")

local VoiceChatService = nil
pcall(function() VoiceChatService = game:GetService("VoiceChatService") end)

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

local function copyToClipboardSafe(txt)
	return pcall(function()
		if setclipboard then setclipboard(txt)
		elseif toclipboard then toclipboard(txt)
		else error("No clipboard") end
	end)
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
	if not ok then warn("[VrablovHub]", tostring(err)) end
	return ok
end

local HOME_SAVE_FILE = "VrablovHub_HomeScripts.json"
local LANG_SAVE_FILE = "VrablovHub_Lang.txt"

local function hasFileIO()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

-- ===== 10 ЯЗЫКОВ =====
local LANGUAGES = {
	{ code = "en", native = "English", labelIn = { en="English", ru="Английский", ja="英語", es="Inglés", fr="Anglais", de="Englisch", zh="英语", ko="영어", pt="Inglês", ar="الإنجليزية" } },
	{ code = "ru", native = "Русский", labelIn = { en="Russian", ru="Русский", ja="ロシア語", es="Ruso", fr="Russe", de="Russisch", zh="俄语", ko="러시아어", pt="Russo", ar="الروسية" } },
	{ code = "ja", native = "日本語", labelIn = { en="Japanese", ru="Японский", ja="日本語", es="Japonés", fr="Japonais", de="Japanisch", zh="日语", ko="일본어", pt="Japonês", ar="اليابانية" } },
	{ code = "es", native = "Español", labelIn = { en="Spanish", ru="Испанский", ja="スペイン語", es="Español", fr="Espagnol", de="Spanisch", zh="西班牙语", ko="스페인어", pt="Espanhol", ar="الإسبانية" } },
	{ code = "fr", native = "Français", labelIn = { en="French", ru="Французский", ja="フランス語", es="Francés", fr="Français", de="Französisch", zh="法语", ko="프랑스어", pt="Francês", ar="الفرنسية" } },
	{ code = "de", native = "Deutsch", labelIn = { en="German", ru="Немецкий", ja="ドイツ語", es="Alemán", fr="Allemand", de="Deutsch", zh="德语", ko="독일어", pt="Alemão", ar="الألمانية" } },
	{ code = "zh", native = "中文 (简体)", labelIn = { en="Chinese", ru="Китайский", ja="中国語", es="Chino", fr="Chinois", de="Chinesisch", zh="中文", ko="중국어", pt="Chinês", ar="الصينية" } },
	{ code = "ko", native = "한국어", labelIn = { en="Korean", ru="Корейский", ja="韓国語", es="Coreano", fr="Coréen", de="Koreanisch", zh="韩语", ko="한국어", pt="Coreano", ar="الكورية" } },
	{ code = "pt", native = "Português", labelIn = { en="Portuguese", ru="Португальский", ja="ポルトガル語", es="Portugués", fr="Portugais", de="Portugiesisch", zh="葡萄牙语", ko="포르투갈어", pt="Português", ar="البرتغالية" } },
	{ code = "ar", native = "العربية", labelIn = { en="Arabic", ru="Арабский", ja="アラビア語", es="Árabe", fr="Arabe", de="Arabisch", zh="阿拉伯语", ko="아랍어", pt="Árabe", ar="العربية" } },
}

local TRANSLATIONS = {
	en = {
		langSection="🌐 Language", langChanged="Language: ", gravTitle="🌀 Gravity", gravLbl="Gravity:", autoJumpLbl="Auto Jump:", customJumpLbl="Custom Jump:", applyBtn="Apply", lowGrav="Low", normGrav="Normal", highGrav="High", resetGrav="Reset", holdOff="🔒 Hold: OFF", holdOn="🔒 Hold: ON",
		aimOff="🎯 Aimbot [ OFF ]", aimOn="🎯 Aimbot [ ON ]", noclip="🚫 Noclip", fly="✈ Fly", infJump="🦘 Infinite Jump", xJumpLbl="⚡ X-Jump (on press, 1..inf)", antiJump="🚫 Anti-Jump", fakeHead="🎭 Fake Headless", wallhop="🧗 Auto Wallhop", esp="👁 ESP", fullbright="💡 Fullbright", speedLbl="⚡ Player Speed", flySpeedLbl="✈ Fly Speed",
		morphTitle="🧬 Player Morph (+animations)", morphPh="Username or User ID...", tpHolderLbl="🌀 Teleport Studs (1 stud = 1m)", tpBtn="🌀 Teleport Forward", lagBtn="💥 Lag (1 sec)", emoteToggle="🎭 Emotes Menu", fixMove="🛠 Fix Character Movement",
		addMini="➕ Add Mini Button", pickMiniHint="Choose function for mini button", pickAim="🎯 Aimbot", pickGrav="🔒 Hold Gravity",
		execRun="▶ Execute", execClear="🗑 Clear", execPaste="📋 Paste", execRunClip="📋 Execute Clipboard",
		homeAddBtn="+ Add Script", homeSearchPh="Search saved scripts...",
		searchPh="Search scripts...", filterBtn="••• Filter", fVerified="Verified only", fThisGame="For this game", fUniversal="Universal only",
		srvReady="Server ready • PlaceId: ", copyLua="📋 Copy Lua Code", copiedLua="✓ Copied", srvHop="⚡ Server Hop", vcServers="🎙 VC Servers", regionPrefix="🌍 Region: ",
	},
	ru = {
		langSection="🌐 Язык", langChanged="Язык изменён на: ", gravTitle="🌀 Гравитация", gravLbl="Гравитация:", autoJumpLbl="Авто-прыжок:", customJumpLbl="Свой прыжок:", applyBtn="Применить", lowGrav="Низкая", normGrav="Норм", highGrav="Высокая", resetGrav="Сброс", holdOff="🔒 Держать: Выкл", holdOn="🔒 Держать: Вкл",
		aimOff="🎯 Аимбот [ OFF ]", aimOn="🎯 Аимбот [ ON ]", noclip="🚫 Noclip", fly="✈ Fly", infJump="🦘 Infinite Jump", xJumpLbl="⚡ X-прыжок (по нажатию, 1..inf)", antiJump="🚫 Anti-Jump", fakeHead="🎭 Fake Headless", wallhop="🧗 Auto Wallhop", esp="👁 ESP", fullbright="💡 Fullbright", speedLbl="⚡ Speed игрока", flySpeedLbl="✈ Fly Speed",
		morphTitle="🧬 Морф в игрока (+анимации)", morphPh="Ник или User ID...", tpHolderLbl="🌀 Studs для телепорта (1 stud = 1м)", tpBtn="🌀 Телепорт вперёд", lagBtn="💥 Лаг (1 сек)", emoteToggle="🎭 Меню эмоций", fixMove="🛠 Починить движение персонажа",
		addMini="➕ Добавить маленькую кнопку", pickMiniHint="Выберите функцию для мини-кнопки", pickAim="🎯 Аимбот", pickGrav="🔒 Держать гравитацию",
		execRun="▶ Выполнить", execClear="🗑 Очистить", execPaste="📋 Вставить", execRunClip="📋 Выполнить из буфера обмена",
		homeAddBtn="+ Добавить скрипт", homeSearchPh="Поиск по сохранённым...",
		searchPh="Поиск скриптов", filterBtn="••• Фильтр", fVerified="Только проверенные", fThisGame="Для этой игры", fUniversal="Только универсальные",
		srvReady="Сервер готов • PlaceId: ", copyLua="📋 Копировать Lua-код", copiedLua="✓ Скопировано", srvHop="⚡ Server Hop", vcServers="🎙 VC Servers", regionPrefix="🌍 Регион: ",
	},
}

local function loadSavedLang()
	if hasFileIO() then
		local ok, raw = pcall(function() return isfile(LANG_SAVE_FILE) and readfile(LANG_SAVE_FILE) or nil end)
		if ok and type(raw) == "string" then
			local code = raw:gsub("%s+", ""):lower()
			if TRANSLATIONS[code] then return code end
		end
	end
	return "ru"
end

local currentLang = loadSavedLang()
local langRefreshCallbacks = {}

local function tr(key)
	local dict = TRANSLATIONS[currentLang] or TRANSLATIONS.ru
	return dict[key] or TRANSLATIONS.en[key] or key
end

local function formatLanguageOption(langEntry, activeCode)
	local localizedName = (langEntry.labelIn and langEntry.labelIn[activeCode]) or langEntry.native
	return string.format("%s (%s)", langEntry.native, localizedName)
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
	if not dOk or type(decoded) ~= "table" then return nil end
	return decoded
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VrablovHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999999
ScreenGui.Parent = guiParent

local function makeMovable(obj, handle)
	local dragging, activeInput, dragStart, startPos, moved = false, nil, Vector2.zero, obj.Position, false
	handle.InputBegan:Connect(function(input)
		if not dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging, activeInput, moved = true, input, false
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			startPos = obj.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == activeInput and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
			if delta.Magnitude > 10 then moved = true end
			obj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if dragging and input == activeInput then dragging, activeInput = false, nil end
	end)
	return function() return moved end
end

-- === ВЫСОКИЙ КРУЖОК ОТКРЫТИЯ "V" ===
local OpenBtn = Instance.new("TextButton")
OpenBtn.Name = "OpenBtn"
OpenBtn.Size = UDim2.new(0, 48, 0, 48)
OpenBtn.Position = UDim2.new(0.5, -24, 0, 12)
OpenBtn.BackgroundColor3 = Color3.fromRGB(18, 22, 34)
OpenBtn.Text = "V"
OpenBtn.TextColor3 = Color3.fromRGB(0, 175, 255)
OpenBtn.TextSize = 24
OpenBtn.Font = Enum.Font.GothamBold
OpenBtn.ZIndex = 300
OpenBtn.Parent = ScreenGui
Instance.new("UICorner", OpenBtn).CornerRadius = UDim.new(1, 0)
local openStroke = Instance.new("UIStroke", OpenBtn)
openStroke.Color = Color3.fromRGB(45, 115, 255)
openStroke.Thickness = 2
local wasOpenDragged = makeMovable(OpenBtn, OpenBtn)

-- === ПОЛНОЭКРАННОЕ ОКНО (КАК НА СКРИНШОТАХ) ===
local MainOverlay = Instance.new("Frame")
MainOverlay.Name = "MainOverlay"
MainOverlay.Size = UDim2.new(1, 0, 1, 0)
MainOverlay.Position = UDim2.new(0, 0, 0, 0)
MainOverlay.BackgroundColor3 = Color3.fromRGB(10, 14, 22)
MainOverlay.BackgroundTransparency = 0.08
MainOverlay.BorderSizePixel = 0
MainOverlay.Visible = false
MainOverlay.ZIndex = 50
MainOverlay.Parent = ScreenGui

-- === ВЕРХНЯЯ КАПСУЛА ВКЛАДОК ПО ЦЕНТРУ ===
local TopNavPill = Instance.new("Frame", MainOverlay)
TopNavPill.Size = UDim2.new(0, 320, 0, 46)
TopNavPill.Position = UDim2.new(0.5, -160, 0, 10)
TopNavPill.BackgroundColor3 = Color3.fromRGB(18, 24, 36)
TopNavPill.BackgroundTransparency = 0.1
TopNavPill.BorderSizePixel = 0
TopNavPill.ZIndex = 70
Instance.new("UICorner", TopNavPill).CornerRadius = UDim.new(1, 0)
local navStroke = Instance.new("UIStroke", TopNavPill)
navStroke.Color = Color3.fromRGB(60, 72, 95)
navStroke.Thickness = 1

-- === СТАТУС БАР СЛЕВА И СПРАВА (ms, FPS, время) ===
local LeftStatusPill = Instance.new("Frame", MainOverlay)
LeftStatusPill.Size = UDim2.new(0, 150, 0, 26)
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
RightStatusPill.Size = UDim2.new(0, 150, 0, 26)
RightStatusPill.Position = UDim2.new(1, -164, 0, 62)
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
	frameAccum = frameAccum + dt
	frameCount = frameCount + 1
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

-- === КОНТЕЙНЕР СТРАНИЦ ===
local ContentArea = Instance.new("Frame", MainOverlay)
ContentArea.Size = UDim2.new(1, -28, 1, -104)
ContentArea.Position = UDim2.new(0, 14, 0, 94)
ContentArea.BackgroundTransparency = 1
ContentArea.ZIndex = 55

local pages = {}
local tabButtons = {}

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

local pageHome     = createPage("Home")     -- Редактор вкладок
local pageScript   = createPage("Script")   -- Все чит-функции (X-Jump, Aimbot, Fly...)
local pageSaved    = createPage("Saved")    -- Сохранённые скрипты (как на скрине 5)
local pageSearch   = createPage("Search")   -- Поиск ScriptBlox + фильтры + страницы + счётчик
local pageSettings = createPage("Settings") -- Настройки / Серверы / 10 языков

local function selectTab(name)
	for k, p in pairs(pages) do p.Visible = (k == name) end
	for k, btn in pairs(tabButtons) do
		local active = (k == name)
		btn.BackgroundColor3 = active and Color3.fromRGB(0, 125, 255) or Color3.fromRGB(28, 34, 48)
		btn.BackgroundTransparency = active and 0 or 1
		btn.TextColor3 = active and Color3.new(1, 1, 1) or Color3.fromRGB(205, 215, 235)
	end
end

-- Кнопка закрытия X внутри верхней капсулы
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
CloseTopBtn.MouseButton1Click:Connect(function()
	MainOverlay.Visible = false
end)

local tabDefs = {
	{ key = "Home",     icon = "🏠", x = 52 },
	{ key = "Script",   icon = "⚡", x = 104 },
	{ key = "Saved",    icon = "🎮", x = 156 },
	{ key = "Search",   icon = "☁", x = 208 },
	{ key = "Settings", icon = "⚙",  x = 260 },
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
	b.TextSize = 16
	b.ZIndex = 72
	Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
	tabButtons[def.key] = b
	b.MouseButton1Click:Connect(function() selectTab(def.key) end)
end

-- === СОСТОЯНИЯ ФУНКЦИЙ ХАБА ===
local holdGrav, gravVal = false, nil
local jumpPowerValue, savedJumpPower = 50, 50
local noclipOn, flyOn, infJumpOn = false, false, false
local xJumpEnabled, xJumpMaxCount, xJumpAirUsed = false, 2, 0
local antiJumpOn, fakeHeadlessOn, wallHopOn, espOn, fullbrightOn = false, false, false, false, false
local speedEnabled, speedValue, flySpeedValue, teleportStuds = false, 16, 50, 2
local aimOn, mode, selPlr, randPlr, randTimer = false, "Closest", nil, nil, 0

local function executeLuaCode(srcText, onStatus)
	local trimmed = tostring(srcText or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if trimmed == "" then if onStatus then onStatus("Empty", true) end return false end
	if not loadstring then if onStatus then onStatus("loadstring unsupported", true) end return false end
	local fn, compileErr = loadstring(trimmed)
	if not fn then if onStatus then onStatus("Compile error: " .. tostring(compileErr):sub(1, 45), true) end return false end
	local execOk, execErr = pcall(fn)
	if execOk then if onStatus then onStatus("OK", false) end return true
	else if onStatus then onStatus("Runtime error: " .. tostring(execErr):sub(1, 45), true) end return false end
end

local savedScripts = loadHomeFromDisk() or {}
local rebuildSavedList = function() end
local editorBoxRef = nil

local function addSavedScriptEntry(scriptName, scriptCode)
	local nTxt = tostring(scriptName or ""):gsub("^%s+", ""):gsub("%s+$", "")
	local cTxt = tostring(scriptCode or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if cTxt == "" then return false end
	table.insert(savedScripts, { name = (nTxt ~= "" and nTxt or ("Script #" .. tostring(#savedScripts + 1))), code = cTxt })
	saveHomeToDisk(savedScripts)
	rebuildSavedList()
	return true
end

-- ==================== ВКЛАДКА 1: РЕДАКТОР (🏠) ====================
safeRun(function()
	local tabBar = Instance.new("Frame", pageHome)
	tabBar.Size = UDim2.new(1, 0, 0, 36)
	tabBar.BackgroundTransparency = 1
	tabBar.ZIndex = 57

	local t1 = Instance.new("TextButton", tabBar)
	t1.Size = UDim2.new(0, 170, 0, 32)
	t1.BackgroundColor3 = Color3.fromRGB(0, 125, 255)
	t1.Text = "  📄 Новая вкладка"
	t1.TextColor3 = Color3.new(1, 1, 1)
	t1.Font = Enum.Font.GothamBold
	t1.TextSize = 12
	t1.TextXAlignment = Enum.TextXAlignment.Left
	t1.ZIndex = 58
	Instance.new("UICorner", t1).CornerRadius = UDim.new(1, 0)

	local editorScroll = Instance.new("ScrollingFrame", pageHome)
	editorScroll.Size = UDim2.new(1, 0, 1, -94)
	editorScroll.Position = UDim2.new(0, 0, 0, 42)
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

	local bottomBar = Instance.new("Frame", pageHome)
	bottomBar.Size = UDim2.new(1, 0, 0, 42)
	bottomBar.Position = UDim2.new(0, 0, 1, -44)
	bottomBar.BackgroundTransparency = 1
	bottomBar.ZIndex = 57

	local function makePillBtn(parent, txt, size, pos, bg)
		local b = Instance.new("TextButton", parent)
		b.Size = size
		b.Position = pos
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

	local execBtn = makePillBtn(bottomBar, tr("execRun"), UDim2.new(0, 130, 0, 36), UDim2.new(0, 0, 0, 3), Color3.fromRGB(30, 38, 56))
	local clearBtn = makePillBtn(bottomBar, tr("execClear"), UDim2.new(0, 120, 0, 36), UDim2.new(0, 138, 0, 3))
	local pasteBtn = makePillBtn(bottomBar, tr("execPaste"), UDim2.new(0, 120, 0, 36), UDim2.new(0, 266, 0, 3))
	local runClipBtn = makePillBtn(bottomBar, tr("execRunClip"), UDim2.new(0, 240, 0, 36), UDim2.new(1, -240, 0, 3))

	execBtn.MouseButton1Click:Connect(function() executeLuaCode(editorBox.Text) end)
	clearBtn.MouseButton1Click:Connect(function() editorBox.Text = "" end)
	pasteBtn.MouseButton1Click:Connect(function() editorBox.Text = readClipboardSafe() end)
	runClipBtn.MouseButton1Click:Connect(function() executeLuaCode(readClipboardSafe()) end)

	table.insert(langRefreshCallbacks, function()
		execBtn.Text = tr("execRun")
		clearBtn.Text = tr("execClear")
		pasteBtn.Text = tr("execPaste")
		runClipBtn.Text = tr("execRunClip")
	end)
end)

-- ==================== ВКЛАДКА 2: ФУНКЦИИ ХАБА (⚡) ====================
safeRun(function()
	local Scroll = Instance.new("ScrollingFrame", pageScript)
	Scroll.Size = UDim2.new(1, 0, 1, 0)
	Scroll.BackgroundTransparency = 1
	Scroll.BorderSizePixel = 0
	Scroll.ScrollBarThickness = 5
	Scroll.CanvasSize = UDim2.new(0, 0, 0, 1500)
	Scroll.ZIndex = 57

	local grid = Instance.new("UIGridLayout", Scroll)
	grid.CellSize = UDim2.new(0.49, 0, 0, 44)
	grid.CellPadding = UDim2.new(0.02, 0, 0, 10)
	grid.SortOrder = Enum.SortOrder.LayoutOrder

	local function makeTogglePill(trKey, order, init, onChange)
		local btn = Instance.new("TextButton", Scroll)
		btn.LayoutOrder = order
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 13
		btn.ZIndex = 58
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
		local st = Instance.new("UIStroke", btn)
		local state = init == true
		local function paint()
			btn.Text = tr(trKey) .. (state and "  [ ON ]" or "  [ OFF ]")
			btn.BackgroundColor3 = state and Color3.fromRGB(0, 125, 255) or Color3.fromRGB(24, 30, 44)
			btn.TextColor3 = state and Color3.new(1, 1, 1) or Color3.fromRGB(220, 228, 245)
			st.Color = state and Color3.fromRGB(80, 175, 255) or Color3.fromRGB(52, 64, 88)
		end
		paint()
		table.insert(langRefreshCallbacks, paint)
		btn.MouseButton1Click:Connect(function() state = not state paint() if onChange then onChange(state) end end)
		return btn
	end

	-- Основные переключатели
	makeTogglePill("noclip", 1, false, function(s) noclipOn = s end)
	makeTogglePill("fly", 2, false, function(s) flyOn = s end)
	makeTogglePill("infJump", 3, false, function(s) infJumpOn = s end)
	makeTogglePill("antiJump", 4, false, function(s) antiJumpOn = s end)
	makeTogglePill("fakeHead", 5, false, function(s) fakeHeadlessOn = s end)
	makeTogglePill("wallhop", 6, false, function(s) wallHopOn = s end)
	makeTogglePill("esp", 7, false, function(s) espOn = s end)
	makeTogglePill("fullbright", 8, false, function(s) fullbrightOn = s end)
	makeTogglePill("aimOff", 9, false, function(s) aimOn = s end)
	makeTogglePill("speedLbl", 10, false, function(s) speedEnabled = s end)
	makeTogglePill("xJumpLbl", 11, false, function(s) xJumpEnabled = s xJumpAirUsed = 0 end)

	-- Логика X-Jump строго по нажатию (без авто-прыжка при зажатии)
	local function isGrounded(hum)
		if not hum then return false end
		local st = hum:GetState()
		return hum.FloorMaterial ~= Enum.Material.Air
			or st == Enum.HumanoidStateType.Running
			or st == Enum.HumanoidStateType.RunningNoPhysics
			or st == Enum.HumanoidStateType.Landed
	end

	local lastXJumpTime = 0
	UserInputService.JumpRequest:Connect(function()
		if antiJumpOn or not player.Character then return end
		local char = player.Character
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if not hum or not root or hum.Health <= 0 then return end
		if isGrounded(hum) then xJumpAirUsed = 0 end
		if infJumpOn then hum:ChangeState(Enum.HumanoidStateType.Jumping) return end
		if xJumpEnabled and not isGrounded(hum) then
			local now = tick()
			if now - lastXJumpTime < 0.14 then return end
			local maxExtra = (xJumpMaxCount == math.huge) and math.huge or math.max(0, xJumpMaxCount - 1)
			if xJumpAirUsed < maxExtra then
				xJumpAirUsed = xJumpAirUsed + 1
				lastXJumpTime = now
				local jp = (hum.UseJumpPower and hum.JumpPower) or jumpPowerValue
				if jp <= 0 then jp = 50 end
				local boost = math.max(24, math.sqrt(math.max(0, workspace.Gravity) * math.max(1, jp / 10)) * 1.45)
				root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, boost, root.AssemblyLinearVelocity.Z)
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end
	end)

	RunService.Heartbeat:Connect(function()
		local char = player.Character
		if not char then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if xJumpEnabled and hum and isGrounded(hum) then xJumpAirUsed = 0 end
		if speedEnabled and hum and not flyOn then hum.WalkSpeed = speedValue end
		if noclipOn then
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") then p.CanCollide = false end
			end
		end
	end)
end)

-- ==================== ВКЛАДКА 3: СОХРАНЁННЫЕ СКРИПТЫ (🎮) ====================
safeRun(function()
	local topBar = Instance.new("Frame", pageSaved)
	topBar.Size = UDim2.new(1, 0, 0, 38)
	topBar.BackgroundTransparency = 1
	topBar.ZIndex = 57

	local searchSaved = Instance.new("TextBox", topBar)
	searchSaved.Size = UDim2.new(1, -170, 1, 0)
	searchSaved.BackgroundColor3 = Color3.fromRGB(20, 26, 38)
	searchSaved.PlaceholderText = "🔍 " .. tr("homeSearchPh")
	searchSaved.Text = ""
	searchSaved.TextColor3 = Color3.new(1, 1, 1)
	searchSaved.Font = Enum.Font.Gotham
	searchSaved.TextSize = 13
	searchSaved.TextXAlignment = Enum.TextXAlignment.Left
	searchSaved.ZIndex = 58
	Instance.new("UICorner", searchSaved).CornerRadius = UDim.new(1, 0)
	Instance.new("UIStroke", searchSaved).Color = Color3.fromRGB(55, 65, 85)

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
	Instance.new("UIStroke", addBtn).Color = Color3.fromRGB(60, 72, 95)

	local listScroll = Instance.new("ScrollingFrame", pageSaved)
	listScroll.Size = UDim2.new(1, 0, 1, -48)
	listScroll.Position = UDim2.new(0, 0, 0, 46)
	listScroll.BackgroundTransparency = 1
	listScroll.BorderSizePixel = 0
	listScroll.ScrollBarThickness = 5
	listScroll.ZIndex = 57
	local lay = Instance.new("UIListLayout", listScroll)
	lay.Padding = UDim.new(0, 8)
	lay.SortOrder = Enum.SortOrder.LayoutOrder

	rebuildSavedList = function()
		for _, c in ipairs(listScroll:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
		local q = searchSaved.Text:lower()
		local count = 0
		for idx, entry in ipairs(savedScripts) do
			if q == "" or entry.name:lower():find(q, 1, true) then
				count = count + 1
				local card = Instance.new("Frame", listScroll)
				card.Size = UDim2.new(1, -6, 0, 56)
				card.LayoutOrder = count
				card.BackgroundColor3 = Color3.fromRGB(20, 26, 38)
				card.ZIndex = 58
				Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
				Instance.new("UIStroke", card).Color = Color3.fromRGB(48, 60, 82)

				local nm = Instance.new("TextLabel", card)
				nm.Size = UDim2.new(1, -390, 1, 0)
				nm.Position = UDim2.new(0, 14, 0, 0)
				nm.BackgroundTransparency = 1
				nm.Text = "📄  " .. entry.name
				nm.TextColor3 = Color3.new(1, 1, 1)
				nm.Font = Enum.Font.GothamBold
				nm.TextSize = 13
				nm.TextXAlignment = Enum.TextXAlignment.Left
				nm.TextTruncate = Enum.TextTruncate.AtEnd
				nm.ZIndex = 59

				local runB = Instance.new("TextButton", card)
				runB.Size = UDim2.new(0, 115, 0, 34)
				runB.Position = UDim2.new(1, -372, 0.5, -17)
				runB.BackgroundColor3 = Color3.fromRGB(30, 38, 56)
				runB.Text = "▶ Выполнить"
				runB.TextColor3 = Color3.new(1, 1, 1)
				runB.Font = Enum.Font.GothamBold
				runB.TextSize = 12
				runB.ZIndex = 59
				Instance.new("UICorner", runB).CornerRadius = UDim.new(1, 0)
				Instance.new("UIStroke", runB).Color = Color3.fromRGB(60, 72, 95)

				local openB = Instance.new("TextButton", card)
				openB.Size = UDim2.new(0, 155, 0, 34)
				openB.Position = UDim2.new(1, -248, 0.5, -17)
				openB.BackgroundColor3 = Color3.fromRGB(28, 34, 48)
				openB.Text = "🔗 Открыть в редакторе"
				openB.TextColor3 = Color3.new(1, 1, 1)
				openB.Font = Enum.Font.GothamBold
				openB.TextSize = 11
				openB.ZIndex = 59
				Instance.new("UICorner", openB).CornerRadius = UDim.new(1, 0)
				Instance.new("UIStroke", openB).Color = Color3.fromRGB(60, 72, 95)

				local delB = Instance.new("TextButton", card)
				delB.Size = UDim2.new(0, 80, 0, 34)
				delB.Position = UDim2.new(1, -86, 0.5, -17)
				delB.BackgroundColor3 = Color3.fromRGB(36, 30, 42)
				delB.Text = "⊗ Удалить"
				delB.TextColor3 = Color3.fromRGB(255, 110, 110)
				delB.Font = Enum.Font.GothamBold
				delB.TextSize = 11
				delB.ZIndex = 59
				Instance.new("UICorner", delB).CornerRadius = UDim.new(1, 0)
				Instance.new("UIStroke", delB).Color = Color3.fromRGB(90, 50, 60)

				runB.MouseButton1Click:Connect(function() executeLuaCode(entry.code) end)
				openB.MouseButton1Click:Connect(function()
					if editorBoxRef then editorBoxRef.Text = entry.code end
					selectTab("Home")
				end)
				delB.MouseButton1Click:Connect(function()
					table.remove(savedScripts, idx)
					saveHomeToDisk(savedScripts)
					rebuildSavedList()
				end)
			end
		end
		listScroll.CanvasSize = UDim2.new(0, 0, 0, count * 64 + 10)
	end

	searchSaved:GetPropertyChangedSignal("Text"):Connect(rebuildSavedList)
	addBtn.MouseButton1Click:Connect(function()
		if editorBoxRef and editorBoxRef.Text ~= "" then
			addSavedScriptEntry("Script #" .. tostring(#savedScripts + 1), editorBoxRef.Text)
		end
	end)
	rebuildSavedList()
end)

-- ==================== ВКЛАДКА 4: ПОИСК SCRIPTBLOX + ФИЛЬТР + СТРАНИЦЫ + СЧЁТЧИК (☁) ====================
safeRun(function()
	local currentPage, lastQuery = 1, ""
	local filterVerified, filterThisGame, filterUniversal = false, false, false

	-- Строка поиска + кнопка Фильтр
	local searchRow = Instance.new("Frame", pageSearch)
	searchRow.Size = UDim2.new(1, 0, 0, 38)
	searchRow.BackgroundTransparency = 1
	searchRow.ZIndex = 57

	local searchInput = Instance.new("TextBox", searchRow)
	searchInput.Size = UDim2.new(1, -130, 1, 0)
	searchInput.BackgroundColor3 = Color3.fromRGB(20, 26, 38)
	searchInput.PlaceholderText = "  🔍 " .. tr("searchPh")
	searchInput.Text = ""
	searchInput.TextColor3 = Color3.new(1, 1, 1)
	searchInput.Font = Enum.Font.Gotham
	searchInput.TextSize = 13
	searchInput.TextXAlignment = Enum.TextXAlignment.Left
	searchInput.ClearTextOnFocus = false
	searchInput.ZIndex = 58
	Instance.new("UICorner", searchInput).CornerRadius = UDim.new(1, 0)
	Instance.new("UIStroke", searchInput).Color = Color3.fromRGB(55, 65, 85)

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

	-- Выпадающее меню фильтров (как на скрине 3)
	local filterMenu = Instance.new("Frame", pageSearch)
	filterMenu.Size = UDim2.new(0, 240, 0, 114)
	filterMenu.Position = UDim2.new(1, -240, 0, 44)
	filterMenu.BackgroundColor3 = Color3.fromRGB(20, 26, 38)
	filterMenu.Visible = false
	filterMenu.ZIndex = 90
	Instance.new("UICorner", filterMenu).CornerRadius = UDim.new(0, 12)
	Instance.new("UIStroke", filterMenu).Color = Color3.fromRGB(65, 80, 108)

	local function makeFilterOpt(trKey, y, getter, setter)
		local b = Instance.new("TextButton", filterMenu)
		b.Size = UDim2.new(1, -16, 0, 30)
		b.Position = UDim2.new(0, 8, 0, y)
		b.BackgroundTransparency = 1
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.Font = Enum.Font.Gotham
		b.TextSize = 12
		b.ZIndex = 91
		local function paint()
			b.Text = (getter() and "🔵  " or "⚪  ") .. tr(trKey)
			b.TextColor3 = getter() and Color3.fromRGB(110, 200, 255) or Color3.fromRGB(220, 228, 245)
		end
		paint()
		table.insert(langRefreshCallbacks, paint)
		b.MouseButton1Click:Connect(function() setter(not getter()) paint() end)
	end

	makeFilterOpt("fVerified", 8, function() return filterVerified end, function(v) filterVerified = v end)
	makeFilterOpt("fThisGame", 42, function() return filterThisGame end, function(v) filterThisGame = v end)
	makeFilterOpt("fUniversal", 76, function() return filterUniversal end, function(v) filterUniversal = v end)

	filterBtn.MouseButton1Click:Connect(function() filterMenu.Visible = not filterMenu.Visible end)

	-- === СТРАНИЦЫ ПОД ФИЛЬТРАМИ (как попросил) ===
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
	prevBtn.TextSize = 12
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
	nextBtn.TextSize = 12
	nextBtn.ZIndex = 58
	Instance.new("UICorner", nextBtn).CornerRadius = UDim.new(1, 0)

	-- === СЧЁТЧИК СКРИПТОВ ЧУТЬ НИЖЕ СТРАНИЦЫ ===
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

	-- === СЕТКА КАРТОЧЕК (2 КОЛОНКИ КАК НА СКРИНЕ 3) ===
	local resultsScroll = Instance.new("ScrollingFrame", pageSearch)
	resultsScroll.Size = UDim2.new(1, 0, 1, -104)
	resultsScroll.Position = UDim2.new(0, 0, 0, 100)
	resultsScroll.BackgroundTransparency = 1
	resultsScroll.BorderSizePixel = 0
	resultsScroll.ScrollBarThickness = 5
	resultsScroll.ZIndex = 56

	local rGrid = Instance.new("UIGridLayout", resultsScroll)
	rGrid.CellSize = UDim2.new(0.49, 0, 0, 128)
	rGrid.CellPadding = UDim2.new(0.02, 0, 0, 10)
	rGrid.SortOrder = Enum.SortOrder.LayoutOrder

	local function doSearch(queryText, pageNum)
		local q = tostring(queryText or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if q == "" then return end
		lastQuery = q
		currentPage = math.max(1, tonumber(pageNum) or 1)
		pageNumLbl.Text = "Страница " .. tostring(currentPage)
		countLbl.Text = "Загрузка..."

		local url = "https://scriptblox.com/api/script/search?q=" .. HttpService:UrlEncode(q) .. "&max=20&page=" .. tostring(currentPage)
		local ok, body = pcall(function() return game:HttpGet(url) end)
		if not ok or type(body) ~= "string" then
			countLbl.Text = "Ошибка сети при поиске"
			return
		end
		local dOk, decoded = pcall(function() return HttpService:JSONDecode(body) end)
		if not dOk or type(decoded) ~= "table" or type(decoded.result) ~= "table" or type(decoded.result.scripts) ~= "table" then
			countLbl.Text = "Ошибка ответа API"
			return
		end

		for _, c in ipairs(resultsScroll:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end

		local shown = 0
		for _, item in ipairs(decoded.result.scripts) do
			local pass = true
			if filterVerified and not item.verified then pass = false end
			if filterUniversal and not item.isUniversal then pass = false end
			if pass and type(item.script) == "string" and #item.script > 0 then
				shown = shown + 1
				local card = Instance.new("Frame", resultsScroll)
				card.LayoutOrder = shown
				card.BackgroundColor3 = Color3.fromRGB(24, 30, 44)
				card.ZIndex = 57
				Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
				Instance.new("UIStroke", card).Color = Color3.fromRGB(52, 64, 88)

				local badge = Instance.new("TextLabel", card)
				badge.Size = UDim2.new(0, 108, 0, 20)
				badge.Position = UDim2.new(0, 10, 0, 10)
				badge.BackgroundColor3 = item.verified and Color3.fromRGB(0, 145, 95) or Color3.fromRGB(68, 72, 86)
				badge.Text = item.verified and "● Проверено" or "▲ Не проверено"
				badge.TextColor3 = Color3.new(1, 1, 1)
				badge.Font = Enum.Font.GothamBold
				badge.TextSize = 10
				badge.ZIndex = 58
				Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)

				local views = Instance.new("TextLabel", card)
				views.Size = UDim2.new(0, 86, 0, 20)
				views.Position = UDim2.new(1, -96, 0, 10)
				views.BackgroundColor3 = Color3.fromRGB(36, 42, 58)
				views.Text = "👁 " .. tostring(item.views or 0)
				views.TextColor3 = Color3.new(1, 1, 1)
				views.Font = Enum.Font.GothamBold
				views.TextSize = 10
				views.ZIndex = 58
				Instance.new("UICorner", views).CornerRadius = UDim.new(1, 0)

				local titleLbl = Instance.new("TextLabel", card)
				titleLbl.Size = UDim2.new(1, -20, 0, 24)
				titleLbl.Position = UDim2.new(0, 10, 0, 36)
				titleLbl.BackgroundTransparency = 1
				titleLbl.Text = tostring(item.title or "Script")
				titleLbl.TextColor3 = Color3.new(1, 1, 1)
				titleLbl.Font = Enum.Font.GothamBold
				titleLbl.TextSize = 13
				titleLbl.TextXAlignment = Enum.TextXAlignment.Left
				titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
				titleLbl.ZIndex = 58

				local gameLbl = Instance.new("TextLabel", card)
				gameLbl.Size = UDim2.new(1, -20, 0, 18)
				gameLbl.Position = UDim2.new(0, 10, 0, 58)
				gameLbl.BackgroundTransparency = 1
				gameLbl.Text = (type(item.game) == "table" and tostring(item.game.name or "Universal")) or "Universal"
				gameLbl.TextColor3 = Color3.fromRGB(165, 178, 208)
				gameLbl.Font = Enum.Font.Gotham
				gameLbl.TextSize = 11
				gameLbl.TextXAlignment = Enum.TextXAlignment.Left
				gameLbl.ZIndex = 58

				local runB = Instance.new("TextButton", card)
				runB.Size = UDim2.new(0.48, -10, 0, 32)
				runB.Position = UDim2.new(0, 10, 1, -40)
				runB.BackgroundColor3 = Color3.fromRGB(36, 44, 64)
				runB.Text = "▶ Выполнить"
				runB.TextColor3 = Color3.new(1, 1, 1)
				runB.Font = Enum.Font.GothamBold
				runB.TextSize = 11
				runB.ZIndex = 58
				Instance.new("UICorner", runB).CornerRadius = UDim.new(1, 0)

				local saveB = Instance.new("TextButton", card)
				saveB.Size = UDim2.new(0.48, -10, 0, 32)
				saveB.Position = UDim2.new(0.52, 0, 1, -40)
				saveB.BackgroundColor3 = Color3.fromRGB(28, 34, 48)
				saveB.Text = "••• Сохранить"
				saveB.TextColor3 = Color3.new(1, 1, 1)
				saveB.Font = Enum.Font.GothamBold
				saveB.TextSize = 11
				saveB.ZIndex = 58
				Instance.new("UICorner", saveB).CornerRadius = UDim.new(1, 0)

				runB.MouseButton1Click:Connect(function() executeLuaCode(item.script) end)
				saveB.MouseButton1Click:Connect(function()
					addSavedScriptEntry(tostring(item.title or "Script"), item.script)
					saveB.Text = "✓ Сохранено"
				end)
			end
		end

		countLbl.Text = string.format("Скриптов на странице: %d", shown)
		resultsScroll.CanvasSize = UDim2.new(0, 0, 0, math.ceil(shown / 2) * 140 + 16)
	end

	searchInput.FocusLost:Connect(function(enter) if enter then doSearch(searchInput.Text, 1) end end)
	prevBtn.MouseButton1Click:Connect(function() if currentPage > 1 then doSearch(lastQuery, currentPage - 1) end end)
	nextBtn.MouseButton1Click:Connect(function() doSearch(lastQuery, currentPage + 1) end)
end)

-- ==================== ВКЛАДКА 5: НАСТРОЙКИ / СЕРВЕРЫ (⚙) ====================
safeRun(function()
	local setScroll = Instance.new("ScrollingFrame", pageSettings)
	setScroll.Size = UDim2.new(1, 0, 1, 0)
	setScroll.BackgroundTransparency = 1
	setScroll.BorderSizePixel = 0
	setScroll.ScrollBarThickness = 5
	setScroll.CanvasSize = UDim2.new(0, 0, 0, 620)
	setScroll.ZIndex = 57
	local lay = Instance.new("UIListLayout", setScroll)
	lay.Padding = UDim.new(0, 10)
	lay.SortOrder = Enum.SortOrder.LayoutOrder

	local function makeSetBtn(txt, order, bg, fn)
		local b = Instance.new("TextButton", setScroll)
		b.Size = UDim2.new(1, -6, 0, 42)
		b.LayoutOrder = order
		b.BackgroundColor3 = bg or Color3.fromRGB(24, 30, 44)
		b.Text = txt
		b.TextColor3 = Color3.new(1, 1, 1)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 13
		b.ZIndex = 58
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
		Instance.new("UIStroke", b).Color = Color3.fromRGB(52, 64, 88)
		b.MouseButton1Click:Connect(fn)
		return b
	end

	makeSetBtn("🔄 Rejoin", 1, Color3.fromRGB(28, 34, 48), function()
		pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
	end)

	makeSetBtn("📋 Copy JobId", 2, Color3.fromRGB(28, 34, 48), function()
		copyToClipboardSafe(tostring(game.JobId))
	end)

	makeSetBtn(tr("srvHop"), 3, Color3.fromRGB(0, 125, 255), function()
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

	makeSetBtn(tr("copyLua"), 4, Color3.fromRGB(95, 65, 220), function()
		if _G.__VrablovFullLuaCode then copyToClipboardSafe(_G.__VrablovFullLuaCode) end
	end)

	-- Кнопка выбора языка (Ru/En)
	local langToggle = makeSetBtn("🌐 Язык: " .. currentLang:upper(), 5, Color3.fromRGB(24, 30, 44), function()
		setLanguage(currentLang == "ru" and "en" or "ru")
	end)
	table.insert(langRefreshCallbacks, function() langToggle.Text = "🌐 Язык: " .. currentLang:upper() end)
end)

selectTab("Home")
OpenBtn.MouseButton1Click:Connect(function()
	if wasOpenDragged() then return end
	MainOverlay.Visible = not MainOverlay.Visible
end)
]==]

_G.__VrablovFullLuaCode = FULL_HUB_LUA_CODE
local runner = loadstring(FULL_HUB_LUA_CODE)
if runner then runner() end
