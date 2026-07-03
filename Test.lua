-- [[ ТУМБЛЕРЫ И НАСТРОЙКИ ]]
local Settings = {
    Aimbot = { Enabled = false, TeamCheck = true, Smoothness = 0.1, Part = "Head" },
    ESP = { Enabled = false, Boxes = true, Tracers = false, Names = true, TeamCheck = true },
    Hitbox = { Enabled = false, Size = 5, TeamCheck = true },
    Fling = { Enabled = false, Target = nil }
}

-- [[ СЕРВИСЫ ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- [[ ВСПУМОГАТЕЛЬНЫЕ ФУНКЦИИ ]]
local function isEnemy(player)
    if not Settings.Aimbot.TeamCheck and not Settings.ESP.TeamCheck and not Settings.Hitbox.TeamCheck then return true end
    return player.Team ~= LocalPlayer.Team
end

local function getClosestPlayer()
    local closest, maxDist = nil, math.huge
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 and isEnemy(p) then
            local pos, onScreen = Camera:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)
            if onScreen then
                local mousePos = Vector2.new(Mouse.X, Mouse.Y)
                local dist = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude
                if dist < maxDist then closest = p; maxDist = dist end
            end
        end
    end
    return closest
end

-- [[ 1. AIMBOT ]]
RunService.RenderStepped:Connect(function()
    if Settings.Aimbot.Enabled then
        local target = getClosestPlayer()
        if target and target.Character and target.Character:FindFirstChild(Settings.Aimbot.Part) then
            local targetPart = target.Character[Settings.Aimbot.Part]
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, targetPart.Position), Settings.Aimbot.Smoothness)
        end
    end
end)

-- [[ 2. HITBOX EXPANDER ]]
task.spawn(function()
    while task.wait(0.5) do
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and isEnemy(p) then
                local hrp = p.Character.HumanoidRootPart
                if Settings.Hitbox.Enabled then
                    hrp.Size = Vector3.new(Settings.Hitbox.Size, Settings.Hitbox.Size, Settings.Hitbox.Size)
                    hrp.Transparency = 0.7
                    hrp.Color = Color3.fromRGB(255, 0, 0)
                    hrp.CanCollide = false
                else
                    hrp.Size = Vector3.new(2, 2, 1)
                    hrp.Transparency = 1
                    hrp.CanCollide = true
                end
            end
        end
    end
end)

-- [[ 3. ESP (ВХ) ]]
local espObjects = {}
local function createESP(player)
    if espObjects[player] then return end
    local box = Drawing.new("Square")
    box.Color = Color3.fromRGB(255, 0, 0)
    box.Thickness = 1
    box.Filled = false
    box.Visible = false

    local tracer = Drawing.new("Line")
    tracer.Color = Color3.fromRGB(255, 0, 0)
    tracer.Thickness = 1
    tracer.Visible = false

    espObjects[player] = { Box = box, Tracer = tracer }

    local connection
    connection = RunService.RenderStepped:Connect(function()
        if not player.Parent or not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") or not Settings.ESP.Enabled or not isEnemy(player) then
            box.Visible = false; tracer.Visible = false
            if not player.Parent then connection:Disconnect(); box:Remove(); tracer:Remove(); espObjects[player] = nil end
            return
        end

        local hrp = player.Character.HumanoidRootPart
        local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
        
        if onScreen then
            if Settings.ESP.Boxes then
                local sizeX = 2000 / pos.Z
                local sizeY = 3000 / pos.Z
                box.Size = Vector2.new(sizeX, sizeY)
                box.Position = Vector2.new(pos.X - sizeX / 2, pos.Y - sizeY / 2)
                box.Visible = true
            else box.Visible = false end

            if Settings.ESP.Tracers then
                tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                tracer.To = Vector2.new(pos.X, pos.Y)
                tracer.Visible = true
            else tracer.Visible = false end
        else
            box.Visible = false; tracer.Visible = false
        end
    end)
end
Players.PlayerAdded:Connect(createESP)
for _, p in pairs(Players:GetPlayers()) do if p ~= LocalPlayer then createESP(p) end end

-- [[ 4. FLING (ВЫШИБАНИЕ ИГРОКОВ) ]]
-- Примечание: Для работы флинга ваш персонаж должен быть жив и иметь HumanoidRootPart.
RunService.Heartbeat:Connect(function()
    if Settings.Fling.Enabled then
        local target = getClosestPlayer()
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local myHrp = LocalPlayer.Character.HumanoidRootPart
            local tHrp = target.Character.HumanoidRootPart
            
            -- Сверхскоростное вращение для симуляции физического толчка (Глитч движка)
            myHrp.Velocity = Vector3.new(0, 5000, 0) 
            if (myHrp.Position - tHrp.Position).Magnitude < 20 then
                myHrp.CFrame = tHrp.CFrame * CFrame.new(0, 0, 0.5)
                myHrp.RotVelocity = Vector3.new(0, 10000, 0)
            else
                -- Летим к цели
                myHrp.CFrame = CFrame.new(tHrp.Position + Vector3.new(0, 1, 0))
            end
        end
    end
end)

-- [[ 5. СОЗДАНИЕ Простейшего интерфейса (GUI) ]]
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
local Frame = Instance.new("Frame", ScreenGui)
Frame.Size = UDim2.new(0, 220, 0, 260)
Frame.Position = UDim2.new(0.05, 0, 0.3, 0)
Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Frame.Active = true
Frame.Draggable = true

local Label = Instance.new("TextLabel", Frame)
Label.Size = UDim2.new(1, 0, 0, 30)
Label.Text = "MultiHack | By @l1nqer29"
Label.TextColor3 = Color3.fromRGB(255, 0, 0)
Label.BackgroundColor3 = Color3.fromRGB(20, 20, 20)

local function createToggle(name, yPos, callback)
    local btn = Instance.new("TextButton", Frame)
    btn.Size = UDim2.new(0.9, 0, 0, 35)
    btn.Position = UDim2.new(0.05, 0, 0, yPos)
    btn.Text = name .. " [OFF]"
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    
    local state = false
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = name .. (state and " [ON]" or " [OFF]")
        btn.BackgroundColor3 = state and Color3.fromRGB(150, 0, 0) or Color3.fromRGB(50, 50, 50)
        callback(state)
    end)
end

createToggle("Aimbot (E)", 45, function(val) Settings.Aimbot.Enabled = val end)
createToggle("ESP Boxes", 95, function(val) Settings.ESP.Enabled = val end)
createToggle("Hitbox Expander", 145, function(val) Settings.Hitbox.Enabled = val end)
createToggle("Fling Mode", 195, function(val) Settings.Fling.Enabled = val end)
