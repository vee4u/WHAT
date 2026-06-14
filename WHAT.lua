local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
LocalPlayer.CharacterAdded:Connect(function(char)
    Character = char
end)

local Settings = {
    ShowRoles = false,
    AutoShoot = false
}

local function getRole(player)
    if not player.Character then return nil end
    for _, tool in pairs(player.Character:GetChildren()) do
        if tool:IsA("Tool") then
            local n = tool.Name:lower()
            if n:find("knife") then
                return "Murderer"
            elseif n:find("gun") or n:find("pistol") then
                return "Sheriff"
            end
        end
    end
    return "Innocent"
end

local billboards = {}
local function updateRoles()
    for _, bbg in pairs(billboards) do
        bbg:Destroy()
    end
    billboards = {}

    if not Settings.ShowRoles then return end

    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if not player.Character or not player.Character:FindFirstChild("Head") then continue end
        local role = getRole(player)
        if not role then continue end

        local head = player.Character.Head
        local bbg = Instance.new("BillboardGui")
        bbg.Size = UDim2.new(0, 200, 0, 40)
        bbg.StudsOffset = Vector3.new(0, 3, 0)
        bbg.AlwaysOnTop = true
        bbg.Parent = head

        local textLabel = Instance.new("TextLabel", bbg)
        textLabel.Size = UDim2.new(1, 0, 1, 0)
        textLabel.BackgroundTransparency = 0.5
        textLabel.Text = role
        textLabel.Font = Enum.Font.GothamBold
        textLabel.TextSize = 18
        if role == "Murderer" then
            textLabel.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
            textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        elseif role == "Sheriff" then
            textLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 255)
            textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            textLabel.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
            textLabel.TextColor3 = Color3.fromRGB(0, 0, 0)
        end
        table.insert(billboards, bbg)
    end
end

local function getMurderer()
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        local role = getRole(player)
        if role == "Murderer" and player.Character and player.Character:FindFirstChild("Head") then
            return player.Character
        end
    end
    return nil
end

local function getSheriffGun()
    if not Character then return nil end
    for _, tool in pairs(Character:GetChildren()) do
        if tool:IsA("Tool") and (tool.Name:lower():find("gun") or tool.Name:lower():find("pistol")) then
            return tool
        end
    end
    return nil
end

local shootCooldown = 0
local function autoShoot()
    if not Settings.AutoShoot then return end
    if not Character or Character.Humanoid.Health <= 0 then return end

    local gun = getSheriffGun()
    if not gun then return end

    local murderer = getMurderer()
    if not murderer then return end

    local head = murderer:FindFirstChild("Head")
    if not head then return end

    local root = Character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local lookAt = head.Position
    root.CFrame = CFrame.new(root.Position, Vector3.new(lookAt.X, root.Position.Y, lookAt.Z))

    local now = tick()
    if now - shootCooldown > 0.5 then
        shootCooldown = now
        gun:Activate()
    end
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MM2Menu"
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false

local mainFrame = Instance.new("Frame")
mainFrame.Name = "Main"
mainFrame.Size = UDim2.new(0, 260, 0, 350)
mainFrame.Position = UDim2.new(0.5, -130, 0.5, -175)
mainFrame.BackgroundColor3 = Color3.fromRGB(75, 0, 130)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 8)

local snowFrame = Instance.new("Frame", mainFrame)
snowFrame.Size = UDim2.new(1, 0, 1, 0)
snowFrame.BackgroundTransparency = 1
snowFrame.ClipsDescendants = true

spawn(function()
    while true do
        if mainFrame.Visible then
            local flake = Instance.new("TextLabel", snowFrame)
            flake.Text = "❄"
            flake.TextSize = 16
            flake.TextColor3 = Color3.fromRGB(255,255,255)
            flake.BackgroundTransparency = 1
            flake.Size = UDim2.new(0, 20, 0, 20)
            flake.Position = UDim2.new(math.random(), 0, -0.1, 0)
            TweenService:Create(flake, TweenInfo.new(3 + math.random()*2), {Position = UDim2.new(math.random(), 0, 1.1, 0)}):Play()
            task.delay(5, function() flake:Destroy() end)
        end
        task.wait(0.3)
    end
end)

local title = Instance.new("TextLabel", mainFrame)
title.Size = UDim2.new(1, -40, 0, 30)
title.Position = UDim2.new(0, 15, 0, 10)
title.Text = "MM2"
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.TextColor3 = Color3.fromRGB(255,255,255)
title.BackgroundTransparency = 1

local closeBtn = Instance.new("ImageButton", mainFrame)
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -32, 0, 8)
closeBtn.BackgroundTransparency = 1
closeBtn.Image = "rbxassetid://7072725342"
closeBtn.MouseButton1Click:Connect(function() mainFrame.Visible = false end)

local scroll = Instance.new("ScrollingFrame", mainFrame)
scroll.Size = UDim2.new(1, -20, 1, -55)
scroll.Position = UDim2.new(0, 10, 0, 45)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 4
scroll.ScrollBarImageColor3 = Color3.fromRGB(255,255,255)
scroll.CanvasSize = UDim2.new(0, 0, 0, 220)
local uiList = Instance.new("UIListLayout", scroll)
uiList.Padding = UDim.new(0, 10)

local function createToggle(name, settingName)
    local frame = Instance.new("Frame", scroll)
    frame.Size = UDim2.new(1, 0, 0, 44)
    frame.BackgroundColor3 = Color3.fromRGB(120,50,180)
    frame.BorderSizePixel = 0
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(0.6, 0, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.Text = name
    label.TextColor3 = Color3.fromRGB(255,255,255)
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 14
    label.BackgroundTransparency = 1
    label.TextXAlignment = Enum.TextXAlignment.Left

    local btn = Instance.new("TextButton", frame)
    btn.Size = UDim2.new(0, 65, 0, 30)
    btn.Position = UDim2.new(0.72, 0, 0.5, -15)
    btn.Text = Settings[settingName] and "ON" or "OFF"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.BackgroundColor3 = Settings[settingName] and Color3.fromRGB(80,180,80) or Color3.fromRGB(180,80,80)
    btn.TextColor3 = Color3.fromRGB(255,255,255)
    btn.BorderSizePixel = 0
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    btn.MouseButton1Click:Connect(function()
        Settings[settingName] = not Settings[settingName]
        local state = Settings[settingName]
        btn.Text = state and "ON" or "OFF"
        btn.BackgroundColor3 = state and Color3.fromRGB(80,180,80) or Color3.fromRGB(180,80,80)
        if settingName == "ShowRoles" then
            if state then updateRoles() else
                for _, b in pairs(billboards) do b:Destroy() end
                billboards = {}
            end
        end
    end)
end

createToggle("Show Roles", "ShowRoles")
createToggle("Auto Shoot", "AutoShoot")

local ezBtn = Instance.new("TextButton", screenGui)
ezBtn.Size = UDim2.new(0, 60, 0, 60)
ezBtn.Position = UDim2.new(1, -70, 1, -70)
ezBtn.BackgroundColor3 = Color3.fromRGB(130, 50, 200)
ezBtn.Text = "EZ"
ezBtn.Font = Enum.Font.GothamBlack
ezBtn.TextSize = 26
ezBtn.TextColor3 = Color3.fromRGB(255,255,255)
ezBtn.BorderSizePixel = 0
Instance.new("UICorner", ezBtn).CornerRadius = UDim.new(1, 0)
ezBtn.MouseButton1Click:Connect(function() mainFrame.Visible = not mainFrame.Visible end)

RunService.Heartbeat:Connect(function()
    if Settings.ShowRoles then
        updateRoles()
    end
    if Settings.AutoShoot then
        autoShoot()
    end
end)

LocalPlayer.CharacterAdded:Connect(function(char)
    Character = char
    for _, b in pairs(billboards) do b:Destroy() end
    billboards = {}
    if Settings.ShowRoles then
        task.wait(0.5)
        updateRoles()
    end
end)
