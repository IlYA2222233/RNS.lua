-- RNS FTAP Anti-Grab & Boomball Script
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

-- Remove old GUI if exists
if player.PlayerGui:FindFirstChild("RNS_FTAP") then
    player.PlayerGui.RNS_FTAP:Destroy()
end

-- Create compact GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RNS_FTAP"
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 160, 0, 90)
MainFrame.Position = UDim2.new(0, 10, 0, 10)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BorderSizePixel = 0

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 6)
UICorner.Parent = MainFrame

-- Title
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 20)
Title.Position = UDim2.new(0, 0, 0, 0)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(0, 255, 255)
Title.Text = "RNS FTAP"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.Parent = MainFrame

-- Anti-Grab Status
local AntiGrabStatus = Instance.new("TextLabel")
AntiGrabStatus.Size = UDim2.new(1, -10, 0, 16)
AntiGrabStatus.Position = UDim2.new(0, 5, 0, 22)
AntiGrabStatus.BackgroundTransparency = 1
AntiGrabStatus.TextColor3 = Color3.fromRGB(255, 50, 50)
AntiGrabStatus.Text = "ANTI-GRAB: OFF"
AntiGrabStatus.Font = Enum.Font.Gotham
AntiGrabStatus.TextSize = 10
AntiGrabStatus.TextXAlignment = Enum.TextXAlignment.Left
AntiGrabStatus.Parent = MainFrame

-- Boomball Status
local BoomballStatus = Instance.new("TextLabel")
BoomballStatus.Size = UDim2.new(1, -10, 0, 16)
BoomballStatus.Position = UDim2.new(0, 5, 0, 40)
BoomballStatus.BackgroundTransparency = 1
BoomballStatus.TextColor3 = Color3.fromRGB(255, 50, 50)
BoomballStatus.Text = "BOOMBALL: OFF"
BoomballStatus.Font = Enum.Font.Gotham
BoomballStatus.TextSize = 10
BoomballStatus.TextXAlignment = Enum.TextXAlignment.Left
BoomballStatus.Parent = MainFrame

-- Info text
local InfoText = Instance.new("TextLabel")
InfoText.Size = UDim2.new(1, -10, 0, 28)
InfoText.Position = UDim2.new(0, 5, 0, 58)
InfoText.BackgroundTransparency = 1
InfoText.TextColor3 = Color3.fromRGB(200, 200, 200)
InfoText.Text = "G - AntiGrab | H - Boomball"
InfoText.Font = Enum.Font.Gotham
InfoText.TextSize = 9
InfoText.TextXAlignment = Enum.TextXAlignment.Left
InfoText.Parent = MainFrame

MainFrame.Parent = ScreenGui
ScreenGui.Parent = player.PlayerGui

-- Variables
local antiGrabEnabled = false
local boomballEnabled = false
local originalGrabFunction = nil
local connections = {}

-- Anti-Grab Protection
local function enableAntiGrab()
    if antiGrabEnabled then return end
    
    antiGrabEnabled = true
    AntiGrabStatus.Text = "ANTI-GRAB: ON"
    AntiGrabStatus.TextColor3 = Color3.fromRGB(50, 255, 50)
    
    -- Method 1: Prevent grab by making character ungrippable
    local function makeUngrippable()
        local character = player.Character
        if character then
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanTouch = false
                    part.CanQuery = false
                end
            end
        end
    end
    
    -- Method 2: Anti-grab force field
    local function createAntiGrabField()
        local character = player.Character
        if not character then return end
        
        local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
        if not humanoidRootPart then return end
        
        -- Create invisible force field
        local forceField = Instance.new("BodyVelocity")
        forceField.Name = "RNS_AntiGrab"
        forceField.MaxForce = Vector3.new(40000, 40000, 40000)
        forceField.Velocity = Vector3.new(0, 0, 0)
        forceField.Parent = humanoidRootPart
        
        -- Anti-grab script detection
        local function blockGrabScripts()
            for _, script in pairs(game:GetDescendants()) do
                if script:IsA("LocalScript") or script:IsA("Script") then
                    if script.Name:lower():find("grab") or script.Name:lower():find("pick") then
                        pcall(function()
                            script.Disabled = true
                        end)
                    end
                end
            end
        end
        
        blockGrabScripts()
        return forceField
    end
    
    -- Apply anti-grab measures
    makeUngrippable()
    
    local forceFieldConnection
    forceFieldConnection = player.CharacterAdded:Connect(function(character)
        wait(1)
        makeUngrippable()
        createAntiGrabField()
    end)
    
    if player.Character then
        createAntiGrabField()
    end
    
    table.insert(connections, forceFieldConnection)
    
    -- Continuous protection
    local protectionLoop
    protectionLoop = RunService.Heartbeat:Connect(function()
        if not antiGrabEnabled then
            protectionLoop:Disconnect()
            return
        end
        
        makeUngrippable()
        
        -- Push away nearby players trying to grab
        local character = player.Character
        if character then
            local root = character:FindFirstChild("HumanoidRootPart")
            if root then
                for _, otherPlayer in pairs(Players:GetPlayers()) do
                    if otherPlayer ~= player and otherPlayer.Character then
                        local otherRoot = otherPlayer.Character:FindFirstChild("HumanoidRootPart")
                        if otherRoot then
                            local distance = (root.Position - otherRoot.Position).Magnitude
                            if distance < 10 then -- Push away if too close
                                local direction = (otherRoot.Position - root.Position).Unit
                                local bodyVelocity = otherRoot:FindFirstChildOfClass("BodyVelocity")
                                if not bodyVelocity then
                                    bodyVelocity = Instance.new("BodyVelocity")
                                    bodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
                                    bodyVelocity.Parent = otherRoot
                                end
                                bodyVelocity.Velocity = direction * 20
                                
                                -- Remove after a moment
                                delay(0.5, function()
                                    if bodyVelocity and bodyVelocity.Parent then
                                        bodyVelocity:Destroy()
                                    end
                                end)
                            end
                        end
                    end
                end
            end
        end
    end)
    
    table.insert(connections, protectionLoop)
end

local function disableAntiGrab()
    if not antiGrabEnabled then return end
    
    antiGrabEnabled = false
    AntiGrabStatus.Text = "ANTI-GRAB: OFF"
    AntiGrabStatus.TextColor3 = Color3.fromRGB(255, 50, 50)
    
    -- Re-enable touching
    local character = player.Character
    if character then
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanTouch = true
                part.CanQuery = true
            end
        end
        
        -- Remove force field
        local forceField = character:FindFirstChild("RNS_AntiGrab")
        if forceField then
            forceField:Destroy()
        end
    end
    
    -- Disconnect all anti-grab connections
    for _, connection in pairs(connections) do
        if connection then
            connection:Disconnect()
        end
    end
    connections = {}
end

-- Boomball Enhancement
local function enableBoomball()
    if boomballEnabled then return end
    
    boomballEnabled = true
    BoomballStatus.Text = "BOOMBALL: ON"
    BoomballStatus.TextColor3 = Color3.fromRGB(50, 255, 50)
    
    local boomballLoop
    boomballLoop = RunService.Heartbeat:Connect(function()
        if not boomballEnabled then
            boomballLoop:Disconnect()
            return
        end
        
        local character = player.Character
        if not character then return end
        
        -- Find boomball in workspace
        for _, item in pairs(workspace:GetDescendants()) do
            if item.Name:lower():find("boom") or item.Name:lower():find("ball") then
                if item:IsA("BasePart") then
                    -- Enhance boomball properties
                    item.CanCollide = false
                    item.Massless = true
                    
                    -- Make boomball attract players
                    local root = character:FindFirstChild("HumanoidRootPart")
                    if root then
                        for _, otherPlayer in pairs(Players:GetPlayers()) do
                            if otherPlayer ~= player and otherPlayer.Character then
                                local otherRoot = otherPlayer.Character:FindFirstChild("HumanoidRootPart")
                                if otherRoot then
                                    local distance = (item.Position - otherRoot.Position).Magnitude
                                    if distance < 30 then
                                        -- Pull player towards boomball
                                        local direction = (item.Position - otherRoot.Position).Unit
                                        local bodyVelocity = otherRoot:FindFirstChildOfClass("BodyVelocity") or Instance.new("BodyVelocity")
                                        bodyVelocity.MaxForce = Vector3.new(8000, 8000, 8000)
                                        bodyVelocity.Velocity = direction * 15
                                        bodyVelocity.Parent = otherRoot
                                    end
                                end
                            end
                        end
                    end
                    
                    -- Enhanced throw power when holding boomball
                    local touchConnections = item:GetConnectedParts()
                    if #touchConnections > 0 then
                        for _, connectedPart in pairs(touchConnections) do
                            if connectedPart:IsDescendantOf(character) then
                                -- Boost boomball velocity
                                item.AssemblyLinearVelocity = item.AssemblyLinearVelocity * 1.5
                                
                                -- Make boomball larger for better grabbing
                                item.Size = item.Size * 1.3
                            end
                        end
                    end
                end
            end
        end
    end)
    
    table.insert(connections, boomballLoop)
end

local function disableBoomball()
    boomballEnabled = false
    BoomballStatus.Text = "BOOMBALL: OFF"
    BoomballStatus.TextColor3 = Color3.fromRGB(255, 50, 50)
end

-- Input handling
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    -- G key for Anti-Grab
    if input.KeyCode == Enum.KeyCode.G then
        if antiGrabEnabled then
            disableAntiGrab()
        else
            enableAntiGrab()
        end
    end
    
    -- H key for Boomball
    if input.KeyCode == Enum.KeyCode.H then
        if boomballEnabled then
            disableBoomball()
        else
            enableBoomball()
        end
    end
    
    -- Enhanced boomball throw (when holding boomball)
    if input.KeyCode == Enum.KeyCode.E and boomballEnabled then
        local character = player.Character
        if character then
            for _, item in pairs(workspace:GetDescendants()) do
                if (item.Name:lower():find("boom") or item.Name:lower():find("ball")) and item:IsA("BasePart") then
                    local touchConnections = item:GetConnectedParts()
                    for _, connectedPart in pairs(touchConnections) do
                        if connectedPart:IsDescendantOf(character) then
                            -- Super throw
                            item.AssemblyLinearVelocity = item.AssemblyLinearVelocity * 3.0
                            
                            -- Find nearest player to target
                            local nearestPlayer = nil
                            local shortestDistance = math.huge
                            
                            for _, otherPlayer in pairs(Players:GetPlayers()) do
                                if otherPlayer ~= player and otherPlayer.Character then
                                    local otherRoot = otherPlayer.Character:FindFirstChild("HumanoidRootPart")
                                    if otherRoot then
                                        local distance = (item.Position - otherRoot.Position).Magnitude
                                        if distance < shortestDistance then
                                            shortestDistance = distance
                                            nearestPlayer = otherPlayer
                                        end
                                    end
                                end
                            end
                            
                            -- Aim at nearest player
                            if nearestPlayer and nearestPlayer.Character then
                                local targetRoot = nearestPlayer.Character:FindFirstChild("HumanoidRootPart")
                                if targetRoot then
                                    local direction = (targetRoot.Position - item.Position).Unit
                                    item.AssemblyLinearVelocity = direction * 100
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end)

-- Auto re-enable anti-grab on respawn
player.CharacterAdded:Connect(function(character)
    wait(2) -- Wait for character to fully load
    
    if antiGrabEnabled then
        enableAntiGrab()
    end
end)

-- Cleanup
ScreenGui.Destroying:Connect(function()
    disableAntiGrab()
    disableBoomball()
end)

-- Success message
warn("🎯 RNS FTAP Script Loaded!")
warn("G - Toggle Anti-Grab Protection")
warn("H - Toggle Boomball Enhancement")
warn("E - Super Throw (when holding boomball)")
