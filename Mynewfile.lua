-- =====================================================================
-- НАСТРОЙКА ИКОНКИ МЕНЮ И СИСТЕМЫ СОХРАНЕНИЯ
-- =====================================================================
local ICON_IMAGE_ID = "rbxassetid://6031075931" 
local FILE_NAME = "MyCustomMenuSettings.txt"
local HttpService = game:GetService("HttpService")

_G.MenuSettings = {
    MegaWallhop = false,
    FlingEnabled = false,
    GodModeSim = false,
    FruitFinderHop = false,
    AutoCollectFruits = false,
    SkinwalkerESP = false -- Новая настройка
}

local function saveSettings()
    if writefile then writefile(FILE_NAME, HttpService:JSONEncode(_G.MenuSettings)) end
end

local function loadSettings()
    if readfile and isfile and isfile(FILE_NAME) then
        local success, data = pcall(function() return HttpService:JSONDecode(readfile(FILE_NAME)) end)
        if success and type(data) == "table" then
            for k, v in pairs(data) do _G.MenuSettings[k] = v end
        end
    end
end
loadSettings()

-- =====================================================================
-- 1. ИНИЦИАЛИЗАЦИЯ ИНТЕРФЕЙСА «ИЗ ВОЗДУХА»
-- =====================================================================
local CoreGui = game:GetService("CoreGui")
local runService = game:GetService("RunService")
local userInputService = game:GetService("UserInputService")
local teleportService = game:GetService("TeleportService")
local players = game:GetService("Players")
local localPlayer = players.LocalPlayer
local camera = workspace.CurrentCamera

if CoreGui:FindFirstChild("SavedMegaMenuGui") then CoreGui.SavedMegaMenuGui:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SavedMegaMenuGui"
ScreenGui.Parent = CoreGui

local IconButton = Instance.new("ImageButton")
IconButton.Name = "MegaMenuIcon"
IconButton.Parent = ScreenGui
IconButton.Size = UDim2.new(0, 70, 0, 70)
IconButton.Position = UDim2.new(0, 30, 0, 30)
IconButton.Image = ICON_IMAGE_ID
IconButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
IconButton.BorderSizePixel = 0
IconButton.ZIndex = 100

local IconCorner = Instance.new("UICorner")
IconCorner.CornerRadius = UDim.new(1, 0)
IconCorner.Parent = IconButton

local MainPanel = Instance.new("Frame")
MainPanel.Name = "MainPanel"
MainPanel.Parent = ScreenGui
MainPanel.Size = UDim2.new(0, 280, 0, 380) -- Немного увеличили высоту под 6 кнопок
MainPanel.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
MainPanel.BorderSizePixel = 0
MainPanel.Visible = false
MainPanel.ClipsDescendants = true

local PanelCorner = Instance.new("UICorner")
PanelCorner.CornerRadius = UDim.new(0, 14)
PanelCorner.Parent = MainPanel

local Title = Instance.new("TextLabel")
Title.Parent = MainPanel
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
Title.Text = "★ ULTIMATE MOD-MENU ★"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 16
Title.Font = Enum.Font.SourceSansBold

local ScrollList = Instance.new("ScrollingFrame")
ScrollList.Parent = MainPanel
ScrollList.Size = UDim2.new(1, -20, 1, -50)
ScrollList.Position = UDim2.new(0, 10, 0, 45)
ScrollList.BackgroundTransparency = 1
ScrollList.BorderSizePixel = 0
ScrollList.CanvasSize = UDim2.new(0, 0, 0, 460)
ScrollList.ScrollBarThickness = 4

local ListLayout = Instance.new("UIListLayout")
ListLayout.Parent = ScrollList
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Padding = UDim.new(0, 8)

local function createToggle(settingKey, name, description, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -5, 0, 50)
    Frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Frame.Parent = ScrollList
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 6)
    Corner.Parent = Frame
    
    local TextLabel = Instance.new("TextLabel")
    TextLabel.Size = UDim2.new(0.65, 0, 1, 0)
    TextLabel.Position = UDim2.new(0, 10, 0, 0)
    TextLabel.Text = name .. "\n" .. description
    TextLabel.TextColor3 = Color3.fromRGB(230, 230, 230)
    TextLabel.TextSize = 13
    TextLabel.TextXAlignment = Enum.TextXAlignment.Left
    TextLabel.BackgroundTransparency = 1
    TextLabel.Font = Enum.Font.SourceSans
    
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(0.25, 0, 0.7, 0)
    Button.Position = UDim2.new(0.7, 0, 0.15, 0)
    
    if _G.MenuSettings[settingKey] then
        Button.BackgroundColor3 = Color3.fromRGB(70, 240, 70)
        Button.Text = "ВКЛ"
        task.spawn(function() callback(true) end)
    else
        Button.BackgroundColor3 = Color3.fromRGB(240, 70, 70)
        Button.Text = "ВЫКЛ"
    end
    
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    Button.Font = Enum.Font.SourceSansBold
    Button.TextSize = 14
    Button.Parent = Frame
    
    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 6)
    BtnCorner.Parent = Button
    
    Button.MouseButton1Click:Connect(function()
        _G.MenuSettings[settingKey] = not _G.MenuSettings[settingKey]
        saveSettings()
        if _G.MenuSettings[settingKey] then
            Button.BackgroundColor3 = Color3.fromRGB(70, 240, 70)
            Button.Text = "ВКЛ"
        else
            Button.BackgroundColor3 = Color3.fromRGB(240, 70, 70)
            Button.Text = "ВЫКЛ"
        end
        callback(_G.MenuSettings[settingKey])
    end)
end

-- =====================================================================
-- 2. СИСТЕМА ПЛАВНОГО ПЕРЕТАСКИВАНИЯ (DRAG LOGIC)
-- =====================================================================
local dragging = false
local dragInput, dragStart, startPos

local function updateDrag(input)
    local delta = input.Position - dragStart
    IconButton.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    if MainPanel.Visible then
        MainPanel.Position = UDim2.new(IconButton.Position.X.Scale, IconButton.Position.X.Offset, IconButton.Position.Y.Scale, IconButton.Position.Y.Offset + 80)
    end
end

IconButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = IconButton.Position
        input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
    end
end)

IconButton.InputChanged:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end end)
userInputService.InputChanged:Connect(function(input) if input == dragInput and dragging then updateDrag(input) end end)
IconButton.MouseButton1Click:Connect(function() if not dragging then MainPanel.Position = UDim2.new(IconButton.Position.X.Scale, IconButton.Position.X.Offset, IconButton.Position.Y.Scale, IconButton.Position.Y.Offset + 80); MainPanel.Visible = not MainPanel.Visible end end)

-- =====================================================================
-- 3. ПОДКЛЮЧЕНИЕ ФУНКЦИЙ ЧИТА
-- =====================================================================

-- [ФУНКЦИЯ 1]: TOWER AUTOMATIC WALLHOP
local sideToggle = true
local lastJumpTime = 0
runService.RenderStepped:Connect(function()
    if not _G.MenuSettings.MegaWallhop then return end
    local character = localPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if humanoid and root then
        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        rayParams.FilterDescendantsInstances = {character}
        local raycastResult = workspace:Raycast(root.Position, root.CFrame.LookVector * 2.5, rayParams)
        if raycastResult and raycastResult.Instance and raycastResult.Instance.CanCollide then
            if tick() - lastJumpTime >= 0.08 then
                lastJumpTime = tick()
                local targetAngle = sideToggle and 135 or 225
                sideToggle = not sideToggle
                local alignCFrame = CFrame.lookAt(Vector3.new(0,0,0), raycastResult.Normal) * CFrame.Angles(0, math.rad(targetAngle), 0)
                camera.CFrame = CFrame.new(camera.CFrame.Position) * alignCFrame.Rotation
                root.CFrame = CFrame.new(root.Position) * alignCFrame.Rotation
                humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end
end)
createToggle("MegaWallhop", "Tower Auto-Hop", "Самонаведение камеры на стены башни", function() end)

-- [ФУНКЦИЯ 2]: FLING PEOPLES
runService.Heartbeat:Connect(function()
    if not _G.MenuSettings.FlingEnabled then return end
    local character = localPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if root then root.Velocity = Vector3.new(9999, 9999, 9999) end
end)
createToggle("FlingEnabled", "Fling People", "Толкает игроков с бешеной силой", function() end)

-- [ФУНКЦИЯ 3]: INF HEALTH / SANITY
task.spawn(function()
    while task.wait(0.5) do
        if _G.MenuSettings.GodModeSim then
            local char = localPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then hum.Health = hum.MaxHealth end
            local stats = localPlayer:FindFirstChild("leaderstats") or localPlayer:FindFirstChild("Data")
            if stats then
                local sanity = stats:FindFirstChild("Sanity") or stats:FindFirstChild("Health")
                if sanity and (sanity:IsA("NumberValue") or sanity:IsA("IntValue")) then sanity.Value = 100 end
            end
        end
    end
end)
createToggle("GodModeSim", "Inf Health/Sanity", "Замораживает ХП и Рассудок", function() end)

-- [ФУНКЦИЯ 4]: ANIMAL HOSPITAL - SKINWALKER & ANOMALY ESP (Новинка!)
runService.RenderStepped:Connect(function()
if not _G.MenuSettings.SkinwalkerESP then return end
-- Сканируем workspace на наличие NPC животных или зараженных игроков
for _, model in ipairs(workspace:GetChildren()) do
-- Проверяем, что это живое существо (у него есть Humanoid), но это не наш персонаж
if model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") and model ~= localPlayer.Character then
local isSkinwalker = false
local name = string.lower(model.Name)
-- Проверка 1: По названию модели/аномалии
if string.find(name, "skinwalker") or string.find(name, "anomaly") or string.find(name, "infected") or string.find(name, "monster") then
isSkinwalker = true
end
-- Проверка 2: По скрытым внутренним значениям (Value), которые часто используют разработчики таких игр
for _, child in ipairs(model:GetDescendants()) do
if child:IsA("StringValue") or child:IsA("BoolValue") then
local valName = string.lower(child.Name)
if string.find(valName, "role") and string.find(string.lower(tostring(child.Value)), "skinwalker") or valName == "isinfected" and child.Value == true then
isSkinwalker = true
break
end
end
end
-- Если это Скинвокер — вешаем на него яркую КРАСНУЮ подсветку сквозь стены
if isSkinwalker then
local highlight = model:FindFirstChild("SkinwalkerESP_Highlight")
if not highlight then
highlight = Instance.new("Highlight")
highlight.Name = "SkinwalkerESP_Highlight"
highlight.FillColor = Color3.fromRGB(255, 0, 0) -- Красный цвет внутри
highlight.OutlineColor = Color3.fromRGB(255, 255, 255) -- Белая обводка
highlight.FillTransparency = 0.4
highlight.Parent = model
end
end
end
end
end)
-- Очистка подсветки, если функцию выключили
createToggle("SkinwalkerESP", "Skinwalker ESP", "Подсвечивает ТОЛЬКО Скинвокеров красным", function(state)
if not state then
for _, model in ipairs(workspace:GetChildren()) do
if model:IsA("Model") and model:FindFirstChild("SkinwalkerESP_Highlight") then
model.SkinwalkerESP_Highlight:Destroy()
end
end
end
end)
-- [ФУНКЦИЯ 5]: BLOX FRUITS - SMART FRUIT GRABBER
local originalPosition = nil
task.spawn(function()
while task.wait(1) do
if _G.MenuSettings.AutoCollectFruits then
local character = localPlayer.Character
local root = character and character:FindFirstChild("HumanoidRootPart")
if root then
for _, object in ipairs(workspace:GetChildren()) do
if object:IsA("Tool") and string.find(string.lower(object.Name), "fruit") then
local fruitHandle = object:FindFirstChild("Handle")
if fruitHandle then
if not originalPosition then originalPosition = root.CFrame end
root.CFrame = fruitHandle.CFrame
task.wait(0.5)
end
end
end
if originalPosition then root.CFrame = originalPosition; originalPosition = nil end
end
end
end
end)
createToggle("AutoCollectFruits", "BF Fruit Grabber", "ТП к фрукту и возвращает назад", function() end)
-- [ФУНКЦИЯ 6]: BLOX FRUITS - SMART SERVER HOP
task.spawn(function()
while task.wait(5) do
if _G.MenuSettings.FruitFinderHop then
local rareFruitFound = false
for _, object in ipairs(workspace:GetChildren()) do
if object:IsA("Tool") and string.find(string.lower(object.Name), "fruit") then
local name = string.lower(object.Name)
if string.find(name, "kitsune") or string.find(name, "leopard") or string.find(name, "dragon") or string.find(name, "dough") then
rareFruitFound = true; break
end
end
end
if not rareFruitFound then
local x = {}
for _, v in ipairs(HttpService:JSONDecode(game:HttpGet("roblox.com" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")).data) do
if v.playing < v.maxTokens and v.id ~= game.JobId then table.insert(x, v.id) end
end
if #x > 0 then teleportService:TeleportToPlaceInstance(game.PlaceId, x[math.random(1, #x)], localPlayer) end
end
end
end
end)
createToggle("FruitFinderHop", "BF Fruit Hopper", "Ищет Kitsune/Leopard по серверам", function() end)
