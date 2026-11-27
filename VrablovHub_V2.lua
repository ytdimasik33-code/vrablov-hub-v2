
-- BlazeHub
-- Версия 87.0 (гравитация: не мешает другим скриптам, пока ты не нажал Enter)

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local ProximityPromptService = game:GetService("ProximityPromptService")

-- Удаляем ВСЕ предыдущие меню
if _G.GravityMenu then
    _G.GravityMenu:Destroy()
    _G.GravityMenu = nil
end

for _, gui in ipairs(LocalPlayer:WaitForChild("PlayerGui"):GetChildren()) do
    if gui:IsA("ScreenGui") and (gui.Name == "GravityMenu" or gui.Name == "BlazeHub") then
        gui:Destroy()
    end
end

-- Переменные
_G.ClipEnabled = false
_G.ClipLoopActive = false
_G.DisabledParts = {}
_G.FullbrightEnabled = false
_G.ChatMode = "Server"
_G.ServerMessages = {}
_G.AllServerMessages = {}
_G.TeleportDistance = 2
_G.MetersEnabled = false
_G.TeleportEnabled = true
_G.InstantInteractEnabled = false
_G.InstantInteractConnection = nil
_G.KillPlatformEnabled = false
_G.SelectingPart = false
_G.KillPlatformConnections = {}
_G.SelectionBox = nil
_G.HighlightedPart = nil
_G.EmoteMenuOpen = false

-- Гравитация: переменные для защиты
_G.GravityHoldActive = false       -- Держим ли гравитацию сейчас
_G.GravityHoldValue = nil          -- Какое значение держим
_G.GravityLoopRunning = false      -- Запущен ли цикл проверки

-- Сохранение слотов эмоций
if not _G.EmoteSlots then
    _G.EmoteSlots = {}
    for i = 1, 20 do
        _G.EmoteSlots[i] = nil
    end
end

_G.DeleteModeActive = false
_G.CurrentEmoteTab = "slots"

-- Список всех эмоций
local allEmotes = {
    {name = "Танцевать", command = "dance"},
    {name = "Танцевать 1", command = "dance1"},
    {name = "Танцевать 2", command = "dance2"},
    {name = "Танцевать 3", command = "dance3"},
    {name = "Танцевать 4", command = "dance4"},
    {name = "Танцевать 5", command = "dance5"},
    {name = "Танцевать 6", command = "dance6"},
    {name = "Танцевать 7", command = "dance7"},
    {name = "Танцевать 8", command = "dance8"},
    {name = "Танцевать 9", command = "dance9"},
    {name = "Танцевать 10", command = "dance10"},
    {name = "Махать", command = "wave"},
    {name = "Смеяться", command = "laugh"},
    {name = "Радоваться", command = "cheer"},
    {name = "Показывать", command = "point"}
}

local function autoRejoin()
    local gameId = game.PlaceId
    spawn(function()
        wait(0.5)
        TeleportService:Teleport(gameId, LocalPlayer)
    end)
end

-- Создаём ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BlazeHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
_G.GravityMenu = ScreenGui

-- ===== КНОПКИ СВЕРХУ =====

local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(0, 110, 0, 30)
ToggleButton.Position = UDim2.new(0.5, -170, 0, -45)
ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
ToggleButton.BorderSizePixel = 0
ToggleButton.Text = "▼ Меню"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.TextSize = 14
ToggleButton.Parent = ScreenGui

local ToggleButtonCorner = Instance.new("UICorner")
ToggleButtonCorner.CornerRadius = UDim.new(0, 8)
ToggleButtonCorner.Parent = ToggleButton

local EmoteMenuButton = Instance.new("TextButton")
EmoteMenuButton.Size = UDim2.new(0, 110, 0, 30)
EmoteMenuButton.Position = UDim2.new(0.5, -55, 0, -45)
EmoteMenuButton.BackgroundColor3 = Color3.fromRGB(180, 0, 255)
EmoteMenuButton.BorderSizePixel = 0
EmoteMenuButton.Text = "🎭 Эмоции"
EmoteMenuButton.TextColor3 = Color3.fromRGB(255, 255, 255)
EmoteMenuButton.Font = Enum.Font.SourceSansBold
EmoteMenuButton.TextSize = 13
EmoteMenuButton.Parent = ScreenGui

local EmoteMenuCorner = Instance.new("UICorner")
EmoteMenuCorner.CornerRadius = UDim.new(0, 8)
EmoteMenuCorner.Parent = EmoteMenuButton

local SelectButton = Instance.new("TextButton")
SelectButton.Size = UDim2.new(0, 110, 0, 30)
SelectButton.Position = UDim2.new(0.5, 60, 0, -45)
SelectButton.BackgroundColor3 = Color3.fromRGB(0, 100, 255)
SelectButton.BorderSizePixel = 0
SelectButton.Text = "🎯 Выбрать"
SelectButton.TextColor3 = Color3.fromRGB(255, 255, 255)
SelectButton.Font = Enum.Font.SourceSansBold
SelectButton.TextSize = 13
SelectButton.Visible = false
SelectButton.Parent = ScreenGui

local SelectButtonCorner = Instance.new("UICorner")
SelectButtonCorner.CornerRadius = UDim.new(0, 8)
SelectButtonCorner.Parent = SelectButton

-- Основное меню
local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 380, 0, 580)
Frame.Position = UDim2.new(0.5, -190, 0, -580)
Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true
Frame.Parent = ScreenGui

local FrameCorner = Instance.new("UICorner")
FrameCorner.CornerRadius = UDim.new(0, 10)
FrameCorner.Parent = Frame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
Title.Text = "BlazeHub (Двигай)"
Title.TextColor3 = Color3.fromRGB(255, 100, 0)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 16
Title.Active = true
Title.Parent = Frame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 10)
TitleCorner.Parent = Title

local BottomDragZone = Instance.new("TextButton")
BottomDragZone.Size = UDim2.new(1, 0, 0, 30)
BottomDragZone.Position = UDim2.new(0, 0, 1, -30)
BottomDragZone.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
BottomDragZone.BorderSizePixel = 0
BottomDragZone.Text = "⬍ Двигай здесь"
BottomDragZone.TextColor3 = Color3.fromRGB(200, 200, 200)
BottomDragZone.Font = Enum.Font.SourceSansBold
BottomDragZone.TextSize = 12
BottomDragZone.Active = true
BottomDragZone.Parent = Frame

local function makeDraggable(obj, handle)
    local dragging = false
    local dragStart = nil
    local startPos = nil
    
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = obj.Position
            
            local moveConnection
            local endConnection
            
            moveConnection = UserInputService.InputChanged:Connect(function(moveInput)
                if not dragging then
                    if moveConnection then moveConnection:Disconnect() end
                    if endConnection then endConnection:Disconnect() end
                    return
                end
                
                if moveInput.UserInputType == Enum.UserInputType.MouseMovement or moveInput.UserInputType == Enum.UserInputType.Touch then
                    local delta = moveInput.Position - dragStart
                    obj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                end
            end)
            
            endConnection = UserInputService.InputEnded:Connect(function(endInput)
                if endInput.UserInputType == Enum.UserInputType.MouseButton1 or endInput.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                    if moveConnection then moveConnection:Disconnect() end
                    if endConnection then endConnection:Disconnect() end
                end
            end)
        end
    end)
end

makeDraggable(Frame, Title)
makeDraggable(Frame, BottomDragZone)

local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size = UDim2.new(1, 0, 1, -65)
ScrollFrame.Position = UDim2.new(0, 0, 0, 35)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.BorderSizePixel = 0
ScrollFrame.ScrollBarThickness = 8
ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(0, 170, 255)
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 1050)
ScrollFrame.Parent = Frame

-- Поле гравитации
local GravityLabel = Instance.new("TextLabel")
GravityLabel.Size = UDim2.new(0, 130, 0, 25)
GravityLabel.Position = UDim2.new(0, 20, 0, 15)
GravityLabel.BackgroundTransparency = 1
GravityLabel.Text = "Гравитация:"
GravityLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
GravityLabel.Font = Enum.Font.SourceSans
GravityLabel.TextSize = 14
GravityLabel.Parent = ScrollFrame

local GravityInput = Instance.new("TextBox")
GravityInput.Size = UDim2.new(0, 200, 0, 35)
GravityInput.Position = UDim2.new(0, 160, 0, 10)
GravityInput.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
GravityInput.Text = tostring(_G.SavedGravity or 196.2)
GravityInput.TextColor3 = Color3.fromRGB(255, 255, 255)
GravityInput.PlaceholderText = "196.2"
GravityInput.Font = Enum.Font.SourceSans
GravityInput.TextSize = 16
GravityInput.Parent = ScrollFrame

local GravityCorner = Instance.new("UICorner")
GravityCorner.CornerRadius = UDim.new(0, 8)
GravityCorner.Parent = GravityInput

local JumpInfoLabel = Instance.new("TextLabel")
JumpInfoLabel.Size = UDim2.new(0, 130, 0, 25)
JumpInfoLabel.Position = UDim2.new(0, 20, 0, 55)
JumpInfoLabel.BackgroundTransparency = 1
JumpInfoLabel.Text = "Будет прыжок:"
JumpInfoLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
JumpInfoLabel.Font = Enum.Font.SourceSans
JumpInfoLabel.TextSize = 12
JumpInfoLabel.Parent = ScrollFrame

local JumpInfoValue = Instance.new("TextLabel")
JumpInfoValue.Size = UDim2.new(0, 200, 0, 30)
JumpInfoValue.Position = UDim2.new(0, 160, 0, 55)
JumpInfoValue.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
JumpInfoValue.Text = "50"
JumpInfoValue.TextColor3 = Color3.fromRGB(0, 255, 0)
JumpInfoValue.Font = Enum.Font.SourceSansBold
JumpInfoValue.TextSize = 16
JumpInfoValue.Parent = ScrollFrame

local JumpInfoCorner = Instance.new("UICorner")
JumpInfoCorner.CornerRadius = UDim.new(0, 6)
JumpInfoCorner.Parent = JumpInfoValue

local JumpLabel = Instance.new("TextLabel")
JumpLabel.Size = UDim2.new(0, 130, 0, 25)
JumpLabel.Position = UDim2.new(0, 20, 0, 95)
JumpLabel.BackgroundTransparency = 1
JumpLabel.Text = "Свой прыжок:"
JumpLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
JumpLabel.Font = Enum.Font.SourceSans
JumpLabel.TextSize = 14
JumpLabel.Parent = ScrollFrame

local JumpInput = Instance.new("TextBox")
JumpInput.Size = UDim2.new(0, 200, 0, 35)
JumpInput.Position = UDim2.new(0, 160, 0, 90)
JumpInput.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
JumpInput.Text = tostring(_G.SavedJumpPower or 50)
JumpInput.TextColor3 = Color3.fromRGB(255, 255, 255)
JumpInput.PlaceholderText = "50"
JumpInput.Font = Enum.Font.SourceSans
JumpInput.TextSize = 16
JumpInput.Parent = ScrollFrame

local JumpCorner = Instance.new("UICorner")
JumpCorner.CornerRadius = UDim.new(0, 8)
JumpCorner.Parent = JumpInput

local ApplyButton = Instance.new("TextButton")
ApplyButton.Size = UDim2.new(0, 220, 0, 35)
ApplyButton.Position = UDim2.new(0, 80, 0, 135)
ApplyButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
ApplyButton.Text = "Применить"
ApplyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ApplyButton.Font = Enum.Font.SourceSansBold
ApplyButton.TextSize = 16
ApplyButton.Parent = ScrollFrame

local ApplyCorner = Instance.new("UICorner")
ApplyCorner.CornerRadius = UDim.new(0, 8)
ApplyCorner.Parent = ApplyButton

local LowGrav = Instance.new("TextButton")
LowGrav.Size = UDim2.new(0, 65, 0, 30)
LowGrav.Position = UDim2.new(0, 20, 0, 180)
LowGrav.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
LowGrav.Text = "Низкая"
LowGrav.TextColor3 = Color3.fromRGB(255, 255, 255)
LowGrav.Font = Enum.Font.SourceSans
LowGrav.TextSize = 12
LowGrav.Parent = ScrollFrame

local LowCorner = Instance.new("UICorner")
LowCorner.CornerRadius = UDim.new(0, 6)
LowCorner.Parent = LowGrav

local NormalGrav = Instance.new("TextButton")
NormalGrav.Size = UDim2.new(0, 65, 0, 30)
NormalGrav.Position = UDim2.new(0, 130, 0, 180)
NormalGrav.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
NormalGrav.Text = "Норм"
NormalGrav.TextColor3 = Color3.fromRGB(255, 255, 255)
NormalGrav.Font = Enum.Font.SourceSans
NormalGrav.TextSize = 12
NormalGrav.Parent = ScrollFrame

local NormCorner = Instance.new("UICorner")
NormCorner.CornerRadius = UDim.new(0, 6)
NormCorner.Parent = NormalGrav

local HighGrav = Instance.new("TextButton")
HighGrav.Size = UDim2.new(0, 65, 0, 30)
HighGrav.Position = UDim2.new(0, 240, 0, 180)
HighGrav.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
HighGrav.Text = "Высокая"
HighGrav.TextColor3 = Color3.fromRGB(255, 255, 255)
HighGrav.Font = Enum.Font.SourceSans
HighGrav.TextSize = 12
HighGrav.Parent = ScrollFrame

local HighCorner = Instance.new("UICorner")
HighCorner.CornerRadius = UDim.new(0, 6)
HighCorner.Parent = HighGrav

local ResetButton = Instance.new("TextButton")
ResetButton.Size = UDim2.new(0, 140, 0, 30)
ResetButton.Position = UDim2.new(0, 110, 0, 220)
ResetButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
ResetButton.Text = "Сброс"
ResetButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ResetButton.Font = Enum.Font.SourceSansBold
ResetButton.TextSize = 14
ResetButton.Parent = ScrollFrame

local ResetCorner = Instance.new("UICorner")
ResetCorner.CornerRadius = UDim.new(0, 6)
ResetCorner.Parent = ResetButton

-- Кнопка "Держать" (вкл/выкл защиту)
local HoldToggle = Instance.new("TextButton")
HoldToggle.Size = UDim2.new(0, 140, 0, 30)
HoldToggle.Position = UDim2.new(0, 110, 0, 255)
HoldToggle.BackgroundColor3 = Color3.fromRGB(150, 100, 0)
HoldToggle.Text = "🔒 Держать: Выкл"
HoldToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
HoldToggle.Font = Enum.Font.SourceSansBold
HoldToggle.TextSize = 14
HoldToggle.Parent = ScrollFrame

local HoldToggleCorner = Instance.new("UICorner")
HoldToggleCorner.CornerRadius = UDim.new(0, 6)
HoldToggleCorner.Parent = HoldToggle

HoldToggle.MouseButton1Click:Connect(function()
    _G.GravityHoldActive = not _G.GravityHoldActive
    if _G.GravityHoldActive then
        _G.GravityHoldValue = tonumber(GravityInput.Text) or workspace.Gravity
        HoldToggle.Text = "🔒 Держать: Вкл"
        HoldToggle.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
        print("Гравитация зафиксирована на: " .. tostring(_G.GravityHoldValue))
        
        -- Запускаем цикл защиты
        if not _G.GravityLoopRunning then
            _G.GravityLoopRunning = true
            spawn(function()
                while _G.GravityHoldActive do
                    wait(0.1)
                    if _G.GravityHoldValue and workspace.Gravity ~= _G.GravityHoldValue then
                        workspace.Gravity = _G.GravityHoldValue
                    end
                end
                _G.GravityLoopRunning = false
            end)
        end
    else
        HoldToggle.Text = "🔒 Держать: Выкл"
        HoldToggle.BackgroundColor3 = Color3.fromRGB(150, 100, 0)
        _G.GravityHoldValue = nil
        print("Защита гравитации отключена")
    end
end)

-- Автоматическое обновление поля, если гравитация изменилась другим скриптом
spawn(function()
    while true do
        wait(0.5)
        if not _G.GravityHoldActive then
            -- Если защита выключена, обновляем поле, если гравитация изменилась
            local currentGravity = math.floor(workspace.Gravity * 10) / 10
            local inputValue = tonumber(GravityInput.Text)
            if inputValue and math.abs(currentGravity - inputValue) > 0.1 then
                GravityInput.Text = tostring(currentGravity)
                updateJumpInfo(currentGravity)
            end
        end
    end
end)

local NoClipToggle = Instance.new("TextButton")
NoClipToggle.Size = UDim2.new(0, 140, 0, 35)
NoClipToggle.Position = UDim2.new(0, 20, 0, 290)
NoClipToggle.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
NoClipToggle.Text = "Ноу клип: Выкл"
NoClipToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
NoClipToggle.Font = Enum.Font.SourceSansBold
NoClipToggle.TextSize = 14
NoClipToggle.Parent = ScrollFrame

local NoClipToggleCorner = Instance.new("UICorner")
NoClipToggleCorner.CornerRadius = UDim.new(0, 6)
NoClipToggleCorner.Parent = NoClipToggle

local FullbrightToggle = Instance.new("TextButton")
FullbrightToggle.Size = UDim2.new(0, 140, 0, 35)
FullbrightToggle.Position = UDim2.new(0, 190, 0, 290)
FullbrightToggle.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
FullbrightToggle.Text = "FB: Выкл"
FullbrightToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
FullbrightToggle.Font = Enum.Font.SourceSansBold
FullbrightToggle.TextSize = 14
FullbrightToggle.Parent = ScrollFrame

local FullbrightToggleCorner = Instance.new("UICorner")
FullbrightToggleCorner.CornerRadius = UDim.new(0, 6)
FullbrightToggleCorner.Parent = FullbrightToggle

local TeleportStudsLabel = Instance.new("TextLabel")
TeleportStudsLabel.Size = UDim2.new(0, 190, 0, 25)
TeleportStudsLabel.Position = UDim2.new(0, 20, 0, 335)
TeleportStudsLabel.BackgroundTransparency = 1
TeleportStudsLabel.Text = "Дистанция ТП (в стадах):"
TeleportStudsLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
TeleportStudsLabel.Font = Enum.Font.SourceSans
TeleportStudsLabel.TextSize = 12
TeleportStudsLabel.Parent = ScrollFrame

local TeleportStudsInput = Instance.new("TextBox")
TeleportStudsInput.Size = UDim2.new(0, 140, 0, 30)
TeleportStudsInput.Position = UDim2.new(0, 210, 0, 335)
TeleportStudsInput.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
TeleportStudsInput.Text = "2"
TeleportStudsInput.TextColor3 = Color3.fromRGB(255, 255, 255)
TeleportStudsInput.PlaceholderText = "2"
TeleportStudsInput.Font = Enum.Font.SourceSans
TeleportStudsInput.TextSize = 14
TeleportStudsInput.Parent = ScrollFrame

local TeleportStudsCorner = Instance.new("UICorner")
TeleportStudsCorner.CornerRadius = UDim.new(0, 6)
TeleportStudsCorner.Parent = TeleportStudsInput

local MetersToggle = Instance.new("TextButton")
MetersToggle.Size = UDim2.new(0, 180, 0, 25)
MetersToggle.Position = UDim2.new(0, 20, 0, 370)
MetersToggle.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
MetersToggle.Text = "Метры: Выкл"
MetersToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
MetersToggle.Font = Enum.Font.SourceSansBold
MetersToggle.TextSize = 12
MetersToggle.Parent = ScrollFrame

local MetersToggleCorner = Instance.new("UICorner")
MetersToggleCorner.CornerRadius = UDim.new(0, 4)
MetersToggleCorner.Parent = MetersToggle

local TeleportMetersLabel = Instance.new("TextLabel")
TeleportMetersLabel.Size = UDim2.new(0, 190, 0, 25)
TeleportMetersLabel.Position = UDim2.new(0, 20, 0, 400)
TeleportMetersLabel.BackgroundTransparency = 1
TeleportMetersLabel.Text = "Дистанция ТП (в метрах):"
TeleportMetersLabel.TextColor3 = Color3.fromRGB(255, 150, 0)
TeleportMetersLabel.Font = Enum.Font.SourceSans
TeleportMetersLabel.TextSize = 12
TeleportMetersLabel.Visible = false
TeleportMetersLabel.Parent = ScrollFrame

local TeleportMetersInput = Instance.new("TextBox")
TeleportMetersInput.Size = UDim2.new(0, 140, 0, 30)
TeleportMetersInput.Position = UDim2.new(0, 210, 0, 400)
TeleportMetersInput.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
TeleportMetersInput.Text = ""
TeleportMetersInput.TextColor3 = Color3.fromRGB(255, 255, 255)
TeleportMetersInput.PlaceholderText = "Введите метры..."
TeleportMetersInput.Font = Enum.Font.SourceSans
TeleportMetersInput.TextSize = 14
TeleportMetersInput.Visible = false
TeleportMetersInput.Parent = ScrollFrame

local TeleportMetersCorner = Instance.new("UICorner")
TeleportMetersCorner.CornerRadius = UDim.new(0, 6)
TeleportMetersCorner.Parent = TeleportMetersInput

MetersToggle.MouseButton1Click:Connect(function()
    _G.MetersEnabled = not _G.MetersEnabled
    if _G.MetersEnabled then
        MetersToggle.Text = "Метры: Вкл"
        MetersToggle.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
        TeleportMetersLabel.Visible = true
        TeleportMetersInput.Visible = true
    else
        MetersToggle.Text = "Метры: Выкл"
        MetersToggle.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
        TeleportMetersLabel.Visible = false
        TeleportMetersInput.Visible = false
        TeleportMetersInput.Text = ""
    end
end)

local TeleportEmoteButton = Instance.new("TextButton")
TeleportEmoteButton.Size = UDim2.new(0, 160, 0, 35)
TeleportEmoteButton.Position = UDim2.new(0, 20, 0, 430)
TeleportEmoteButton.BackgroundColor3 = Color3.fromRGB(255, 100, 0)
TeleportEmoteButton.Text = "🔮 Телепорт"
TeleportEmoteButton.TextColor3 = Color3.fromRGB(255, 255, 255)
TeleportEmoteButton.Font = Enum.Font.SourceSansBold
TeleportEmoteButton.TextSize = 14
TeleportEmoteButton.Parent = ScrollFrame

local TeleportEmoteCorner = Instance.new("UICorner")
TeleportEmoteCorner.CornerRadius = UDim.new(0, 8)
TeleportEmoteCorner.Parent = TeleportEmoteButton

local LagButton = Instance.new("TextButton")
LagButton.Size = UDim2.new(0, 160, 0, 35)
LagButton.Position = UDim2.new(0, 190, 0, 430)
LagButton.BackgroundColor3 = Color3.fromRGB(180, 0, 255)
LagButton.Text = "💥 Лаг (1 сек)"
LagButton.TextColor3 = Color3.fromRGB(255, 255, 255)
LagButton.Font = Enum.Font.SourceSansBold
LagButton.TextSize = 14
LagButton.Parent = ScrollFrame

local LagButtonCorner = Instance.new("UICorner")
LagButtonCorner.CornerRadius = UDim.new(0, 8)
LagButtonCorner.Parent = LagButton

local function sendChatMessage(message)
    if message and message ~= "" then
        local chatService = game:GetService("Chat")
        if chatService then
            chatService:Chat(LocalPlayer.Character.Head, message, Enum.ChatColor.White)
        end
        local chatEvent = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
        if chatEvent then
            local sayMessageRequest = chatEvent:FindFirstChild("SayMessageRequest")
            if sayMessageRequest then
                sayMessageRequest:FireServer(message, "All")
            end
        end
        local textChatService = game:GetService("TextChatService")
        if textChatService then
            local textChannels = textChatService:FindFirstChild("TextChannels")
            if textChannels then
                local generalChannel = textChannels:FindFirstChild("RBXGeneral")
                if generalChannel then
                    generalChannel:SendAsync(message)
                end
            end
        end
        print("Отправлено сообщение: " .. message)
    end
end

local function sendEmote(emoteName)
    sendChatMessage("/e " .. emoteName)
end

TeleportEmoteButton.MouseButton1Click:Connect(function()
    if not _G.TeleportEnabled then return end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
    if not humanoidRootPart then return end
    
    local distanceInUnits
    
    if _G.MetersEnabled and TeleportMetersInput.Text ~= "" and tonumber(TeleportMetersInput.Text) then
        distanceInUnits = tonumber(TeleportMetersInput.Text)
    else
        local studs = tonumber(TeleportStudsInput.Text) or 2
        distanceInUnits = studs * 1
    end
    
    _G.TeleportDistance = distanceInUnits
    
    local lookVector = humanoidRootPart.CFrame.LookVector
    local offsetVector = lookVector * distanceInUnits
    
    humanoidRootPart.CFrame = humanoidRootPart.CFrame + offsetVector
end)

LagButton.MouseButton1Click:Connect(function()
    LagButton.Text = "💥 Лагает..."
    LagButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    
    local startTime = tick()
    
    for i = 1, 50 do
        coroutine.wrap(function()
            while tick() - startTime < 1 do
                local x = 0
                for j = 1, 1000 do
                    x = x + math.sqrt(j) * math.sin(j) * math.cos(j)
                end
            end
        end)()
    end
    
    local parts = {}
    for i = 1, 200 do
        local part = Instance.new("Part")
        part.Size = Vector3.new(1, 1, 1)
        part.Position = Vector3.new(math.random(-100, 100), math.random(0, 100), math.random(-100, 100))
        part.Anchored = true
        part.CanCollide = false
        part.Transparency = 0.5
        part.Parent = workspace
        table.insert(parts, part)
    end
    
    spawn(function()
        wait(1)
        for _, part in ipairs(parts) do
            if part and part.Parent then
                part:Destroy()
            end
        end
    end)
    
    wait(1)
    LagButton.Text = "💥 Лаг (1 сек)"
    LagButton.BackgroundColor3 = Color3.fromRGB(180, 0, 255)
end)

-- ===== ОКНО ЭМОЦИЙ =====

local EmoteFrame = Instance.new("Frame")
EmoteFrame.Size = UDim2.new(0, 420, 0, 500)
EmoteFrame.Position = UDim2.new(0.5, -210, 0.5, -250)
EmoteFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
EmoteFrame.BorderSizePixel = 0
EmoteFrame.Active = true
EmoteFrame.Visible = false
EmoteFrame.Parent = ScreenGui

local EmoteFrameCorner = Instance.new("UICorner")
EmoteFrameCorner.CornerRadius = UDim.new(0, 10)
EmoteFrameCorner.Parent = EmoteFrame

local EmoteFrameTitle = Instance.new("TextLabel")
EmoteFrameTitle.Size = UDim2.new(1, 0, 0, 35)
EmoteFrameTitle.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
EmoteFrameTitle.Text = "🎭 Меню эмоций"
EmoteFrameTitle.TextColor3 = Color3.fromRGB(180, 0, 255)
EmoteFrameTitle.Font = Enum.Font.SourceSansBold
EmoteFrameTitle.TextSize = 15
EmoteFrameTitle.Active = true
EmoteFrameTitle.Parent = EmoteFrame

local EmoteFrameTitleCorner = Instance.new("UICorner")
EmoteFrameTitleCorner.CornerRadius = UDim.new(0, 10)
EmoteFrameTitleCorner.Parent = EmoteFrameTitle

local CloseEmoteButton = Instance.new("TextButton")
CloseEmoteButton.Size = UDim2.new(0, 30, 0, 30)
CloseEmoteButton.Position = UDim2.new(1, -35, 0, 3)
CloseEmoteButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
CloseEmoteButton.Text = "X"
CloseEmoteButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseEmoteButton.Font = Enum.Font.SourceSansBold
CloseEmoteButton.TextSize = 16
CloseEmoteButton.Parent = EmoteFrame

local CloseEmoteButtonCorner = Instance.new("UICorner")
CloseEmoteButtonCorner.CornerRadius = UDim.new(0, 15)
CloseEmoteButtonCorner.Parent = CloseEmoteButton

local SlotsTabButton = Instance.new("TextButton")
SlotsTabButton.Size = UDim2.new(0, 190, 0, 30)
SlotsTabButton.Position = UDim2.new(0, 10, 0, 40)
SlotsTabButton.BackgroundColor3 = Color3.fromRGB(180, 0, 255)
SlotsTabButton.Text = "🎭 Мои слоты"
SlotsTabButton.TextColor3 = Color3.fromRGB(255, 255, 255)
SlotsTabButton.Font = Enum.Font.SourceSansBold
SlotsTabButton.TextSize = 13
SlotsTabButton.Parent = EmoteFrame

local SlotsTabCorner = Instance.new("UICorner")
SlotsTabCorner.CornerRadius = UDim.new(0, 6)
SlotsTabCorner.Parent = SlotsTabButton

local AllEmotesTabButton = Instance.new("TextButton")
AllEmotesTabButton.Size = UDim2.new(0, 190, 0, 30)
AllEmotesTabButton.Position = UDim2.new(0, 220, 0, 40)
AllEmotesTabButton.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
AllEmotesTabButton.Text = "📋 Все эмоции"
AllEmotesTabButton.TextColor3 = Color3.fromRGB(255, 255, 255)
AllEmotesTabButton.Font = Enum.Font.SourceSansBold
AllEmotesTabButton.TextSize = 13
AllEmotesTabButton.Parent = EmoteFrame

local AllEmotesTabCorner = Instance.new("UICorner")
AllEmotesTabCorner.CornerRadius = UDim.new(0, 6)
AllEmotesTabCorner.Parent = AllEmotesTabButton

local SlotsContent = Instance.new("Frame")
SlotsContent.Size = UDim2.new(1, -20, 1, -170)
SlotsContent.Position = UDim2.new(0, 10, 0, 80)
SlotsContent.BackgroundTransparency = 1
SlotsContent.Visible = true
SlotsContent.Parent = EmoteFrame

local slotButtons = {}

local function updateSlotDisplay(index)
    local slot = slotButtons[index]
    if not slot then return end
    
    if _G.EmoteSlots[index] then
        slot.Text = _G.EmoteSlots[index].name
        slot.BackgroundColor3 = Color3.fromRGB(100, 50, 150)
    else
        slot.Text = "+"
        slot.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    end
end

for i = 1, 20 do
    local row = math.floor((i - 1) / 5)
    local col = (i - 1) % 5
    
    local slot = Instance.new("TextButton")
    slot.Size = UDim2.new(0, 72, 0, 72)
    slot.Position = UDim2.new(0, col * 78, 0, row * 78)
    slot.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    slot.Text = "+"
    slot.TextColor3 = Color3.fromRGB(255, 255, 255)
    slot.Font = Enum.Font.SourceSansBold
    slot.TextSize = 11
    slot.TextWrapped = true
    slot.Parent = SlotsContent
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = slot
    
    slotButtons[i] = slot
    
    slot.MouseButton1Click:Connect(function()
        if _G.DeleteModeActive then
            _G.EmoteSlots[i] = nil
            updateSlotDisplay(i)
            print("Слот " .. i .. " очищен")
        else
            if _G.EmoteSlots[i] then
                sendEmote(_G.EmoteSlots[i].command)
                print("Активирована эмоция: " .. _G.EmoteSlots[i].name)
            else
                local selectionFrame = Instance.new("Frame")
                selectionFrame.Size = UDim2.new(0, 250, 0, 350)
                selectionFrame.Position = UDim2.new(0.5, -125, 0.5, -175)
                selectionFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
                selectionFrame.BorderSizePixel = 0
                selectionFrame.ZIndex = 100
                selectionFrame.Parent = ScreenGui
                
                local selCorner = Instance.new("UICorner")
                selCorner.CornerRadius = UDim.new(0, 10)
                selCorner.Parent = selectionFrame
                
                local selTitle = Instance.new("TextLabel")
                selTitle.Size = UDim2.new(1, 0, 0, 35)
                selTitle.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
                selTitle.Text = "Слот " .. i .. " - выбери эмоцию"
                selTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
                selTitle.Font = Enum.Font.SourceSansBold
                selTitle.TextSize = 13
                selTitle.ZIndex = 101
                selTitle.Parent = selectionFrame
                
                local selTitleCorner = Instance.new("UICorner")
                selTitleCorner.CornerRadius = UDim.new(0, 10)
                selTitleCorner.Parent = selTitle
                
                local selClose = Instance.new("TextButton")
                selClose.Size = UDim2.new(0, 25, 0, 25)
                selClose.Position = UDim2.new(1, -30, 0, 5)
                selClose.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                selClose.Text = "X"
                selClose.TextColor3 = Color3.fromRGB(255, 255, 255)
                selClose.Font = Enum.Font.SourceSansBold
                selClose.TextSize = 14
                selClose.ZIndex = 102
                selClose.Parent = selectionFrame
                
                local selCloseCorner = Instance.new("UICorner")
                selCloseCorner.CornerRadius = UDim.new(0, 12)
                selCloseCorner.Parent = selClose
                
                local selScroll = Instance.new("ScrollingFrame")
                selScroll.Size = UDim2.new(1, -10, 1, -45)
                selScroll.Position = UDim2.new(0, 5, 0, 40)
                selScroll.BackgroundTransparency = 1
                selScroll.BorderSizePixel = 0
                selScroll.ScrollBarThickness = 6
                selScroll.ScrollBarImageColor3 = Color3.fromRGB(180, 0, 255)
                selScroll.CanvasSize = UDim2.new(0, 0, 0, #allEmotes * 40 + 10)
                selScroll.ZIndex = 101
                selScroll.Parent = selectionFrame
                
                for j, emote in ipairs(allEmotes) do
                    local emoteBtn = Instance.new("TextButton")
                    emoteBtn.Size = UDim2.new(1, -10, 0, 35)
                    emoteBtn.Position = UDim2.new(0, 5, 0, (j - 1) * 40 + 5)
                    emoteBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
                    emoteBtn.Text = emote.name
                    emoteBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                    emoteBtn.Font = Enum.Font.SourceSansBold
                    emoteBtn.TextSize = 13
                    emoteBtn.ZIndex = 102
                    emoteBtn.Parent = selScroll
                    
                    local eCorner = Instance.new("UICorner")
                    eCorner.CornerRadius = UDim.new(0, 6)
                    eCorner.Parent = emoteBtn
                    
                    emoteBtn.MouseButton1Click:Connect(function()
                        _G.EmoteSlots[i] = {name = emote.name, command = emote.command}
                        updateSlotDisplay(i)
                        selectionFrame:Destroy()
                    end)
                end
                
                selClose.MouseButton1Click:Connect(function()
                    selectionFrame:Destroy()
                end)
            end
        end
    end)
end

for i = 1, 20 do
    updateSlotDisplay(i)
end

local AllEmotesContent = Instance.new("Frame")
AllEmotesContent.Size = UDim2.new(1, -20, 1, -170)
AllEmotesContent.Position = UDim2.new(0, 10, 0, 80)
AllEmotesContent.BackgroundTransparency = 1
AllEmotesContent.Visible = false
AllEmotesContent.Parent = EmoteFrame

local allEmotesScroll = Instance.new("ScrollingFrame")
allEmotesScroll.Size = UDim2.new(1, 0, 1, 0)
allEmotesScroll.Position = UDim2.new(0, 0, 0, 0)
allEmotesScroll.BackgroundTransparency = 1
allEmotesScroll.BorderSizePixel = 0
allEmotesScroll.ScrollBarThickness = 6
allEmotesScroll.ScrollBarImageColor3 = Color3.fromRGB(180, 0, 255)
allEmotesScroll.CanvasSize = UDim2.new(0, 0, 0, #allEmotes * 45 + 10)
allEmotesScroll.Parent = AllEmotesContent

for i, emote in ipairs(allEmotes) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 40)
    btn.Position = UDim2.new(0, 5, 0, (i - 1) * 45 + 5)
    btn.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    btn.Text = emote.name
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 14
    btn.Parent = allEmotesScroll
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn
    
    btn.MouseButton1Click:Connect(function()
        sendEmote(emote.command)
        print("Активирована эмоция: " .. emote.name)
    end)
end

SlotsTabButton.MouseButton1Click:Connect(function()
    _G.CurrentEmoteTab = "slots"
    SlotsTabButton.BackgroundColor3 = Color3.fromRGB(180, 0, 255)
    AllEmotesTabButton.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
    SlotsContent.Visible = true
    AllEmotesContent.Visible = false
end)

AllEmotesTabButton.MouseButton1Click:Connect(function()
    _G.CurrentEmoteTab = "all"
    AllEmotesTabButton.BackgroundColor3 = Color3.fromRGB(180, 0, 255)
    SlotsTabButton.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
    AllEmotesContent.Visible = true
    SlotsContent.Visible = false
end)

local DeleteButton = Instance.new("TextButton")
DeleteButton.Size = UDim2.new(1, -20, 0, 30)
DeleteButton.Position = UDim2.new(0, 10, 1, -65)
DeleteButton.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
DeleteButton.Text = "🗑️ Delete: Выкл"
DeleteButton.TextColor3 = Color3.fromRGB(255, 255, 255)
DeleteButton.Font = Enum.Font.SourceSansBold
DeleteButton.TextSize = 14
DeleteButton.Parent = EmoteFrame

local DeleteButtonCorner = Instance.new("UICorner")
DeleteButtonCorner.CornerRadius = UDim.new(0, 6)
DeleteButtonCorner.Parent = DeleteButton

local EmoteBottomDragZone = Instance.new("TextButton")
EmoteBottomDragZone.Size = UDim2.new(1, 0, 0, 30)
EmoteBottomDragZone.Position = UDim2.new(0, 0, 1, -30)
EmoteBottomDragZone.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
EmoteBottomDragZone.BorderSizePixel = 0
EmoteBottomDragZone.Text = "⬍ Двигай здесь"
EmoteBottomDragZone.TextColor3 = Color3.fromRGB(200, 200, 200)
EmoteBottomDragZone.Font = Enum.Font.SourceSansBold
EmoteBottomDragZone.TextSize = 12
EmoteBottomDragZone.Active = true
EmoteBottomDragZone.Parent = EmoteFrame

makeDraggable(EmoteFrame, EmoteFrameTitle)
makeDraggable(EmoteFrame, EmoteBottomDragZone)

DeleteButton.MouseButton1Click:Connect(function()
    _G.DeleteModeActive = not _G.DeleteModeActive
    if _G.DeleteModeActive then
        DeleteButton.Text = "🗑️ Delete: Вкл (нажми слот)"
        DeleteButton.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
    else
        DeleteButton.Text = "🗑️ Delete: Выкл"
        DeleteButton.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    end
end)

CloseEmoteButton.MouseButton1Click:Connect(function()
    EmoteFrame.Visible = false
    _G.EmoteMenuOpen = false
end)

EmoteMenuButton.MouseButton1Click:Connect(function()
    _G.EmoteMenuOpen = not _G.EmoteMenuOpen
    EmoteFrame.Visible = _G.EmoteMenuOpen
end)

-- ===== КОНЕЦ ОКНА ЭМОЦИЙ =====

-- Глобальный чат
local GlobalChatTitle = Instance.new("TextLabel")
GlobalChatTitle.Size = UDim2.new(0, 380, 0, 25)
GlobalChatTitle.Position = UDim2.new(0, 0, 0, 470)
GlobalChatTitle.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
GlobalChatTitle.Text = "Глобальный чат"
GlobalChatTitle.TextColor3 = Color3.fromRGB(255, 255, 0)
GlobalChatTitle.Font = Enum.Font.SourceSansBold
GlobalChatTitle.TextSize = 14
GlobalChatTitle.Parent = ScrollFrame

local ServerTab = Instance.new("TextButton")
ServerTab.Size = UDim2.new(0, 140, 0, 25)
ServerTab.Position = UDim2.new(0, 20, 0, 500)
ServerTab.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
ServerTab.Text = "Сервер"
ServerTab.TextColor3 = Color3.fromRGB(255, 255, 255)
ServerTab.Font = Enum.Font.SourceSansBold
ServerTab.TextSize = 12
ServerTab.Parent = ScrollFrame
local ServerTabCorner = Instance.new("UICorner")
ServerTabCorner.CornerRadius = UDim.new(0, 4)
ServerTabCorner.Parent = ServerTab

local AllServerTab = Instance.new("TextButton")
AllServerTab.Size = UDim2.new(0, 140, 0, 25)
AllServerTab.Position = UDim2.new(0, 190, 0, 500)
AllServerTab.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
AllServerTab.Text = "ALL-Сервер"
AllServerTab.TextColor3 = Color3.fromRGB(255, 255, 255)
AllServerTab.Font = Enum.Font.SourceSansBold
AllServerTab.TextSize = 12
AllServerTab.Parent = ScrollFrame
local AllServerTabCorner = Instance.new("UICorner")
AllServerTabCorner.CornerRadius = UDim.new(0, 4)
AllServerTabCorner.Parent = AllServerTab

local GlobalChatDisplay = Instance.new("ScrollingFrame")
GlobalChatDisplay.Size = UDim2.new(0, 330, 0, 100)
GlobalChatDisplay.Position = UDim2.new(0, 20, 0, 530)
GlobalChatDisplay.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
GlobalChatDisplay.BorderSizePixel = 0
GlobalChatDisplay.ScrollBarThickness = 4
GlobalChatDisplay.ScrollBarImageColor3 = Color3.fromRGB(150, 150, 150)
GlobalChatDisplay.CanvasSize = UDim2.new(0, 0, 0, 100)
GlobalChatDisplay.Parent = ScrollFrame
local GlobalChatCorner = Instance.new("UICorner")
GlobalChatCorner.CornerRadius = UDim.new(0, 6)
GlobalChatCorner.Parent = GlobalChatDisplay
local GlobalChatList = Instance.new("UIListLayout")
GlobalChatList.SortOrder = Enum.SortOrder.LayoutOrder
GlobalChatList.Padding = UDim.new(0, 2)
GlobalChatList.Parent = GlobalChatDisplay

local function displayMessages(messages)
    for _, child in ipairs(GlobalChatDisplay:GetChildren()) do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end
    for _, msg in ipairs(messages) do
        local msgLabel = Instance.new("TextLabel")
        msgLabel.Size = UDim2.new(1, -10, 0, 20)
        msgLabel.BackgroundTransparency = 1
        msgLabel.Text = msg.sender .. ": " .. msg.message
        msgLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        msgLabel.Font = Enum.Font.SourceSans
        msgLabel.TextSize = 12
        msgLabel.TextXAlignment = Enum.TextXAlignment.Left
        msgLabel.TextWrapped = true
        msgLabel.Parent = GlobalChatDisplay
    end
    local totalHeight = #messages * 22
    GlobalChatDisplay.CanvasSize = UDim2.new(0, 0, 0, totalHeight + 10)
end

local function addMessage(sender, message)
    local msgData = {sender = sender, message = message}
    table.insert(_G.ServerMessages, msgData)
    table.insert(_G.AllServerMessages, msgData)
    if #_G.ServerMessages > 50 then table.remove(_G.ServerMessages, 1) end
    if #_G.AllServerMessages > 50 then table.remove(_G.AllServerMessages, 1) end
    if _G.ChatMode == "Server" then
        displayMessages(_G.ServerMessages)
    else
        displayMessages(_G.AllServerMessages)
    end
end

ServerTab.MouseButton1Click:Connect(function()
    _G.ChatMode = "Server"
    ServerTab.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    AllServerTab.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
    displayMessages(_G.ServerMessages)
end)

AllServerTab.MouseButton1Click:Connect(function()
    _G.ChatMode = "ALL-Server"
    AllServerTab.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    ServerTab.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
    displayMessages(_G.AllServerMessages)
end)

spawn(function()
    local chatEvent = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
    if chatEvent then
        local onMessageDoneFiltering = chatEvent:FindFirstChild("OnMessageDoneFiltering")
        if onMessageDoneFiltering then
            onMessageDoneFiltering.OnClientEvent:Connect(function(messageData)
                if messageData and messageData.FromSpeaker and messageData.Message then
                    addMessage(messageData.FromSpeaker, messageData.Message)
                end
            end)
        end
    end
end)

local ChatInput = Instance.new("TextBox")
ChatInput.Size = UDim2.new(0, 260, 0, 30)
ChatInput.Position = UDim2.new(0, 20, 0, 640)
ChatInput.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
ChatInput.Text = ""
ChatInput.TextColor3 = Color3.fromRGB(255, 255, 255)
ChatInput.PlaceholderText = "Введите сообщение..."
ChatInput.Font = Enum.Font.SourceSans
ChatInput.TextSize = 14
ChatInput.Parent = ScrollFrame
local ChatInputCorner = Instance.new("UICorner")
ChatInputCorner.CornerRadius = UDim.new(0, 6)
ChatInputCorner.Parent = ChatInput

local EnterButton = Instance.new("TextButton")
EnterButton.Size = UDim2.new(0, 70, 0, 30)
EnterButton.Position = UDim2.new(0, 290, 0, 640)
EnterButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
EnterButton.Text = "Enter"
EnterButton.TextColor3 = Color3.fromRGB(255, 255, 255)
EnterButton.Font = Enum.Font.SourceSansBold
EnterButton.TextSize = 11
EnterButton.Parent = ScrollFrame
local EnterCorner = Instance.new("UICorner")
EnterCorner.CornerRadius = UDim.new(0, 6)
EnterCorner.Parent = EnterButton

-- Мгновенный захват
local InstantInteractButton = Instance.new("TextButton")
InstantInteractButton.Size = UDim2.new(0, 180, 0, 30)
InstantInteractButton.Position = UDim2.new(0, 20, 0, 680)
InstantInteractButton.BackgroundColor3 = Color3.fromRGB(0, 200, 200)
InstantInteractButton.Text = "⚡ Мгновенный захват: Выкл"
InstantInteractButton.TextColor3 = Color3.fromRGB(255, 255, 255)
InstantInteractButton.Font = Enum.Font.SourceSansBold
InstantInteractButton.TextSize = 11
InstantInteractButton.Parent = ScrollFrame

local InstantInteractCorner = Instance.new("UICorner")
InstantInteractCorner.CornerRadius = UDim.new(0, 6)
InstantInteractCorner.Parent = InstantInteractButton

local function startInstantInteract()
    for _, prompt in ipairs(workspace:GetDescendants()) do
        if prompt:IsA("ProximityPrompt") then
            pcall(function()
                prompt.HoldDuration = 0
            end)
        end
    end
    
    _G.InstantInteractConnection = workspace.DescendantAdded:Connect(function(descendant)
        if not _G.InstantInteractEnabled then return end
        
        if descendant:IsA("ProximityPrompt") then
            pcall(function()
                descendant.HoldDuration = 0
            end)
        end
    end)
end

local function stopInstantInteract()
    if _G.InstantInteractConnection then
        _G.InstantInteractConnection:Disconnect()
        _G.InstantInteractConnection = nil
    end
end

InstantInteractButton.MouseButton1Click:Connect(function()
    _G.InstantInteractEnabled = not _G.InstantInteractEnabled
    
    if _G.InstantInteractEnabled then
        InstantInteractButton.Text = "⚡ Мгновенный захват: Вкл"
        InstantInteractButton.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
        startInstantInteract()
    else
        InstantInteractButton.Text = "⚡ Мгновенный захват: Выкл"
        InstantInteractButton.BackgroundColor3 = Color3.fromRGB(0, 200, 200)
        stopInstantInteract()
    end
end)

-- Автопризаход
local AutoRejoinButton = Instance.new("TextButton")
AutoRejoinButton.Size = UDim2.new(0, 180, 0, 30)
AutoRejoinButton.Position = UDim2.new(0, 20, 0, 715)
AutoRejoinButton.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
AutoRejoinButton.Text = "🔄 Автопризаход"
AutoRejoinButton.TextColor3 = Color3.fromRGB(255, 255, 255)
AutoRejoinButton.Font = Enum.Font.SourceSansBold
AutoRejoinButton.TextSize = 12
AutoRejoinButton.Parent = ScrollFrame

local AutoRejoinCorner = Instance.new("UICorner")
AutoRejoinCorner.CornerRadius = UDim.new(0, 6)
AutoRejoinCorner.Parent = AutoRejoinButton

AutoRejoinButton.MouseButton1Click:Connect(function()
    AutoRejoinButton.Text = "⏳ Перезаход..."
    AutoRejoinButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    autoRejoin()
end)

-- Автоскрипт
local AutoScriptButton = Instance.new("TextButton")
AutoScriptButton.Size = UDim2.new(0, 180, 0, 30)
AutoScriptButton.Position = UDim2.new(0, 20, 0, 750)
AutoScriptButton.BackgroundColor3 = Color3.fromRGB(150, 0, 255)
AutoScriptButton.Text = "🤖 Автоскрипт"
AutoScriptButton.TextColor3 = Color3.fromRGB(255, 255, 255)
AutoScriptButton.Font = Enum.Font.SourceSansBold
AutoScriptButton.TextSize = 12
AutoScriptButton.Parent = ScrollFrame

local AutoScriptCorner = Instance.new("UICorner")
AutoScriptCorner.CornerRadius = UDim.new(0, 6)
AutoScriptCorner.Parent = AutoScriptButton

AutoScriptButton.MouseButton1Click:Connect(function()
    AutoScriptButton.Text = "⏳ Загрузка..."
    AutoScriptButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    
    spawn(function()
        local success, err = pcall(function()
            loadstring(game:HttpGet("https://api.luarmor.net/files/v4/loaders/5857a6cfae3b902eb3c2dff7cdbf173b.lua"))()
        end)
        
        if success then
            AutoScriptButton.Text = "✅ Загружено!"
            AutoScriptButton.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
            wait(2)
            AutoScriptButton.Text = "🤖 Автоскрипт"
            AutoScriptButton.BackgroundColor3 = Color3.fromRGB(150, 0, 255)
        else
            AutoScriptButton.Text = "❌ Ошибка"
            AutoScriptButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
            wait(2)
            AutoScriptButton.Text = "🤖 Автоскрипт"
            AutoScriptButton.BackgroundColor3 = Color3.fromRGB(150, 0, 255)
            autoRejoin()
        end
    end)
end)

-- Автору
local AuthorButton = Instance.new("TextButton")
AuthorButton.Size = UDim2.new(0, 180, 0, 30)
AuthorButton.Position = UDim2.new(0, 20, 0, 785)
AuthorButton.BackgroundColor3 = Color3.fromRGB(255, 150, 0)
AuthorButton.Text = "👤 Автору"
AuthorButton.TextColor3 = Color3.fromRGB(255, 255, 255)
AuthorButton.Font = Enum.Font.SourceSansBold
AuthorButton.TextSize = 12
AuthorButton.Parent = ScrollFrame

local AuthorCorner = Instance.new("UICorner")
AuthorCorner.CornerRadius = UDim.new(0, 6)
AuthorCorner.Parent = AuthorButton

local AuthorFrame = Instance.new("Frame")
AuthorFrame.Size = UDim2.new(0, 250, 0, 150)
AuthorFrame.Position = UDim2.new(0.5, -125, 0.5, -75)
AuthorFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
AuthorFrame.BorderSizePixel = 0
AuthorFrame.Visible = false
AuthorFrame.Parent = ScreenGui

local AuthorFrameCorner = Instance.new("UICorner")
AuthorFrameCorner.CornerRadius = UDim.new(0, 10)
AuthorFrameCorner.Parent = AuthorFrame

local AuthorTitle = Instance.new("TextLabel")
AuthorTitle.Size = UDim2.new(1, 0, 0, 30)
AuthorTitle.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
AuthorTitle.Text = "Автор"
AuthorTitle.TextColor3 = Color3.fromRGB(255, 150, 0)
AuthorTitle.Font = Enum.Font.SourceSansBold
AuthorTitle.TextSize = 16
AuthorTitle.Parent = AuthorFrame

local AuthorName = Instance.new("TextLabel")
AuthorName.Size = UDim2.new(1, 0, 0, 40)
AuthorName.Position = UDim2.new(0, 0, 0, 40)
AuthorName.BackgroundTransparency = 1
AuthorName.Text = "woron721"
AuthorName.TextColor3 = Color3.fromRGB(255, 255, 255)
AuthorName.Font = Enum.Font.SourceSansBold
AuthorName.TextSize = 18
AuthorName.Parent = AuthorFrame

local FriendRequestButton = Instance.new("TextButton")
FriendRequestButton.Size = UDim2.new(0, 200, 0, 35)
FriendRequestButton.Position = UDim2.new(0, 25, 0, 90)
FriendRequestButton.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
FriendRequestButton.Text = "🤝 Отправить запрос на друзья"
FriendRequestButton.TextColor3 = Color3.fromRGB(255, 255, 255)
FriendRequestButton.Font = Enum.Font.SourceSansBold
FriendRequestButton.TextSize = 12
FriendRequestButton.Parent = AuthorFrame

local FriendRequestCorner = Instance.new("UICorner")
FriendRequestCorner.CornerRadius = UDim.new(0, 6)
FriendRequestCorner.Parent = FriendRequestButton

FriendRequestButton.MouseButton1Click:Connect(function()
    print("Запрос на друзья: woron721")
    FriendRequestButton.Text = "✅ Запрос отправлен!"
    FriendRequestButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
end)

local CloseAuthorButton = Instance.new("TextButton")
CloseAuthorButton.Size = UDim2.new(0, 30, 0, 30)
CloseAuthorButton.Position = UDim2.new(1, -35, 0, 5)
CloseAuthorButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
CloseAuthorButton.Text = "X"
CloseAuthorButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseAuthorButton.Font = Enum.Font.SourceSansBold
CloseAuthorButton.TextSize = 16
CloseAuthorButton.Parent = AuthorFrame

local CloseAuthorCorner = Instance.new("UICorner")
CloseAuthorCorner.CornerRadius = UDim.new(0, 15)
CloseAuthorCorner.Parent = CloseAuthorButton

CloseAuthorButton.MouseButton1Click:Connect(function()
    AuthorFrame.Visible = false
end)

AuthorButton.MouseButton1Click:Connect(function()
    AuthorFrame.Visible = not AuthorFrame.Visible
end)

-- Килл-платформа
local KillPlatformButton = Instance.new("TextButton")
KillPlatformButton.Size = UDim2.new(0, 180, 0, 30)
KillPlatformButton.Position = UDim2.new(0, 20, 0, 820)
KillPlatformButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
KillPlatformButton.Text = "☠️ Килл-платформа: Выкл"
KillPlatformButton.TextColor3 = Color3.fromRGB(255, 255, 255)
KillPlatformButton.Font = Enum.Font.SourceSansBold
KillPlatformButton.TextSize = 11
KillPlatformButton.Parent = ScrollFrame

local KillPlatformCorner = Instance.new("UICorner")
KillPlatformCorner.CornerRadius = UDim.new(0, 6)
KillPlatformCorner.Parent = KillPlatformButton

local function startSelecting()
    _G.SelectingPart = true
    SelectButton.Text = "🎯 Наведи"
    SelectButton.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
end

local function stopSelecting()
    _G.SelectingPart = false
    SelectButton.Text = "🎯 Выбрать"
    SelectButton.BackgroundColor3 = Color3.fromRGB(0, 100, 255)
    
    if _G.SelectionBox then
        _G.SelectionBox:Destroy()
        _G.SelectionBox = nil
    end
    _G.HighlightedPart = nil
end

local function selectPart(part)
    if not part or not part:IsA("BasePart") then return end
    
    local connection = part.Touched:Connect(function(hit)
        if not _G.KillPlatformEnabled then return end
        
        local hitCharacter = hit.Parent
        if hitCharacter then
            local humanoid = hitCharacter:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health > 0 then
                humanoid.Health = 0
                print("Убит: " .. (hitCharacter.Name or "Неизвестный"))
            end
        end
    end)
    
    table.insert(_G.KillPlatformConnections, connection)
    
    local confirmBox = Instance.new("SelectionBox")
    confirmBox.Adornee = part
    confirmBox.Color3 = Color3.fromRGB(0, 255, 0)
    confirmBox.LineThickness = 0.15
    confirmBox.Parent = ScreenGui
    
    spawn(function()
        wait(0.5)
        confirmBox:Destroy()
    end)
end

RunService.RenderStepped:Connect(function()
    if not _G.SelectingPart then
        if _G.SelectionBox then
            _G.SelectionBox:Destroy()
            _G.SelectionBox = nil
        end
        return
    end
    
    local mouse = LocalPlayer:GetMouse()
    local target = mouse.Target
    
    if target and target:IsA("BasePart") and not target:IsDescendantOf(LocalPlayer.Character) then
        if _G.HighlightedPart ~= target then
            if _G.SelectionBox then
                _G.SelectionBox:Destroy()
            end
            
            local box = Instance.new("SelectionBox")
            box.Adornee = target
            box.Color3 = Color3.fromRGB(0, 100, 255)
            box.LineThickness = 0.15
            box.Parent = ScreenGui
            
            _G.SelectionBox = box
            _G.HighlightedPart = target
        end
    else
        if _G.SelectionBox then
            _G.SelectionBox:Destroy()
            _G.SelectionBox = nil
            _G.HighlightedPart = nil
        end
    end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if not _G.SelectingPart then return end
    
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        local mouse = LocalPlayer:GetMouse()
        local target = mouse.Target
        
        if target and target:IsA("BasePart") and not target:IsDescendantOf(LocalPlayer.Character) then
            selectPart(target)
            stopSelecting()
        end
    end
end)

SelectButton.MouseButton1Click:Connect(function()
    if _G.SelectingPart then
        stopSelecting()
    else
        startSelecting()
    end
end)

KillPlatformButton.MouseButton1Click:Connect(function()
    _G.KillPlatformEnabled = not _G.KillPlatformEnabled
    
    if _G.KillPlatformEnabled then
        KillPlatformButton.Text = "☠️ Килл-платформа: Вкл"
        KillPlatformButton.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
        SelectButton.Visible = true
    else
        KillPlatformButton.Text = "☠️ Килл-платформа: Выкл"
        KillPlatformButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        SelectButton.Visible = false
        
        for _, conn in ipairs(_G.KillPlatformConnections) do
            conn:Disconnect()
        end
        _G.KillPlatformConnections = {}
        
        stopSelecting()
    end
end)

-- Fullbright
local function toggleFullbright()
    _G.FullbrightEnabled = not _G.FullbrightEnabled
    if _G.FullbrightEnabled then
        FullbrightToggle.Text = "FB: Вкл"
        FullbrightToggle.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.ColorShift_Bottom = Color3.fromRGB(255, 255, 255)
        Lighting.ColorShift_Top = Color3.fromRGB(255, 255, 255)
    else
        FullbrightToggle.Text = "FB: Выкл"
        FullbrightToggle.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 10000
        Lighting.GlobalShadows = true
        Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
        Lighting.Ambient = Color3.fromRGB(128, 128, 128)
    end
end

FullbrightToggle.MouseButton1Click:Connect(toggleFullbright)

-- Ноу клип
local function disableNearbyCollisions()
    local character = LocalPlayer.Character
    if not character then return end
    local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
    if not humanoidRootPart then return end
    for _, part in ipairs(character:GetChildren()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
    local nearbyParts = workspace:GetPartsInPart(humanoidRootPart)
    for _, part in ipairs(nearbyParts) do
        if part ~= humanoidRootPart and part:IsA("BasePart") and part.CanCollide and not part:IsDescendantOf(character) then
            part.CanCollide = false
            table.insert(_G.DisabledParts, part)
        end
    end
end

local function restoreAllCollisions()
    for _, part in ipairs(_G.DisabledParts) do
        if part and part.Parent then
            part.CanCollide = true
        end
    end
    _G.DisabledParts = {}
    local character = LocalPlayer.Character
    if character then
        local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
        if humanoidRootPart then
            humanoidRootPart.CanCollide = true
        end
    end
end

local function startClipLoop()
    if _G.ClipLoopActive then return end
    _G.ClipLoopActive = true
    spawn(function()
        while _G.ClipEnabled do
            wait(0.01)
            disableNearbyCollisions()
        end
        restoreAllCollisions()
        _G.ClipLoopActive = false
    end)
end

NoClipToggle.MouseButton1Click:Connect(function()
    _G.ClipEnabled = not _G.ClipEnabled
    if _G.ClipEnabled then
        NoClipToggle.Text = "Ноу клип: Вкл"
        NoClipToggle.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
        _G.DisabledParts = {}
        local character = LocalPlayer.Character
        if character then
            for _, part in ipairs(character:GetChildren()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
        startClipLoop()
    else
        NoClipToggle.Text = "Ноу клип: Выкл"
        NoClipToggle.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
        restoreAllCollisions()
    end
end)

-- ===== ГРАВИТАЦИЯ (НОВАЯ ЛОГИКА) =====

local function calculateJumpPower(gravity)
    if gravity == 0 then return 0 end
    local standardGravity = 196.2
    local standardJumpPower = 50
    local jumpPower = (standardGravity / gravity) * standardJumpPower
    if jumpPower < 0 then jumpPower = 0
    elseif jumpPower > 1000 then jumpPower = 1000 end
    return math.floor(jumpPower * 10) / 10
end

local function updateJumpInfo(gravity)
    local numGravity = tonumber(gravity)
    if numGravity and numGravity > 0 then
        JumpInfoValue.Text = tostring(calculateJumpPower(numGravity))
        JumpInfoValue.TextColor3 = Color3.fromRGB(0, 255, 0)
    elseif numGravity == 0 then
        JumpInfoValue.Text = "0"
        JumpInfoValue.TextColor3 = Color3.fromRGB(255, 255, 0)
    else
        JumpInfoValue.Text = "Ошибка"
        JumpInfoValue.TextColor3 = Color3.fromRGB(255, 0, 0)
    end
end

local function setGravity(value, autoJump)
    local numValue = tonumber(value)
    if numValue and numValue >= 0 then
        workspace.Gravity = numValue
        _G.SavedGravity = numValue
        updateJumpInfo(numValue)
        if autoJump then
            local autoJumpPower = calculateJumpPower(numValue)
            JumpInput.Text = tostring(autoJumpPower)
            setJumpPower(autoJumpPower)
        end
        return true
    end
    return false
end

local function setJumpPower(value)
    local numValue = tonumber(value)
    if numValue and numValue >= 0 then
        _G.SavedJumpPower = numValue
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                if numValue == 0 then
                    humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
                    humanoid.JumpPower = 0
                    humanoid.JumpHeight = 0
                else
                    humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
                    humanoid.JumpPower = numValue
                    humanoid.JumpHeight = numValue / 10
                end
            end
        end
        return true
    end
    return false
end

local function applyAllSettings()
    setGravity(GravityInput.Text, false)
    setJumpPower(JumpInput.Text)
end

ApplyButton.MouseButton1Click:Connect(applyAllSettings)

GravityInput:GetPropertyChangedSignal("Text"):Connect(function()
    updateJumpInfo(GravityInput.Text)
end)

GravityInput.FocusLost:Connect(function(enterPressed)
    if enterPressed then setGravity(GravityInput.Text, true) end
end)

JumpInput.FocusLost:Connect(function(enterPressed)
    if enterPressed then setJumpPower(JumpInput.Text) end
end)

LowGrav.MouseButton1Click:Connect(function()
    GravityInput.Text = "1"
    setGravity(1, true)
end)

NormalGrav.MouseButton1Click:Connect(function()
    GravityInput.Text = "196.2"
    setGravity(196.2, true)
end)

HighGrav.MouseButton1Click:Connect(function()
    GravityInput.Text = "500"
    setGravity(500, true)
end)

ResetButton.MouseButton1Click:Connect(function()
    GravityInput.Text = "196.2"
    JumpInput.Text = "50"
    _G.SavedGravity = nil
    _G.SavedJumpPower = nil
    _G.GravityHoldActive = false
    _G.GravityHoldValue = nil
    HoldToggle.Text = "🔒 Держать: Выкл"
    HoldToggle.BackgroundColor3 = Color3.fromRGB(150, 100, 0)
    workspace.Gravity = 196.2
    updateJumpInfo(196.2)
    local character = LocalPlayer.Character
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
            humanoid.JumpPower = 50
            humanoid.JumpHeight = 7.2
        end
    end
    restoreAllCollisions()
end)

EnterButton.MouseButton1Click:Connect(function()
    sendChatMessage(ChatInput.Text)
    addMessage(LocalPlayer.Name, ChatInput.Text)
end)

-- Открытие/закрытие меню
local menuOpen = false
local function toggleMenu()
    menuOpen = not menuOpen
    if menuOpen then
        Frame:TweenPosition(UDim2.new(0.5, -190, 0, 0), "Out", "Quad", 0.3)
        ToggleButton.Text = "▲ Закрыть"
    else
        Frame:TweenPosition(UDim2.new(0.5, -190, 0, -580), "In", "Quad", 0.3)
        ToggleButton.Text = "▼ Меню"
    end
end

ToggleButton.MouseButton1Click:Connect(toggleMenu)

-- Спавн
LocalPlayer.CharacterAdded:Connect(function(character)
    local humanoid = character:WaitForChild("Humanoid")
    if _G.SavedGravity and _G.GravityHoldActive then
        workspace.Gravity = _G.SavedGravity
        updateJumpInfo(_G.SavedGravity)
    end
    if _G.SavedJumpPower then
        if _G.SavedJumpPower == 0 then
            humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
            humanoid.JumpPower = 0
            humanoid.JumpHeight = 0
        else
            humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
            humanoid.JumpPower = _G.SavedJumpPower
            humanoid.JumpHeight = _G.SavedJumpPower / 10
        end
    end
    if not _G.ClipEnabled then
        restoreAllCollisions()
    end
end)

-- Автопризаход при ошибке
spawn(function()
    while true do
        wait(1)
        if not _G.GravityMenu or not _G.GravityMenu.Parent then
            autoRejoin()
            break
        end
    end
end)

-- Применяем сохранённые настройки (только если "Держать" был включён)
if _G.SavedGravity and _G.GravityHoldActive then
    setGravity(_G.SavedGravity, false)
else
    updateJumpInfo(196.2)
end

if _G.SavedJumpPower then
    setJumpPower(_G.SavedJumpPower)
end

print("BlazeHub v87 загружен!")
print("Автор: woron721")
print("Гравитация: не мешает другим скриптам, пока не нажал Enter или 'Держать'")
