-- [[ RIVALS HYBRID DOMINATOR V10 ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- 1. КОНФИГ
_G.Settings = {
    Aimbot = true,
    AimSmooth = 0.2,
    Trigger = true,
    Hitboxes = true,
    HitboxSize = 6,
    WallCheck = true,
    TeamCheck = true,
    Visible = true
}

-- [ ФУНКЦИЯ ПРОВЕРКИ СТЕН (УПРОЩЕННАЯ) ]
local function IsVisible(part)
    if not _G.Settings.WallCheck then return true end
    local char = LocalPlayer.Character
    if not char then return false end
    
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {char, Camera}
    
    local result = workspace:Raycast(Camera.CFrame.Position, (part.Position - Camera.CFrame.Position).Unit * 500, params)
    
    if result and result.Instance:IsDescendantOf(part.Parent) then
        return true
    end
    return false
end

-- [ ПОИСК ЦЕЛИ ]
local function GetTarget()
    local closest = nil
    local dist = math.huge
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Head") then
            if _G.Settings.TeamCheck and plr.Team == LocalPlayer.Team then continue end
            local head = plr.Character.Head
            local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
            if onScreen and IsVisible(head) then
                local magnitude = (Vector2.new(pos.X, pos.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
                if magnitude < dist then
                    dist = magnitude
                    closest = head
                end
            end
        end
    end
    return closest
end

-- 2. СОЗДАНИЕ ГИБРИДНОГО МЕНЮ (ИЗ V6)
local ScreenGui = Instance.new("ScreenGui", game:GetService("CoreGui"))
local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 200, 0, 280)
MainFrame.Position = UDim2.new(0.05, 0, 0.3, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.Active = true
MainFrame.Draggable = true

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 30)
Title.Text = "BURGER HYBRID V10"
Title.TextColor3 = Color3.new(1,1,1)
Title.BackgroundColor3 = Color3.fromRGB(40, 40, 40)

local function NewBtn(text, setting, y)
    local btn = Instance.new("TextButton", MainFrame)
    btn.Size = UDim2.new(0.9, 0, 0, 35)
    btn.Position = UDim2.new(0.05, 0, 0, 40 + y)
    btn.Text = text
    btn.BackgroundColor3 = _G.Settings[setting] and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(50, 50, 50)
    btn.TextColor3 = Color3.new(1,1,1)
    
    btn.MouseButton1Click:Connect(function()
        _G.Settings[setting] = not _G.Settings[setting]
        btn.BackgroundColor3 = _G.Settings[setting] and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(50, 50, 50)
    end)
end

NewBtn("AIMBOT (Head)", "Aimbot", 0)
NewBtn("SMART TRIGGER", "Trigger", 40)
NewBtn("BIG HEADS", "Hitboxes", 80)
NewBtn("WALL CHECK", "WallCheck", 120)
NewBtn("TEAM CHECK", "TeamCheck", 160)

-- Мобильная кнопка скрытия
local MobBtn = Instance.new("TextButton", ScreenGui)
MobBtn.Size = UDim2.new(0, 50, 0, 50)
MobBtn.Position = UDim2.new(0, 10, 0.4, 0)
MobBtn.Text = "H"
MobBtn.BackgroundColor3 = Color3.fromRGB(100, 0, 0)
Instance.new("UICorner", MobBtn)
MobBtn.MouseButton1Click:Connect(function() MainFrame.Visible = not MainFrame.Visible end)

-- 3. ОСНОВНОЙ ЦИКЛ (АИМ + ХИТБОКС + ТРИГГЕР)
RunService.RenderStepped:Connect(function()
    -- Аимбот (зажми правую кнопку мыши или экранную кнопку)
    if _G.Settings.Aimbot and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local target = GetTarget()
        if target then
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, target.Position), _G.Settings.AimSmooth)
        end
    end

    -- Хитбоксы и Триггер
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Head") then
            local head = plr.Character.Head
            
            -- Увеличение головы
            if _G.Settings.Hitboxes then
                head.Size = Vector3.new(_G.Settings.HitboxSize, _G.Settings.HitboxSize, _G.Settings.HitboxSize)
                head.Transparency = 0.6
                head.CanCollide = false
            else
                head.Size = Vector3.new(1.2, 1.2, 1.2)
                head.Transparency = 0
            end
        end
    end

    -- Логика Триггера
    if _G.Settings.Trigger and Mouse.Target then
        local hit = Mouse.Target
        if hit.Parent:FindFirstChild("Humanoid") and hit.Parent.Name ~= LocalPlayer.Name then
            local targetPlayer = Players:GetPlayerFromCharacter(hit.Parent)
            if targetPlayer then
                if _G.Settings.TeamCheck and targetPlayer.Team == LocalPlayer.Team then return end
                if IsVisible(hit) then
                    if mouse1click then mouse1click() elseif tap then tap() end
                end
            end
        end
    end
end)

