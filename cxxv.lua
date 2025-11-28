-- =========================================
-- Linoria UI base
-- =========================================
local repo = 'https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/'
local Library = loadstring(game:HttpGet(repo .. 'Library.lua'))()
local ThemeManager = loadstring(game:HttpGet(repo .. 'addons/ThemeManager.lua'))()
local SaveManager  = loadstring(game:HttpGet(repo .. 'addons/SaveManager.lua'))()

local Window = Library:CreateWindow({
    Title = 'CXV External',
    Center = true,
    AutoShow = true,
    TabPadding = 8,
    MenuFadeTime = 0.2
})

local Tabs = {
    Main = Window:AddTab('Main'),
    Aimbot = Window:AddTab('Aimbot'),
    Player = Window:AddTab('Player'),
    ['UI Settings'] = Window:AddTab('UI Settings'),
}

local MenuGroup = Tabs['UI Settings']:AddLeftGroupbox('Menu')
MenuGroup:AddButton('Unload', function() Library:Unload() end)
MenuGroup:AddLabel('Menu bind'):AddKeyPicker('MenuKeybind', { Default = 'End', NoUI = true, Text = 'Menu keybind' })
Library.ToggleKeybind = Options.MenuKeybind

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ 'MenuKeybind' })
ThemeManager:SetFolder('CXV')
SaveManager:SetFolder('CXV/Baseplate')
SaveManager:BuildConfigSection(Tabs['UI Settings'])
ThemeManager:ApplyToTab(Tabs['UI Settings'])
SaveManager:LoadAutoloadConfig()

-- =========================================
-- Services e variáveis
-- =========================================
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local UIS = game:GetService('UserInputService')
local Stats = game:GetService('Stats')
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local function IsAlive(plr)
    local char = plr.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass('Humanoid')
    return hum and hum.Health > 0
end

local function WorldToScreen(v3)
    local v, on = Camera:WorldToViewportPoint(v3)
    return Vector2.new(v.X, v.Y), on, v.Z
end

-- =========================================
-- ESP UI
-- =========================================
local EspGB = Tabs.Main:AddLeftGroupbox('ESP')
EspGB:AddToggle('ESP_Enable',   { Text = 'Enabled', Default = false })
EspGB:AddToggle('ESP_Box',      { Text = 'Box', Default = true })
EspGB:AddToggle('ESP_Name',     { Text = 'Name', Default = true })
EspGB:AddToggle('ESP_Health',   { Text = 'Health', Default = true })
EspGB:AddToggle('ESP_Distance', { Text = 'Distance', Default = false })
EspGB:AddToggle('ESP_Skeleton', { Text = 'Skeleton', Default = false })

-- =========================================
-- Aimbot UI
-- =========================================
local AimGB = Tabs.Aimbot:AddLeftGroupbox('Aimbot')
AimGB:AddToggle('Aimbot_Enable', { Text = 'Enable', Default = false })
AimGB:AddLabel('Bind'):AddKeyPicker('Aimbot_Key', { Default = 'Q', Mode = 'Hold', Text = 'Aimbot Key' })
AimGB:AddSlider('Aimbot_FOV', { Text = 'FOV', Default = 150, Min = 20, Max = 400, Rounding = 0 }):OnChanged(function(v) _G.AimbotFOV = v end)
AimGB:AddSlider('Aimbot_Smooth', { Text = 'Smooth', Default = 0.15, Min = 0.01, Max = 0.5, Rounding = 2 }):OnChanged(function(v) _G.AimbotSmooth = v end)
AimGB:AddDropdown('Aimbot_TargetPart', { Values = { 'Head', 'HumanoidRootPart' }, Default = 'Head', Text = 'Target Part' })

-- FOV circle (opcional)
local canDraw = pcall(function() return Drawing.new('Circle') end)
local FOVCircle
if canDraw then
    FOVCircle = Drawing.new('Circle')
    FOVCircle.Thickness = 1.5
    FOVCircle.Filled = false
    FOVCircle.Color = Color3.fromRGB(140, 180, 255)
    FOVCircle.Transparency = 1
    FOVCircle.Visible = false
end

local function UpdateFOVCircle()
    if not canDraw then return end
    local mouse = UIS:GetMouseLocation()
    FOVCircle.Position = Vector2.new(mouse.X, mouse.Y)
    FOVCircle.Radius = _G.AimbotFOV or 150
    FOVCircle.Visible = Toggles.Aimbot_Enable.Value and Options.Aimbot_Key:GetState()
end

local function GetClosestTarget()
    local mouse = UIS:GetMouseLocation()
    local closest, dist = nil, math.huge
    local maxFOV = _G.AimbotFOV or 150
    local partName = Options.Aimbot_TargetPart.Value
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and IsAlive(plr) then
            local part = plr.Character and plr.Character:FindFirstChild(partName)
            if part then
                local v, on = Camera:WorldToViewportPoint(part.Position)
                if on then
                    local mag = (Vector2.new(v.X, v.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude
                    if mag < dist and mag <= maxFOV then
                        dist = mag
                        closest = part
                    end
                end
            end
        end
    end
    return closest
end

local function AimbotStep()
    if Toggles.Aimbot_Enable.Value and Options.Aimbot_Key:GetState() then
        local targetPart = GetClosestTarget()
        if targetPart then
            local smooth = _G.AimbotSmooth or 0.15
            local currentPos = Camera.CFrame.Position
            local dir = (targetPart.Position - currentPos).Unit
            local newDir = Camera.CFrame.LookVector:Lerp(dir, smooth)
            Camera.CFrame = CFrame.new(currentPos, currentPos + newDir)
        end
    end
    UpdateFOVCircle()
end

-- =========================================
-- Player UI
-- =========================================
local PlayerGB = Tabs.Player:AddLeftGroupbox('Player')
PlayerGB:AddToggle('Player_SpeedHack', { Text = 'Speed Hack', Default = false })
PlayerGB:AddSlider('Player_SpeedValue', { Text = 'Speed', Default = 16, Min = 16, Max = 100, Rounding = 0 })
PlayerGB:AddToggle('Player_JumpHack', { Text = 'Jump Hack', Default = false })
PlayerGB:AddSlider('Player_JumpValue', { Text = 'Jump Power', Default = 50, Min = 50, Max = 200, Rounding = 0 })

-- Fly UI
PlayerGB:AddToggle('Player_Fly', { Text = 'Fly', Default = false })
PlayerGB:AddLabel('Fly bind'):AddKeyPicker('Player_FlyKey', { Default = 'F', Mode = 'Toggle', Text = 'Fly Key' })
PlayerGB:AddSlider('Player_FlySpeed', { Text = 'Fly Speed', Default = 60, Min = 10, Max = 200, Rounding = 0 })

-- =========================================
-- Fly System (personagem parado no ar)
-- =========================================
local flying = false
local lastFlyState = false

local function GetMoveVectorFromInput()
    local cam = workspace.CurrentCamera
    local cf = cam.CFrame

    local forward = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z).Unit
    local right   = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z).Unit
    local up      = Vector3.new(0, 1, 0)

    local move = Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then move += forward end
    if UIS:IsKeyDown(Enum.KeyCode.S) then move -= forward end
    if UIS:IsKeyDown(Enum.KeyCode.D) then move += right   end
    if UIS:IsKeyDown(Enum.KeyCode.A) then move -= right   end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then move += up  end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.C) then move -= up end

    return move
end

local function FlyStep(dt)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    local bindOn = Options.Player_FlyKey and Options.Player_FlyKey:GetState()
    flying = (Toggles.Player_Fly.Value and bindOn) or false

    if flying then
        local speed = (Options.Player_FlySpeed and Options.Player_FlySpeed.Value) or 60
        local move = GetMoveVectorFromInput()

        -- aplica movimento diretamente sem girar o personagem
        if move.Magnitude > 0 then
            hrp.CFrame = CFrame.new(hrp.Position + move * speed * dt)
        end

        -- zera velocidade e impede rotação
        hrp.Velocity = Vector3.zero
        hrp.RotVelocity = Vector3.zero
        hum.PlatformStand = true
    else
        hum.PlatformStand = false
    end
end

-- =========================================
-- Loops principais (sem Wait dentro de callbacks)
-- =========================================
RunService.RenderStepped:Connect(function(dt) 
    pcall(UpdateESP)
    pcall(AimbotStep)
    pcall(function() FlyStep(dt) end) -- Fly integrado

    if canDraw then
        local fps = math.floor(1 / math.max(dt, 1/240))
        FPSDisplay.Text = 'FPS: ' .. fps

        local pingItem = Stats.Network.ServerStatsItem['Data Ping']
        local ping = (pingItem and math.floor(pingItem:GetValue())) or 0
        PingDisplay.Text = 'Ping: ' .. ping .. ' ms'
    end
end)

RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass('Humanoid')
    if hum then
        hum.WalkSpeed = (Toggles.Player_SpeedHack.Value and Options.Player_SpeedValue.Value) or 16
        hum.JumpPower = (Toggles.Player_JumpHack.Value and Options.Player_JumpValue.Value) or 50
    end
end)
