-- Vrablov Hub V2 | Без ТП назад + фикс Rejoin и входа по JobId + Speed ON/OFF + мини-кнопка + 10 языков + VC Servers + X-Jump
local FULL_HUB_LUA_CODE = [==[
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local TextChatService = game:GetService("TextChatService")

local VoiceChatService = nil
pcall(function()
	VoiceChatService = game:GetService("VoiceChatService")
end)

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
			if g.Name == "VrablovHub" then
				g:Destroy()
			end
		end
	end)
end

if _G.VrablovAimConn then
	pcall(function() _G.VrablovAimConn:Disconnect() end)
	_G.VrablovAimConn = nil
end

if _G.VrablovFollowHitboxConn then
	pcall(function() _G.VrablovFollowHitboxConn:Disconnect() end)
	_G.VrablovFollowHitboxConn = nil
end

local function copyToClipboardSafe(txt)
	local ok = pcall(function()
		if setclipboard then
			setclipboard(txt)
		elseif toclipboard then
			toclipboard(txt)
		else
			error("No clipboard")
		end
	end)
	return ok
end

local function safeRun(fn)
	local ok, err = pcall(fn)
	if not ok then
		warn("[VrablovHub]", tostring(err))
	end
	return ok
end

local HOME_SAVE_FILE = "VrablovHub_HomeScripts.json"
local LANG_SAVE_FILE = "VrablovHub_Lang.txt"

local function hasFileIO()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

-- ===== 10 ЯЗЫКОВ: [На самом языке] ([На выбранном языке]) =====
local LANGUAGES = {
	{
		code = "en",
		native = "English",
		labelIn = {
			en = "English", ru = "Английский", ja = "英語", es = "Inglés", fr = "Anglais",
			de = "Englisch", zh = "英语", ko = "영어", pt = "Inglês", ar = "الإنجليزية"
		}
	},
	{
		code = "ru",
		native = "Русский",
		labelIn = {
			en = "Russian", ru = "Русский", ja = "ロシア語", es = "Ruso", fr = "Russe",
			de = "Russisch", zh = "俄语", ko = "러시아어", pt = "Russo", ar = "الروسية"
		}
	},
	{
		code = "ja",
		native = "日本語",
		labelIn = {
			en = "Japanese", ru = "Японский", ja = "日本語", es = "Japonés", fr = "Japonais",
			de = "Japanisch", zh = "日语", ko = "일본어", pt = "Japonês", ar = "اليابانية"
		}
	},
	{
		code = "es",
		native = "Español",
		labelIn = {
			en = "Spanish", ru = "Испанский", ja = "スペイン語", es = "Español", fr = "Espagnol",
			de = "Spanisch", zh = "西班牙语", ko = "스페인어", pt = "Espanhol", ar = "الإسبانية"
		}
	},
	{
		code = "fr",
		native = "Français",
		labelIn = {
			en = "French", ru = "Французский", ja = "フランス語", es = "Francés", fr = "Français",
			de = "Französisch", zh = "法语", ko = "프랑스어", pt = "Francês", ar = "الفرنسية"
		}
	},
	{
		code = "de",
		native = "Deutsch",
		labelIn = {
			en = "German", ru = "Немецкий", ja = "ドイツ語", es = "Alemán", fr = "Allemand",
			de = "Deutsch", zh = "德语", ko = "독일어", pt = "Alemão", ar = "الألمانية"
		}
	},
	{
		code = "zh",
		native = "中文 (简体)",
		labelIn = {
			en = "Chinese", ru = "Китайский", ja = "中国語", es = "Chino", fr = "Chinois",
			de = "Chinesisch", zh = "中文", ko = "중국어", pt = "Chinês", ar = "الصينية"
		}
	},
	{
		code = "ko",
		native = "한국어",
		labelIn = {
			en = "Korean", ru = "Корейский", ja = "韓国語", es = "Coreano", fr = "Coréen",
			de = "Koreanisch", zh = "韩语", ko = "한국어", pt = "Coreano", ar = "الكورية"
		}
	},
	{
		code = "pt",
		native = "Português",
		labelIn = {
			en = "Portuguese", ru = "Португальский", ja = "ポルトガル語", es = "Portugués", fr = "Portugais",
			de = "Portugiesisch", zh = "葡萄牙语", ko = "포르투갈어", pt = "Português", ar = "البرتغالية"
		}
	},
	{
		code = "ar",
		native = "العربية",
		labelIn = {
			en = "Arabic", ru = "Арабский", ja = "アラビア語", es = "Árabe", fr = "Arabe",
			de = "Arabisch", zh = "阿拉伯语", ko = "아랍어", pt = "Árabe", ar = "العربية"
		}
	},
}

local TRANSLATIONS = {
	en = {
		hubTitle = "  Vrablov Hub V2",
		langSection = "🌐 Language",
		langChanged = "Language switched to: ",
		gravTitle = "🌀 Gravity",
		gravLbl = "Gravity:",
		autoJumpLbl = "Auto Jump:",
		customJumpLbl = "Custom Jump:",
		applyBtn = "Apply",
		lowGrav = "Low",
		normGrav = "Normal",
		highGrav = "High",
		resetGrav = "Reset",
		holdOff = "🔒 Hold: OFF",
		holdOn = "🔒 Hold: ON",
		aimOff = "🎯 Aimbot [ OFF ]",
		aimOn = "🎯 Aimbot [ ON ]",
		noclip = "🚫 Noclip",
		fly = "✈ Fly",
		infJump = "🦘 Infinite Jump",
		xJumpLbl = "⚡ X-Jump (min 1 .. inf)",
		antiJump = "🚫 Anti-Jump",
		fakeHead = "🎭 Fake Headless",
		wallhop = "🧗 Auto Wallhop",
		esp = "👁 ESP",
		fullbright = "💡 Fullbright",
		speedLbl = "⚡ Player Speed",
		flySpeedLbl = "✈ Fly Speed",
		morphTitle = "🧬 Player Morph (+animations)",
		morphPh = "Username or User ID...",
		tpHolderLbl = "🌀 Teleport Studs (1 stud = 1m)",
		tpBtn = "🌀 Teleport Forward",
		lagBtn = "💥 Lag (1 sec)",
		emoteToggle = "🎭 Emotes Menu",
		fixMove = "🛠 Fix Character Movement",
		addMini = "➕ Add Mini Button",
		pickMiniHint = "Choose function for mini button",
		pickAim = "🎯 Aimbot",
		pickGrav = "🔒 Hold Gravity",
		homeTitle = "🏠 Home — Saved Scripts",
		homeSaveBtn = "+ Save to Home",
		homeNamePh = "Name...",
		homeCodePh = "Code or loadstring(...)",
		codeTitle = ">_ Code / Large Lua Scripts",
		codeExec = "▶ Run",
		codeClear = "🗑 Clear",
		searchTitle = "🔍 Search (scriptblox.com)",
		searchBtn = "Search",
		searchPh = "Game or script name...",
		srvReady = "Server ready • PlaceId: ",
		copyLua = "📋 Copy Lua Code",
		copiedLua = "✓ Lua Code Copied",
		autoExecOn = "🚀 Auto-Exec All Games: ON",
		autoExecOff = "🚀 Auto-Exec All Games: OFF",
		srvHop = "⚡ Server Hop",
		vcServers = "🎙 VC Servers",
		regionPrefix = "🌍 Region: ",
	},
	ru = {
		hubTitle = "  Vrablov Hub V2",
		langSection = "🌐 Язык",
		langChanged = "Язык изменён на: ",
		gravTitle = "🌀 Гравитация",
		gravLbl = "Гравитация:",
		autoJumpLbl = "Авто-прыжок:",
		customJumpLbl = "Свой прыжок:",
		applyBtn = "Применить",
		lowGrav = "Низкая",
		normGrav = "Норм",
		highGrav = "Высокая",
		resetGrav = "Сброс",
		holdOff = "🔒 Держать: Выкл",
		holdOn = "🔒 Держать: Вкл",
		aimOff = "🎯 Аимбот [ OFF ]",
		aimOn = "🎯 Аимбот [ ON ]",
		noclip = "🚫 Noclip",
		fly = "✈ Fly",
		infJump = "🦘 Infinite Jump",
		xJumpLbl = "⚡ X-прыжок (от 1 до inf)",
		antiJump = "🚫 Anti-Jump",
		fakeHead = "🎭 Fake Headless",
		wallhop = "🧗 Auto Wallhop",
		esp = "👁 ESP",
		fullbright = "💡 Fullbright",
		speedLbl = "⚡ Speed игрока",
		flySpeedLbl = "✈ Fly Speed",
		morphTitle = "🧬 Морф в игрока (+анимации)",
		morphPh = "Ник или User ID...",
		tpHolderLbl = "🌀 Studs для телепорта (1 stud = 1 метр)",
		tpBtn = "🌀 Телепорт вперёд",
		lagBtn = "💥 Лаг (1 сек)",
		emoteToggle = "🎭 Меню эмоций",
		fixMove = "🛠 Починить движение персонажа",
		addMini = "➕ Добавить маленькую кнопку",
		pickMiniHint = "Выберите функцию, которую хотите сделать маленькой кнопкой",
		pickAim = "🎯 Аимбот",
		pickGrav = "🔒 Держать гравитацию",
		homeTitle = "🏠 Дом — Сохранённые скрипты",
		homeSaveBtn = "+ Сохранить в Дом",
		homeNamePh = "Название...",
		homeCodePh = "Код или loadstring(...)",
		codeTitle = ">_ Ввод локодов / крупных Lua-скриптов",
		codeExec = "▶ Загрузить",
		codeClear = "🗑 Очистить",
		searchTitle = "🔍 Поиск (scriptblox.com)",
		searchBtn = "Найти",
		searchPh = "Введите название игры или скрипта...",
		srvReady = "Сервер готов • PlaceId: ",
		copyLua = "📋 Копировать Lua-код",
		copiedLua = "✓ Lua-код скопирован",
		autoExecOn = "🚀 Автозагрузка во всех играх: Вкл",
		autoExecOff = "🚀 Автозагрузка во всех играх: Выкл",
		srvHop = "⚡ Server Hop",
		vcServers = "🎙 VC Servers",
		regionPrefix = "🌍 Реджон: ",
	},
	ja = {
		hubTitle = "  Vrablov Hub V2",
		langSection = "🌐 言語",
		langChanged = "言語を変更しました: ",
		gravTitle = "🌀 重力",
		gravLbl = "重力:",
		autoJumpLbl = "自動ジャンプ:",
		customJumpLbl = "カスタムジャンプ:",
		applyBtn = "適用",
		lowGrav = "低い",
		normGrav = "標準",
		highGrav = "高い",
		resetGrav = "リセット",
		holdOff = "🔒 固定: オフ",
		holdOn = "🔒 固定: オン",
		aimOff = "🎯 エイムボット [ OFF ]",
		aimOn = "🎯 エイムボット [ ON ]",
		noclip = "🚫 通り抜け (Noclip)",
		fly = "✈ 飛行 (Fly)",
		infJump = "🦘 無限ジャンプ",
		xJumpLbl = "⚡ Xジャンプ (1〜inf)",
		antiJump = "🚫 ジャンプ無効",
		fakeHead = "🎭 フェイクヘッドレス",
		wallhop = "🧗 オートウォールホップ",
		esp = "👁 ESP",
		fullbright = "💡 フルブライト",
		speedLbl = "⚡ 移動速度",
		flySpeedLbl = "✈ 飛行速度",
		morphTitle = "🧬 プレイヤー変身 (+アニメーション)",
		morphPh = "ユーザー名またはID...",
		tpHolderLbl = "🌀 テレポート距離 (Studs)",
		tpBtn = "🌀 前方へテレポート",
		lagBtn = "💥 ラグ (1秒)",
		emoteToggle = "🎭 エモートメニュー",
		fixMove = "🛠 キャラクター移動を修復",
		addMini = "➕ ミニボタンを追加",
		pickMiniHint = "ミニボタンにする機能を選択",
		pickAim = "🎯 エイムボット",
		pickGrav = "🔒 重力を固定",
		homeTitle = "🏠 ホーム — 保存済みスクリプト",
		homeSaveBtn = "+ ホームに保存",
		homeNamePh = "名前...",
		homeCodePh = "コードまたは loadstring(...)",
		codeTitle = ">_ Luaスクリプトエディタ",
		codeExec = "▶ 実行",
		codeClear = "🗑 クリア",
		searchTitle = "🔍 検索 (scriptblox.com)",
		searchBtn = "検索",
		searchPh = "ゲーム名またはスクリプト名...",
		srvReady = "サーバー準備完了 • PlaceId: ",
		copyLua = "📋 Luaコードをコピー",
		copiedLua = "✓ コピー完了",
		autoExecOn = "🚀 全ゲーム自動実行: オン",
		autoExecOff = "🚀 全ゲーム自動実行: オフ",
		srvHop = "⚡ サーバー移動",
		vcServers = "🎙 VC Servers",
		regionPrefix = "🌍 リージョン: ",
	},
	es = {
		hubTitle = "  Vrablov Hub V2",
		langSection = "🌐 Idioma",
		langChanged = "Idioma cambiado a: ",
		gravTitle = "🌀 Gravedad",
		gravLbl = "Gravedad:",
		autoJumpLbl = "Salto auto:",
		customJumpLbl = "Salto custom:",
		applyBtn = "Aplicar",
		lowGrav = "Baja",
		normGrav = "Normal",
		highGrav = "Alta",
		resetGrav = "Reiniciar",
		holdOff = "🔒 Fijar: OFF",
		holdOn = "🔒 Fijar: ON",
		aimOff = "🎯 Aimbot [ OFF ]",
		aimOn = "🎯 Aimbot [ ON ]",
		noclip = "🚫 Noclip",
		fly = "✈ Fly",
		infJump = "🦘 Salto Infinito",
		xJumpLbl = "⚡ X-Salto (min 1 .. inf)",
		antiJump = "🚫 Anti-Salto",
		fakeHead = "🎭 Fake Headless",
		wallhop = "🧗 Auto Wallhop",
		esp = "👁 ESP",
		fullbright = "💡 Fullbright",
		speedLbl = "⚡ Velocidad",
		flySpeedLbl = "✈ Vel. Fly",
		morphTitle = "🧬 Morfaje (+animaciones)",
		morphPh = "Usuario o ID...",
		tpHolderLbl = "🌀 Studs de TP",
		tpBtn = "🌀 TP Adelante",
		lagBtn = "💥 Lag (1 seg)",
		emoteToggle = "🎭 Menú Emotes",
		fixMove = "🛠 Arreglar Movimiento",
		addMini = "➕ Añadir Mini Botón",
		pickMiniHint = "Elige función para mini botón",
		pickAim = "🎯 Aimbot",
		pickGrav = "🔒 Fijar Gravedad",
		homeTitle = "🏠 Inicio — Scripts Guardados",
		homeSaveBtn = "+ Guardar en Inicio",
		homeNamePh = "Nombre...",
		homeCodePh = "Código o loadstring(...)",
		codeTitle = ">_ Código / Scripts Lua",
		codeExec = "▶ Ejecutar",
		codeClear = "🗑 Limpiar",
		searchTitle = "🔍 Buscar (scriptblox.com)",
		searchBtn = "Buscar",
		searchPh = "Juego o script...",
		srvReady = "Servidor listo • PlaceId: ",
		copyLua = "📋 Copiar Código Lua",
		copiedLua = "✓ Código Lua Copiado",
		autoExecOn = "🚀 Auto-Ejecutar: ON",
		autoExecOff = "🚀 Auto-Ejecutar: OFF",
		srvHop = "⚡ Cambiar Servidor",
		vcServers = "🎙 VC Servers",
		regionPrefix = "🌍 Región: ",
	},
	fr = {
		hubTitle = "  Vrablov Hub V2",
		langSection = "🌐 Langue",
		langChanged = "Langue changée : ",
		gravTitle = "🌀 Gravité",
		gravLbl = "Gravité:",
		autoJumpLbl = "Saut auto:",
		customJumpLbl = "Saut perso:",
		applyBtn = "Appliquer",
		lowGrav = "Basse",
		normGrav = "Normale",
		highGrav = "Haute",
		resetGrav = "Reset",
		holdOff = "🔒 Fixer : OFF",
		holdOn = "🔒 Fixer : ON",
		aimOff = "🎯 Aimbot [ OFF ]",
		aimOn = "🎯 Aimbot [ ON ]",
		noclip = "🚫 Noclip",
		fly = "✈ Fly",
		infJump = "🦘 Saut Infini",
		xJumpLbl = "⚡ X-Saut (min 1 .. inf)",
		antiJump = "🚫 Anti-Saut",
		fakeHead = "🎭 Fake Headless",
		wallhop = "🧗 Auto Wallhop",
		esp = "👁 ESP",
		fullbright = "💡 Fullbright",
		speedLbl = "⚡ Vitesse Joueur",
		flySpeedLbl = "✈ Vitesse Fly",
		morphTitle = "🧬 Morph (+animations)",
		morphPh = "Pseudo ou ID...",
		tpHolderLbl = "🌀 Studs TP",
		tpBtn = "🌀 TP Avant",
		lagBtn = "💥 Lag (1 sec)",
		emoteToggle = "🎭 Menu Emotes",
		fixMove = "🛠 Réparer Mouvement",
		addMini = "➕ Ajouter Mini Bouton",
		pickMiniHint = "Choisir fonction mini bouton",
		pickAim = "🎯 Aimbot",
		pickGrav = "🔒 Fixer Gravité",
		homeTitle = "🏠 Accueil — Scripts Sauvés",
		homeSaveBtn = "+ Sauver à l'Accueil",
		homeNamePh = "Nom...",
		homeCodePh = "Code ou loadstring(...)",
		codeTitle = ">_ Code / Scripts Lua",
		codeExec = "▶ Lancer",
		codeClear = "🗑 Effacer",
		searchTitle = "🔍 Recherche (scriptblox.com)",
		searchBtn = "Chercher",
		searchPh = "Jeu ou script...",
		srvReady = "Serveur prêt • PlaceId: ",
		copyLua = "📋 Copier Code Lua",
		copiedLua = "✓ Code Lua Copié",
		autoExecOn = "🚀 Auto-Exec : ON",
		autoExecOff = "🚀 Auto-Exec : OFF",
		srvHop = "⚡ Changer Serveur",
		vcServers = "🎙 VC Servers",
		regionPrefix = "🌍 Région : ",
	},
	de = {
		hubTitle = "  Vrablov Hub V2",
		langSection = "🌐 Sprache",
		langChanged = "Sprache geändert zu: ",
		gravTitle = "🌀 Gravitation",
		gravLbl = "Gravitation:",
		autoJumpLbl = "Auto-Sprung:",
		customJumpLbl = "Sprungkraft:",
		applyBtn = "Anwenden",
		lowGrav = "Niedrig",
		normGrav = "Normal",
		highGrav = "Hoch",
		resetGrav = "Reset",
		holdOff = "🔒 Halten: AUS",
		holdOn = "🔒 Halten: AN",
		aimOff = "🎯 Aimbot [ OFF ]",
		aimOn = "🎯 Aimbot [ ON ]",
		noclip = "🚫 Noclip",
		fly = "✈ Fly",
		infJump = "🦘 Unendlich Sprung",
		xJumpLbl = "⚡ X-Sprung (min 1 .. inf)",
		antiJump = "🚫 Anti-Sprung",
		fakeHead = "🎭 Fake Headless",
		wallhop = "🧗 Auto Wallhop",
		esp = "👁 ESP",
		fullbright = "💡 Fullbright",
		speedLbl = "⚡ Spieler-Tempo",
		flySpeedLbl = "✈ Fly-Tempo",
		morphTitle = "🧬 Morph (+Animationen)",
		morphPh = "Name oder User-ID...",
		tpHolderLbl = "🌀 TP Studs",
		tpBtn = "🌀 Vorwärts TP",
		lagBtn = "💥 Lag (1 Sek.)",
		emoteToggle = "🎭 Emote-Menü",
		fixMove = "🛠 Bewegung Reparieren",
		addMini = "➕ Mini-Button Hinzufügen",
		pickMiniHint = "Funktion für Mini-Button wählen",
		pickAim = "🎯 Aimbot",
		pickGrav = "🔒 Gravitation Halten",
		homeTitle = "🏠 Start — Gespeicherte Skripte",
		homeSaveBtn = "+ In Start Speichern",
		homeNamePh = "Name...",
		homeCodePh = "Code oder loadstring(...)",
		codeTitle = ">_ Code / Lua-Skripte",
		codeExec = "▶ Starten",
		codeClear = "🗑 Leeren",
		searchTitle = "🔍 Suche (scriptblox.com)",
		searchBtn = "Suchen",
		searchPh = "Spiel oder Skript...",
		srvReady = "Server bereit • PlaceId: ",
		copyLua = "📋 Lua-Code Kopieren",
		copiedLua = "✓ Lua-Code Kopiert",
		autoExecOn = "🚀 Auto-Exec: AN",
		autoExecOff = "🚀 Auto-Exec: AUS",
		srvHop = "⚡ Serverwechsel",
		vcServers = "🎙 VC Servers",
		regionPrefix = "🌍 Region: ",
	},
	zh = {
		hubTitle = "  Vrablov Hub V2",
		langSection = "🌐 语言",
		langChanged = "语言已切换为：",
		gravTitle = "🌀 重力",
		gravLbl = "重力:",
		autoJumpLbl = "自动跳跃:",
		customJumpLbl = "自定义跳跃:",
		applyBtn = "应用",
		lowGrav = "低",
		normGrav = "标准",
		highGrav = "高",
		resetGrav = "重置",
		holdOff = "🔒 锁定重力: 关",
		holdOn = "🔒 锁定重力: 开",
		aimOff = "🎯 自瞄 [ OFF ]",
		aimOn = "🎯 自瞄 [ ON ]",
		noclip = "🚫 穿墙 (Noclip)",
		fly = "✈ 飞行 (Fly)",
		infJump = "🦘 无限跳跃",
		xJumpLbl = "⚡ X连跳 (最少1 .. inf)",
		antiJump = "🚫 禁止跳跃",
		fakeHead = "🎭 假无头",
		wallhop = "🧗 自动蹬墙跳",
		esp = "👁 透视 (ESP)",
		fullbright = "💡 全亮",
		speedLbl = "⚡ 玩家速度",
		flySpeedLbl = "✈ 飞行速度",
		morphTitle = "🧬 变身玩家 (+动画)",
		morphPh = "用户名或 ID...",
		tpHolderLbl = "🌀 传送距离 (Studs)",
		tpBtn = "🌀 向前传送",
		lagBtn = "💥 卡顿 (1秒)",
		emoteToggle = "🎭 动作菜单",
		fixMove = "🛠 修复角色移动",
		addMini = "➕ 添加小按钮",
		pickMiniHint = "选择小按钮功能",
		pickAim = "🎯 自瞄",
		pickGrav = "🔒 锁定重力",
		homeTitle = "🏠 主页 — 已保存脚本",
		homeSaveBtn = "+ 保存到主页",
		homeNamePh = "名称...",
		homeCodePh = "代码或 loadstring(...)",
		codeTitle = ">_ 代码 / Lua 脚本",
		codeExec = "▶ 运行",
		codeClear = "🗑 清空",
		searchTitle = "🔍 搜索 (scriptblox.com)",
		searchBtn = "搜索",
		searchPh = "游戏或脚本名称...",
		srvReady = "服务器就绪 • PlaceId: ",
		copyLua = "📋 复制 Lua 代码",
		copiedLua = "✓ 已复制 Lua 代码",
		autoExecOn = "🚀 全局自动执行: 开",
		autoExecOff = "🚀 全局自动执行: 关",
		srvHop = "⚡ 换服",
		vcServers = "🎙 VC Servers",
		regionPrefix = "🌍 地区: ",
	},
	ko = {
		hubTitle = "  Vrablov Hub V2",
		langSection = "🌐 언어",
		langChanged = "언어 변경됨: ",
		gravTitle = "🌀 중력",
		gravLbl = "중력:",
		autoJumpLbl = "자동 점프:",
		customJumpLbl = "커스텀 점프:",
		applyBtn = "적용",
		lowGrav = "낮음",
		normGrav = "보통",
		highGrav = "높음",
		resetGrav = "초기화",
		holdOff = "🔒 중력 고정: 끔",
		holdOn = "🔒 중력 고정: 켬",
		aimOff = "🎯 에임봇 [ OFF ]",
		aimOn = "🎯 에임봇 [ ON ]",
		noclip = "🚫 노클립",
		fly = "✈ 비행 (Fly)",
		infJump = "🦘 무한 점프",
		xJumpLbl = "⚡ X점프 (최소 1 .. inf)",
		antiJump = "🚫 점프 방지",
		fakeHead = "🎭 페이크 헤드리스",
		wallhop = "🧗 자동 월홉",
		esp = "👁 ESP",
		fullbright = "💡 밝게",
		speedLbl = "⚡ 이동 속도",
		flySpeedLbl = "✈ 비행 속도",
		morphTitle = "🧬 플레이어 변신 (+애니메이션)",
		morphPh = "닉네임 또는 ID...",
		tpHolderLbl = "🌀 텔레포트 거리 (Studs)",
		tpBtn = "🌀 앞으로 텔레포트",
		lagBtn = "💥 렉 (1초)",
		emoteToggle = "🎭 감정표현 메뉴",
		fixMove = "🛠 캐릭터 이동 복구",
		addMini = "➕ 미니 버튼 추가",
		pickMiniHint = "미니 버튼 기능 선택",
		pickAim = "🎯 에임봇",
		pickGrav = "🔒 중력 고정",
		homeTitle = "🏠 홈 — 저장된 스크립트",
		homeSaveBtn = "+ 홈에 저장",
		homeNamePh = "이름...",
		homeCodePh = "코드 또는 loadstring(...)",
		codeTitle = ">_ 코드 / Lua 스크립트",
		codeExec = "▶ 실행",
		codeClear = "🗑 지우기",
		searchTitle = "🔍 검색 (scriptblox.com)",
		searchBtn = "검색",
		searchPh = "게임 또는 스크립트...",
		srvReady = "서버 준비됨 • PlaceId: ",
		copyLua = "📋 Lua 코드 복사",
		copiedLua = "✓ Lua 코드 복사됨",
		autoExecOn = "🚀 전체 자동실행: 켬",
		autoExecOff = "🚀 전체 자동실행: 끔",
		srvHop = "⚡ 서버 이동",
		vcServers = "🎙 VC Servers",
		regionPrefix = "🌍 지역: ",
	},
	pt = {
		hubTitle = "  Vrablov Hub V2",
		langSection = "🌐 Idioma",
		langChanged = "Idioma alterado para: ",
		gravTitle = "🌀 Gravidade",
		gravLbl = "Gravidade:",
		autoJumpLbl = "Pulo auto:",
		customJumpLbl = "Pulo custom:",
		applyBtn = "Aplicar",
		lowGrav = "Baixa",
		normGrav = "Normal",
		highGrav = "Alta",
		resetGrav = "Resetar",
		holdOff = "🔒 Fixar: OFF",
		holdOn = "🔒 Fixar: ON",
		aimOff = "🎯 Aimbot [ OFF ]",
		aimOn = "🎯 Aimbot [ ON ]",
		noclip = "🚫 Noclip",
		fly = "✈ Fly",
		infJump = "🦘 Pulo Infinito",
		xJumpLbl = "⚡ X-Pulo (mín 1 .. inf)",
		antiJump = "🚫 Anti-Pulo",
		fakeHead = "🎭 Fake Headless",
		wallhop = "🧗 Auto Wallhop",
		esp = "👁 ESP",
		fullbright = "💡 Fullbright",
		speedLbl = "⚡ Velocidade",
		flySpeedLbl = "✈ Vel. Fly",
		morphTitle = "🧬 Morph (+animações)",
		morphPh = "Usuário ou ID...",
		tpHolderLbl = "🌀 Studs de TP",
		tpBtn = "🌀 TP à Frente",
		lagBtn = "💥 Lag (1 seg)",
		emoteToggle = "🎭 Menu Emotes",
		fixMove = "🛠 Corrigir Movimento",
		addMini = "➕ Add Mini Botão",
		pickMiniHint = "Escolha função do mini botão",
		pickAim = "🎯 Aimbot",
		pickGrav = "🔒 Fixar Gravidade",
		homeTitle = "🏠 Início — Scripts Salvos",
		homeSaveBtn = "+ Salvar no Início",
		homeNamePh = "Nome...",
		homeCodePh = "Código ou loadstring(...)",
		codeTitle = ">_ Código / Scripts Lua",
		codeExec = "▶ Executar",
		codeClear = "🗑 Limpar",
		searchTitle = "🔍 Buscar (scriptblox.com)",
		searchBtn = "Buscar",
		searchPh = "Jogo ou script...",
		srvReady = "Servidor pronto • PlaceId: ",
		copyLua = "📋 Copiar Código Lua",
		copiedLua = "✓ Código Lua Copiado",
		autoExecOn = "🚀 Auto-Exec: ON",
		autoExecOff = "🚀 Auto-Exec: OFF",
		srvHop = "⚡ Trocar Servidor",
		vcServers = "🎙 VC Servers",
		regionPrefix = "🌍 Região: ",
	},
	ar = {
		hubTitle = "  Vrablov Hub V2",
		langSection = "🌐 اللغة",
		langChanged = "تم تغيير اللغة إلى: ",
		gravTitle = "🌀 الجاذبية",
		gravLbl = "الجاذبية:",
		autoJumpLbl = "قفز تلقائي:",
		customJumpLbl = "قفز مخصص:",
		applyBtn = "تطبيق",
		lowGrav = "منخفضة",
		normGrav = "عادية",
		highGrav = "عالية",
		resetGrav = "إعادة",
		holdOff = "🔒 تثبيت: إيقاف",
		holdOn = "🔒 تثبيت: تشغيل",
		aimOff = "🎯 Aimbot [ OFF ]",
		aimOn = "🎯 Aimbot [ ON ]",
		noclip = "🚫 اختراق (Noclip)",
		fly = "✈ طيران (Fly)",
		infJump = "🦘 قفز لانهائي",
		xJumpLbl = "⚡ قفز X (أدنى 1 .. inf)",
		antiJump = "🚫 منع القفز",
		fakeHead = "🎭 إخفاء الرأس",
		wallhop = "🧗 قفز الجدران",
		esp = "👁 ESP",
		fullbright = "💡 إضاءة كاملة",
		speedLbl = "⚡ سرعة اللاعب",
		flySpeedLbl = "✈ سرعة الطيران",
		morphTitle = "🧬 تحول لاعب (+حركات)",
		morphPh = "اسم المستخدم أو ID...",
		tpHolderLbl = "🌀 مسافة الانتقال (Studs)",
		tpBtn = "🌀 انتقال للأمام",
		lagBtn = "💥 لاغ (1 ثانية)",
		emoteToggle = "🎭 قائمة الحركات",
		fixMove = "🛠 إصلاح الحركة",
		addMini = "➕ إضافة زر مصغر",
		pickMiniHint = "اختر وظيفة الزر المصغر",
		pickAim = "🎯 Aimbot",
		pickGrav = "🔒 تثبيت الجاذبية",
		homeTitle = "🏠 الرئيسية — السكربتات المحفوظة",
		homeSaveBtn = "+ حفظ في الرئيسية",
		homeNamePh = "الاسم...",
		homeCodePh = "كود أو loadstring(...)",
		codeTitle = ">_ كود / سكربتات Lua",
		codeExec = "▶ تشغيل",
		codeClear = "🗑 مسح",
		searchTitle = "🔍 بحث (scriptblox.com)",
		searchBtn = "بحث",
		searchPh = "اسم اللعبة أو السكربت...",
		srvReady = "الخادم جاهز • PlaceId: ",
		copyLua = "📋 نسخ كود Lua",
		copiedLua = "✓ تم نسخ كود Lua",
		autoExecOn = "🚀 تشغيل تلقائي: مفعل",
		autoExecOff = "🚀 تشغيل تلقائي: متوقف",
		srvHop = "⚡ تغيير الخادم",
		vcServers = "🎙 VC Servers",
		regionPrefix = "🌍 المنطقة: ",
	},
}

local function loadSavedLang()
	if hasFileIO() then
		local ok, raw = pcall(function()
			if isfile(LANG_SAVE_FILE) then return readfile(LANG_SAVE_FILE) end
			return nil
		end)
		if ok and type(raw) == "string" then
			local code = raw:gsub("%s+", ""):lower()
			if TRANSLATIONS[code] then
				return code
			end
		end
	end
	return "en"
end

local function saveLangToDisk(code)
	if hasFileIO() then
		pcall(function()
			writefile(LANG_SAVE_FILE, tostring(code))
		end)
	end
end

local currentLang = loadSavedLang()
local langRefreshCallbacks = {}

local function tr(key)
	local dict = TRANSLATIONS[currentLang] or TRANSLATIONS.en
	return dict[key] or TRANSLATIONS.en[key] or key
end

local function formatLanguageOption(langEntry, activeCode)
	local localizedName = (langEntry.labelIn and langEntry.labelIn[activeCode]) or langEntry.native
	return string.format("%s (%s)", langEntry.native, localizedName)
end

local function setLanguage(newCode)
	if not TRANSLATIONS[newCode] then return end
	currentLang = newCode
	saveLangToDisk(newCode)
	for _, fn in ipairs(langRefreshCallbacks) do
		pcall(fn)
	end
end

local function isAutoExecEnabled()
	return false
end

local function syncAutoExec(_enabled)
end

local function saveHomeToDisk(tbl)
	if not hasFileIO() then return false end
	local ok = pcall(function()
		local encoded = HttpService:JSONEncode(tbl)
		writefile(HOME_SAVE_FILE, encoded)
	end)
	return ok
end

local function loadHomeFromDisk()
	if not hasFileIO() then return nil end
	local ok, raw = pcall(function()
		if not isfile(HOME_SAVE_FILE) then return nil end
		return readfile(HOME_SAVE_FILE)
	end)
	if not ok or type(raw) ~= "string" or raw == "" then return nil end
	local dOk, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
	if not dOk or type(decoded) ~= "table" then return nil end
	local clean = {}
	for _, entry in ipairs(decoded) do
		if type(entry) == "table" and type(entry.code) == "string" and entry.code ~= "" then
			local eName = tostring(entry.name or "Скрипт")
			if not eName:lower():find("infinite yield", 1, true) then
				table.insert(clean, {
					name = eName,
					code = entry.code
				})
			end
		end
	end
	return clean
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VrablovHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999999
ScreenGui.Parent = guiParent

local function makeMovable(obj, handle)
	local dragging = false
	local activeInput = nil
	local dragStart = Vector2.zero
	local startPos = obj.Position
	local moved = false

	handle.InputBegan:Connect(function(input)
		if not dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = true
			activeInput = input
			moved = false
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			startPos = obj.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == activeInput and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local cur = Vector2.new(input.Position.X, input.Position.Y)
			local delta = cur - dragStart
			if delta.Magnitude > 10 then
				moved = true
			end
			obj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if dragging and input == activeInput then
			dragging = false
			activeInput = nil
		end
	end)

	return function()
		return moved
	end
end

local OpenBtn = Instance.new("TextButton")
OpenBtn.Name = "OpenBtn"
OpenBtn.Size = UDim2.new(0, 50, 0, 50)
OpenBtn.Position = UDim2.new(0, 15, 0.5, -25)
OpenBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
OpenBtn.Text = "V"
OpenBtn.TextColor3 = Color3.fromRGB(0, 200, 255)
OpenBtn.TextSize = 26
OpenBtn.Font = Enum.Font.GothamBold
OpenBtn.ZIndex = 200
OpenBtn.Parent = ScreenGui
Instance.new("UICorner", OpenBtn).CornerRadius = UDim.new(1, 0)
local wasOpenDragged = makeMovable(OpenBtn, OpenBtn)

local Frame = Instance.new("Frame")
Frame.Name = "MainFrame"
Frame.Size = UDim2.new(0, 500, 0, 400)
Frame.Position = UDim2.new(0, 80, 0.5, -200)
Frame.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
Frame.BorderSizePixel = 0
Frame.Visible = false
Frame.ZIndex = 50
Frame.Parent = ScreenGui
Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 12)
local mainStroke = Instance.new("UIStroke", Frame)
mainStroke.Color = Color3.fromRGB(0, 200, 255)
mainStroke.Thickness = 1.5

local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(1, -44, 0, 38)
Title.Position = UDim2.new(0, 0, 0, 0)
Title.BackgroundColor3 = Color3.fromRGB(30, 30, 42)
Title.Text = tr("hubTitle")
Title.TextColor3 = Color3.fromRGB(0, 200, 255)
Title.TextSize = 17
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Active = true
Title.ZIndex = 55
Title.Parent = Frame
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 12)
makeMovable(Frame, Title)

table.insert(langRefreshCallbacks, function()
	Title.Text = tr("hubTitle")
end)

local holdGrav, gravVal = false, nil
local gHold, gInp, gJumpInp, gJumpInfo
local jumpPowerValue = 50
local savedJumpPower = 50

local noclipOn = false
local flyOn = false
local infJumpOn = false
local xJumpEnabled = false
local xJumpMaxCount = 2 -- X2 по умолчанию (минимум 1 .. inf)
local xJumpAirUsed = 0
local antiJumpOn = false
local fakeHeadlessOn = false
local wallHopOn = false
local espOn = false
local fullbrightOn = false
local speedEnabled = false
local speedValue = 16
local flySpeedValue = 50
local teleportStuds = 2

local function calculateJumpPower(gravity)
	if not gravity or gravity <= 0 then return 0 end
	local jp = (196.2 / gravity) * 50
	if jp < 0 then jp = 0
	elseif jp > 1000 then jp = 1000 end
	return math.floor(jp * 10) / 10
end

local function updateJumpInfo(gravity)
	if not gJumpInfo then return end
	local numGravity = tonumber(gravity)
	if numGravity and numGravity > 0 then
		gJumpInfo.Text = tostring(calculateJumpPower(numGravity))
		gJumpInfo.TextColor3 = Color3.fromRGB(0, 255, 0)
	elseif numGravity == 0 then
		gJumpInfo.Text = "0"
		gJumpInfo.TextColor3 = Color3.fromRGB(255, 255, 0)
	else
		gJumpInfo.Text = "ERR"
		gJumpInfo.TextColor3 = Color3.fromRGB(255, 80, 80)
	end
end

local function setGravity(value, autoJump)
	local numValue = tonumber(value)
	if numValue and numValue >= 0 then
		workspace.Gravity = numValue
		updateJumpInfo(numValue)
		if autoJump then
			local autoJumpPower = calculateJumpPower(numValue)
			savedJumpPower = autoJumpPower
			jumpPowerValue = autoJumpPower
			if gJumpInp then gJumpInp.Text = tostring(autoJumpPower) end
			if not antiJumpOn and player.Character then
				local hum = player.Character:FindFirstChildOfClass("Humanoid")
				if hum then
					hum.UseJumpPower = true
					hum.JumpPower = autoJumpPower
				end
			end
		end
		if holdGrav then
			gravVal = numValue
		end
		return true
	end
	return false
end

local function setHoldGrav(state)
	holdGrav = state
	gravVal = holdGrav and (tonumber(gInp and gInp.Text) or workspace.Gravity) or nil
	if gHold then
		gHold.Text = holdGrav and tr("holdOn") or tr("holdOff")
		gHold.BackgroundColor3 = holdGrav and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(150, 100, 0)
	end
end

local noclipSavedCollide = {}
local noclipCoreParts = {
	Head = true,
	Torso = true,
	UpperTorso = true,
	LowerTorso = true,
	HumanoidRootPart = true,
}

local function applyNoclip()
	local char = player.Character
	if not char then return end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			if noclipSavedCollide[part] == nil then
				noclipSavedCollide[part] = part.CanCollide
			end
			part.CanCollide = false
		end
	end
end

local function removeNoclip()
	local char = player.Character
	if char then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				if not part:FindFirstAncestorOfClass("Accessory") and noclipCoreParts[part.Name] then
					if noclipSavedCollide[part] ~= nil then
						part.CanCollide = noclipSavedCollide[part]
					else
						part.CanCollide = (part.Name ~= "HumanoidRootPart")
					end
				end
			end
		end
	end
	table.clear(noclipSavedCollide)
end

local aimOn, mode, selPlr, randPlr, randTimer = false, "Closest", nil, nil, 0
local stopFlyFn, stopWallHopFn, clearESPFn, toggleFullbrightFn, cleanupEmoteGuiFn = nil, nil, nil, nil, nil

local function cleanupHub()
	aimOn = false
	speedEnabled = false
	holdGrav = false
	gravVal = nil
	noclipOn = false
	flyOn = false
	infJumpOn = false
	xJumpEnabled = false
	xJumpAirUsed = 0
	antiJumpOn = false
	fakeHeadlessOn = false
	wallHopOn = false
	espOn = false

	pcall(removeNoclip)
	if type(stopFlyFn) == "function" then pcall(stopFlyFn) end
	if type(stopWallHopFn) == "function" then pcall(stopWallHopFn) end
	if type(clearESPFn) == "function" then pcall(clearESPFn) end
	if fullbrightOn and type(toggleFullbrightFn) == "function" then
		fullbrightOn = false
		pcall(toggleFullbrightFn, false)
	end
	if type(cleanupEmoteGuiFn) == "function" then pcall(cleanupEmoteGuiFn) end

	if _G.VrablovAimConn then
		pcall(function() _G.VrablovAimConn:Disconnect() end)
		_G.VrablovAimConn = nil
	end
	if _G.VrablovFollowHitboxConn then
		pcall(function() _G.VrablovFollowHitboxConn:Disconnect() end)
		_G.VrablovFollowHitboxConn = nil
	end
	pcall(function() ScreenGui:Destroy() end)
end

local HideBtn = Instance.new("TextButton")
HideBtn.Name = "HideBtn"
HideBtn.Size = UDim2.new(0, 28, 0, 28)
HideBtn.Position = UDim2.new(1, -36, 0, 5)
HideBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
HideBtn.Text = "—"
HideBtn.TextColor3 = Color3.new(1, 1, 1)
HideBtn.Font = Enum.Font.GothamBold
HideBtn.ZIndex = 60
HideBtn.Parent = Frame
Instance.new("UICorner", HideBtn).CornerRadius = UDim.new(1, 0)
HideBtn.MouseButton1Click:Connect(function()
	Frame.Visible = false
end)

local SideBar = Instance.new("Frame")
SideBar.Name = "SideBar"
SideBar.Size = UDim2.new(0, 54, 1, -44)
SideBar.Position = UDim2.new(1, -58, 0, 42)
SideBar.BackgroundColor3 = Color3.fromRGB(26, 27, 38)
SideBar.BorderSizePixel = 0
SideBar.ZIndex = 55
SideBar.Parent = Frame
Instance.new("UICorner", SideBar).CornerRadius = UDim.new(0, 10)

local ContentArea = Instance.new("Frame")
ContentArea.Name = "ContentArea"
ContentArea.Size = UDim2.new(1, -72, 1, -44)
ContentArea.Position = UDim2.new(0, 6, 0, 42)
ContentArea.BackgroundTransparency = 1
ContentArea.BorderSizePixel = 0
ContentArea.ZIndex = 55
ContentArea.Parent = Frame

local pages = {}
local tabButtons = {}

local function createPage(name)
	local p = Instance.new("Frame")
	p.Name = name
	p.Size = UDim2.new(1, 0, 1, 0)
	p.BackgroundTransparency = 1
	p.Visible = false
	p.ZIndex = 56
	p.Parent = ContentArea
	pages[name] = p
	return p
end

local pageScript   = createPage("Script")
local pageHome     = createPage("Home")
local pageCode     = createPage("Code")
local pageSearch   = createPage("Search")
local pageSettings = createPage("Settings")

local function selectTab(name)
	for k, p in pairs(pages) do
		p.Visible = (k == name)
	end
	for k, btn in pairs(tabButtons) do
		local active = (k == name)
		btn.BackgroundColor3 = active and Color3.fromRGB(0, 145, 215) or Color3.fromRGB(38, 40, 56)
		btn.TextColor3 = active and Color3.new(1, 1, 1) or Color3.fromRGB(185, 195, 225)
	end
end

local tabDefs = {
	{ key = "Script",   icon = "⚡", y = 6 },
	{ key = "Home",     icon = "🏠", y = 50 },
	{ key = "Code",     icon = ">_", y = 94 },
	{ key = "Search",   icon = "🔍", y = 138 },
	{ key = "Settings", icon = "⚙",  y = 182 },
}

for _, def in ipairs(tabDefs) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 40, 0, 40)
	b.Position = UDim2.new(0.5, -20, 0, def.y)
	b.BackgroundColor3 = Color3.fromRGB(38, 40, 56)
	b.Text = def.icon
	b.TextColor3 = Color3.fromRGB(185, 195, 225)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 16
	b.ZIndex = 60
	b.Parent = SideBar
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
	tabButtons[def.key] = b
	b.MouseButton1Click:Connect(function()
		selectTab(def.key)
	end)
end

local ExitAllBtn = Instance.new("TextButton")
ExitAllBtn.Name = "ExitAllBtn"
ExitAllBtn.Size = UDim2.new(0, 40, 0, 40)
ExitAllBtn.Position = UDim2.new(0.5, -20, 1, -46)
ExitAllBtn.BackgroundColor3 = Color3.fromRGB(205, 55, 65)
ExitAllBtn.Text = "✕"
ExitAllBtn.TextColor3 = Color3.new(1, 1, 1)
ExitAllBtn.Font = Enum.Font.GothamBold
ExitAllBtn.TextSize = 18
ExitAllBtn.ZIndex = 60
ExitAllBtn.Parent = SideBar
Instance.new("UICorner", ExitAllBtn).CornerRadius = UDim.new(0, 10)
ExitAllBtn.MouseButton1Click:Connect(cleanupHub)

local function executeLuaCode(srcText, onStatus)
	local trimmed = tostring(srcText or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if trimmed == "" then
		if onStatus then onStatus("Empty", true) end
		return false
	end
	if not loadstring then
		if onStatus then onStatus("loadstring unsupported", true) end
		return false
	end
	local fn, compileErr = loadstring(trimmed)
	if not fn then
		if onStatus then onStatus("Compile error: " .. tostring(compileErr):sub(1, 38), true) end
		return false
	end
	local execOk, execErr = pcall(fn)
	if execOk then
		if onStatus then onStatus("OK", false) end
		return true
	else
		if onStatus then onStatus("Runtime error: " .. tostring(execErr):sub(1, 38), true) end
		return false
	end
end

local defaultHomeScripts = {}
local savedScripts = loadHomeFromDisk() or defaultHomeScripts
if hasFileIO() and isfile(HOME_SAVE_FILE) then
	saveHomeToDisk(savedScripts)
end
local rebuildSavedList = function() end
local homeStatus

local function addSavedScriptEntry(scriptName, scriptCode)
	local nTxt = tostring(scriptName or ""):gsub("^%s+", ""):gsub("%s+$", "")
	local cTxt = tostring(scriptCode or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if cTxt == "" then
		return false
	end
	table.insert(savedScripts, {
		name = (nTxt ~= "" and nTxt or ("Script #" .. tostring(#savedScripts + 1))),
		code = cTxt
	})
	saveHomeToDisk(savedScripts)
	rebuildSavedList()
	return true
end

-- ==================== ВКЛАДКА 1: СКРИПТ (⚡) ====================
safeRun(function()
	local Scroll = Instance.new("ScrollingFrame")
	Scroll.Size = UDim2.new(1, 0, 1, 0)
	Scroll.BackgroundTransparency = 1
	Scroll.BorderSizePixel = 0
	Scroll.ScrollBarThickness = 5
	Scroll.CanvasSize = UDim2.new(0, 0, 0, 1900)
	Scroll.ZIndex = 57
	Scroll.Parent = pageScript

	local List = Instance.new("UIListLayout", Scroll)
	List.SortOrder = Enum.SortOrder.LayoutOrder
	List.Padding = UDim.new(0, 8)

	local function syncScriptCanvas()
		local totalH = 16
		for _, child in ipairs(Scroll:GetChildren()) do
			if child:IsA("GuiObject") and child.Visible then
				totalH = totalH + child.Size.Y.Offset + 8
			end
		end
		Scroll.CanvasSize = UDim2.new(0, 0, 0, math.max(totalH, Scroll.AbsoluteSize.Y))
	end

	local function makeToggleRow(trKey, order, initialState, onChange)
		local btn = Instance.new("TextButton", Scroll)
		btn.Size = UDim2.new(1, -6, 0, 36)
		btn.LayoutOrder = order
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 13
		btn.ZIndex = 58
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

		local state = initialState == true
		local function paintToggle()
			local baseTxt = tr(trKey)
			if state then
				btn.Text = baseTxt .. " [ ON ]"
				btn.TextColor3 = Color3.fromRGB(0, 255, 130)
				btn.BackgroundColor3 = Color3.fromRGB(30, 50, 45)
			else
				btn.Text = baseTxt .. " [ OFF ]"
				btn.TextColor3 = Color3.fromRGB(220, 220, 220)
				btn.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
			end
		end
		paintToggle()
		table.insert(langRefreshCallbacks, paintToggle)

		btn.MouseButton1Click:Connect(function()
			state = not state
			paintToggle()
			if onChange then onChange(state) end
		end)

		return btn
	end

	local function makeNumberBoxRow(trKey, defaultVal, order, onApply)
		local holder = Instance.new("Frame", Scroll)
		holder.Size = UDim2.new(1, -6, 0, 58)
		holder.LayoutOrder = order
		holder.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
		holder.ZIndex = 58
		Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 8)

		local lbl = Instance.new("TextLabel", holder)
		lbl.Size = UDim2.new(1, -12, 0, 20)
		lbl.Position = UDim2.new(0, 8, 0, 3)
		lbl.BackgroundTransparency = 1
		lbl.Text = tr(trKey)
		lbl.TextColor3 = Color3.fromRGB(220, 220, 220)
		lbl.TextSize = 12
		lbl.Font = Enum.Font.GothamBold
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 59
		table.insert(langRefreshCallbacks, function() lbl.Text = tr(trKey) end)

		local box = Instance.new("TextBox", holder)
		box.Size = UDim2.new(1, -16, 0, 26)
		box.Position = UDim2.new(0, 8, 0, 26)
		box.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
		box.Text = tostring(defaultVal)
		box.PlaceholderText = "0..inf"
		box.TextColor3 = Color3.fromRGB(0, 200, 255)
		box.TextSize = 13
		box.Font = Enum.Font.GothamBold
		box.ClearTextOnFocus = false
		box.ZIndex = 59
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

		local function commitBox()
			local txt = tostring(box.Text or ""):lower():gsub("%s", "")
			local num
			if txt == "inf" or txt == "huge" or txt == "math.huge" then
				num = math.huge
				box.Text = "inf"
			elseif txt == "-inf" or txt == "-huge" then
				num = -math.huge
				box.Text = "-inf"
			else
				num = tonumber(box.Text)
				if num then
					box.Text = tostring(num)
				else
					box.Text = tostring(defaultVal)
					return
				end
			end
			if onApply then onApply(num) end
		end

		box.FocusLost:Connect(commitBox)
		return holder, box
	end

	-- === 🌀 ГРАВИТАЦИЯ ===
	local gBox = Instance.new("Frame", Scroll)
	gBox.Size = UDim2.new(1, -6, 0, 206)
	gBox.LayoutOrder = 1
	gBox.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
	gBox.ZIndex = 58
	Instance.new("UICorner", gBox).CornerRadius = UDim.new(0, 8)

	local gTitle = Instance.new("TextLabel", gBox)
	gTitle.Size = UDim2.new(1, -12, 0, 18)
	gTitle.Position = UDim2.new(0, 8, 0, 3)
	gTitle.BackgroundTransparency = 1
	gTitle.Text = tr("gravTitle")
	gTitle.TextColor3 = Color3.fromRGB(255, 200, 0)
	gTitle.TextSize = 12
	gTitle.Font = Enum.Font.GothamBold
	gTitle.TextXAlignment = Enum.TextXAlignment.Left
	gTitle.ZIndex = 59

	local gravLbl = Instance.new("TextLabel", gBox)
	gravLbl.Size = UDim2.new(0, 96, 0, 24)
	gravLbl.Position = UDim2.new(0, 8, 0, 23)
	gravLbl.BackgroundTransparency = 1
	gravLbl.Text = tr("gravLbl")
	gravLbl.TextColor3 = Color3.fromRGB(220, 220, 220)
	gravLbl.TextSize = 11
	gravLbl.Font = Enum.Font.Gotham
	gravLbl.TextXAlignment = Enum.TextXAlignment.Left
	gravLbl.ZIndex = 59

	gInp = Instance.new("TextBox", gBox)
	gInp.Size = UDim2.new(1, -112, 0, 24)
	gInp.Position = UDim2.new(0, 104, 0, 23)
	gInp.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
	gInp.Text = tostring(workspace.Gravity)
	gInp.TextColor3 = Color3.new(1, 1, 1)
	gInp.Font = Enum.Font.Gotham
	gInp.TextSize = 12
	gInp.ClearTextOnFocus = false
	gInp.ZIndex = 59
	Instance.new("UICorner", gInp).CornerRadius = UDim.new(0, 6)

	local jumpInfoLbl = Instance.new("TextLabel", gBox)
	jumpInfoLbl.Size = UDim2.new(0, 96, 0, 22)
	jumpInfoLbl.Position = UDim2.new(0, 8, 0, 51)
	jumpInfoLbl.BackgroundTransparency = 1
	jumpInfoLbl.Text = tr("autoJumpLbl")
	jumpInfoLbl.TextColor3 = Color3.fromRGB(255, 255, 0)
	jumpInfoLbl.TextSize = 11
	jumpInfoLbl.Font = Enum.Font.Gotham
	jumpInfoLbl.TextXAlignment = Enum.TextXAlignment.Left
	jumpInfoLbl.ZIndex = 59

	gJumpInfo = Instance.new("TextLabel", gBox)
	gJumpInfo.Size = UDim2.new(1, -112, 0, 22)
	gJumpInfo.Position = UDim2.new(0, 104, 0, 51)
	gJumpInfo.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
	gJumpInfo.Text = tostring(calculateJumpPower(workspace.Gravity))
	gJumpInfo.TextColor3 = Color3.fromRGB(0, 255, 0)
	gJumpInfo.TextSize = 12
	gJumpInfo.Font = Enum.Font.GothamBold
	gJumpInfo.ZIndex = 59
	Instance.new("UICorner", gJumpInfo).CornerRadius = UDim.new(0, 6)

	local customJumpLbl = Instance.new("TextLabel", gBox)
	customJumpLbl.Size = UDim2.new(0, 96, 0, 24)
	customJumpLbl.Position = UDim2.new(0, 8, 0, 77)
	customJumpLbl.BackgroundTransparency = 1
	customJumpLbl.Text = tr("customJumpLbl")
	customJumpLbl.TextColor3 = Color3.fromRGB(220, 220, 220)
	customJumpLbl.TextSize = 11
	customJumpLbl.Font = Enum.Font.Gotham
	customJumpLbl.TextXAlignment = Enum.TextXAlignment.Left
	customJumpLbl.ZIndex = 59

	gJumpInp = Instance.new("TextBox", gBox)
	gJumpInp.Size = UDim2.new(1, -112, 0, 24)
	gJumpInp.Position = UDim2.new(0, 104, 0, 77)
	gJumpInp.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
	gJumpInp.Text = "50"
	gJumpInp.TextColor3 = Color3.new(1, 1, 1)
	gJumpInp.Font = Enum.Font.Gotham
	gJumpInp.TextSize = 12
	gJumpInp.ClearTextOnFocus = false
	gJumpInp.ZIndex = 59
	Instance.new("UICorner", gJumpInp).CornerRadius = UDim.new(0, 6)

	gJumpInp.FocusLost:Connect(function()
		local num = tonumber(gJumpInp.Text)
		if num and num >= 0 then
			jumpPowerValue = num
			savedJumpPower = num
			if not antiJumpOn and player.Character then
				local hum = player.Character:FindFirstChildOfClass("Humanoid")
				if hum then
					hum.UseJumpPower = true
					hum.JumpPower = num
				end
			end
		else
			gJumpInp.Text = tostring(savedJumpPower)
		end
	end)

	local applyGravBtn = Instance.new("TextButton", gBox)
	applyGravBtn.Size = UDim2.new(1, -16, 0, 24)
	applyGravBtn.Position = UDim2.new(0, 8, 0, 106)
	applyGravBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
	applyGravBtn.Text = tr("applyBtn")
	applyGravBtn.TextColor3 = Color3.new(1, 1, 1)
	applyGravBtn.Font = Enum.Font.GothamBold
	applyGravBtn.TextSize = 12
	applyGravBtn.ZIndex = 59
	Instance.new("UICorner", applyGravBtn).CornerRadius = UDim.new(0, 6)

	local function makePresetBtn(trKey, xScale, xOff, bg)
		local b = Instance.new("TextButton", gBox)
		b.Size = UDim2.new(0.24, -2, 0, 24)
		b.Position = UDim2.new(xScale, xOff, 0, 135)
		b.BackgroundColor3 = bg or Color3.fromRGB(80, 80, 100)
		b.Text = tr(trKey)
		b.TextColor3 = Color3.new(1, 1, 1)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 11
		b.ZIndex = 59
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
		table.insert(langRefreshCallbacks, function() b.Text = tr(trKey) end)
		return b
	end

	local lowGravBtn   = makePresetBtn("lowGrav",  0,    8)
	local normGravBtn  = makePresetBtn("normGrav", 0.25, 6)
	local highGravBtn  = makePresetBtn("highGrav", 0.50, 4)
	local resetGravBtn = makePresetBtn("resetGrav",0.75, 2, Color3.fromRGB(200, 50, 50))

	applyGravBtn.MouseButton1Click:Connect(function()
		if not setGravity(gInp.Text, true) then
			gInp.Text = "196.2"
			setGravity(196.2, true)
		end
	end)
	lowGravBtn.MouseButton1Click:Connect(function()
		gInp.Text = "1"
		setGravity(1, true)
	end)
	normGravBtn.MouseButton1Click:Connect(function()
		gInp.Text = "196.2"
		setGravity(196.2, true)
	end)
	highGravBtn.MouseButton1Click:Connect(function()
		gInp.Text = "500"
		setGravity(500, true)
	end)
	resetGravBtn.MouseButton1Click:Connect(function()
		gInp.Text = "196.2"
		gJumpInp.Text = "50"
		jumpPowerValue = 50
		savedJumpPower = 50
		setHoldGrav(false)
		workspace.Gravity = 196.2
		updateJumpInfo(196.2)
		if not antiJumpOn and player.Character then
			local hum = player.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.UseJumpPower = true
				hum.JumpPower = 50
			end
		end
	end)

	gInp:GetPropertyChangedSignal("Text"):Connect(function()
		updateJumpInfo(gInp.Text)
	end)
	gInp.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			setGravity(gInp.Text, true)
		end
	end)

	gHold = Instance.new("TextButton", gBox)
	gHold.Size = UDim2.new(1, -16, 0, 26)
	gHold.Position = UDim2.new(0, 8, 0, 168)
	gHold.BackgroundColor3 = Color3.fromRGB(150, 100, 0)
	gHold.Text = tr("holdOff")
	gHold.TextColor3 = Color3.new(1, 1, 1)
	gHold.Font = Enum.Font.GothamBold
	gHold.TextSize = 12
	gHold.ZIndex = 59
	Instance.new("UICorner", gHold).CornerRadius = UDim.new(0, 6)
	gHold.MouseButton1Click:Connect(function() setHoldGrav(not holdGrav) end)

	table.insert(langRefreshCallbacks, function()
		gTitle.Text = tr("gravTitle")
		gravLbl.Text = tr("gravLbl")
		jumpInfoLbl.Text = tr("autoJumpLbl")
		customJumpLbl.Text = tr("customJumpLbl")
		applyGravBtn.Text = tr("applyBtn")
		gHold.Text = holdGrav and tr("holdOn") or tr("holdOff")
	end)

	updateJumpInfo(workspace.Gravity)

	-- === 🎯 АИМБОТ + МИНИ-КНОПКА ===
	local tBtn
	local miniBtn, miniStroke, boundFunc = nil, nil, "Aimbot"

	local function syncMiniVisual()
		if not miniBtn or not miniBtn.Visible then return end
		local active = false
		if boundFunc == "Aimbot" then
			active = aimOn
			miniBtn.Text = "🎯"
		elseif boundFunc == "HoldGrav" then
			active = holdGrav
			miniBtn.Text = "🔒"
		end
		miniBtn.BackgroundColor3 = active and Color3.fromRGB(30, 75, 50) or Color3.fromRGB(35, 35, 48)
		if miniStroke then
			miniStroke.Color = active and Color3.fromRGB(0, 255, 130) or Color3.fromRGB(0, 200, 255)
		end
	end

	local function paintAimBtn()
		if not tBtn then return end
		tBtn.Text = aimOn and tr("aimOn") or tr("aimOff")
		tBtn.TextColor3 = aimOn and Color3.fromRGB(0, 255, 130) or Color3.fromRGB(220, 220, 220)
		tBtn.BackgroundColor3 = aimOn and Color3.fromRGB(30, 50, 45) or Color3.fromRGB(35, 35, 48)
	end

	local function setAimbot(state)
		aimOn = state
		if not aimOn then
			randPlr = nil
			randTimer = 0
		end
		paintAimBtn()
		syncMiniVisual()
	end

	table.insert(langRefreshCallbacks, paintAimBtn)

	local origSetHoldGrav = setHoldGrav
	setHoldGrav = function(state)
		origSetHoldGrav(state)
		syncMiniVisual()
	end

	local row = Instance.new("Frame", Scroll)
	row.Size = UDim2.new(1, -6, 0, 36)
	row.LayoutOrder = 2
	row.BackgroundTransparency = 1
	row.ZIndex = 58

	tBtn = Instance.new("TextButton", row)
	tBtn.Size = UDim2.new(1, -42, 1, 0)
	tBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
	tBtn.Text = tr("aimOff")
	tBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
	tBtn.Font = Enum.Font.GothamBold
	tBtn.TextSize = 13
	tBtn.ZIndex = 59
	Instance.new("UICorner", tBtn).CornerRadius = UDim.new(0, 8)

	local gBtn = Instance.new("TextButton", row)
	gBtn.Size = UDim2.new(0, 36, 1, 0)
	gBtn.Position = UDim2.new(1, -36, 0, 0)
	gBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 62)
	gBtn.Text = "⚙"
	gBtn.TextColor3 = Color3.fromRGB(0, 200, 255)
	gBtn.Font = Enum.Font.GothamBold
	gBtn.TextSize = 15
	gBtn.ZIndex = 59
	Instance.new("UICorner", gBtn).CornerRadius = UDim.new(0, 8)

	local drop = Instance.new("Frame", Scroll)
	drop.Size = UDim2.new(1, -6, 0, 204)
	drop.LayoutOrder = 3
	drop.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
	drop.Visible = false
	drop.ZIndex = 58
	Instance.new("UICorner", drop).CornerRadius = UDim.new(0, 8)

	local function mBtn(txt, y)
		local b = Instance.new("TextButton", drop)
		b.Size = UDim2.new(1, -12, 0, 24)
		b.Position = UDim2.new(0, 6, 0, y)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 12
		b.ZIndex = 59
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
		return b
	end
	local bRand, bClose, bFar = mBtn("🎲 Random", 6), mBtn("📍 Closest", 34), mBtn("🔭 Farthest", 62)

	local pSc = Instance.new("ScrollingFrame", drop)
	pSc.Size = UDim2.new(1, -12, 0, 108)
	pSc.Position = UDim2.new(0, 6, 0, 90)
	pSc.BackgroundColor3 = Color3.fromRGB(22, 22, 32)
	pSc.BorderSizePixel = 0
	pSc.ScrollBarThickness = 4
	pSc.ZIndex = 59
	Instance.new("UICorner", pSc).CornerRadius = UDim.new(0, 6)
	Instance.new("UIListLayout", pSc).SortOrder = Enum.SortOrder.LayoutOrder

	local pMap = {}
	local function locked() return selPlr ~= nil and selPlr.Parent == Players end
	local function paint()
		local lk = locked()
		for k, v in pairs({Random={bRand,"🎲 Random"}, Closest={bClose,"📍 Closest"}, Farthest={bFar,"🔭 Farthest"}}) do
			local b, t = v[1], v[2]
			if not lk and mode == k then
				b.BackgroundColor3 = Color3.fromRGB(30, 65, 45)
				b.TextColor3 = Color3.fromRGB(0, 255, 130)
				b.Text = t .. " [ON]"
			elseif lk then
				b.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
				b.TextColor3 = Color3.fromRGB(110, 110, 130)
				b.Text = t .. " [LOCK]"
			else
				b.BackgroundColor3 = Color3.fromRGB(45, 45, 62)
				b.TextColor3 = Color3.fromRGB(220, 220, 220)
				b.Text = t .. " [OFF]"
			end
		end
		for plr, b in pairs(pMap) do
			if b.Parent then
				local s = (selPlr == plr)
				b.BackgroundColor3 = s and Color3.fromRGB(30, 65, 45) or Color3.fromRGB(45, 45, 62)
				b.TextColor3 = s and Color3.fromRGB(0, 255, 130) or Color3.fromRGB(220, 220, 220)
			end
		end
	end
	local function setM(m)
		if locked() then paint(); return end
		selPlr = nil; mode = m; randPlr = nil; randTimer = 0; paint()
	end
	local function fillPlrs()
		for _, c in ipairs(pSc:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
		pMap = {}; local n = 0
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then
				n = n + 1
				local b = Instance.new("TextButton", pSc)
				b.Size = UDim2.new(1, -4, 0, 22)
				b.LayoutOrder = n
				b.BackgroundColor3 = Color3.fromRGB(45, 45, 62)
				b.Text = p.Name
				b.TextColor3 = Color3.fromRGB(220, 220, 220)
				b.Font = Enum.Font.Gotham
				b.TextSize = 12
				b.ZIndex = 60
				Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
				pMap[p] = b
				b.MouseButton1Click:Connect(function()
					if selPlr == p then selPlr = nil; mode = mode or "Closest"
					else selPlr = p; mode = nil; randPlr = nil end
					paint()
				end)
			end
		end
		pSc.CanvasSize = UDim2.new(0, 0, 0, n * 24 + 4); paint()
	end

	tBtn.MouseButton1Click:Connect(function() setAimbot(not aimOn) end)
	gBtn.MouseButton1Click:Connect(function() drop.Visible = not drop.Visible; if drop.Visible then fillPlrs() end; syncScriptCanvas() end)
	bRand.MouseButton1Click:Connect(function() setM("Random") end)
	bClose.MouseButton1Click:Connect(function() setM("Closest") end)
	bFar.MouseButton1Click:Connect(function() setM("Farthest") end)
	Players.PlayerAdded:Connect(function() if drop.Visible then fillPlrs() end end)
	Players.PlayerRemoving:Connect(function(p) if selPlr == p then selPlr = nil; mode = mode or "Closest" end; if drop.Visible then fillPlrs() end end)
	fillPlrs()

	miniBtn = Instance.new("TextButton", ScreenGui)
	miniBtn.Size = UDim2.new(0, 44, 0, 44)
	miniBtn.Position = UDim2.new(0.5, -22, 0.5, -22)
	miniBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
	miniBtn.Text = "🎯"
	miniBtn.TextColor3 = Color3.fromRGB(0, 200, 255)
	miniBtn.TextSize = 18
	miniBtn.Font = Enum.Font.GothamBold
	miniBtn.Visible = false
	miniBtn.ZIndex = 210
	Instance.new("UICorner", miniBtn).CornerRadius = UDim.new(1, 0)
	miniStroke = Instance.new("UIStroke", miniBtn); miniStroke.Color = Color3.fromRGB(0, 200, 255); miniStroke.Thickness = 2

	local wasMiniDragged = makeMovable(miniBtn, miniBtn)
	miniBtn.MouseButton1Click:Connect(function()
		if wasMiniDragged() then return end
		if boundFunc == "Aimbot" then setAimbot(not aimOn)
		elseif boundFunc == "HoldGrav" then setHoldGrav(not holdGrav) end
	end)

	local addMiniBtn = Instance.new("TextButton", Scroll)
	addMiniBtn.Size = UDim2.new(1, -6, 0, 34); addMiniBtn.LayoutOrder = 4
	addMiniBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 65); addMiniBtn.Text = tr("addMini")
	addMiniBtn.TextColor3 = Color3.fromRGB(0, 200, 255); addMiniBtn.Font = Enum.Font.GothamBold; addMiniBtn.TextSize = 12
	addMiniBtn.TextWrapped = true; addMiniBtn.ZIndex = 59
	Instance.new("UICorner", addMiniBtn).CornerRadius = UDim.new(0, 8)

	local pickHolder = Instance.new("Frame", Scroll)
	pickHolder.Size = UDim2.new(1, -6, 0, 68); pickHolder.LayoutOrder = 5
	pickHolder.BackgroundColor3 = Color3.fromRGB(28, 28, 38); pickHolder.Visible = false; pickHolder.ZIndex = 58
	Instance.new("UICorner", pickHolder).CornerRadius = UDim.new(0, 8)

	local pickAim = Instance.new("TextButton", pickHolder)
	pickAim.Size = UDim2.new(1, -12, 0, 26); pickAim.Position = UDim2.new(0, 6, 0, 6)
	pickAim.BackgroundColor3 = Color3.fromRGB(45, 45, 62); pickAim.Text = tr("pickAim")
	pickAim.TextColor3 = Color3.fromRGB(0, 255, 130); pickAim.Font = Enum.Font.GothamBold; pickAim.TextSize = 12; pickAim.ZIndex = 59
	Instance.new("UICorner", pickAim).CornerRadius = UDim.new(0, 6)

	local pickGrav = Instance.new("TextButton", pickHolder)
	pickGrav.Size = UDim2.new(1, -12, 0, 26); pickGrav.Position = UDim2.new(0, 6, 0, 36)
	pickGrav.BackgroundColor3 = Color3.fromRGB(45, 45, 62); pickGrav.Text = tr("pickGrav")
	pickGrav.TextColor3 = Color3.fromRGB(220, 220, 220); pickGrav.Font = Enum.Font.GothamBold; pickGrav.TextSize = 12; pickGrav.ZIndex = 59
	Instance.new("UICorner", pickGrav).CornerRadius = UDim.new(0, 6)

	addMiniBtn.MouseButton1Click:Connect(function()
		pickHolder.Visible = not pickHolder.Visible
		addMiniBtn.Text = pickHolder.Visible and tr("pickMiniHint") or tr("addMini")
		syncScriptCanvas()
	end)

	table.insert(langRefreshCallbacks, function()
		addMiniBtn.Text = pickHolder.Visible and tr("pickMiniHint") or tr("addMini")
		pickAim.Text = tr("pickAim")
		pickGrav.Text = tr("pickGrav")
	end)

	local function spawnMiniFor(funcKey)
		boundFunc = funcKey
		miniBtn.Position = UDim2.new(0.5, -22, 0.5, -22)
		miniBtn.Visible = true
		syncMiniVisual()
		pickHolder.Visible = false
		addMiniBtn.Text = tr("addMini")
		syncScriptCanvas()
	end

	pickAim.MouseButton1Click:Connect(function() spawnMiniFor("Aimbot") end)
	pickGrav.MouseButton1Click:Connect(function() spawnMiniFor("HoldGrav") end)

	-- === 🛠 ПОЧИНИТЬ ДВИЖЕНИЕ ===
	local fixMoveBtn = Instance.new("TextButton", Scroll)
	fixMoveBtn.Size = UDim2.new(1, -6, 0, 34); fixMoveBtn.LayoutOrder = 6
	fixMoveBtn.BackgroundColor3 = Color3.fromRGB(45, 95, 70); fixMoveBtn.Text = tr("fixMove")
	fixMoveBtn.TextColor3 = Color3.new(1, 1, 1); fixMoveBtn.Font = Enum.Font.GothamBold; fixMoveBtn.TextSize = 12; fixMoveBtn.ZIndex = 59
	Instance.new("UICorner", fixMoveBtn).CornerRadius = UDim.new(0, 8)
	table.insert(langRefreshCallbacks, function() fixMoveBtn.Text = tr("fixMove") end)
	fixMoveBtn.MouseButton1Click:Connect(function()
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hum then
			hum.PlatformStand = false; hum.Sit = false
			hum.WalkSpeed = speedEnabled and speedValue or 16
			hum.UseJumpPower = true; hum.JumpPower = jumpPowerValue
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
		if hrp and hrp:IsA("BasePart") then hrp.Anchored = false end
	end)

	-- === NOCLIP ===
	makeToggleRow("noclip", 7, false, function(state)
		noclipOn = state
		if state then applyNoclip() else removeNoclip() end
	end)

	RunService.Stepped:Connect(function()
		if noclipOn then applyNoclip() end
	end)

	-- === FLY ===
	local flyBV, flyBG, flyConn
	local function cleanFlyObjects()
		if player.Character then
			local root = player.Character:FindFirstChild("HumanoidRootPart")
			if root then
				for _, obj in ipairs(root:GetChildren()) do
					if obj:IsA("BodyVelocity") or obj:IsA("BodyGyro") then
						obj:Destroy()
					end
				end
			end
			local hum = player.Character:FindFirstChildOfClass("Humanoid")
			if hum then hum.PlatformStand = false end
		end
	end

	local function startFly()
		local char = player.Character
		if not char then return end
		local root = char:FindFirstChild("HumanoidRootPart")
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not root or not hum then return end

		if flyConn then flyConn:Disconnect() flyConn = nil end
		if flyBV then flyBV:Destroy() flyBV = nil end
		if flyBG then flyBG:Destroy() flyBG = nil end
		cleanFlyObjects()

		hum.PlatformStand = true

		flyBV = Instance.new("BodyVelocity")
		flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
		flyBV.Velocity = Vector3.zero
		flyBV.P = 1250
		flyBV.Parent = root

		flyBG = Instance.new("BodyGyro")
		flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
		flyBG.P = 1250
		flyBG.D = 50
		flyBG.CFrame = root.CFrame
		flyBG.Parent = root

		flyConn = RunService.RenderStepped:Connect(function()
			if not flyOn or not player.Character then return end
			local cam = workspace.CurrentCamera
			local h = player.Character:FindFirstChildOfClass("Humanoid")
			local r = player.Character:FindFirstChild("HumanoidRootPart")
			if not cam or not h or not r then return end

			local moveDir = h.MoveDirection
			local vel = Vector3.zero

			if moveDir.Magnitude > 0 then
				local camLook = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
				local camRight = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z)
				if camLook.Magnitude > 0 then camLook = camLook.Unit end
				if camRight.Magnitude > 0 then camRight = camRight.Unit end
				local forwardAmount = moveDir:Dot(camLook)
				local rightAmount = moveDir:Dot(camRight)
				local horiz = camLook * forwardAmount + camRight * rightAmount
				if horiz.Magnitude > 0 then
					vel = horiz.Unit * flySpeedValue
				end
			end

			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
				vel = vel + Vector3.new(0, flySpeedValue, 0)
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
				vel = vel - Vector3.new(0, flySpeedValue, 0)
			end

			if flyBV and flyBV.Parent then flyBV.Velocity = vel end
			if flyBG and flyBG.Parent then
				flyBG.CFrame = CFrame.new(r.Position, r.Position + cam.CFrame.LookVector)
			end
		end)
	end

	local function stopFly()
		if flyConn then flyConn:Disconnect() flyConn = nil end
		if flyBV then flyBV:Destroy() flyBV = nil end
		if flyBG then flyBG:Destroy() flyBG = nil end
		cleanFlyObjects()
	end
	stopFlyFn = stopFly

	makeToggleRow("fly", 8, false, function(state)
		flyOn = state
		if state then startFly() else stopFly() end
	end)

	-- === INFINITE JUMP & X-JUMP (от 1 до бесконечности) ===
	makeToggleRow("infJump", 9, false, function(state)
		infJumpOn = state
	end)

	local xJumpHolder = Instance.new("Frame", Scroll)
	xJumpHolder.Size = UDim2.new(1, -6, 0, 88)
	xJumpHolder.LayoutOrder = 9.5
	xJumpHolder.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
	xJumpHolder.ZIndex = 58
	Instance.new("UICorner", xJumpHolder).CornerRadius = UDim.new(0, 8)

	local xJumpLbl = Instance.new("TextLabel", xJumpHolder)
	xJumpLbl.Size = UDim2.new(1, -12, 0, 18)
	xJumpLbl.Position = UDim2.new(0, 8, 0, 3)
	xJumpLbl.BackgroundTransparency = 1
	xJumpLbl.Text = tr("xJumpLbl")
	xJumpLbl.TextColor3 = Color3.fromRGB(220, 220, 220)
	xJumpLbl.TextSize = 12
	xJumpLbl.Font = Enum.Font.GothamBold
	xJumpLbl.TextXAlignment = Enum.TextXAlignment.Left
	xJumpLbl.ZIndex = 59
	table.insert(langRefreshCallbacks, function() xJumpLbl.Text = tr("xJumpLbl") end)

	local xJumpToggleBtn = Instance.new("TextButton", xJumpHolder)
	xJumpToggleBtn.Size = UDim2.new(1, -16, 0, 26)
	xJumpToggleBtn.Position = UDim2.new(0, 8, 0, 22)
	xJumpToggleBtn.Font = Enum.Font.GothamBold
	xJumpToggleBtn.TextSize = 12
	xJumpToggleBtn.ZIndex = 59
	Instance.new("UICorner", xJumpToggleBtn).CornerRadius = UDim.new(0, 6)

	local xJumpBox = Instance.new("TextBox", xJumpHolder)
	xJumpBox.Size = UDim2.new(1, -16, 0, 26)
	xJumpBox.Position = UDim2.new(0, 8, 0, 53)
	xJumpBox.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
	xJumpBox.Text = tostring(xJumpMaxCount)
	xJumpBox.PlaceholderText = "1..inf"
	xJumpBox.TextColor3 = Color3.fromRGB(0, 200, 255)
	xJumpBox.TextSize = 13
	xJumpBox.Font = Enum.Font.GothamBold
	xJumpBox.ClearTextOnFocus = false
	xJumpBox.ZIndex = 59
	Instance.new("UICorner", xJumpBox).CornerRadius = UDim.new(0, 6)

	local function formatXJumpTag()
		if xJumpMaxCount == math.huge then
			return "X∞"
		end
		return "X" .. tostring(xJumpMaxCount)
	end

	local function paintXJumpToggle()
		if xJumpEnabled then
			xJumpToggleBtn.Text = "X-Jump (" .. formatXJumpTag() .. ") [ ON ]"
			xJumpToggleBtn.TextColor3 = Color3.fromRGB(0, 255, 130)
			xJumpToggleBtn.BackgroundColor3 = Color3.fromRGB(30, 65, 45)
		else
			xJumpToggleBtn.Text = "X-Jump (" .. formatXJumpTag() .. ") [ OFF ]"
			xJumpToggleBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
			xJumpToggleBtn.BackgroundColor3 = Color3.fromRGB(48, 48, 66)
		end
	end

	paintXJumpToggle()

	xJumpToggleBtn.MouseButton1Click:Connect(function()
		xJumpEnabled = not xJumpEnabled
		xJumpAirUsed = 0
		paintXJumpToggle()
	end)

	local function commitXJumpCount()
		local raw = tostring(xJumpBox.Text or ""):lower():gsub("%s", "")
		local parsed
		if raw == "inf" or raw == "huge" or raw == "math.huge" or raw == "∞" then
			parsed = math.huge
			xJumpBox.Text = "inf"
		else
			local num = tonumber(raw)
			if num and num >= 1 then
				parsed = math.floor(num)
				xJumpBox.Text = tostring(parsed)
			else
				parsed = 1
				xJumpBox.Text = "1"
			end
		end
		xJumpMaxCount = parsed
		xJumpAirUsed = 0
		paintXJumpToggle()
	end

	xJumpBox.FocusLost:Connect(commitXJumpCount)

	local function isGrounded(hum)
		if not hum then return false end
		local st = hum:GetState()
		return hum.FloorMaterial ~= Enum.Material.Air
			or st == Enum.HumanoidStateType.Running
			or st == Enum.HumanoidStateType.RunningNoPhysics
			or st == Enum.HumanoidStateType.Landed
	end

	local function triggerMidairJump(hum, root)
		if not hum or not root or hum.Health <= 0 then return end
		local jp = (hum.UseJumpPower and hum.JumpPower) or (hum.JumpHeight and (hum.JumpHeight * 7.8)) or jumpPowerValue
		if jp <= 0 then jp = jumpPowerValue end
		local boostSpeed = math.max(24, math.sqrt(math.max(0, workspace.Gravity) * math.max(1, jp / 10)) * 1.45)
		root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, boostSpeed, root.AssemblyLinearVelocity.Z)
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end

	local lastXJumpTime = 0
	UserInputService.JumpRequest:Connect(function()
		if antiJumpOn or not player.Character then return end
		local char = player.Character
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if not hum or not root or hum.Health <= 0 then return end

		if isGrounded(hum) then
			xJumpAirUsed = 0
		end

		if infJumpOn then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
			return
		end

		if xJumpEnabled and not isGrounded(hum) then
			local now = tick()
			if now - lastXJumpTime < 0.14 then return end
			local maxExtraAirJumps = (xJumpMaxCount == math.huge) and math.huge or math.max(0, xJumpMaxCount - 1)
			if xJumpAirUsed < maxExtraAirJumps then
				xJumpAirUsed = xJumpAirUsed + 1
				lastXJumpTime = now
				triggerMidairJump(hum, root)
			end
		end
	end)

	RunService.Heartbeat:Connect(function()
		if not xJumpEnabled or antiJumpOn or not player.Character then return end
		local hum = player.Character:FindFirstChildOfClass("Humanoid")
		local root = player.Character:FindFirstChild("HumanoidRootPart")
		if not hum or not root then return end

		if isGrounded(hum) then
			xJumpAirUsed = 0
			return
		end

		-- Поддержка зажатой кнопки прыжка (клавиатура / экранная кнопка Jump) при падении/в воздухе
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) or hum.Jump then
			local now = tick()
			if root.AssemblyLinearVelocity.Y < 8 and (now - lastXJumpTime) >= 0.18 then
				local maxExtraAirJumps = (xJumpMaxCount == math.huge) and math.huge or math.max(0, xJumpMaxCount - 1)
				if xJumpAirUsed < maxExtraAirJumps then
					xJumpAirUsed = xJumpAirUsed + 1
					lastXJumpTime = now
					triggerMidairJump(hum, root)
				end
			end
		end
	end)

	-- === ANTI-JUMP ===
	local function enableAntiJump()
		if player.Character then
			local hum = player.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
				hum.JumpPower = 0
				hum.JumpHeight = 0
			end
		end
	end

	local function disableAntiJump()
		if player.Character then
			local hum = player.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
				hum.JumpPower = jumpPowerValue
				hum.JumpHeight = jumpPowerValue / 10
			end
		end
	end

	makeToggleRow("antiJump", 10, false, function(state)
		antiJumpOn = state
		if state then enableAntiJump() else disableAntiJump() end
	end)

	-- === FAKE HEADLESS ===
	local function enableFakeHeadless()
		if player.Character then
			local head = player.Character:FindFirstChild("Head")
			if head then
				head.Transparency = 1
				local face = head:FindFirstChild("face")
				if face then face.Transparency = 1 end
			end
		end
	end

	local function disableFakeHeadless()
		if player.Character then
			local head = player.Character:FindFirstChild("Head")
			if head then
				head.Transparency = 0
				local face = head:FindFirstChild("face")
				if face then face.Transparency = 0 end
			end
		end
	end

	makeToggleRow("fakeHead", 11, false, function(state)
		fakeHeadlessOn = state
		if state then enableFakeHeadless() else disableFakeHeadless() end
	end)

	-- === AUTO WALLHOP ===
	local wallHopConn = nil
	local canHop = true
	local currentChar, currentRoot, currentHum

	local function updateWallhopRefs()
		currentChar = player.Character
		if currentChar then
			currentRoot = currentChar:FindFirstChild("HumanoidRootPart")
			currentHum = currentChar:FindFirstChildOfClass("Humanoid")
		else
			currentRoot, currentHum = nil, nil
		end
	end

	player.CharacterAdded:Connect(function() task.wait(0.5) updateWallhopRefs() end)
	player.CharacterRemoving:Connect(function() currentChar, currentRoot, currentHum = nil, nil, nil end)

	local function startWallHop()
		if wallHopConn then wallHopConn:Disconnect() end
		updateWallhopRefs()
		canHop = true

		wallHopConn = RunService.PreSimulation:Connect(function()
			if not wallHopOn then return end
			if not currentChar or not currentRoot or not currentHum or currentHum.Health <= 0 then
				updateWallhopRefs()
				return
			end

			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Blacklist
			params.FilterDescendantsInstances = {currentChar}

			local origin = currentRoot.Position + Vector3.new(0, -1, 0)
			local direction = currentRoot.CFrame.LookVector * 1.5
			local wallResult = workspace:Raycast(origin, direction, params)

			if wallResult and currentHum.FloorMaterial == Enum.Material.Air then
				local hitPart = wallResult.Instance
				local topPoint = wallResult.Position + Vector3.new(0, 0.1, 0)
				local upperCheck = workspace:Raycast(topPoint, Vector3.new(0, 2, 0), params)

				if upperCheck and upperCheck.Instance ~= hitPart then
					if currentRoot.AssemblyLinearVelocity.Y < -1 and canHop then
						canHop = false
						local originalYaw = currentRoot.Orientation.Y
						local flickAngle = 35 * (math.random(0, 1) == 0 and -1 or 1)
						local newYaw = originalYaw + flickAngle
						currentRoot.CFrame = CFrame.new(currentRoot.Position) * CFrame.Angles(0, math.rad(newYaw), 0)
						currentHum:ChangeState(Enum.HumanoidStateType.Jumping)
						task.delay(0.1, function()
							if currentRoot and currentRoot.Parent then
								currentRoot.CFrame = CFrame.new(currentRoot.Position) * CFrame.Angles(0, math.rad(originalYaw), 0)
							end
						end)
					end
				end
			end

			if currentRoot.AssemblyLinearVelocity.Y > 0 then canHop = true end
		end)
	end

	local function stopWallHop()
		if wallHopConn then wallHopConn:Disconnect() wallHopConn = nil end
	end
	stopWallHopFn = stopWallHop

	makeToggleRow("wallhop", 12, false, function(state)
		wallHopOn = state
		if state then startWallHop() else stopWallHop() end
	end)

	-- === ESP ===
	local espObjects = {}
	local function createESP(target)
		if target == player or espObjects[target] or not target.Character then return end
		local root = target.Character:FindFirstChild("HumanoidRootPart")
		if not root then return end
		local box = Instance.new("BoxHandleAdornment")
		box.Size = Vector3.new(3, 5, 2)
		box.Adornee = root
		box.AlwaysOnTop = true
		box.ZIndex = 5
		box.Transparency = 0.5
		box.Color3 = Color3.fromRGB(255, 0, 0)
		box.Parent = target.Character
		espObjects[target] = box
	end

	local function clearESP()
		for _, box in pairs(espObjects) do
			pcall(function() box:Destroy() end)
		end
		espObjects = {}
	end
	clearESPFn = clearESP

	makeToggleRow("esp", 13, false, function(state)
		espOn = state
		if state then
			clearESP()
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= player and plr.Character then createESP(plr) end
			end
		else
			clearESP()
		end
	end)

	-- === FULLBRIGHT ===
	local oldBrightness
	local function toggleFullbright(state)
		if state then
			if not oldBrightness then oldBrightness = Lighting.Brightness end
			Lighting.Brightness = 3
			Lighting.Ambient = Color3.fromRGB(200, 200, 200)
			Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
		else
			Lighting.Brightness = oldBrightness or 1
			Lighting.Ambient = Color3.fromRGB(70, 70, 70)
			Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
		end
	end
	toggleFullbrightFn = toggleFullbright

	makeToggleRow("fullbright", 14, false, function(state)
		fullbrightOn = state
		toggleFullbright(state)
	end)

	-- === ⚡ SPEED ИГРОКА (С ВКЛ/ВЫКЛ) & FLY SPEED ===
	local speedHolder = Instance.new("Frame", Scroll)
	speedHolder.Size = UDim2.new(1, -6, 0, 88)
	speedHolder.LayoutOrder = 15
	speedHolder.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
	speedHolder.ZIndex = 58
	Instance.new("UICorner", speedHolder).CornerRadius = UDim.new(0, 8)

	local speedLbl = Instance.new("TextLabel", speedHolder)
	speedLbl.Size = UDim2.new(1, -12, 0, 18)
	speedLbl.Position = UDim2.new(0, 8, 0, 3)
	speedLbl.BackgroundTransparency = 1
	speedLbl.Text = tr("speedLbl")
	speedLbl.TextColor3 = Color3.fromRGB(220, 220, 220)
	speedLbl.TextSize = 12
	speedLbl.Font = Enum.Font.GothamBold
	speedLbl.TextXAlignment = Enum.TextXAlignment.Left
	speedLbl.ZIndex = 59
	table.insert(langRefreshCallbacks, function() speedLbl.Text = tr("speedLbl") end)

	local speedToggleBtn = Instance.new("TextButton", speedHolder)
	speedToggleBtn.Size = UDim2.new(1, -16, 0, 26)
	speedToggleBtn.Position = UDim2.new(0, 8, 0, 22)
	speedToggleBtn.Font = Enum.Font.GothamBold
	speedToggleBtn.TextSize = 12
	speedToggleBtn.ZIndex = 59
	Instance.new("UICorner", speedToggleBtn).CornerRadius = UDim.new(0, 6)

	local speedBox = Instance.new("TextBox", speedHolder)
	speedBox.Size = UDim2.new(1, -16, 0, 26)
	speedBox.Position = UDim2.new(0, 8, 0, 53)
	speedBox.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
	speedBox.Text = tostring(speedValue)
	speedBox.PlaceholderText = "16..500"
	speedBox.TextColor3 = Color3.fromRGB(0, 200, 255)
	speedBox.TextSize = 13
	speedBox.Font = Enum.Font.GothamBold
	speedBox.ClearTextOnFocus = false
	speedBox.ZIndex = 59
	Instance.new("UICorner", speedBox).CornerRadius = UDim.new(0, 6)

	local function applySpeedToCharacter()
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		if speedEnabled then
			hum.WalkSpeed = speedValue
		elseif hum.WalkSpeed ~= 16 then
			hum.WalkSpeed = 16
		end
	end

	local function paintSpeedToggle()
		local base = tr("speedLbl")
		if speedEnabled then
			speedToggleBtn.Text = base .. " [ ON ]"
			speedToggleBtn.TextColor3 = Color3.fromRGB(0, 255, 130)
			speedToggleBtn.BackgroundColor3 = Color3.fromRGB(30, 65, 45)
		else
			speedToggleBtn.Text = base .. " [ OFF ]"
			speedToggleBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
			speedToggleBtn.BackgroundColor3 = Color3.fromRGB(48, 48, 66)
		end
	end

	paintSpeedToggle()
	table.insert(langRefreshCallbacks, paintSpeedToggle)

	speedToggleBtn.MouseButton1Click:Connect(function()
		speedEnabled = not speedEnabled
		paintSpeedToggle()
		applySpeedToCharacter()
	end)

	local function readSpeedInput()
		local txt = tostring(speedBox.Text or ""):lower():gsub("%s", "")
		local num
		if txt == "inf" or txt == "huge" or txt == "math.huge" then
			num = 500
		else
			num = tonumber(speedBox.Text)
		end
		if num and num >= 0 then
			speedValue = num
			if speedEnabled then
				applySpeedToCharacter()
			end
		end
	end

	speedBox:GetPropertyChangedSignal("Text"):Connect(readSpeedInput)
	speedBox.FocusLost:Connect(function()
		readSpeedInput()
		speedBox.Text = tostring(speedValue)
	end)

	RunService.Heartbeat:Connect(function(dt)
		if not speedEnabled or flyOn then return end
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then
			if hum.WalkSpeed ~= speedValue then
				hum.WalkSpeed = speedValue
			end
			if hum.MoveDirection.Magnitude > 0 and hum.WalkSpeed < speedValue then
				local extraSpeed = speedValue - hum.WalkSpeed
				hrp.CFrame = hrp.CFrame + (hum.MoveDirection * extraSpeed * dt)
			end
		end
	end)

	makeNumberBoxRow("flySpeedLbl", 50, 16, function(value)
		flySpeedValue = value
	end)

	-- === 🧬 МОРФ В ИГРОКА (+АНИМАЦИИ) ===
	local morphHolder = Instance.new("Frame", Scroll)
	morphHolder.Size = UDim2.new(1, -6, 0, 102)
	morphHolder.LayoutOrder = 17
	morphHolder.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
	morphHolder.ZIndex = 58
	Instance.new("UICorner", morphHolder).CornerRadius = UDim.new(0, 8)

	local morphTitle = Instance.new("TextLabel", morphHolder)
	morphTitle.Size = UDim2.new(1, -12, 0, 18)
	morphTitle.Position = UDim2.new(0, 8, 0, 3)
	morphTitle.BackgroundTransparency = 1
	morphTitle.Text = tr("morphTitle")
	morphTitle.TextColor3 = Color3.fromRGB(180, 0, 255)
	morphTitle.TextSize = 12
	morphTitle.Font = Enum.Font.GothamBold
	morphTitle.TextXAlignment = Enum.TextXAlignment.Left
	morphTitle.ZIndex = 59

	local morphBtn = Instance.new("TextButton", morphHolder)
	morphBtn.Size = UDim2.new(1, -16, 0, 30)
	morphBtn.Position = UDim2.new(0, 8, 0, 24)
	morphBtn.BackgroundColor3 = Color3.fromRGB(180, 0, 255)
	morphBtn.Text = "MORPH"
	morphBtn.TextColor3 = Color3.new(1, 1, 1)
	morphBtn.Font = Enum.Font.GothamBold
	morphBtn.TextSize = 13
	morphBtn.ZIndex = 59
	Instance.new("UICorner", morphBtn).CornerRadius = UDim.new(0, 6)

	local morphInput = Instance.new("TextBox", morphHolder)
	morphInput.Size = UDim2.new(1, -16, 0, 30)
	morphInput.Position = UDim2.new(0, 8, 0, 60)
	morphInput.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
	morphInput.Text = ""
	morphInput.PlaceholderText = tr("morphPh")
	morphInput.TextColor3 = Color3.new(1, 1, 1)
	morphInput.TextSize = 13
	morphInput.Font = Enum.Font.Gotham
	morphInput.ClearTextOnFocus = false
	morphInput.ZIndex = 59
	Instance.new("UICorner", morphInput).CornerRadius = UDim.new(0, 6)

	table.insert(langRefreshCallbacks, function()
		morphTitle.Text = tr("morphTitle")
		morphInput.PlaceholderText = tr("morphPh")
	end)

	local morphHue = 0
	RunService.RenderStepped:Connect(function(dt)
		if morphBtn and morphBtn.Parent then
			morphHue = (morphHue + (dt * 0.3)) % 1
			morphBtn.BackgroundColor3 = Color3.fromHSV(morphHue, 0.7, 0.8)
		end
	end)

	morphBtn.MouseButton1Click:Connect(function()
		local targetInput = tostring(morphInput.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")

		if not character or not humanoid or targetInput == "" then
			morphBtn.Text = "❌"
			task.wait(1)
			morphBtn.Text = "MORPH"
			return
		end

		local targetUserId = tonumber(targetInput)
		if not targetUserId then
			local idSuccess, idResult = pcall(function()
				return Players:GetUserIdFromNameAsync(targetInput)
			end)
			if idSuccess then
				targetUserId = idResult
			else
				morphBtn.Text = "❌"
				task.wait(1.5)
				morphBtn.Text = "MORPH"
				return
			end
		end

		morphBtn.Text = "⏳"

		local modelSuccess, generatedModel = pcall(function()
			local desc = Players:GetHumanoidDescriptionFromUserId(targetUserId)
			return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R6)
		end)

		if modelSuccess and generatedModel then
			for _, item in ipairs(character:GetChildren()) do
				if item:IsA("Accessory") or item:IsA("Clothing") or item:IsA("ShirtGraphic") or item:IsA("BodyColors") or item:IsA("CharacterMesh") then
					item:Destroy()
				end
			end

			for _, targetItem in ipairs(generatedModel:GetChildren()) do
				local existingPart = character:FindFirstChild(targetItem.Name)
				if existingPart and existingPart:IsA("BasePart") and existingPart.Name ~= "HumanoidRootPart" and targetItem:IsA("BasePart") then
					existingPart.Color = targetItem.Color
				end
			end

			local targetHead = generatedModel:FindFirstChild("Head")
			local currentHead = character:FindFirstChild("Head")
			if targetHead and currentHead then
				local oldFace = currentHead:FindFirstChildOfClass("Decal")
				if oldFace then oldFace:Destroy() end

				local newFace = targetHead:FindFirstChildOfClass("Decal")
				if newFace then
					newFace:Clone().Parent = currentHead
				else
					local defaultFace = Instance.new("Decal")
					defaultFace.Name = "face"
					defaultFace.Texture = "rbxasset://textures/face.png"
					defaultFace.Parent = currentHead
				end

				local oldMesh = currentHead:FindFirstChildOfClass("SpecialMesh")
				if oldMesh then oldMesh:Destroy() end

				local newMesh = targetHead:FindFirstChildOfClass("SpecialMesh")
				if newMesh then
					newMesh:Clone().Parent = currentHead
				end
			end

			for _, item in ipairs(generatedModel:GetChildren()) do
				if item:IsA("Clothing") or item:IsA("ShirtGraphic") or item:IsA("BodyColors") or item:IsA("CharacterMesh") then
					item:Clone().Parent = character
				elseif item:IsA("Accessory") then
					local clonedAccessory = item:Clone()
					local handle = clonedAccessory:FindFirstChild("Handle")
					if handle then
						local attachment = handle:FindFirstChildOfClass("Attachment")
						if attachment then
							local targetAttachment = character:FindFirstChild(attachment.Name, true)
							if targetAttachment then
								handle.CFrame = targetAttachment.WorldCFrame
								local weld = Instance.new("Weld")
								weld.Name = "AccessoryWeld"
								weld.Part0 = handle
								weld.Part1 = targetAttachment.Parent
								weld.C0 = attachment.CFrame
								weld.C1 = targetAttachment.CFrame
								weld.Parent = handle
							end
						end
					end
					clonedAccessory.Parent = character
				end
			end

			generatedModel:Destroy()

			local hum = character:FindFirstChildOfClass("Humanoid")
			if hum then
				local oldAnimator = hum:FindFirstChildOfClass("Animator")
				if oldAnimator then oldAnimator:Destroy() end

				task.wait()

				local newAnimator = Instance.new("Animator")
				newAnimator.Parent = hum

				local okDesc, desc = pcall(function()
					return Players:GetHumanoidDescriptionFromUserId(targetUserId)
				end)

				if okDesc and desc then
					local animIDs = {
						{name = "idle", id = desc.IdleAnimation, priority = "Idle"},
						{name = "walk", id = desc.WalkAnimation, priority = "Movement"},
						{name = "run", id = desc.RunAnimation, priority = "Movement"},
						{name = "jump", id = desc.JumpAnimation, priority = "Movement"},
						{name = "fall", id = desc.FallAnimation, priority = "Movement"},
						{name = "climb", id = desc.ClimbAnimation, priority = "Movement"},
						{name = "swim", id = desc.SwimAnimation, priority = "Movement"},
						{name = "swimidle", id = desc.SwimIdleAnimation, priority = "Idle"}
					}

					for _, anim in ipairs(animIDs) do
						if anim.id and anim.id ~= 0 then
							local animObj = Instance.new("Animation")
							animObj.AnimationId = "rbxassetid://" .. tostring(anim.id)

							local ok, track = pcall(function()
								return newAnimator:LoadAnimation(animObj)
							end)

							if ok and track then
								if anim.priority == "Movement" then
									track.Priority = Enum.AnimationPriority.Movement
								else
									track.Priority = Enum.AnimationPriority.Idle
								end
								track.Looped = true
								track:Play()
							end
						end
					end
				end
			end

			morphBtn.Text = "✅"
			task.wait(1.5)
			morphBtn.Text = "MORPH"
		else
			morphBtn.Text = "❌"
			task.wait(1.5)
			morphBtn.Text = "MORPH"
		end
	end)

	-- === 🌀 STUDS ДЛЯ ТЕЛЕПОРТА + ТЕЛЕПОРТ ВПЕРЁД ===
	local tpHolder = Instance.new("Frame", Scroll)
	tpHolder.Size = UDim2.new(1, -6, 0, 58)
	tpHolder.LayoutOrder = 18
	tpHolder.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
	tpHolder.ZIndex = 58
	Instance.new("UICorner", tpHolder).CornerRadius = UDim.new(0, 8)

	local tpLabel = Instance.new("TextLabel", tpHolder)
	tpLabel.Size = UDim2.new(1, -12, 0, 20)
	tpLabel.Position = UDim2.new(0, 8, 0, 3)
	tpLabel.BackgroundTransparency = 1
	tpLabel.Text = tr("tpHolderLbl")
	tpLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
	tpLabel.TextSize = 12
	tpLabel.Font = Enum.Font.GothamBold
	tpLabel.TextXAlignment = Enum.TextXAlignment.Left
	tpLabel.ZIndex = 59

	local tpBox = Instance.new("TextBox", tpHolder)
	tpBox.Size = UDim2.new(1, -16, 0, 26)
	tpBox.Position = UDim2.new(0, 8, 0, 26)
	tpBox.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
	tpBox.Text = "2"
	tpBox.PlaceholderText = "2"
	tpBox.TextColor3 = Color3.fromRGB(0, 200, 255)
	tpBox.TextSize = 13
	tpBox.Font = Enum.Font.GothamBold
	tpBox.ClearTextOnFocus = false
	tpBox.ZIndex = 59
	Instance.new("UICorner", tpBox).CornerRadius = UDim.new(0, 6)

	tpBox.FocusLost:Connect(function()
		local num = tonumber(tpBox.Text)
		if num and num > 0 then
			teleportStuds = num
			tpBox.Text = tostring(num)
		else
			tpBox.Text = "2"
			teleportStuds = 2
		end
	end)

	local tpBtn = Instance.new("TextButton", Scroll)
	tpBtn.Size = UDim2.new(1, -6, 0, 36)
	tpBtn.LayoutOrder = 19
	tpBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
	tpBtn.Text = tr("tpBtn")
	tpBtn.TextColor3 = Color3.fromRGB(0, 200, 255)
	tpBtn.TextSize = 13
	tpBtn.Font = Enum.Font.GothamBold
	tpBtn.ZIndex = 58
	Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 8)

	tpBtn.MouseButton1Click:Connect(function()
		local character = player.Character
		local hrp = character and character:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		local dist = tonumber(teleportStuds) or 2
		hrp.CFrame = hrp.CFrame + (hrp.CFrame.LookVector * dist)
	end)

	-- === 💥 ЛАГ (1 СЕК) ===
	local lagBtn = Instance.new("TextButton", Scroll)
	lagBtn.Size = UDim2.new(1, -6, 0, 36)
	lagBtn.LayoutOrder = 20
	lagBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
	lagBtn.Text = tr("lagBtn")
	lagBtn.TextColor3 = Color3.fromRGB(180, 0, 255)
	lagBtn.TextSize = 13
	lagBtn.Font = Enum.Font.GothamBold
	lagBtn.ZIndex = 58
	Instance.new("UICorner", lagBtn).CornerRadius = UDim.new(0, 8)

	lagBtn.MouseButton1Click:Connect(function()
		lagBtn.Text = "💥..."
		lagBtn.BackgroundColor3 = Color3.fromRGB(60, 20, 70)
		local startTime = tick()

		for _ = 1, 50 do
			coroutine.wrap(function()
				local x = 0
				while tick() - startTime < 1 do
					for j = 1, 1000 do
						x = x + math.sqrt(j) * math.sin(j) * math.cos(j)
					end
				end
			end)()
		end

		local parts = {}
		for _ = 1, 200 do
			local part = Instance.new("Part")
			part.Size = Vector3.new(1, 1, 1)
			part.Position = Vector3.new(math.random(-100, 100), math.random(0, 100), math.random(-100, 100))
			part.Anchored = true
			part.CanCollide = false
			part.Transparency = 0.5
			part.Parent = workspace
			table.insert(parts, part)
		end

		task.spawn(function()
			task.wait(1)
			for _, part in ipairs(parts) do
				if part and part.Parent then part:Destroy() end
			end
		end)

		task.wait(1)
		lagBtn.Text = tr("lagBtn")
		lagBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
	end)

	table.insert(langRefreshCallbacks, function()
		tpLabel.Text = tr("tpHolderLbl")
		tpBtn.Text = tr("tpBtn")
		lagBtn.Text = tr("lagBtn")
	end)

	-- === 🎭 ЭМОЦИИ ===
	local EmoteBtn = Instance.new("TextButton", ScreenGui)
	EmoteBtn.Name = "EmoteToggleBtn"
	EmoteBtn.Size = UDim2.new(0, 130, 0, 34)
	EmoteBtn.Position = UDim2.new(0.5, -65, 0, 12)
	EmoteBtn.BackgroundColor3 = Color3.fromRGB(180, 0, 255)
	EmoteBtn.BorderSizePixel = 0
	EmoteBtn.Text = "🎭 Emotes"
	EmoteBtn.TextColor3 = Color3.new(1, 1, 1)
	EmoteBtn.Font = Enum.Font.GothamBold
	EmoteBtn.TextSize = 13
	EmoteBtn.ZIndex = 205
	EmoteBtn.Visible = false
	EmoteBtn.Parent = ScreenGui
	Instance.new("UICorner", EmoteBtn).CornerRadius = UDim.new(0, 8)
	local wasEmoteBtnDragged = makeMovable(EmoteBtn, EmoteBtn)

	local allEmotes = {
		{name = "dance", command = "dance"},
		{name = "dance1", command = "dance1"},
		{name = "dance2", command = "dance2"},
		{name = "dance3", command = "dance3"},
		{name = "dance4", command = "dance4"},
		{name = "dance5", command = "dance5"},
		{name = "dance6", command = "dance6"},
		{name = "dance7", command = "dance7"},
		{name = "dance8", command = "dance8"},
		{name = "dance9", command = "dance9"},
		{name = "dance10", command = "dance10"},
		{name = "wave", command = "wave"},
		{name = "laugh", command = "laugh"},
		{name = "cheer", command = "cheer"},
		{name = "point", command = "point"}
	}

	local emoteSlots = {}
	for i = 1, 20 do emoteSlots[i] = nil end
	local deleteModeActive = false

	local function sendEmote(command)
		local message = "/e " .. command
		pcall(function()
			local chatService = game:GetService("Chat")
			if chatService and player.Character and player.Character:FindFirstChild("Head") then
				chatService:Chat(player.Character.Head, message, Enum.ChatColor.White)
			end
		end)
		pcall(function()
			local textChannels = TextChatService:FindFirstChild("TextChannels")
			if textChannels then
				local generalChannel = textChannels:FindFirstChild("RBXGeneral")
				if generalChannel then
					generalChannel:SendAsync(message)
				end
			end
		end)
	end

	local EmoteFrame = Instance.new("Frame", ScreenGui)
	EmoteFrame.Name = "EmoteMenuFrame"
	EmoteFrame.Size = UDim2.new(0, 420, 0, 470)
	EmoteFrame.Position = UDim2.new(0.5, -210, 0.5, -235)
	EmoteFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
	EmoteFrame.BorderSizePixel = 0
	EmoteFrame.Visible = false
	EmoteFrame.ZIndex = 220
	Instance.new("UICorner", EmoteFrame).CornerRadius = UDim.new(0, 12)
	local EmoteFrameStroke = Instance.new("UIStroke", EmoteFrame)
	EmoteFrameStroke.Color = Color3.fromRGB(180, 0, 255)
	EmoteFrameStroke.Thickness = 1.5

	local EmoteTitle = Instance.new("TextLabel", EmoteFrame)
	EmoteTitle.Size = UDim2.new(1, -40, 0, 38)
	EmoteTitle.BackgroundColor3 = Color3.fromRGB(30, 30, 42)
	EmoteTitle.Text = "  🎭 Emotes"
	EmoteTitle.TextColor3 = Color3.fromRGB(180, 0, 255)
	EmoteTitle.Font = Enum.Font.GothamBold
	EmoteTitle.TextSize = 16
	EmoteTitle.TextXAlignment = Enum.TextXAlignment.Left
	EmoteTitle.Active = true
	EmoteTitle.ZIndex = 221
	Instance.new("UICorner", EmoteTitle).CornerRadius = UDim.new(0, 12)
	makeMovable(EmoteFrame, EmoteTitle)

	local CloseEmoteBtn = Instance.new("TextButton", EmoteFrame)
	CloseEmoteBtn.Size = UDim2.new(0, 28, 0, 28)
	CloseEmoteBtn.Position = UDim2.new(1, -34, 0, 5)
	CloseEmoteBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
	CloseEmoteBtn.Text = "X"
	CloseEmoteBtn.TextColor3 = Color3.new(1, 1, 1)
	CloseEmoteBtn.Font = Enum.Font.GothamBold
	CloseEmoteBtn.TextSize = 14
	CloseEmoteBtn.ZIndex = 222
	Instance.new("UICorner", CloseEmoteBtn).CornerRadius = UDim.new(1, 0)

	local SlotsTab = Instance.new("TextButton", EmoteFrame)
	SlotsTab.Size = UDim2.new(0.47, 0, 0, 28)
	SlotsTab.Position = UDim2.new(0, 10, 0, 44)
	SlotsTab.BackgroundColor3 = Color3.fromRGB(180, 0, 255)
	SlotsTab.Text = "Slots"
	SlotsTab.TextColor3 = Color3.new(1, 1, 1)
	SlotsTab.Font = Enum.Font.GothamBold
	SlotsTab.TextSize = 12
	SlotsTab.ZIndex = 221
	Instance.new("UICorner", SlotsTab).CornerRadius = UDim.new(0, 6)

	local AllTab = Instance.new("TextButton", EmoteFrame)
	AllTab.Size = UDim2.new(0.47, 0, 0, 28)
	AllTab.Position = UDim2.new(0.53, -6, 0, 44)
	AllTab.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
	AllTab.Text = "All"
	AllTab.TextColor3 = Color3.new(1, 1, 1)
	AllTab.Font = Enum.Font.GothamBold
	AllTab.TextSize = 12
	AllTab.ZIndex = 221
	Instance.new("UICorner", AllTab).CornerRadius = UDim.new(0, 6)

	local SlotsContent = Instance.new("Frame", EmoteFrame)
	SlotsContent.Size = UDim2.new(1, -20, 1, -155)
	SlotsContent.Position = UDim2.new(0, 10, 0, 78)
	SlotsContent.BackgroundTransparency = 1
	SlotsContent.Visible = true
	SlotsContent.ZIndex = 221

	local slotButtons = {}
	local activePickerFrame = nil

	local function closeEmotePicker()
		if activePickerFrame then
			pcall(function() activePickerFrame:Destroy() end)
			activePickerFrame = nil
		end
	end

	local function updateSlotDisplay(index)
		local slot = slotButtons[index]
		if not slot then return end
		if emoteSlots[index] then
			slot.Text = emoteSlots[index].name
			slot.BackgroundColor3 = Color3.fromRGB(100, 50, 150)
		else
			slot.Text = "+"
			slot.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
		end
	end

	for i = 1, 20 do
		local rowIdx = math.floor((i - 1) / 5)
		local colIdx = (i - 1) % 5

		local slot = Instance.new("TextButton", SlotsContent)
		slot.Size = UDim2.new(0, 72, 0, 70)
		slot.Position = UDim2.new(0, colIdx * 78, 0, rowIdx * 76)
		slot.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
		slot.Text = "+"
		slot.TextColor3 = Color3.new(1, 1, 1)
		slot.Font = Enum.Font.GothamBold
		slot.TextSize = 11
		slot.TextWrapped = true
		slot.ZIndex = 222
		Instance.new("UICorner", slot).CornerRadius = UDim.new(0, 8)
		slotButtons[i] = slot

		slot.MouseButton1Click:Connect(function()
			if deleteModeActive then
				emoteSlots[i] = nil
				updateSlotDisplay(i)
			elseif emoteSlots[i] then
				sendEmote(emoteSlots[i].command)
			else
				closeEmotePicker()
				local selFrame = Instance.new("Frame", ScreenGui)
				selFrame.Size = UDim2.new(0, 250, 0, 340)
				selFrame.Position = UDim2.new(0.5, -125, 0.5, -170)
				selFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 42)
				selFrame.BorderSizePixel = 0
				selFrame.ZIndex = 240
				Instance.new("UICorner", selFrame).CornerRadius = UDim.new(0, 10)
				activePickerFrame = selFrame

				local selTitle = Instance.new("TextLabel", selFrame)
				selTitle.Size = UDim2.new(1, -34, 0, 34)
				selTitle.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
				selTitle.Text = "  Slot " .. i
				selTitle.TextColor3 = Color3.new(1, 1, 1)
				selTitle.Font = Enum.Font.GothamBold
				selTitle.TextSize = 12
				selTitle.TextXAlignment = Enum.TextXAlignment.Left
				selTitle.ZIndex = 241
				Instance.new("UICorner", selTitle).CornerRadius = UDim.new(0, 10)

				local selClose = Instance.new("TextButton", selFrame)
				selClose.Size = UDim2.new(0, 24, 0, 24)
				selClose.Position = UDim2.new(1, -29, 0, 5)
				selClose.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
				selClose.Text = "X"
				selClose.TextColor3 = Color3.new(1, 1, 1)
				selClose.Font = Enum.Font.GothamBold
				selClose.TextSize = 13
				selClose.ZIndex = 242
				Instance.new("UICorner", selClose).CornerRadius = UDim.new(1, 0)

				local selScroll = Instance.new("ScrollingFrame", selFrame)
				selScroll.Size = UDim2.new(1, -10, 1, -44)
				selScroll.Position = UDim2.new(0, 5, 0, 39)
				selScroll.BackgroundTransparency = 1
				selScroll.BorderSizePixel = 0
				selScroll.ScrollBarThickness = 5
				selScroll.ScrollBarImageColor3 = Color3.fromRGB(180, 0, 255)
				selScroll.CanvasSize = UDim2.new(0, 0, 0, #allEmotes * 40 + 8)
				selScroll.ZIndex = 241

				for j, emote in ipairs(allEmotes) do
					local emoteBtn = Instance.new("TextButton", selScroll)
					emoteBtn.Size = UDim2.new(1, -8, 0, 34)
					emoteBtn.Position = UDim2.new(0, 4, 0, (j - 1) * 40 + 4)
					emoteBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
					emoteBtn.Text = emote.name
					emoteBtn.TextColor3 = Color3.new(1, 1, 1)
					emoteBtn.Font = Enum.Font.GothamBold
					emoteBtn.TextSize = 12
					emoteBtn.ZIndex = 242
					Instance.new("UICorner", emoteBtn).CornerRadius = UDim.new(0, 6)

					emoteBtn.MouseButton1Click:Connect(function()
						emoteSlots[i] = {name = emote.name, command = emote.command}
						updateSlotDisplay(i)
						closeEmotePicker()
					end)
				end

				selClose.MouseButton1Click:Connect(closeEmotePicker)
			end
		end)
	end
	for i = 1, 20 do updateSlotDisplay(i) end

	local AllContent = Instance.new("ScrollingFrame", EmoteFrame)
	AllContent.Size = UDim2.new(1, -20, 1, -155)
	AllContent.Position = UDim2.new(0, 10, 0, 78)
	AllContent.BackgroundTransparency = 1
	AllContent.BorderSizePixel = 0
	AllContent.ScrollBarThickness = 5
	AllContent.ScrollBarImageColor3 = Color3.fromRGB(180, 0, 255)
	AllContent.CanvasSize = UDim2.new(0, 0, 0, #allEmotes * 44 + 8)
	AllContent.Visible = false
	AllContent.ZIndex = 221

	for i, emote in ipairs(allEmotes) do
		local btn = Instance.new("TextButton", AllContent)
		btn.Size = UDim2.new(1, -8, 0, 38)
		btn.Position = UDim2.new(0, 4, 0, (i - 1) * 44 + 4)
		btn.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
		btn.Text = emote.name
		btn.TextColor3 = Color3.new(1, 1, 1)
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 13
		btn.ZIndex = 222
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

		btn.MouseButton1Click:Connect(function()
			sendEmote(emote.command)
		end)
	end

	local DeleteBtn = Instance.new("TextButton", EmoteFrame)
	DeleteBtn.Size = UDim2.new(1, -20, 0, 30)
	DeleteBtn.Position = UDim2.new(0, 10, 1, -68)
	DeleteBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
	DeleteBtn.Text = "🗑️ Delete: OFF"
	DeleteBtn.TextColor3 = Color3.new(1, 1, 1)
	DeleteBtn.Font = Enum.Font.GothamBold
	DeleteBtn.TextSize = 13
	DeleteBtn.ZIndex = 221
	Instance.new("UICorner", DeleteBtn).CornerRadius = UDim.new(0, 6)

	DeleteBtn.MouseButton1Click:Connect(function()
		deleteModeActive = not deleteModeActive
		if deleteModeActive then
			DeleteBtn.Text = "🗑️ Delete: ON"
			DeleteBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
		else
			DeleteBtn.Text = "🗑️ Delete: OFF"
			DeleteBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
		end
	end)

	SlotsTab.MouseButton1Click:Connect(function()
		SlotsTab.BackgroundColor3 = Color3.fromRGB(180, 0, 255)
		AllTab.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
		SlotsContent.Visible = true
		AllContent.Visible = false
	end)

	AllTab.MouseButton1Click:Connect(function()
		AllTab.BackgroundColor3 = Color3.fromRGB(180, 0, 255)
		SlotsTab.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
		AllContent.Visible = true
		SlotsContent.Visible = false
	end)

	EmoteBtn.MouseButton1Click:Connect(function()
		if wasEmoteBtnDragged() then return end
		EmoteFrame.Visible = not EmoteFrame.Visible
		if not EmoteFrame.Visible then closeEmotePicker() end
	end)

	CloseEmoteBtn.MouseButton1Click:Connect(function()
		EmoteFrame.Visible = false
		closeEmotePicker()
	end)

	cleanupEmoteGuiFn = function()
		closeEmotePicker()
		pcall(function() EmoteFrame:Destroy() end)
		pcall(function() EmoteBtn:Destroy() end)
	end

	makeToggleRow("emoteToggle", 21, false, function(state)
		EmoteBtn.Visible = state
		if not state then
			EmoteFrame.Visible = false
			closeEmotePicker()
		end
	end)

	-- === ПОСТОЯННАЯ ПОДДЕРЖКА (без Anti-Kill) ===
	RunService.Heartbeat:Connect(function()
		if holdGrav and gravVal and workspace.Gravity ~= gravVal then
			workspace.Gravity = gravVal
		end

		if not player.Character then return end
		local hum = player.Character:FindFirstChildOfClass("Humanoid")
		if not hum then return end

		if antiJumpOn then
			hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
			hum.JumpPower = 0
			hum.JumpHeight = 0
		else
			if hum.UseJumpPower ~= true then hum.UseJumpPower = true end
			if hum.JumpPower ~= jumpPowerValue then hum.JumpPower = jumpPowerValue end
		end

		if fakeHeadlessOn then
			local head = player.Character:FindFirstChild("Head")
			if head and head.Transparency ~= 1 then
				head.Transparency = 1
			end
		end
	end)

	-- === АВТО-ВОССТАНОВЛЕНИЕ ПОСЛЕ СМЕРТИ ===
	player.CharacterAdded:Connect(function()
		xJumpAirUsed = 0
		task.wait(0.8)
		if not player.Character then return end

		table.clear(noclipSavedCollide)
		if speedEnabled then
			applySpeedToCharacter()
		end
		if flyOn then
			task.wait(0.2)
			startFly()
		else
			cleanFlyObjects()
		end

		if noclipOn then applyNoclip() end
		if wallHopOn then
			task.wait(0.4)
			startWallHop()
		end
		if antiJumpOn then
			task.wait(0.4)
			enableAntiJump()
		end
		if fakeHeadlessOn then
			task.wait(0.2)
			enableFakeHeadless()
		end
		if espOn then
			clearESP()
			task.wait(0.4)
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= player and plr.Character then createESP(plr) end
			end
		end
		if fullbrightOn then toggleFullbright(true) end
	end)

	Players.PlayerAdded:Connect(function(plr)
		if espOn and plr ~= player then
			plr.CharacterAdded:Connect(function()
				task.wait(0.4)
				if espOn then createESP(plr) end
			end)
		end
	end)

	Players.PlayerRemoving:Connect(function(plr)
		if espObjects[plr] then
			pcall(function() espObjects[plr]:Destroy() end)
			espObjects[plr] = nil
		end
	end)

	-- === АИМБОТ RENDERSTEPPED ===
	local function partOf(p)
		if not p or not p.Character then return nil end
		local h = p.Character:FindFirstChildOfClass("Humanoid")
		if not h or h.Health <= 0 then return nil end
		return p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")
	end

	_G.VrablovAimConn = RunService.RenderStepped:Connect(function(dt)
		if not aimOn then return end
		local cam = workspace.CurrentCamera; if not cam then return end
		local pt
		if locked() then pt = partOf(selPlr)
		elseif mode then
			local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			local orig = r and r.Position or cam.CFrame.Position
			local arr = {}
			for _, p in ipairs(Players:GetPlayers()) do
				local x = partOf(p); if p ~= player and x then table.insert(arr, {p=p, x=x, d=(x.Position - orig).Magnitude}) end
			end
			if #arr > 0 then
				if mode == "Closest" then table.sort(arr, function(a,b) return a.d < b.d end); pt = arr[1].x
				elseif mode == "Farthest" then table.sort(arr, function(a,b) return a.d > b.d end); pt = arr[1].x
				elseif mode == "Random" then
					randTimer = randTimer - dt
					if not partOf(randPlr) or randTimer <= 0 then randPlr = arr[math.random(1, #arr)].p; randTimer = 2.5 end
					pt = partOf(randPlr)
				end
			end
		end
		if pt then cam.CFrame = CFrame.new(cam.CFrame.Position, pt.Position) end
	end)

	syncScriptCanvas()
end)

-- ==================== ВКЛАДКА 2: ДОМ ====================
safeRun(function()
	local homeTitle = Instance.new("TextLabel", pageHome)
	homeTitle.Size = UDim2.new(1, -36, 0, 26); homeTitle.BackgroundTransparency = 1
	homeTitle.Text = tr("homeTitle"); homeTitle.TextColor3 = Color3.fromRGB(0, 200, 255)
	homeTitle.Font = Enum.Font.GothamBold; homeTitle.TextSize = 14; homeTitle.TextXAlignment = Enum.TextXAlignment.Left; homeTitle.ZIndex = 58

	local homeDBtn = Instance.new("TextButton", pageHome)
	homeDBtn.Name = "HomeQuickAddD"
	homeDBtn.Size = UDim2.new(0, 28, 0, 26); homeDBtn.Position = UDim2.new(1, -28, 0, 0)
	homeDBtn.BackgroundColor3 = Color3.fromRGB(0, 155, 110); homeDBtn.Text = "D"
	homeDBtn.TextColor3 = Color3.new(1, 1, 1); homeDBtn.Font = Enum.Font.GothamBold; homeDBtn.TextSize = 13; homeDBtn.ZIndex = 65
	Instance.new("UICorner", homeDBtn).CornerRadius = UDim.new(0, 7)

	local saveNameInp = Instance.new("TextBox", pageHome)
	saveNameInp.Size = UDim2.new(0.45, -4, 0, 28); saveNameInp.Position = UDim2.new(0, 0, 0, 30)
	saveNameInp.BackgroundColor3 = Color3.fromRGB(35, 38, 54); saveNameInp.PlaceholderText = tr("homeNamePh")
	saveNameInp.PlaceholderColor3 = Color3.fromRGB(135, 145, 180); saveNameInp.Text = ""
	saveNameInp.TextColor3 = Color3.new(1, 1, 1); saveNameInp.Font = Enum.Font.Gotham; saveNameInp.TextSize = 12; saveNameInp.ClearTextOnFocus = false; saveNameInp.ZIndex = 58
	Instance.new("UICorner", saveNameInp).CornerRadius = UDim.new(0, 7)

	local saveCodeInp = Instance.new("TextBox", pageHome)
	saveCodeInp.Size = UDim2.new(0.55, -4, 0, 28); saveCodeInp.Position = UDim2.new(0.45, 4, 0, 30)
	saveCodeInp.BackgroundColor3 = Color3.fromRGB(35, 38, 54); saveCodeInp.PlaceholderText = tr("homeCodePh")
	saveCodeInp.PlaceholderColor3 = Color3.fromRGB(135, 145, 180); saveCodeInp.Text = ""
	saveCodeInp.TextColor3 = Color3.new(1, 1, 1); saveCodeInp.Font = Enum.Font.Gotham; saveCodeInp.TextSize = 12; saveCodeInp.ClearTextOnFocus = false; saveCodeInp.ZIndex = 58
	Instance.new("UICorner", saveCodeInp).CornerRadius = UDim.new(0, 7)

	homeDBtn.MouseButton1Click:Connect(function()
		if saveNameInp.Text == "" then
			saveNameInp.Text = "#" .. tostring(#savedScripts + 1)
		end
		saveCodeInp:CaptureFocus()
	end)

	local saveAddBtn = Instance.new("TextButton", pageHome)
	saveAddBtn.Size = UDim2.new(1, 0, 0, 30); saveAddBtn.Position = UDim2.new(0, 0, 0, 64)
	saveAddBtn.BackgroundColor3 = Color3.fromRGB(0, 155, 110); saveAddBtn.Text = tr("homeSaveBtn")
	saveAddBtn.TextColor3 = Color3.new(1, 1, 1); saveAddBtn.Font = Enum.Font.GothamBold; saveAddBtn.TextSize = 12; saveAddBtn.ZIndex = 58
	Instance.new("UICorner", saveAddBtn).CornerRadius = UDim.new(0, 7)

	homeStatus = Instance.new("TextLabel", pageHome)
	homeStatus.Size = UDim2.new(1, 0, 0, 18); homeStatus.Position = UDim2.new(0, 0, 0, 98)
	homeStatus.BackgroundTransparency = 1
	homeStatus.Text = ""
	homeStatus.TextColor3 = Color3.fromRGB(150, 205, 255); homeStatus.Font = Enum.Font.Gotham; homeStatus.TextSize = 11
	homeStatus.TextXAlignment = Enum.TextXAlignment.Left; homeStatus.TextTruncate = Enum.TextTruncate.AtEnd; homeStatus.ZIndex = 58

	table.insert(langRefreshCallbacks, function()
		homeTitle.Text = tr("homeTitle")
		saveNameInp.PlaceholderText = tr("homeNamePh")
		saveCodeInp.PlaceholderText = tr("homeCodePh")
		saveAddBtn.Text = tr("homeSaveBtn")
	end)

	local savedScroll = Instance.new("ScrollingFrame", pageHome)
	savedScroll.Size = UDim2.new(1, 0, 1, -122); savedScroll.Position = UDim2.new(0, 0, 0, 120)
	savedScroll.BackgroundColor3 = Color3.fromRGB(24, 26, 38); savedScroll.BorderSizePixel = 0; savedScroll.ScrollBarThickness = 4
	savedScroll.CanvasSize = UDim2.new(0, 0, 0, 0); savedScroll.ZIndex = 58
	Instance.new("UICorner", savedScroll).CornerRadius = UDim.new(0, 8)
	Instance.new("UIListLayout", savedScroll).SortOrder = Enum.SortOrder.LayoutOrder

	rebuildSavedList = function()
		for _, c in ipairs(savedScroll:GetChildren()) do
			if c:IsA("Frame") then c:Destroy() end
		end
		for idx, entry in ipairs(savedScripts) do
			local card = Instance.new("Frame", savedScroll)
			card.Size = UDim2.new(1, -8, 0, 44); card.LayoutOrder = idx
			card.BackgroundColor3 = Color3.fromRGB(34, 37, 56); card.BorderSizePixel = 0; card.ZIndex = 59
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 7)

			local nameCopyBtn = Instance.new("TextButton", card)
			nameCopyBtn.Size = UDim2.new(1, -124, 1, 0); nameCopyBtn.Position = UDim2.new(0, 10, 0, 0)
			nameCopyBtn.BackgroundTransparency = 1; nameCopyBtn.Text = entry.name
			nameCopyBtn.TextColor3 = Color3.new(1, 1, 1); nameCopyBtn.Font = Enum.Font.GothamBold; nameCopyBtn.TextSize = 12
			nameCopyBtn.TextXAlignment = Enum.TextXAlignment.Left; nameCopyBtn.TextTruncate = Enum.TextTruncate.AtEnd; nameCopyBtn.ZIndex = 60
			nameCopyBtn.MouseButton1Click:Connect(function()
				copyToClipboardSafe(entry.code)
				homeStatus.Text = "✓ " .. entry.name
				homeStatus.TextColor3 = Color3.fromRGB(110, 255, 170)
			end)

			local runB = Instance.new("TextButton", card)
			runB.Size = UDim2.new(0, 68, 0, 28); runB.Position = UDim2.new(1, -112, 0.5, -14)
			runB.BackgroundColor3 = Color3.fromRGB(0, 165, 115); runB.Text = "▶"
			runB.TextColor3 = Color3.new(1, 1, 1); runB.Font = Enum.Font.GothamBold; runB.TextSize = 12; runB.ZIndex = 60
			Instance.new("UICorner", runB).CornerRadius = UDim.new(0, 6)
			runB.MouseButton1Click:Connect(function()
				executeLuaCode(entry.code, function(msg, isErr)
					homeStatus.Text = msg
					homeStatus.TextColor3 = isErr and Color3.fromRGB(255, 110, 110) or Color3.fromRGB(110, 255, 170)
				end)
			end)

			local delB = Instance.new("TextButton", card)
			delB.Size = UDim2.new(0, 32, 0, 28); delB.Position = UDim2.new(1, -38, 0.5, -14)
			delB.BackgroundColor3 = Color3.fromRGB(185, 55, 70); delB.Text = "✕"
			delB.TextColor3 = Color3.new(1, 1, 1); delB.Font = Enum.Font.GothamBold; delB.TextSize = 12; delB.ZIndex = 60
			Instance.new("UICorner", delB).CornerRadius = UDim.new(0, 6)
			delB.MouseButton1Click:Connect(function()
				local pos = table.find(savedScripts, entry) or idx
				table.remove(savedScripts, pos)
				saveHomeToDisk(savedScripts)
				rebuildSavedList()
			end)
		end
		savedScroll.CanvasSize = UDim2.new(0, 0, 0, #savedScripts * 48 + 6)
	end

	saveAddBtn.MouseButton1Click:Connect(function()
		if not addSavedScriptEntry(saveNameInp.Text, saveCodeInp.Text) then
			homeStatus.Text = "!"
			homeStatus.TextColor3 = Color3.fromRGB(255, 120, 120)
			return
		end
		saveNameInp.Text = ""
		saveCodeInp.Text = ""
		homeStatus.Text = "✓"
		homeStatus.TextColor3 = Color3.fromRGB(110, 255, 170)
	end)
	rebuildSavedList()
end)

-- ==================== ВКЛАДКА 3: КОД (ДО 100 000 СИМВОЛОВ) ====================
safeRun(function()
	local MAX_CODE_CHARS = 100000
	local isClampingText = false

	local codeTitle = Instance.new("TextLabel", pageCode)
	codeTitle.Size = UDim2.new(1, 0, 0, 24)
	codeTitle.BackgroundTransparency = 1
	codeTitle.Text = tr("codeTitle")
	codeTitle.TextColor3 = Color3.fromRGB(0, 200, 255)
	codeTitle.Font = Enum.Font.GothamBold
	codeTitle.TextSize = 14
	codeTitle.TextXAlignment = Enum.TextXAlignment.Left
	codeTitle.ZIndex = 58

	local codeStatus = Instance.new("TextLabel", pageCode)
	codeStatus.Size = UDim2.new(1, 0, 0, 18)
	codeStatus.Position = UDim2.new(0, 0, 1, -68)
	codeStatus.BackgroundTransparency = 1
	codeStatus.Text = "0 / " .. tostring(MAX_CODE_CHARS)
	codeStatus.TextColor3 = Color3.fromRGB(150, 205, 255)
	codeStatus.Font = Enum.Font.Gotham
	codeStatus.TextSize = 11
	codeStatus.TextXAlignment = Enum.TextXAlignment.Left
	codeStatus.TextTruncate = Enum.TextTruncate.AtEnd
	codeStatus.ZIndex = 58

	local codeScroll = Instance.new("ScrollingFrame", pageCode)
	codeScroll.Name = "CodeEditorScroll"
	codeScroll.Size = UDim2.new(1, 0, 1, -130)
	codeScroll.Position = UDim2.new(0, 0, 0, 58)
	codeScroll.BackgroundColor3 = Color3.fromRGB(25, 27, 40)
	codeScroll.BorderSizePixel = 0
	codeScroll.ScrollBarThickness = 5
	codeScroll.CanvasSize = UDim2.new(0, 0, 0, 240)
	codeScroll.ZIndex = 58
	Instance.new("UICorner", codeScroll).CornerRadius = UDim.new(0, 8)

	local codeBox = Instance.new("TextBox", codeScroll)
	codeBox.Name = "LargeCodeBox"
	codeBox.Size = UDim2.new(1, -10, 0, 230)
	codeBox.Position = UDim2.new(0, 5, 0, 5)
	codeBox.BackgroundTransparency = 1
	codeBox.BorderSizePixel = 0
	codeBox.MultiLine = true
	codeBox.ClearTextOnFocus = false
	codeBox.TextXAlignment = Enum.TextXAlignment.Left
	codeBox.TextYAlignment = Enum.TextYAlignment.Top
	codeBox.PlaceholderText = "Lua / loadstring (<= 100000)"
	codeBox.PlaceholderColor3 = Color3.fromRGB(130, 140, 175)
	codeBox.Text = ""
	codeBox.TextColor3 = Color3.new(1, 1, 1)
	codeBox.Font = Enum.Font.Code
	codeBox.TextSize = 12
	codeBox.TextWrapped = true
	codeBox.ZIndex = 59

	local function refreshCodeMetrics(wasTrimmed)
		local txt = codeBox.Text or ""
		local charCount = #txt
		local _, lineCount = txt:gsub("\n", "\n")
		lineCount = charCount > 0 and (lineCount + 1) or 0

		local neededHeight = math.max(codeScroll.AbsoluteSize.Y - 10, lineCount * 16 + 24)
		codeBox.Size = UDim2.new(1, -10, 0, neededHeight)
		codeScroll.CanvasSize = UDim2.new(0, 0, 0, neededHeight + 10)

		if wasTrimmed then
			codeStatus.Text = string.format("%d / %d (MAX)", MAX_CODE_CHARS, MAX_CODE_CHARS)
			codeStatus.TextColor3 = Color3.fromRGB(255, 200, 110)
		else
			codeStatus.Text = string.format("%d / %d • L:%d", charCount, MAX_CODE_CHARS, lineCount)
			codeStatus.TextColor3 = Color3.fromRGB(150, 205, 255)
		end
	end

	codeBox:GetPropertyChangedSignal("Text"):Connect(function()
		if isClampingText then return end
		local txt = codeBox.Text or ""
		local trimmed = false
		if #txt > MAX_CODE_CHARS then
			isClampingText = true
			codeBox.Text = txt:sub(1, MAX_CODE_CHARS)
			isClampingText = false
			trimmed = true
		end
		refreshCodeMetrics(trimmed)
	end)

	codeScroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		refreshCodeMetrics(false)
	end)

	local quickScripts = {
		{
			label = "Infinity",
			color = Color3.fromRGB(45, 90, 145),
			code = 'loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()'
		},
		{
			label = "Eulen",
			color = Color3.fromRGB(110, 65, 185),
			code = nil
		},
		{
			label = "Nameless Admin",
			color = Color3.fromRGB(0, 145, 125),
			code = 'loadstring(game:HttpGet("https://raw.githubusercontent.com/FilteringEnabled/NamelessAdmin/main/Source"))()'
		},
	}

	local quickRow = Instance.new("Frame", pageCode)
	quickRow.Size = UDim2.new(1, 0, 0, 28)
	quickRow.Position = UDim2.new(0, 0, 0, 26)
	quickRow.BackgroundTransparency = 1
	quickRow.ZIndex = 58

	for i, item in ipairs(quickScripts) do
		local qBtn = Instance.new("TextButton", quickRow)
		local wScale = (i == 3) and 0.38 or 0.29
		local xScale = (i == 1) and 0 or ((i == 2) and 0.305 or 0.61)
		qBtn.Size = UDim2.new(wScale, 0, 1, 0)
		qBtn.Position = UDim2.new(xScale, 0, 0, 0)
		qBtn.BackgroundColor3 = item.color
		qBtn.Text = item.label
		qBtn.TextColor3 = Color3.new(1, 1, 1)
		qBtn.Font = Enum.Font.GothamBold
		qBtn.TextSize = 11
		qBtn.TextTruncate = Enum.TextTruncate.AtEnd
		qBtn.ZIndex = 59
		Instance.new("UICorner", qBtn).CornerRadius = UDim.new(0, 6)
		qBtn.MouseButton1Click:Connect(function()
			if not item.code then
				codeBox.Text = 'loadstring(game:HttpGet("URL"))()'
				return
			end
			executeLuaCode(item.code, function(msg, isErr)
				codeStatus.Text = item.label .. ": " .. msg
				codeStatus.TextColor3 = isErr and Color3.fromRGB(255, 110, 110) or Color3.fromRGB(110, 255, 170)
			end)
		end)
	end

	local execCodeBtn = Instance.new("TextButton", pageCode)
	execCodeBtn.Size = UDim2.new(0.48, -4, 0, 36)
	execCodeBtn.Position = UDim2.new(0, 0, 1, -42)
	execCodeBtn.BackgroundColor3 = Color3.fromRGB(0, 165, 115)
	execCodeBtn.Text = tr("codeExec")
	execCodeBtn.TextColor3 = Color3.new(1, 1, 1)
	execCodeBtn.Font = Enum.Font.GothamBold
	execCodeBtn.TextSize = 13
	execCodeBtn.ZIndex = 58
	Instance.new("UICorner", execCodeBtn).CornerRadius = UDim.new(0, 8)
	execCodeBtn.MouseButton1Click:Connect(function()
		local rawText = codeBox.Text or ""
		if rawText:gsub("%s+", "") == "" then
			codeStatus.Text = "0 / " .. tostring(MAX_CODE_CHARS)
			return
		end
		task.defer(function()
			executeLuaCode(rawText, function(msg, isErr)
				codeStatus.Text = msg
				codeStatus.TextColor3 = isErr and Color3.fromRGB(255, 110, 110) or Color3.fromRGB(110, 255, 170)
			end)
		end)
	end)

	local clearCodeBtn = Instance.new("TextButton", pageCode)
	clearCodeBtn.Size = UDim2.new(0.48, -4, 0, 36)
	clearCodeBtn.Position = UDim2.new(0.52, 4, 1, -42)
	clearCodeBtn.BackgroundColor3 = Color3.fromRGB(65, 68, 92)
	clearCodeBtn.Text = tr("codeClear")
	clearCodeBtn.TextColor3 = Color3.new(1, 1, 1)
	clearCodeBtn.Font = Enum.Font.GothamBold
	clearCodeBtn.TextSize = 13
	clearCodeBtn.ZIndex = 58
	Instance.new("UICorner", clearCodeBtn).CornerRadius = UDim.new(0, 8)
	clearCodeBtn.MouseButton1Click:Connect(function()
		codeBox.Text = ""
		refreshCodeMetrics(false)
	end)

	table.insert(langRefreshCallbacks, function()
		codeTitle.Text = tr("codeTitle")
		execCodeBtn.Text = tr("codeExec")
		clearCodeBtn.Text = tr("codeClear")
	end)
end)

-- ==================== ВКЛАДКА 4: ПОИСК ====================
safeRun(function()
	local SEARCH_MAX_RESULTS = 50
	local currentPage = 1
	local lastQuery = ""

	local searchHeader = Instance.new("TextLabel", pageSearch)
	searchHeader.Size = UDim2.new(1, -132, 0, 26); searchHeader.BackgroundTransparency = 1
	searchHeader.Text = tr("searchTitle"); searchHeader.TextColor3 = Color3.fromRGB(185, 145, 255)
	searchHeader.Font = Enum.Font.GothamBold; searchHeader.TextSize = 13; searchHeader.TextXAlignment = Enum.TextXAlignment.Left; searchHeader.TextTruncate = Enum.TextTruncate.AtEnd; searchHeader.ZIndex = 58

	local prevPageBtn = Instance.new("TextButton", pageSearch)
	prevPageBtn.Size = UDim2.new(0, 36, 0, 24); prevPageBtn.Position = UDim2.new(1, -126, 0, 1)
	prevPageBtn.BackgroundColor3 = Color3.fromRGB(48, 52, 76); prevPageBtn.Text = "◀"
	prevPageBtn.TextColor3 = Color3.new(1, 1, 1); prevPageBtn.Font = Enum.Font.GothamBold; prevPageBtn.TextSize = 11; prevPageBtn.ZIndex = 59
	Instance.new("UICorner", prevPageBtn).CornerRadius = UDim.new(0, 6)

	local pageLbl = Instance.new("TextLabel", pageSearch)
	pageLbl.Size = UDim2.new(0, 50, 0, 24); pageLbl.Position = UDim2.new(1, -88, 0, 1)
	pageLbl.BackgroundTransparency = 1; pageLbl.Text = "P.1"
	pageLbl.TextColor3 = Color3.fromRGB(140, 210, 255); pageLbl.Font = Enum.Font.GothamBold; pageLbl.TextSize = 11; pageLbl.ZIndex = 59

	local nextPageBtn = Instance.new("TextButton", pageSearch)
	nextPageBtn.Size = UDim2.new(0, 36, 0, 24); nextPageBtn.Position = UDim2.new(1, -36, 0, 1)
	nextPageBtn.BackgroundColor3 = Color3.fromRGB(48, 52, 76); nextPageBtn.Text = "▶"
	nextPageBtn.TextColor3 = Color3.new(1, 1, 1); nextPageBtn.Font = Enum.Font.GothamBold; nextPageBtn.TextSize = 11; nextPageBtn.ZIndex = 59
	Instance.new("UICorner", nextPageBtn).CornerRadius = UDim.new(0, 6)

	local searchInput = Instance.new("TextBox", pageSearch)
	searchInput.Size = UDim2.new(1, -102, 0, 30); searchInput.Position = UDim2.new(0, 0, 0, 30)
	searchInput.BackgroundColor3 = Color3.fromRGB(38, 42, 62); searchInput.PlaceholderText = tr("searchPh")
	searchInput.PlaceholderColor3 = Color3.fromRGB(145, 152, 188); searchInput.Text = ""
	searchInput.TextColor3 = Color3.new(1, 1, 1); searchInput.Font = Enum.Font.Gotham; searchInput.TextSize = 12; searchInput.ClearTextOnFocus = false; searchInput.ZIndex = 58
	Instance.new("UICorner", searchInput).CornerRadius = UDim.new(0, 7)

	local searchGoBtn = Instance.new("TextButton", pageSearch)
	searchGoBtn.Size = UDim2.new(0, 96, 0, 30); searchGoBtn.Position = UDim2.new(1, -96, 0, 30)
	searchGoBtn.BackgroundColor3 = Color3.fromRGB(105, 65, 235); searchGoBtn.Text = tr("searchBtn")
	searchGoBtn.TextColor3 = Color3.new(1, 1, 1); searchGoBtn.Font = Enum.Font.GothamBold; searchGoBtn.TextSize = 12; searchGoBtn.ZIndex = 58
	Instance.new("UICorner", searchGoBtn).CornerRadius = UDim.new(0, 7)

	local searchStatus = Instance.new("TextLabel", pageSearch)
	searchStatus.Size = UDim2.new(1, 0, 0, 20); searchStatus.Position = UDim2.new(0, 0, 0, 64)
	searchStatus.BackgroundTransparency = 1; searchStatus.Text = "scriptblox.com"
	searchStatus.TextColor3 = Color3.fromRGB(140, 210, 255); searchStatus.Font = Enum.Font.Gotham; searchStatus.TextSize = 11
	searchStatus.TextXAlignment = Enum.TextXAlignment.Left; searchStatus.ZIndex = 58

	table.insert(langRefreshCallbacks, function()
		searchHeader.Text = tr("searchTitle")
		searchInput.PlaceholderText = tr("searchPh")
		searchGoBtn.Text = tr("searchBtn")
	end)

	local foundScroll = Instance.new("ScrollingFrame", pageSearch)
	foundScroll.Size = UDim2.new(1, 0, 1, -90); foundScroll.Position = UDim2.new(0, 0, 0, 88)
	foundScroll.BackgroundColor3 = Color3.fromRGB(21, 23, 35); foundScroll.BorderSizePixel = 0; foundScroll.ScrollBarThickness = 4
	foundScroll.CanvasSize = UDim2.new(0, 0, 0, 0); foundScroll.ZIndex = 58
	Instance.new("UICorner", foundScroll).CornerRadius = UDim.new(0, 8)
	Instance.new("UIListLayout", foundScroll).SortOrder = Enum.SortOrder.LayoutOrder

	local function httpGetSafe(url)
		local ok, res = pcall(function() return game:HttpGet(url) end)
		if ok and type(res) == "string" and #res > 0 then return true, res end
		local reqFn = (syn and syn.request) or (http and http.request) or request or http_request
		if type(reqFn) == "function" then
			local rOk, rData = pcall(function() return reqFn({ Url = url, Method = "GET" }) end)
			if rOk and type(rData) == "table" and type(rData.Body) == "string" and #rData.Body > 0 then return true, rData.Body end
		end
		return false, "HTTP error"
	end

	local function renderFound(items, pageNum)
		for _, child in ipairs(foundScroll:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
		local count = 0
		for _, item in ipairs(items) do
			if type(item) == "table" and type(item.script) == "string" and #item.script > 0 then
				count = count + 1
				local card = Instance.new("Frame", foundScroll)
				card.Size = UDim2.new(1, -8, 0, 52); card.LayoutOrder = count
				card.BackgroundColor3 = Color3.fromRGB(30, 33, 52); card.BorderSizePixel = 0; card.ZIndex = 59
				Instance.new("UICorner", card).CornerRadius = UDim.new(0, 7)

				local titleTxt = tostring(item.title or "Script")
				local gameTxt = (type(item.game) == "table" and tostring(item.game.name or "Roblox")) or "Roblox"

				local nameLbl = Instance.new("TextLabel", card)
				nameLbl.Size = UDim2.new(1, -138, 0, 20); nameLbl.Position = UDim2.new(0, 8, 0, 4)
				nameLbl.BackgroundTransparency = 1; nameLbl.Text = titleTxt; nameLbl.TextColor3 = Color3.new(1, 1, 1)
				nameLbl.Font = Enum.Font.GothamBold; nameLbl.TextSize = 12; nameLbl.TextXAlignment = Enum.TextXAlignment.Left; nameLbl.TextTruncate = Enum.TextTruncate.AtEnd; nameLbl.ZIndex = 60

				local subLbl = Instance.new("TextLabel", card)
				subLbl.Size = UDim2.new(1, -138, 0, 18); subLbl.Position = UDim2.new(0, 8, 0, 26)
				subLbl.BackgroundTransparency = 1; subLbl.Text = gameTxt; subLbl.TextColor3 = Color3.fromRGB(150, 160, 200)
				subLbl.Font = Enum.Font.Gotham; subLbl.TextSize = 11; subLbl.TextXAlignment = Enum.TextXAlignment.Left; subLbl.TextTruncate = Enum.TextTruncate.AtEnd; subLbl.ZIndex = 60

				local saveBtn = Instance.new("TextButton", card)
				saveBtn.Size = UDim2.new(0, 52, 0, 32); saveBtn.Position = UDim2.new(1, -136, 0.5, -16)
				saveBtn.BackgroundColor3 = Color3.fromRGB(52, 58, 86); saveBtn.Text = "+"; saveBtn.TextColor3 = Color3.new(1, 1, 1)
				saveBtn.Font = Enum.Font.GothamBold; saveBtn.TextSize = 13; saveBtn.ZIndex = 60
				Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 6)

				local runBtn = Instance.new("TextButton", card)
				runBtn.Size = UDim2.new(0, 76, 0, 32); runBtn.Position = UDim2.new(1, -80, 0.5, -16)
				runBtn.BackgroundColor3 = Color3.fromRGB(0, 165, 115); runBtn.Text = "▶"; runBtn.TextColor3 = Color3.new(1, 1, 1)
				runBtn.Font = Enum.Font.GothamBold; runBtn.TextSize = 13; runBtn.ZIndex = 60
				Instance.new("UICorner", runBtn).CornerRadius = UDim.new(0, 6)

				saveBtn.MouseButton1Click:Connect(function()
					if addSavedScriptEntry(titleTxt, item.script) then
						saveBtn.Text = "✓"
						saveBtn.BackgroundColor3 = Color3.fromRGB(0, 155, 110)
					end
				end)

				runBtn.MouseButton1Click:Connect(function()
					executeLuaCode(item.script, function(msg, isErr)
						searchStatus.Text = isErr and msg or ("✓ " .. titleTxt:sub(1, 32))
						if not isErr then runBtn.Text = "✓"; runBtn.BackgroundColor3 = Color3.fromRGB(35, 125, 200) end
					end)
				end)
			end
		end
		foundScroll.CanvasSize = UDim2.new(0, 0, 0, count * 56 + 6)
		foundScroll.CanvasPosition = Vector2.zero
		pageLbl.Text = "P." .. tostring(pageNum)
		searchStatus.Text = "P." .. tostring(pageNum) .. " • " .. tostring(count)
	end

	local function doSearch(queryText, pageNum)
		local trimmed = tostring(queryText or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if trimmed == "" then return end
		local targetPage = math.max(1, tonumber(pageNum) or 1)
		lastQuery = trimmed
		currentPage = targetPage

		searchStatus.Text = "..."
		local url = "https://scriptblox.com/api/script/search?q=" .. HttpService:UrlEncode(trimmed) .. "&max=" .. tostring(SEARCH_MAX_RESULTS) .. "&page=" .. tostring(targetPage)
		local ok, body = httpGetSafe(url)
		if not ok then searchStatus.Text = tostring(body):sub(1, 48); return end
		local dOk, decoded = pcall(function() return HttpService:JSONDecode(body) end)
		if not dOk or type(decoded) ~= "table" or type(decoded.result) ~= "table" or type(decoded.result.scripts) ~= "table" then
			searchStatus.Text = "JSON error"; return
		end
		renderFound(decoded.result.scripts, targetPage)
	end

	searchGoBtn.MouseButton1Click:Connect(function() doSearch(searchInput.Text, 1) end)
	searchInput.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			doSearch(searchInput.Text, 1)
		end
	end)
	prevPageBtn.MouseButton1Click:Connect(function()
		if currentPage > 1 then
			doSearch(lastQuery ~= "" and lastQuery or searchInput.Text, currentPage - 1)
		end
	end)
	nextPageBtn.MouseButton1Click:Connect(function()
		doSearch(lastQuery ~= "" and lastQuery or searchInput.Text, currentPage + 1)
	end)
end)

-- ==================== ВКЛАДКА 5: СЕРВЕРЫ / НАСТРОЙКИ (10 ЯЗЫКОВ + VC SERVERS) ====================
safeRun(function()
	local setScroll = Instance.new("ScrollingFrame", pageSettings)
	setScroll.Size = UDim2.new(1, 0, 1, 0); setScroll.BackgroundTransparency = 1; setScroll.BorderSizePixel = 0; setScroll.ScrollBarThickness = 5
	setScroll.CanvasSize = UDim2.new(0, 0, 0, 860); setScroll.ZIndex = 57
	local setLayout = Instance.new("UIListLayout", setScroll)
	setLayout.SortOrder = Enum.SortOrder.LayoutOrder
	setLayout.Padding = UDim.new(0, 8)

	local function syncSettingsCanvas()
		local totalH = 16
		for _, child in ipairs(setScroll:GetChildren()) do
			if child:IsA("GuiObject") and child.Visible then
				totalH = totalH + child.Size.Y.Offset + 8
			end
		end
		setScroll.CanvasSize = UDim2.new(0, 0, 0, math.max(totalH, setScroll.AbsoluteSize.Y))
	end

	local function countVoicePlayersInServer()
		local vcCount = 0
		for _, plr in ipairs(Players:GetPlayers()) do
			local hasVc = false
			pcall(function()
				if VoiceChatService and VoiceChatService:IsVoiceEnabledForUserIdAsync(plr.UserId) then
					hasVc = true
				end
			end)
			if not hasVc then
				pcall(function()
					if plr:GetAttribute("VoiceChatEnabled") == true or plr:FindFirstChild("AudioDeviceInput") then
						hasVc = true
					end
				end)
			end
			if hasVc then
				vcCount = vcCount + 1
			end
		end
		return vcCount
	end

	local srvStatus = Instance.new("TextLabel", setScroll)
	srvStatus.Size = UDim2.new(1, -6, 0, 20); srvStatus.LayoutOrder = 1; srvStatus.BackgroundTransparency = 1
	srvStatus.Text = tr("srvReady") .. tostring(game.PlaceId); srvStatus.TextColor3 = Color3.fromRGB(140, 210, 255)
	srvStatus.Font = Enum.Font.Gotham; srvStatus.TextSize = 11; srvStatus.TextXAlignment = Enum.TextXAlignment.Left; srvStatus.TextTruncate = Enum.TextTruncate.AtEnd; srvStatus.ZIndex = 58

	local function normalizeJobCode(raw)
		local s = tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
		s = s:gsub("^['\"]+", ""):gsub("['\"]+$", "")
		return s
	end

	local function teleportToJobSafe(targetJobId, allowPlaceFallback)
		local placeId = tonumber(game.PlaceId)
		if not placeId or placeId <= 0 then
			srvStatus.Text = "ERR: invalid PlaceId"
			srvStatus.TextColor3 = Color3.fromRGB(255, 110, 110)
			return false
		end

		local cleanJob = normalizeJobCode(targetJobId)
		if cleanJob ~= "" then
			srvStatus.Text = "TP -> " .. cleanJob:sub(1, 18) .. "..."
			srvStatus.TextColor3 = Color3.fromRGB(140, 210, 255)
			local ok, err = pcall(function()
				TeleportService:TeleportToPlaceInstance(placeId, cleanJob, player)
			end)
			if ok then
				return true
			end
			srvStatus.Text = "TP err: " .. tostring(err):sub(1, 36)
			srvStatus.TextColor3 = Color3.fromRGB(255, 110, 110)
			return false
		end

		if allowPlaceFallback then
			srvStatus.Text = "Rejoin -> Place " .. tostring(placeId)
			srvStatus.TextColor3 = Color3.fromRGB(140, 210, 255)
			local ok, err = pcall(function()
				TeleportService:Teleport(placeId, player)
			end)
			if not ok then
				srvStatus.Text = "Rejoin err: " .. tostring(err):sub(1, 36)
				srvStatus.TextColor3 = Color3.fromRGB(255, 110, 110)
				return false
			end
			return true
		end

		srvStatus.Text = "ERR: empty JobId"
		srvStatus.TextColor3 = Color3.fromRGB(255, 110, 110)
		return false
	end

	-- === БЛОК ВЫБОРА ЯЗЫКА (10 ЯЗЫКОВ): [Родной (На текущем языке)] ===
	local langCard = Instance.new("Frame", setScroll)
	langCard.Name = "LanguageCard"
	langCard.Size = UDim2.new(1, -6, 0, 36 + (#LANGUAGES * 33))
	langCard.LayoutOrder = 2
	langCard.BackgroundColor3 = Color3.fromRGB(30, 33, 50)
	langCard.BorderSizePixel = 0
	langCard.ZIndex = 58
	Instance.new("UICorner", langCard).CornerRadius = UDim.new(0, 8)
	local langStroke = Instance.new("UIStroke", langCard)
	langStroke.Color = Color3.fromRGB(0, 200, 255)
	langStroke.Thickness = 1

	local langTitleLbl = Instance.new("TextLabel", langCard)
	langTitleLbl.Size = UDim2.new(1, -12, 0, 24)
	langTitleLbl.Position = UDim2.new(0, 8, 0, 4)
	langTitleLbl.BackgroundTransparency = 1
	langTitleLbl.Text = tr("langSection")
	langTitleLbl.TextColor3 = Color3.fromRGB(0, 200, 255)
	langTitleLbl.Font = Enum.Font.GothamBold
	langTitleLbl.TextSize = 12
	langTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
	langTitleLbl.ZIndex = 59

	local langButtons = {}
	local function refreshLanguageUI()
		langTitleLbl.Text = tr("langSection")
		srvStatus.Text = tr("srvReady") .. tostring(game.PlaceId)
		for _, entry in ipairs(langButtons) do
			local isSelected = (entry.code == currentLang)
			entry.btn.Text = formatLanguageOption(entry.data, currentLang)
			entry.btn.BackgroundColor3 = isSelected and Color3.fromRGB(0, 155, 110) or Color3.fromRGB(45, 50, 72)
			entry.btn.TextColor3 = isSelected and Color3.new(1, 1, 1) or Color3.fromRGB(210, 218, 245)
		end
	end

	for idx, langData in ipairs(LANGUAGES) do
		local lBtn = Instance.new("TextButton", langCard)
		lBtn.Size = UDim2.new(1, -16, 0, 28)
		lBtn.Position = UDim2.new(0, 8, 0, 28 + (idx - 1) * 33)
		lBtn.Font = Enum.Font.GothamBold
		lBtn.TextSize = 12
		lBtn.ZIndex = 59
		Instance.new("UICorner", lBtn).CornerRadius = UDim.new(0, 6)

		table.insert(langButtons, { code = langData.code, data = langData, btn = lBtn })

		lBtn.MouseButton1Click:Connect(function()
			setLanguage(langData.code)
			srvStatus.Text = tr("langChanged") .. formatLanguageOption(langData, currentLang)
			srvStatus.TextColor3 = Color3.fromRGB(110, 255, 170)
		end)
	end

	table.insert(langRefreshCallbacks, refreshLanguageUI)
	refreshLanguageUI()

	local curSrvCard = Instance.new("Frame", setScroll)
	curSrvCard.Size = UDim2.new(1, -6, 0, 68); curSrvCard.LayoutOrder = 3; curSrvCard.BackgroundColor3 = Color3.fromRGB(30, 33, 50); curSrvCard.BorderSizePixel = 0; curSrvCard.ZIndex = 58
	Instance.new("UICorner", curSrvCard).CornerRadius = UDim.new(0, 8)

	local curJobText = (tostring(game.JobId) ~= "" and tostring(game.JobId)) or "Local / Studio"
	local curSrvLbl = Instance.new("TextLabel", curSrvCard)
	curSrvLbl.Size = UDim2.new(1, -12, 0, 22); curSrvLbl.Position = UDim2.new(0, 6, 0, 4); curSrvLbl.BackgroundTransparency = 1
	curSrvLbl.Text = "🌐 JobId: " .. curJobText; curSrvLbl.TextColor3 = Color3.new(1, 1, 1)
	curSrvLbl.Font = Enum.Font.GothamBold; curSrvLbl.TextSize = 11; curSrvLbl.TextXAlignment = Enum.TextXAlignment.Left; curSrvLbl.TextTruncate = Enum.TextTruncate.AtEnd; curSrvLbl.ZIndex = 59

	local copyJobBtn = Instance.new("TextButton", curSrvCard)
	copyJobBtn.Size = UDim2.new(0.48, -4, 0, 28); copyJobBtn.Position = UDim2.new(0, 6, 0, 32)
	copyJobBtn.BackgroundColor3 = Color3.fromRGB(45, 50, 72); copyJobBtn.Text = "📋 JobId"; copyJobBtn.TextColor3 = Color3.new(1, 1, 1)
	copyJobBtn.Font = Enum.Font.GothamBold; copyJobBtn.TextSize = 11; copyJobBtn.ZIndex = 59
	Instance.new("UICorner", copyJobBtn).CornerRadius = UDim.new(0, 6)

	local rejoinBtn = Instance.new("TextButton", curSrvCard)
	rejoinBtn.Size = UDim2.new(0.48, -4, 0, 28); rejoinBtn.Position = UDim2.new(0.52, -2, 0, 32)
	rejoinBtn.BackgroundColor3 = Color3.fromRGB(52, 55, 74); rejoinBtn.Text = "🔄 Rejoin"; rejoinBtn.TextColor3 = Color3.new(1, 1, 1)
	rejoinBtn.Font = Enum.Font.GothamBold; rejoinBtn.TextSize = 11; rejoinBtn.ZIndex = 59
	Instance.new("UICorner", rejoinBtn).CornerRadius = UDim.new(0, 6)

	copyJobBtn.MouseButton1Click:Connect(function()
		local jid = normalizeJobCode(game.JobId)
		if jid == "" then
			srvStatus.Text = "ERR: empty JobId"
			srvStatus.TextColor3 = Color3.fromRGB(255, 110, 110)
			return
		end
		if copyToClipboardSafe(jid) then
			srvStatus.Text = "✓ JobId"
			srvStatus.TextColor3 = Color3.fromRGB(110, 255, 170)
		else
			srvStatus.Text = "Clipboard err"
			srvStatus.TextColor3 = Color3.fromRGB(255, 110, 110)
		end
	end)

	rejoinBtn.MouseButton1Click:Connect(function()
		local curJid = normalizeJobCode(game.JobId)
		teleportToJobSafe(curJid, true)
	end)

	local hopCard = Instance.new("Frame", setScroll)
	hopCard.Size = UDim2.new(1, -6, 0, 44); hopCard.LayoutOrder = 4; hopCard.BackgroundColor3 = Color3.fromRGB(30, 33, 50); hopCard.BorderSizePixel = 0; hopCard.ZIndex = 58
	Instance.new("UICorner", hopCard).CornerRadius = UDim.new(0, 8)

	local selectedRegion = "Auto"
	local regions = { "Auto", "EU", "US", "ASIA" }
	local regIndex = 1

	local regCycleBtn = Instance.new("TextButton", hopCard)
	regCycleBtn.Size = UDim2.new(0.42, -4, 0, 28); regCycleBtn.Position = UDim2.new(0, 6, 0, 8)
	regCycleBtn.BackgroundColor3 = Color3.fromRGB(48, 52, 76); regCycleBtn.Text = tr("regionPrefix") .. selectedRegion; regCycleBtn.TextColor3 = Color3.fromRGB(0, 200, 255)
	regCycleBtn.Font = Enum.Font.GothamBold; regCycleBtn.TextSize = 11; regCycleBtn.ZIndex = 59
	Instance.new("UICorner", regCycleBtn).CornerRadius = UDim.new(0, 6)
	regCycleBtn.MouseButton1Click:Connect(function()
		regIndex = (regIndex % #regions) + 1; selectedRegion = regions[regIndex]
		regCycleBtn.Text = tr("regionPrefix") .. selectedRegion
	end)

	local serverHopBtn = Instance.new("TextButton", hopCard)
	serverHopBtn.Size = UDim2.new(0.56, -4, 0, 28); serverHopBtn.Position = UDim2.new(0.43, 0, 0, 8)
	serverHopBtn.BackgroundColor3 = Color3.fromRGB(0, 155, 110); serverHopBtn.Text = tr("srvHop"); serverHopBtn.TextColor3 = Color3.new(1, 1, 1)
	serverHopBtn.Font = Enum.Font.GothamBold; serverHopBtn.TextSize = 12; serverHopBtn.ZIndex = 59
	Instance.new("UICorner", serverHopBtn).CornerRadius = UDim.new(0, 6)

	table.insert(langRefreshCallbacks, function()
		regCycleBtn.Text = tr("regionPrefix") .. selectedRegion
		serverHopBtn.Text = tr("srvHop")
	end)

	local function pickServerFromList(servers)
		local candidates = {}
		for _, s in ipairs(servers) do
			if type(s) == "table" and type(s.id) == "string" and s.id ~= "" and s.id ~= game.JobId then
				local playing = tonumber(s.playing) or 0
				local maxPlayers = tonumber(s.maxPlayers) or 0
				if maxPlayers == 0 or playing < maxPlayers then table.insert(candidates, s) end
			end
		end
		if #candidates == 0 then return nil end
		if selectedRegion ~= "Auto" then
			local regionMatches = {}
			local target = string.lower(selectedRegion)
			for _, s in ipairs(candidates) do
				local regStr = tostring(s.region or s.location or s.country or ""):lower()
				if regStr:find(target, 1, true) then table.insert(regionMatches, s) end
			end
			if #regionMatches > 0 then return regionMatches[math.random(1, #regionMatches)].id end
		end
		return candidates[math.random(1, #candidates)].id
	end

	serverHopBtn.MouseButton1Click:Connect(function()
		srvStatus.Text = "Hop (" .. selectedRegion .. ")..."
		srvStatus.TextColor3 = Color3.fromRGB(140, 210, 255)
		local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
		local ok, body = pcall(function() return game:HttpGet(url) end)
		if ok and type(body) == "string" and #body > 0 then
			local dOk, decoded = pcall(function() return HttpService:JSONDecode(body) end)
			if dOk and type(decoded) == "table" and type(decoded.data) == "table" then
				local targetJobId = pickServerFromList(decoded.data)
				if targetJobId then
					teleportToJobSafe(targetJobId, true)
					return
				end
			end
		end
		teleportToJobSafe("", true)
	end)

	local codeJoinCard = Instance.new("Frame", setScroll)
	codeJoinCard.Size = UDim2.new(1, -6, 0, 72); codeJoinCard.LayoutOrder = 5; codeJoinCard.BackgroundColor3 = Color3.fromRGB(28, 32, 48); codeJoinCard.BorderSizePixel = 0; codeJoinCard.ZIndex = 58
	Instance.new("UICorner", codeJoinCard).CornerRadius = UDim.new(0, 8)
	local joinStroke = Instance.new("UIStroke", codeJoinCard); joinStroke.Color = Color3.fromRGB(0, 200, 255); joinStroke.Thickness = 1

	local serverCodeInp = Instance.new("TextBox", codeJoinCard)
	serverCodeInp.Size = UDim2.new(1, -12, 0, 28); serverCodeInp.Position = UDim2.new(0, 6, 0, 6)
	serverCodeInp.BackgroundColor3 = Color3.fromRGB(42, 46, 68); serverCodeInp.BorderSizePixel = 0
	serverCodeInp.PlaceholderText = "JobId..."; serverCodeInp.PlaceholderColor3 = Color3.fromRGB(145, 155, 195)
	serverCodeInp.Text = ""; serverCodeInp.TextColor3 = Color3.new(1, 1, 1); serverCodeInp.Font = Enum.Font.Code; serverCodeInp.TextSize = 12; serverCodeInp.ClearTextOnFocus = false; serverCodeInp.ZIndex = 59
	Instance.new("UICorner", serverCodeInp).CornerRadius = UDim.new(0, 6)

	local joinByCodeBtn = Instance.new("TextButton", codeJoinCard)
	joinByCodeBtn.Size = UDim2.new(1, -12, 0, 28); joinByCodeBtn.Position = UDim2.new(0, 6, 0, 38)
	joinByCodeBtn.BackgroundColor3 = Color3.fromRGB(0, 145, 215); joinByCodeBtn.Text = "🚀 JobId"; joinByCodeBtn.TextColor3 = Color3.new(1, 1, 1)
	joinByCodeBtn.Font = Enum.Font.GothamBold; joinByCodeBtn.TextSize = 12; joinByCodeBtn.ZIndex = 59
	Instance.new("UICorner", joinByCodeBtn).CornerRadius = UDim.new(0, 7)

	local function triggerJoinByCode()
		local rawCode = normalizeJobCode(serverCodeInp.Text)
		if rawCode == "" then
			srvStatus.Text = "ERR: enter JobId"
			srvStatus.TextColor3 = Color3.fromRGB(255, 110, 110)
			return
		end
		teleportToJobSafe(rawCode, false)
	end

	joinByCodeBtn.MouseButton1Click:Connect(triggerJoinByCode)
	serverCodeInp.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			triggerJoinByCode()
		end
	end)

	local copyFullLuaBtn = Instance.new("TextButton", setScroll)
	copyFullLuaBtn.Name = "CopyFullLuaBtn"
	copyFullLuaBtn.Size = UDim2.new(1, -6, 0, 36); copyFullLuaBtn.LayoutOrder = 6
	copyFullLuaBtn.BackgroundColor3 = Color3.fromRGB(105, 65, 235); copyFullLuaBtn.BorderSizePixel = 0
	copyFullLuaBtn.Text = tr("copyLua"); copyFullLuaBtn.TextColor3 = Color3.new(1, 1, 1)
	copyFullLuaBtn.Font = Enum.Font.GothamBold; copyFullLuaBtn.TextSize = 13; copyFullLuaBtn.ZIndex = 59
	Instance.new("UICorner", copyFullLuaBtn).CornerRadius = UDim.new(0, 8)

	copyFullLuaBtn.MouseButton1Click:Connect(function()
		local payload = _G.__VrablovFullLuaCode or ""
		if payload ~= "" and copyToClipboardSafe(payload) then
			copyFullLuaBtn.Text = tr("copiedLua")
		end
	end)

	local autoExecState = false
	local autoExecBtn = Instance.new("TextButton", setScroll)
	autoExecBtn.Name = "AutoExecToggleBtn"
	autoExecBtn.Size = UDim2.new(1, -6, 0, 36); autoExecBtn.LayoutOrder = 7
	autoExecBtn.BorderSizePixel = 0
	autoExecBtn.TextColor3 = Color3.new(1, 1, 1)
	autoExecBtn.Font = Enum.Font.GothamBold; autoExecBtn.TextSize = 12; autoExecBtn.ZIndex = 59
	Instance.new("UICorner", autoExecBtn).CornerRadius = UDim.new(0, 8)

	local function refreshAutoExecBtn()
		autoExecBtn.Text = autoExecState and tr("autoExecOn") or tr("autoExecOff")
		autoExecBtn.BackgroundColor3 = autoExecState and Color3.fromRGB(0, 155, 110) or Color3.fromRGB(65, 68, 92)
	end
	refreshAutoExecBtn()

	autoExecBtn.MouseButton1Click:Connect(function()
		autoExecState = not autoExecState
		refreshAutoExecBtn()
		syncAutoExec(autoExecState)
	end)

	-- === САМАЯ НИЖНЯЯ КНОПКА В НАСТРОЙКАХ: VC SERVERS ===
	local vcServersBtn = Instance.new("TextButton", setScroll)
	vcServersBtn.Name = "VcServersBtn"
	vcServersBtn.Size = UDim2.new(1, -6, 0, 38)
	vcServersBtn.LayoutOrder = 99
	vcServersBtn.BackgroundColor3 = Color3.fromRGB(0, 145, 215)
	vcServersBtn.BorderSizePixel = 0
	vcServersBtn.Text = tr("vcServers")
	vcServersBtn.TextColor3 = Color3.new(1, 1, 1)
	vcServersBtn.Font = Enum.Font.GothamBold
	vcServersBtn.TextSize = 13
	vcServersBtn.ZIndex = 59
	Instance.new("UICorner", vcServersBtn).CornerRadius = UDim.new(0, 8)

	table.insert(langRefreshCallbacks, function()
		copyFullLuaBtn.Text = tr("copyLua")
		refreshAutoExecBtn()
		vcServersBtn.Text = tr("vcServers")
	end)

	vcServersBtn.MouseButton1Click:Connect(function()
		local vcHere = countVoicePlayersInServer()
		srvStatus.Text = "VC scan (here:" .. tostring(vcHere) .. ") -> hopping..."
		srvStatus.TextColor3 = Color3.fromRGB(110, 255, 170)

		local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Desc&limit=100"
		local ok, body = pcall(function() return game:HttpGet(url) end)
		if ok and type(body) == "string" and #body > 0 then
			local dOk, decoded = pcall(function() return HttpService:JSONDecode(body) end)
			if dOk and type(decoded) == "table" and type(decoded.data) == "table" then
				local candidates = {}
				for _, s in ipairs(decoded.data) do
					if type(s) == "table" and type(s.id) == "string" and s.id ~= "" and s.id ~= game.JobId then
						local playing = tonumber(s.playing) or 0
						local maxPlayers = tonumber(s.maxPlayers) or 0
						if playing >= 2 and (maxPlayers == 0 or playing < maxPlayers) then
							table.insert(candidates, s)
						end
					end
				end
				table.sort(candidates, function(a, b)
					return (tonumber(a.playing) or 0) > (tonumber(b.playing) or 0)
				end)
				if #candidates > 0 then
					local pickIdx = math.random(1, math.min(5, #candidates))
					teleportToJobSafe(candidates[pickIdx].id, true)
					return
				end
			end
		end
		teleportToJobSafe("", true)
	end)

	syncSettingsCanvas()
end)

selectTab("Script")
OpenBtn.MouseButton1Click:Connect(function()
	if wasOpenDragged() then return end
	Frame.Visible = not Frame.Visible
end)
]==]

_G.__VrablovFullLuaCode = FULL_HUB_LUA_CODE
local runner = loadstring(FULL_HUB_LUA_CODE)
if runner then
	runner()
end
