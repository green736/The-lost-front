-- The Lost Front Script By Betmenbd3
-- ESP + Aimbot + No Lag (Hardcore)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Camera = workspace.CurrentCamera

local Config = {
    ESP_Enabled = true,
    ESP_Names = true,
    ESP_Distance = true,
    ESP_Highlight = true,
    MaxDistance = 500,
    NoLag = false,
    Aimbot = false,
    AimbotCircle = true,
    AimbotFOV = 80,        -- было 120
    AimbotSmooth = 0.5,    -- было 0.2
    AimbotDelay = 0.01,    -- было 0.1
    AimbotMaxDist = 150,   -- новое
}

local teamColorCache = {}
local hiddenDecor = {}
local originalLighting = {}
local aimbotTimer = 0

-- ===== NO LAG =====
local function toggleNoLag(state)
    Config.NoLag = state
    if state then
        originalLighting.Brightness = Lighting.Brightness
        originalLighting.FogEnd = Lighting.FogEnd
        originalLighting.FogColor = Lighting.FogColor
        originalLighting.GlobalShadows = Lighting.GlobalShadows
        
        Lighting.Brightness = 1
        Lighting.FogEnd = 350 
        Lighting.FogColor = Color3.fromRGB(80, 80, 85)
        Lighting.GlobalShadows = false 
        
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Sound") and (string.find(string.lower(obj.Name), "shot") or string.find(string.lower(obj.Name), "gun") or string.find(string.lower(obj.Name), "fire")) then
                obj.Volume = 0
            end
        end

        local effectNames = {"muzzle", "flash", "smoke", "spark", "bullet", "tracer", "shell", "casing", "blood", "hit", "impact", "dust", "fire", "branch", "tree", "grass", "bush", "leaf", "leaves", "plant", "foliage", "pine", "oak", "weed", "decor"}
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
                obj.Enabled = false
            elseif obj:IsA("BasePart") or obj:IsA("MeshPart") or obj:IsA("Texture") or obj:IsA("Decal") then
                local nameLower = string.lower(obj.Name)
                for _, eName in ipairs(effectNames) do
                    if string.find(nameLower, eName) then
                        if obj:IsA("BasePart") or obj:IsA("MeshPart") then
                            if not hiddenDecor[obj] then hiddenDecor[obj] = obj.Transparency end
                            obj.Transparency = 1
                        else
                            obj.Transparency = 1
                        end
                        break
                    end
                end
            end
        end

        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then
                for _, obj in ipairs(p.Character:GetDescendants()) do
                    if obj:IsA("BasePart") then obj.CastShadow = false end
                end
            end
        end
    else
        Lighting.Brightness = originalLighting.Brightness or 2
        Lighting.FogEnd = originalLighting.FogEnd or 10000
        Lighting.FogColor = originalLighting.FogColor or Color3.fromRGB(192, 192, 192)
        Lighting.GlobalShadows = originalLighting.GlobalShadows or true
        
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
                obj.Enabled = true
            elseif obj:IsA("Sound") then
                obj.Volume = 1
            end
        end
        for obj, originalTransparency in pairs(hiddenDecor) do
            if obj and obj.Parent then obj.Transparency = originalTransparency end
        end
        hiddenDecor = {}
        
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then
                for _, obj in ipairs(p.Character:GetDescendants()) do
                    if obj:IsA("BasePart") then obj.CastShadow = true end
                end
            end
        end
    end
end

workspace.DescendantAdded:Connect(function(obj)
    if Config.NoLag then
        if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
            obj.Enabled = false
        elseif obj:IsA("BasePart") or obj:IsA("MeshPart") then
            local nameLower = string.lower(obj.Name)
            local effectNames = {"muzzle", "flash", "smoke", "spark", "bullet", "tracer", "shell", "casing", "blood", "hit", "impact", "dust", "fire"}
            for _, eName in ipairs(effectNames) do
                if string.find(nameLower, eName) then
                    if not hiddenDecor[obj] then hiddenDecor[obj] = obj.Transparency end
                    obj.Transparency = 1
                    break
                end
            end
        elseif obj:IsA("Sound") then
            local nameLower = string.lower(obj.Name)
            if string.find(nameLower, "shot") or string.find(nameLower, "gun") or string.find(nameLower, "fire") then
                obj.Volume = 0
            end
        end
    end
end)

-- ===== TEAM COLOR =====
local function detectTeamColor(player)
    if player.Team then
        local teamName = string.lower(player.Team.Name)
        if string.find(teamName, "red") or string.find(teamName, "красн") then return Color3.fromRGB(255, 50, 50) end
        if string.find(teamName, "blue") or string.find(teamName, "син") then return Color3.fromRGB(50, 120, 255) end
    end
    if player.TeamColor and player.TeamColor ~= BrickColor.new("White") then return player.TeamColor.Color end
    local tags = CollectionService:GetTags(player)
    for _, tag in ipairs(tags) do
        local l = string.lower(tag)
        if string.find(l, "red") then return Color3.fromRGB(255, 50, 50) end
        if string.find(l, "blue") then return Color3.fromRGB(50, 120, 255) end
    end
    for _, obj in ipairs(player:GetChildren()) do
        local n = string.lower(obj.Name)
        if string.find(n, "red") then return Color3.fromRGB(255, 50, 50) end
        if string.find(n, "blue") then return Color3.fromRGB(50, 120, 255) end
        if obj:IsA("StringValue") then
            local v = string.lower(obj.Value)
            if string.find(v, "red") then return Color3.fromRGB(255, 50, 50) end
            if string.find(v, "blue") then return Color3.fromRGB(50, 120, 255) end
        end
    end
    local char = player.Character
    if char then
        for _, obj in ipairs(char:GetDescendants()) do
            local n = string.lower(obj.Name)
            if string.find(n, "red") then return Color3.fromRGB(255, 50, 50) end
            if string.find(n, "blue") then return Color3.fromRGB(50, 120, 255) end
            if obj:IsA("StringValue") or obj:IsA("BoolValue") then
                local v = string.lower(tostring(obj.Value))
                if string.find(v, "red") then return Color3.fromRGB(255, 50, 50) end
                if string.find(v, "blue") then return Color3.fromRGB(50, 120, 255) end
            end
        end
    end
    return nil
end

-- ===== GET PART =====
local function getHighestPart(char)
    if not char then return nil end
    local highestPart = nil
    local highestY = -math.huge
    for _, obj in ipairs(char:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Transparency < 1 then
            if obj.Position.Y > highestY then
                highestY = obj.Position.Y
                highestPart = obj
            end
        end
    end
    return highestPart
end

-- ===== UI =====
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SSK_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui")

local Theme = {
    Bg = Color3.fromRGB(20, 20, 25),
    Panel = Color3.fromRGB(30, 30, 35),
    Accent = Color3.fromRGB(0, 150, 255),
    Text = Color3.fromRGB(255, 255, 255),
    TextDim = Color3.fromRGB(150, 150, 160),
    ToggleOff = Color3.fromRGB(50, 50, 60),
    Green = Color3.fromRGB(50, 255, 100),
}

local FOVCircle = Instance.new("Frame")
FOVCircle.Name = "FOVCircle"
FOVCircle.Size = UDim2.new(0, Config.AimbotFOV * 2, 0, Config.AimbotFOV * 2)
FOVCircle.Position = UDim2.new(0.5, -Config.AimbotFOV, 0.5, -Config.AimbotFOV)
FOVCircle.BackgroundTransparency = 1
FOVCircle.BorderSizePixel = 0
FOVCircle.Visible = false
FOVCircle.Parent = ScreenGui
Instance.new("UICorner", FOVCircle).CornerRadius = UDim.new(1, 0)
local fovStroke = Instance.new("UIStroke", FOVCircle)
fovStroke.Color = Theme.Accent
fovStroke.Thickness = 1.5
fovStroke.Transparency = 0.3

local Ball = Instance.new("TextButton")
Ball.Name = "SSKBall"
Ball.Size = UDim2.new(0, 50, 0, 50)
Ball.Position = UDim2.new(0, 20, 0, 100)
Ball.BackgroundColor3 = Theme.Panel
Ball.Text = "SSK"
Ball.TextColor3 = Theme.Accent
Ball.Font = Enum.Font.GothamBold
Ball.TextSize = 14
Ball.Parent = ScreenGui
Ball.AutoButtonColor = false
Ball.BorderSizePixel = 0
Instance.new("UICorner", Ball).CornerRadius = UDim.new(1, 0)
local ballStroke = Instance.new("UIStroke", Ball)
ballStroke.Color = Theme.Accent
ballStroke.Thickness = 2

local Main = Instance.new("Frame")
Main.Name = "MainMenu"
Main.Size = UDim2.new(0, 240, 0, 320)
Main.Position = UDim2.new(0, 20, 0, 100)
Main.BackgroundColor3 = Theme.Panel
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Visible = false
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)
local mainStroke = Instance.new("UIStroke", Main)
mainStroke.Color = Theme.Accent
mainStroke.Thickness = 1
mainStroke.Transparency = 0.5

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundColor3 = Theme.Bg
TitleBar.BorderSizePixel = 0
TitleBar.Parent = Main
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 12)

-- НАЗВАНИЕ СКРИПТА
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 1, 0)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "The Lost Front Script By Betmenbd3"
Title.TextColor3 = Theme.Text
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 24, 0, 24)
CloseBtn.Position = UDim2.new(1, -32, 0, 8)
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
CloseBtn.Text = "×"
CloseBtn.TextColor3 = Theme.Text
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 18
CloseBtn.Parent = TitleBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -20, 0, 30)
TabBar.Position = UDim2.new(0, 10, 0, 45)
TabBar.BackgroundColor3 = Theme.Bg
TabBar.Parent = Main
Instance.new("UICorner", TabBar).CornerRadius = UDim.new(0, 6)

local TabESP = Instance.new("TextButton")
TabESP.Size = UDim2.new(0.33, 0, 1, 0)
TabESP.BackgroundColor3 = Theme.Accent
TabESP.Text = "ESP"
TabESP.TextColor3 = Theme.Text
TabESP.Font = Enum.Font.GothamBold
TabESP.TextSize = 12
TabESP.Parent = TabBar
Instance.new("UICorner", TabESP).CornerRadius = UDim.new(0, 6)

local TabAimbot = Instance.new("TextButton")
TabAimbot.Size = UDim2.new(0.33, 0, 1, 0)
TabAimbot.Position = UDim2.new(0.33, 0, 0, 0)
TabAimbot.BackgroundColor3 = Theme.Bg
TabAimbot.Text = "AIMBOT"
TabAimbot.TextColor3 = Theme.TextDim
TabAimbot.Font = Enum.Font.GothamBold
TabAimbot.TextSize = 12
TabAimbot.Parent = TabBar
Instance.new("UICorner", TabAimbot).CornerRadius = UDim.new(0, 6)

local TabMisc = Instance.new("TextButton")
TabMisc.Size = UDim2.new(0.33, 0, 1, 0)
TabMisc.Position = UDim2.new(0.66, 0, 0, 0)
TabMisc.BackgroundColor3 = Theme.Bg
TabMisc.Text = "MISC"
TabMisc.TextColor3 = Theme.TextDim
TabMisc.Font = Enum.Font.GothamBold
TabMisc.TextSize = 12
TabMisc.Parent = TabBar
Instance.new("UICorner", TabMisc).CornerRadius = UDim.new(0, 6)

local ContentESP = Instance.new("ScrollingFrame")
ContentESP.Size = UDim2.new(1, -20, 1, -90)
ContentESP.Position = UDim2.new(0, 10, 0, 85)
ContentESP.BackgroundTransparency = 1
ContentESP.ScrollBarThickness = 2
ContentESP.ScrollBarImageColor3 = Theme.Accent
ContentESP.CanvasSize = UDim2.new(0, 0, 0, 200)
ContentESP.Parent = Main

local ContentAimbot = Instance.new("ScrollingFrame")
ContentAimbot.Size = UDim2.new(1, -20, 1, -90)
ContentAimbot.Position = UDim2.new(0, 10, 0, 85)
ContentAimbot.BackgroundTransparency = 1
ContentAimbot.ScrollBarThickness = 2
ContentAimbot.ScrollBarImageColor3 = Theme.Accent
ContentAimbot.CanvasSize = UDim2.new(0, 0, 0, 200)
ContentAimbot.Visible = false
ContentAimbot.Parent = Main

local ContentMisc = Instance.new("ScrollingFrame")
ContentMisc.Size = UDim2.new(1, -20, 1, -90)
ContentMisc.Position = UDim2.new(0, 10, 0, 85)
ContentMisc.BackgroundTransparency = 1
ContentMisc.ScrollBarThickness = 2
ContentMisc.ScrollBarImageColor3 = Theme.Accent
ContentMisc.CanvasSize = UDim2.new(0, 0, 0, 200)
ContentMisc.Visible = false
ContentMisc.Parent = Main

TabESP.MouseButton1Click:Connect(function()
    ContentESP.Visible = true; ContentAimbot.Visible = false; ContentMisc.Visible = false
    TabESP.BackgroundColor3 = Theme.Accent; TabESP.TextColor3 = Theme.Text
    TabAimbot.BackgroundColor3 = Theme.Bg; TabAimbot.TextColor3 = Theme.TextDim
    TabMisc.BackgroundColor3 = Theme.Bg; TabMisc.TextColor3 = Theme.TextDim
end)

TabAimbot.MouseButton1Click:Connect(function()
    ContentESP.Visible = false; ContentAimbot.Visible = true; ContentMisc.Visible = false
    TabAimbot.BackgroundColor3 = Theme.Accent; TabAimbot.TextColor3 = Theme.Text
    TabESP.BackgroundColor3 = Theme.Bg; TabESP.TextColor3 = Theme.TextDim
    TabMisc.BackgroundColor3 = Theme.Bg; TabMisc.TextColor3 = Theme.TextDim
end)

TabMisc.MouseButton1Click:Connect(function()
    ContentESP.Visible = false; ContentAimbot.Visible = false; ContentMisc.Visible = true
    TabMisc.BackgroundColor3 = Theme.Accent; TabMisc.TextColor3 = Theme.Text
    TabESP.BackgroundColor3 = Theme.Bg; TabESP.TextColor3 = Theme.TextDim
    TabAimbot.BackgroundColor3 = Theme.Bg; TabAimbot.TextColor3 = Theme.TextDim
end)

local function createModernToggle(parent, text, key, yPos, isNoLag)
    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, 0, 0, 30)
    Container.Position = UDim2.new(0, 0, 0, yPos)
    Container.BackgroundTransparency = 1
    Container.Parent = parent

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -50, 1, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Theme.Text
    Label.Font = Enum.Font.GothamMedium
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Container

    local ToggleBg = Instance.new("TextButton")
    ToggleBg.Size = UDim2.new(0, 36, 0, 18)
    ToggleBg.Position = UDim2.new(1, -36, 0.5, -9)
    ToggleBg.BackgroundColor3 = Config[key] and Theme.Green or Theme.ToggleOff
    ToggleBg.Text = ""
    ToggleBg.AutoButtonColor = false
    ToggleBg.Parent = Container
    Instance.new("UICorner", ToggleBg).CornerRadius = UDim.new(1, 0)

    local Circle = Instance.new("Frame")
    Circle.Size = UDim2.new(0, 14, 0, 14)
    Circle.Position = Config[key] and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
    Circle.BackgroundColor3 = Theme.Text
    Circle.Parent = ToggleBg
    Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)

    ToggleBg.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        if Config[key] then
            ToggleBg.BackgroundColor3 = Theme.Green
            Circle.Position = UDim2.new(1, -16, 0.5, -7)
        else
            ToggleBg.BackgroundColor3 = Theme.ToggleOff
            Circle.Position = UDim2.new(0, 2, 0.5, -7)
        end
        if isNoLag then toggleNoLag(Config[key]) end
        if key == "Aimbot" or key == "AimbotCircle" then
            FOVCircle.Visible = Config.AimbotCircle and Config.Aimbot
        end
    end)
end

createModernToggle(ContentESP, "ESP (Wallhack)", "ESP_Enabled", 0)
createModernToggle(ContentESP, "Show Names", "ESP_Names", 35)
createModernToggle(ContentESP, "Show Distance", "ESP_Distance", 70)
createModernToggle(ContentESP, "Highlight (Glow)", "ESP_Highlight", 105)

createModernToggle(ContentAimbot, "Enable Aimbot", "Aimbot", 0)
createModernToggle(ContentAimbot, "Show FOV Circle", "AimbotCircle", 35)

local Line = Instance.new("Frame")
Line.Size = UDim2.new(1, -10, 0, 1)
Line.Position = UDim2.new(0, 5, 0, 75)
Line.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
Line.Parent = ContentAimbot

local FovContainer = Instance.new("Frame")
FovContainer.Size = UDim2.new(1, 0, 0, 30)
FovContainer.Position = UDim2.new(0, 0, 0, 90)
FovContainer.BackgroundTransparency = 1
FovContainer.Parent = ContentAimbot

local FovLabel = Instance.new("TextLabel")
FovLabel.Size = UDim2.new(1, -100, 1, 0)
FovLabel.BackgroundTransparency = 1
FovLabel.Text = "FOV Radius"
FovLabel.TextColor3 = Theme.Text
FovLabel.Font = Enum.Font.GothamMedium
FovLabel.TextSize = 13
FovLabel.TextXAlignment = Enum.TextXAlignment.Left
FovLabel.Parent = FovContainer

local fovMinus = Instance.new("TextButton")
fovMinus.Size = UDim2.new(0, 24, 0, 24)
fovMinus.Position = UDim2.new(1, -75, 0.5, -12)
fovMinus.BackgroundColor3 = Theme.Bg
fovMinus.Text = "-"
fovMinus.TextColor3 = Theme.Text
fovMinus.Font = Enum.Font.GothamBold
fovMinus.TextSize = 14
fovMinus.Parent = FovContainer
Instance.new("UICorner", fovMinus).CornerRadius = UDim.new(0, 4)

local fovValue = Instance.new("TextLabel")
fovValue.Size = UDim2.new(0, 30, 0, 24)
fovValue.Position = UDim2.new(1, -50, 0.5, -12)
fovValue.BackgroundTransparency = 1
fovValue.Text = tostring(Config.AimbotFOV)
fovValue.TextColor3 = Theme.Accent
fovValue.Font = Enum.Font.GothamBold
fovValue.TextSize = 13
fovValue.Parent = FovContainer

local fovPlus = Instance.new("TextButton")
fovPlus.Size = UDim2.new(0, 24, 0, 24)
fovPlus.Position = UDim2.new(1, -20, 0.5, -12)
fovPlus.BackgroundColor3 = Theme.Bg
fovPlus.Text = "+"
fovPlus.TextColor3 = Theme.Text
fovPlus.Font = Enum.Font.GothamBold
fovPlus.TextSize = 14
fovPlus.Parent = FovContainer
Instance.new("UICorner", fovPlus).CornerRadius = UDim.new(0, 4)

fovMinus.MouseButton1Click:Connect(function()
    Config.AimbotFOV = math.max(30, Config.AimbotFOV - 20)
    fovValue.Text = tostring(Config.AimbotFOV)
    FOVCircle.Size = UDim2.new(0, Config.AimbotFOV * 2, 0, Config.AimbotFOV * 2)
    FOVCircle.Position = UDim2.new(0.5, -Config.AimbotFOV, 0.5, -Config.AimbotFOV)
end)

fovPlus.MouseButton1Click:Connect(function()
    Config.AimbotFOV = math.min(500, Config.AimbotFOV + 20)
    fovValue.Text = tostring(Config.AimbotFOV)
    FOVCircle.Size = UDim2.new(0, Config.AimbotFOV * 2, 0, Config.AimbotFOV * 2)
    FOVCircle.Position = UDim2.new(0.5, -Config.AimbotFOV, 0.5, -Config.AimbotFOV)
end)

createModernToggle(ContentMisc, "No Lag (Nature/Effects)", "NoLag", 0, true)

Ball.MouseButton1Click:Connect(function() Ball.Visible = false; Main.Visible = true end)
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false; Ball.Visible = true end)

-- ===== ESP CACHE =====
local espCache = {}

local function createESP(player)
    if player == LocalPlayer then return end
    local function onCharacter(char)
        if not char then return end
        local old = char:FindFirstChild("TLF_ESP"); if old then old:Destroy() end
        local oldHl = char:FindFirstChild("TLF_HL"); if oldHl then oldHl:Destroy() end

        task.wait(0.5)
        local part = getHighestPart(char)
        if not part then return end

        local billboard = Instance.new("BillboardGui")
        billboard.Name = "TLF_ESP"
        billboard.Adornee = part
        billboard.StudsOffset = Vector3.new(0, 2, 0)
        billboard.Size = UDim2.new(0, 200, 0, 40)
        billboard.AlwaysOnTop = true
        billboard.Parent = part

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.TextColor3 = Theme.Text
        label.TextStrokeTransparency = 0.3
        label.Font = Enum.Font.GothamBold
        label.TextSize = 14
        label.Text = player.Name
        label.Parent = billboard

        local highlight = Instance.new("Highlight")
        highlight.Name = "TLF_HL"
        highlight.Adornee = char
        highlight.FillTransparency = 0.5
        highlight.OutlineTransparency = 0
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Parent = char

        espCache[player] = { billboard = billboard, label = label, part = part, highlight = highlight, character = char }
    end
    if player.Character then onCharacter(player.Character) end
    player.CharacterAdded:Connect(onCharacter)
end

for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(function(p)
    local data = espCache[p]
    if data then
        if data.billboard then data.billboard:Destroy() end
        if data.highlight then data.highlight:Destroy() end
    end
    espCache[p] = nil
    teamColorCache[p] = nil 
end)

LocalPlayer.CharacterAdded:Connect(function()
    teamColorCache[LocalPlayer] = nil
end)

-- ===== UPDATE LOOP =====
RunService.RenderStepped:Connect(function(deltaTime)
    FOVCircle.Visible = Config.Aimbot and Config.AimbotCircle

    if not teamColorCache[LocalPlayer] then
        local myDetected = detectTeamColor(LocalPlayer)
        if myDetected then teamColorCache[LocalPlayer] = myDetected end
    end
    local myColor = teamColorCache[LocalPlayer]

    for player, data in pairs(espCache) do
        if not data.billboard or not data.billboard.Parent then 
            espCache[player] = nil
        else
            if not teamColorCache[player] then
                local detected = detectTeamColor(player)
                if detected then teamColorCache[player] = detected end
            end
            
            local theirColor = teamColorCache[player]
            
            if theirColor then
                data.label.TextColor3 = theirColor

                if data.highlight then
                    if Config.ESP_Enabled and Config.ESP_Highlight then
                        data.highlight.Enabled = true
                        data.highlight.FillColor = theirColor
                        data.highlight.OutlineColor = theirColor
                    else
                        data.highlight.Enabled = false
                    end
                end

                if Config.ESP_Enabled then
                    local part = data.part
                    if part and part.Parent then
                        local dist = 0
                        local myPart = LocalPlayer.Character and (LocalPlayer.Character:FindFirstChild("HumanoidRootPart") or getHighestPart(LocalPlayer.Character))
                        if myPart then dist = math.floor((myPart.Position - part.Position).Magnitude) end

                        if dist <= Config.MaxDistance then
                            data.billboard.Enabled = true
                            local nameText = ""
                            if Config.ESP_Names then nameText = player.Name end
                            if Config.ESP_Distance then nameText = nameText .. (nameText ~= "" and " | " or "") .. dist .. "m" end
                            data.label.Text = nameText
                        else
                            data.billboard.Enabled = false
                        end
                    else
                        data.billboard.Enabled = false
                    end
                else
                    data.billboard.Enabled = false
                end
            else
                data.billboard.Enabled = false
            end
        end
    end

    if Config.Aimbot and myColor then
        aimbotTimer = aimbotTimer + deltaTime
        
        if aimbotTimer >= Config.AimbotDelay then
            local closestEnemy = nil
            local shortestDistance = Config.AimbotFOV
            local myChar = LocalPlayer.Character
            local myHead = myChar and myChar:FindFirstChild("Head")

            if myHead then
                for _, player in ipairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
                        local theirColor = teamColorCache[player]
                        local isEnemy = (theirColor and theirColor ~= myColor)

                        if isEnemy then
                            local head = player.Character.Head
                            local targetPos = head.Position
                            
                            -- проверка дистанции
                            local distToTarget = (head.Position - myHead.Position).Magnitude
                            if distToTarget <= Config.AimbotMaxDist then
                                local screenPos, onScreen = Camera:WorldToViewportPoint(targetPos)
                                
                                if onScreen then
                                    local rayOrigin = Camera.CFrame.Position
                                    local rayDirection = (targetPos - rayOrigin)
                                    local raycastParams = RaycastParams.new()
                                    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, player.Character}
                                    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
                                    
                                    local rayResult = workspace:Raycast(rayOrigin, rayDirection, raycastParams)
                                    
                                    -- исправленный рейкаст: стена блокирует цель
                                    if not rayResult or rayResult.Distance >= rayDirection.Magnitude - 1 then
                                        local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
                                        local mousePos = Vector2.new(screenPos.X, screenPos.Y)
                                        local distanceToCenter = (mousePos - screenCenter).Magnitude
                                        
                                        if distanceToCenter < shortestDistance then
                                            shortestDistance = distanceToCenter
                                            closestEnemy = head
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end

            if closestEnemy then
                local targetCFrame = CFrame.new(Camera.CFrame.Position, closestEnemy.Position)
                Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, Config.AimbotSmooth)
                aimbotTimer = 0
            end
        end
    end
end)
