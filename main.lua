local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera

local correctKeys = {
    "StklTi%@#9sTEak%(#&!8Lik%(@Eskids@%!)ksfjig@!%*%#9#%@!NoCap@%U(!%(U%#",
    "DELTA-PRO-KEY-001",
    "DELTA-PRO-KEY-002",
    "DELTA-PRO-KEY-003"
}

local function isKeyValid(key)
    if not key or key == "" then return false end
    for _, k in ipairs(correctKeys) do
        if key == k then return true end
    end
    return false
end

local function loadMainProjectDelta()
    getgenv().ProjectDelta = { Version = "2.0", Loaded = true }

    local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

    local Window = Rayfield:CreateWindow({
        Name = "Project Delta v2.0",
        LoadingTitle = "Project Delta",
        LoadingSubtitle = "All Features Loaded",
        ConfigurationSaving = { Enabled = true, FolderName = "ProjectDelta", FileName = "Config" },
        Discord = { Enabled = false },
        KeySystem = false
    })

    local Visuals = Window:CreateTab("Visuals", 4483362748)
    local Combat = Window:CreateTab("Combat", 4483362748)
    local Movement = Window:CreateTab("Movement", 4483362748)
    local PlayersTab = Window:CreateTab("Players", 4483362748)
    local Misc = Window:CreateTab("Misc", 4483362748)

    local espEnabled = false
    local boxESP, nameESP, healthESP, tracerESP, chamsEnabled = true, true, true, true, false
    local aimbotEnabled, silentAimEnabled = false, false
    local aimbotFOV, aimbotSmoothness, predictionStrength = 160, 0.35, 0.12
    local teamCheck, visibleCheck = true, true
    local flyEnabled, flySpeed, noclipEnabled = false, 80, false
    local speedEnabled, speedValue, infJumpEnabled = false, 120, false
    local godModeEnabled, antiAFKEnabled = false, false
    local killAuraEnabled = false
    local espObjects = {}
    local bodyVelocity = nil

    local fovCircle = Drawing.new("Circle")
    fovCircle.Visible = false
    fovCircle.Color = Color3.fromRGB(255, 50, 50)
    fovCircle.Thickness = 2
    fovCircle.NumSides = 64
    fovCircle.Filled = false
    fovCircle.Transparency = 0.65

    local function createESPObject(player)
        if espObjects[player] then return end
        espObjects[player] = {
            box = Drawing.new("Square"),
            name = Drawing.new("Text"),
            health = Drawing.new("Text"),
            tracer = Drawing.new("Line"),
            distance = Drawing.new("Text")
        }
        local e = espObjects[player]
        e.box.Visible = false; e.box.Color = Color3.fromRGB(0,255,100); e.box.Thickness = 1.6; e.box.Filled = false
        e.name.Visible = false; e.name.Color = Color3.fromRGB(255,255,255); e.name.Size = 16; e.name.Center = true; e.name.Outline = true
        e.health.Visible = false; e.health.Color = Color3.fromRGB(0,255,80); e.health.Size = 14; e.health.Center = true; e.health.Outline = true
        e.tracer.Visible = false; e.tracer.Color = Color3.fromRGB(255,255,255); e.tracer.Thickness = 1.3
        e.distance.Visible = false; e.distance.Color = Color3.fromRGB(200,200,200); e.distance.Size = 14; e.distance.Center = true; e.distance.Outline = true
    end

    local function removeESPObject(player)
        if espObjects[player] then
            for _, d in pairs(espObjects[player]) do if d.Remove then d:Remove() end end
            espObjects[player] = nil
        end
    end

    local function updateESP()
        for player, esp in pairs(espObjects) do
            if not espEnabled or not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") or not player.Character:FindFirstChild("Humanoid") then
                for _, d in pairs(esp) do if d.Visible then d.Visible = false end end
                continue
            end
            local hrp = player.Character.HumanoidRootPart
            local head = player.Character:FindFirstChild("Head") or hrp
            local humanoid = player.Character.Humanoid
            local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
            local topPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0,1.5,0))
            local bottomPos = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0,3,0))
            if onScreen then
                local scale = math.clamp(1 / (pos.Z * 0.002), 0.5, 3)
                local width = 52 * scale
                local height = math.abs(topPos.Y - bottomPos.Y)
                if boxESP then
                    esp.box.Visible = true
                    esp.box.Position = Vector2.new(pos.X - width/2, topPos.Y)
                    esp.box.Size = Vector2.new(width, height)
                    esp.box.Color = (player.Team == LocalPlayer.Team) and Color3.fromRGB(100,150,255) or Color3.fromRGB(255,70,70)
                else esp.box.Visible = false end
                if nameESP then esp.name.Visible = true; esp.name.Text = player.DisplayName or player.Name; esp.name.Position = Vector2.new(pos.X, topPos.Y - 20) else esp.name.Visible = false end
                if healthESP then esp.health.Visible = true; esp.health.Text = math.floor(humanoid.Health).." HP"; esp.health.Position = Vector2.new(pos.X, bottomPos.Y + 6) else esp.health.Visible = false end
                esp.distance.Visible = true; esp.distance.Text = math.floor((hrp.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude).." studs"; esp.distance.Position = Vector2.new(pos.X, bottomPos.Y + 24)
                if tracerESP then
                    esp.tracer.Visible = true
                    esp.tracer.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
                    esp.tracer.To = Vector2.new(pos.X, pos.Y)
                    esp.tracer.Color = esp.box.Color
                else esp.tracer.Visible = false end
            else
                for _, d in pairs(esp) do if d.Visible then d.Visible = false end end
            end
        end
    end

    local function getClosestTarget()
        local closest, shortest = nil, aimbotFOV
        local myPos = Camera.CFrame.Position
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
                if teamCheck and player.Team == LocalPlayer.Team then continue end
                local head = player.Character.Head
                local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
                    if dist < shortest then
                        if visibleCheck then
                            local rayParams = RaycastParams.new()
                            rayParams.FilterDescendantsInstances = {LocalPlayer.Character}
                            rayParams.FilterType = Enum.RaycastFilterType.Exclude
                            local result = Workspace:Raycast(myPos, (head.Position - myPos).Unit * 5000, rayParams)
                            if result and result.Instance:IsDescendantOf(player.Character) then
                                shortest = dist
                                closest = player
                            end
                        else
                            shortest = dist
                            closest = player
                        end
                    end
                end
            end
        end
        return closest
    end

    RunService.RenderStepped:Connect(function()
        fovCircle.Visible = aimbotEnabled or silentAimEnabled
        fovCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
        fovCircle.Radius = aimbotFOV
        if aimbotEnabled then
            local target = getClosestTarget()
            if target and target.Character and target.Character:FindFirstChild("Head") then
                local targetPos = target.Character.Head.Position
                if target.Character:FindFirstChild("HumanoidRootPart") then
                    targetPos = targetPos + (target.Character.HumanoidRootPart.Velocity * predictionStrength)
                end
                local current = Camera.CFrame
                Camera.CFrame = current:Lerp(CFrame.new(current.Position, targetPos), aimbotSmoothness)
            end
        end
        if espEnabled then updateESP() end
    end)

    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local method = getnamecallmethod()
        local args = {...}
        if silentAimEnabled and (method == "FindPartOnRayWithIgnoreList" or method == "Raycast") then
            local target = getClosestTarget()
            if target and target.Character and target.Character:FindFirstChild("Head") then
                local targetPos = target.Character.Head.Position
                if target.Character:FindFirstChild("HumanoidRootPart") then targetPos = targetPos + (target.Character.HumanoidRootPart.Velocity * predictionStrength) end
                if method == "FindPartOnRayWithIgnoreList" then
                    args[1] = Ray.new(Camera.CFrame.Position, (targetPos - Camera.CFrame.Position).Unit * 10000)
                end
            end
        end
        return oldNamecall(self, unpack(args))
    end))

    Movement:CreateToggle({Name = "Fly", CurrentValue = false, Callback = function(v) flyEnabled = v if not v and bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end end})
    Movement:CreateSlider({Name = "Fly Speed", Range = {10, 300}, Increment = 5, CurrentValue = 80, Callback = function(v) flySpeed = v end})
    Movement:CreateToggle({Name = "Noclip", CurrentValue = false, Callback = function(v) noclipEnabled = v end})
    Movement:CreateToggle({Name = "Speed Hack", CurrentValue = false, Callback = function(v) speedEnabled = v end})
    Movement:CreateSlider({Name = "Speed Value", Range = {16, 500}, Increment = 5, CurrentValue = 120, Callback = function(v) speedValue = v end})
    Movement:CreateToggle({Name = "Infinite Jump", CurrentValue = false, Callback = function(v) infJumpEnabled = v end})

    RunService.Heartbeat:Connect(function()
        if flyEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = LocalPlayer.Character.HumanoidRootPart
            if not bodyVelocity or not bodyVelocity.Parent then bodyVelocity = Instance.new("BodyVelocity") bodyVelocity.MaxForce = Vector3.new(9e9,9e9,9e9) bodyVelocity.Parent = hrp end
            local move = Vector3.new()
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then move = move - Vector3.new(0,1,0) end
            bodyVelocity.Velocity = move.Unit.Magnitude > 0 and move.Unit * flySpeed or Vector3.new()
        end
    end)

    RunService.Stepped:Connect(function()
        if noclipEnabled and LocalPlayer.Character then for _, p in ipairs(LocalPlayer.Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end
    end)

    RunService.Heartbeat:Connect(function()
        if speedEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then LocalPlayer.Character.Humanoid.WalkSpeed = speedValue end
    end)

    UserInputService.JumpRequest:Connect(function()
        if infJumpEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
    end)

    Visuals:CreateToggle({Name = "ESP Master", CurrentValue = false, Callback = function(v) espEnabled = v end})
    Visuals:CreateToggle({Name = "Box ESP", CurrentValue = true, Callback = function(v) boxESP = v end})
    Visuals:CreateToggle({Name = "Name ESP", CurrentValue = true, Callback = function(v) nameESP = v end})
    Visuals:CreateToggle({Name = "Health ESP", CurrentValue = true, Callback = function(v) healthESP = v end})
    Visuals:CreateToggle({Name = "Tracers", CurrentValue = true, Callback = function(v) tracerESP = v end})
    Visuals:CreateToggle({
        Name = "Chams (Highlight)",
        CurrentValue = false,
        Callback = function(v)
            chamsEnabled = v
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    local h = p.Character:FindFirstChild("ProjectDeltaChams")
                    if v and not h then h = Instance.new("Highlight") h.Name = "ProjectDeltaChams" h.FillColor = (p.Team == LocalPlayer.Team) and Color3.fromRGB(100,150,255) or Color3.fromRGB(255,70,70) h.Parent = p.Character
                    elseif not v and h then h:Destroy() end
                end
            end
        end
    })

    Combat:CreateToggle({Name = "Aimbot", CurrentValue = false, Callback = function(v) aimbotEnabled = v end})
    Combat:CreateToggle({Name = "Silent Aim", CurrentValue = false, Callback = function(v) silentAimEnabled = v end})
    Combat:CreateSlider({Name = "Aimbot FOV", Range = {30, 500}, Increment = 10, CurrentValue = 160, Callback = function(v) aimbotFOV = v end})
    Combat:CreateSlider({Name = "Smoothness", Range = {0.05, 1}, Increment = 0.05, CurrentValue = 0.35, Callback = function(v) aimbotSmoothness = v end})
    Combat:CreateSlider({Name = "Prediction", Range = {0, 0.5}, Increment = 0.01, CurrentValue = 0.12, Callback = function(v) predictionStrength = v end})
    Combat:CreateToggle({Name = "Team Check", CurrentValue = true, Callback = function(v) teamCheck = v end})
    Combat:CreateToggle({Name = "Visible Check", CurrentValue = true, Callback = function(v) visibleCheck = v end})

    PlayersTab:CreateButton({Name = "Teleport to Random Player", Callback = function()
        local list = Players:GetPlayers()
        local t = list[math.random(1,#list)]
        if t ~= LocalPlayer and t.Character and t.Character:FindFirstChild("HumanoidRootPart") then LocalPlayer.Character.HumanoidRootPart.CFrame = t.Character.HumanoidRootPart.CFrame end
    end})

    PlayersTab:CreateButton({Name = "Teleport to Nearest Enemy", Callback = function()
        local t = getClosestTarget()
        if t and t.Character and t.Character:FindFirstChild("HumanoidRootPart") then LocalPlayer.Character.HumanoidRootPart.CFrame = t.Character.HumanoidRootPart.CFrame end
    end})

    Misc:CreateToggle({Name = "God Mode (Basic)", CurrentValue = false, Callback = function(v) godModeEnabled = v end})
    Misc:CreateToggle({Name = "Anti AFK", CurrentValue = false, Callback = function(v)
        antiAFKEnabled = v
        if v then LocalPlayer.Idled:Connect(function() game:GetService("VirtualUser"):Button2Down(Vector2.new(0,0), Camera.CFrame) wait(1) game:GetService("VirtualUser"):Button2Up(Vector2.new(0,0), Camera.CFrame) end) end
    end})
    Misc:CreateButton({Name = "Unlock FPS (999)", Callback = function() setfpscap(999) end})
    Misc:CreateButton({Name = "Rejoin Server", Callback = function() game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer) end})

    RunService.Heartbeat:Connect(function()
        if godModeEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then LocalPlayer.Character.Humanoid.Health = LocalPlayer.Character.Humanoid.MaxHealth end
    end)

    for _, player in ipairs(Players:GetPlayers()) do if player ~= LocalPlayer then createESPObject(player) player.CharacterAdded:Connect(function() createESPObject(player) end) end end
    Players.PlayerAdded:Connect(function(p) p.CharacterAdded:Connect(function() createESPObject(p) end) end)
    Players.PlayerRemoving:Connect(removeESPObject)

    Rayfield:Notify({Title = "Project Delta v2.0", Content = "All features loaded successfully.", Duration = 5})
end

if getgenv().Key and isKeyValid(getgenv().Key) then
    loadMainProjectDelta()
else
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "ProjectDeltaKeyGUI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = game:GetService("CoreGui") or LocalPlayer:WaitForChild("PlayerGui")

    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 420, 0, 280)
    mainFrame.Position = UDim2.new(0.5, -210, 0.5, -140)
    mainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = screenGui

    local uiCorner = Instance.new("UICorner")
    uiCorner.CornerRadius = UDim.new(0, 10)
    uiCorner.Parent = mainFrame

    local title = Instance.new("TextLabel")
    title.Text = "PROJECT DELTA v2.0"
    title.Size = UDim2.new(1, 0, 0, 55)
    title.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    title.TextColor3 = Color3.fromRGB(0, 255, 130)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 24
    title.Parent = mainFrame

    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 10)
    titleCorner.Parent = title

    local subtitle = Instance.new("TextLabel")
    subtitle.Text = "Enter Key to Unlock All Features"
    subtitle.Size = UDim2.new(1, 0, 0, 30)
    subtitle.Position = UDim2.new(0, 0, 0, 55)
    subtitle.BackgroundTransparency = 1
    subtitle.TextColor3 = Color3.fromRGB(180, 180, 180)
    subtitle.Font = Enum.Font.Gotham
    subtitle.TextSize = 14
    subtitle.Parent = mainFrame

    local keyBox = Instance.new("TextBox")
    keyBox.PlaceholderText = "Enter your Project Delta key..."
    keyBox.Size = UDim2.new(0.85, 0, 0, 48)
    keyBox.Position = UDim2.new(0.075, 0, 0.32, 0)
    keyBox.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    keyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    keyBox.Font = Enum.Font.Gotham
    keyBox.TextSize = 18
    keyBox.ClearTextOnFocus = false
    keyBox.Parent = mainFrame

    local keyCorner = Instance.new("UICorner")
    keyCorner.CornerRadius = UDim.new(0, 8)
    keyCorner.Parent = keyBox

    local submitBtn = Instance.new("TextButton")
    submitBtn.Text = "UNLOCK PROJECT DELTA"
    submitBtn.Size = UDim2.new(0.85, 0, 0, 48)
    submitBtn.Position = UDim2.new(0.075, 0, 0.55, 0)
    submitBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 90)
    submitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    submitBtn.Font = Enum.Font.GothamBold
    submitBtn.TextSize = 18
    submitBtn.Parent = mainFrame

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 8)
    btnCorner.Parent = submitBtn

    local statusLabel = Instance.new("TextLabel")
    statusLabel.Text = "Key required to access full script"
    statusLabel.Size = UDim2.new(1, 0, 0, 35)
    statusLabel.Position = UDim2.new(0, 0, 0.78, 0)
    statusLabel.BackgroundTransparency = 1
    statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.TextSize = 13
    statusLabel.Parent = mainFrame

    local getKeyBtn = Instance.new("TextButton")
    getKeyBtn.Text = "Get Key (Copy Link)"
    getKeyBtn.Size = UDim2.new(0.85, 0, 0, 32)
    getKeyBtn.Position = UDim2.new(0.075, 0, 0.9, 0)
    getKeyBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    getKeyBtn.TextColor3 = Color3.fromRGB(170, 170, 170)
    getKeyBtn.Font = Enum.Font.Gotham
    getKeyBtn.TextSize = 14
    getKeyBtn.Parent = mainFrame

    getKeyBtn.MouseButton1Click:Connect(function()
        setclipboard("https://discord.gg/yourserver")
        statusLabel.Text = "Key link copied to clipboard!"
        statusLabel.TextColor3 = Color3.fromRGB(100, 200, 255)
        wait(2)
        statusLabel.Text = "Key required to access full script"
        statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    end)

    submitBtn.MouseButton1Click:Connect(function()
        local enteredKey = keyBox.Text:gsub("%s+", "")
        if isKeyValid(enteredKey) then
            statusLabel.Text = "KEY ACCEPTED - LOADING..."
            statusLabel.TextColor3 = Color3.fromRGB(0, 255, 120)
            getgenv().Key = enteredKey
            wait(1.3)
            screenGui:Destroy()
            loadMainProjectDelta()
        else
            statusLabel.Text = "INVALID KEY - Try again"
            statusLabel.TextColor3 = Color3.fromRGB(255, 70, 70)
            keyBox.Text = ""
        end
    end)
end
