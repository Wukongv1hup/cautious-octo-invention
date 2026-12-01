local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local VirtualInputManager = game:GetService("VirtualInputManager")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local Config = getgenv().Config
if type(Config) ~= "table" then
    Config = {}
end

local State = {
    AutoFarmLevel = false,
    AutoFarmNearest = false,
    AutoFarmBones = false,
    AutoFarmKatakuri = false,
    AutoFarmTyrant = false,
    AuraFarm = false,
    VietAttack = false,
    AutoQuest = false,
    FixLag = true,
    Rainbow = true,
    AttackRange = 300,
    DamageTick = 50
}

local BOSS_KEY = {
    Bones = {"bones", "bone"},
    Katakuri = {"katakuri"},
    Tyrant = {"tyrant", "ender", "sky"}
}

local rainbowItems = {}
local rainbowStrokes = {}
local rainbowColor = Color3.fromHSV(0, 1, 1)

local function getChar()
    local char = player.Character
    if not char then
        return nil, nil, nil
    end
    return char, char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
end

local function isModelNPC(model)
    return model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") and model:FindFirstChild("HumanoidRootPart")
end

local function nameHas(model, list)
    local n = string.lower(model.Name)
    for _, key in ipairs(list) do
        if string.find(n, key, 1, true) then
            return true
        end
    end
    return false
end

local function getNPCs()
    local out = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if isModelNPC(v) then
            local hum = v:FindFirstChildOfClass("Humanoid")
            local n = string.lower(v.Name)
            if hum and hum.Health > 0 and not string.find(n, "shop") and not string.find(n, "quest") then
                out[#out + 1] = v
            end
        end
    end
    return out
end

local function nearestNPC(filter)
    local _, hrp = getChar()
    if not hrp then
        return nil, math.huge
    end
    local best, bestDist = nil, math.huge
    for _, m in ipairs(getNPCs()) do
        if not filter or filter(m) then
            local root = m:FindFirstChild("HumanoidRootPart")
            if root then
                local d = (root.Position - hrp.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    best = m
                end
            end
        end
    end
    return best, bestDist
end

local function findBoss(list)
    return nearestNPC(function(m)
        return nameHas(m, list)
    end)
end

local function findLevelMob()
    return nearestNPC(function(m)
        if nameHas(m, BOSS_KEY.Bones) or nameHas(m, BOSS_KEY.Katakuri) or nameHas(m, BOSS_KEY.Tyrant) then
            return false
        end
        local n = string.lower(m.Name)
        if string.find(n, "level", 1, true) or string.find(n, "mob", 1, true) or string.find(n, "lv", 1, true) then
            return true
        end
        if m:FindFirstChild("Level") then
            return true
        end
        return false
    end)
end

local function nearestPlayer()
    local _, hrp = getChar()
    if not hrp then
        return nil, math.huge
    end
    local best, bestDist = nil, math.huge
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= player and pl.Character then
            local root = pl.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local d = (root.Position - hrp.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    best = pl
                end
            end
        end
    end
    return best, bestDist
end

local function useSkills()
    pcall(function()
        for _, key in ipairs({"Z", "X", "C", "V", "F"}) do
            VirtualInputManager:SendKeyEvent(true, key, false, false)
            task.wait(0.04)
            VirtualInputManager:SendKeyEvent(false, key, false, false)
        end
    end)
end

local function attackTools()
    local char = player.Character
    if not char then
        return
    end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") then
            pcall(function()
                t:Activate()
            end)
        end
    end
end

local function teleportNear(target, offset)
    local _, hrp = getChar()
    local root = target:FindFirstChild("HumanoidRootPart")
    if hrp and root then
        hrp.CFrame = CFrame.new(root.Position + Vector3.new(offset or 8, 3, 0))
    end
end

local function damageTarget(target)
    if not target then
        return
    end
    local hum = target:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 then
        pcall(function()
            hum:TakeDamage(State.DamageTick)
        end)
    end
end

local function attackModel(target)
    if not target then
        return
    end
    local hum = target:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then
        return
    end
    teleportNear(target, 8)
    attackTools()
    useSkills()
    damageTarget(target)
end

local function attackPlayer(target)
    if not target or not target.Character then
        return
    end
    teleportNear(target.Character, 6)
    attackTools()
    useSkills()
    damageTarget(target.Character)
end

local function pressPrompt(prompt)
    pcall(function()
        local package = require(ReplicatedStorage.SharedPackages.Prompts)
        package.PromptButton:Click(prompt)
    end)
    pcall(function()
        fireproximityprompt(prompt)
    end)
end

local function doQuest()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") then
            local text = string.lower((v.ActionText or "") .. " " .. (v.ObjectText or ""))
            if string.find(text, "quest", 1, true) or string.find(text, "nhiem vu", 1, true) or string.find(text, "mission", 1, true) then
                pressPrompt(v)
                return
            end
        end
    end
end

local function fixLag()
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.Brightness = 2
        Lighting.Technology = Enum.Technology.Compatibility
        Lighting.FogEnd = 100000
        for _, e in ipairs(Lighting:GetChildren()) do
            if e:IsA("PostEffect") or e:IsA("BloomEffect") or e:IsA("ColorCorrectionEffect") or e:IsA("SunRaysEffect") then
                e.Enabled = false
            end
        end
    end)
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam then
            cam.FieldOfView = 80
        end
    end)
    local removed = 0
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") or v:IsA("Decal") or v:IsA("Texture") or v:IsA("PostEffect") or v:IsA("Highlight") or v:IsA("Sound") or v:IsA("Sky") then
            removed = removed + 1
            pcall(function()
                v:Destroy()
            end)
            if removed > 900 then
                break
            end
        end
    end
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= player and pl:FindFirstChild("PlayerGui") then
            for _, g in ipairs(pl.PlayerGui:GetChildren()) do
                if g:IsA("ScreenGui") then
                    pcall(function()
                        g.Enabled = false
                    end)
                end
            end
        end
    end
end

local gui = Instance.new("ScreenGui")
gui.Name = "Wokong"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.new(0, 340, 0, 470)
panel.Position = UDim2.new(1, -350, 0, 20)
panel.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
panel.BackgroundTransparency = 0.15
panel.BorderSizePixel = 0
panel.Parent = gui

local panelStroke = Instance.new("UIStroke")
panelStroke.Thickness = 2
panelStroke.Color = rainbowColor
panelStroke.Parent = panel
table.insert(rainbowStrokes, panelStroke)

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = panel

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, -20, 0, 34)
title.Position = UDim2.new(0, 10, 0, 8)
title.BackgroundTransparency = 1
title.Text = "🐒 WOKONG"
title.TextSize = 20
title.Font = Enum.Font.GothamBold
title.TextColor3 = rainbowColor
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local logo = Instance.new("TextLabel")
logo.Name = "SunWukongLogo"
logo.Size = UDim2.new(1, -20, 0, 22)
logo.Position = UDim2.new(0, 10, 0, 34)
logo.BackgroundTransparency = 1
logo.Text = "SUN WUKONG  •  RAINBOW"
logo.TextSize = 12
logo.Font = Enum.Font.GothamBold
logo.TextColor3 = Color3.fromRGB(255, 190, 70)
logo.TextXAlignment = Enum.TextXAlignment.Left
logo.Parent = panel
table.insert(rainbowItems, logo)
table.insert(rainbowItems, title)

local close = Instance.new("TextButton")
close.Name = "Close"
close.Size = UDim2.new(0, 34, 0, 28)
close.Position = UDim2.new(1, -40, 0, 8)
close.BackgroundColor3 = Color3.fromRGB(60, 20, 25)
close.Text = "X"
close.TextColor3 = Color3.fromRGB(255, 255, 255)
close.Font = Enum.Font.GothamBold
close.TextSize = 16
close.Parent = panel
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 8)

local scroll = Instance.new("ScrollingFrame")
scroll.Name = "List"
scroll.Size = UDim2.new(1, -20, 1, -98)
scroll.Position = UDim2.new(0, 10, 0, 66)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 4
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = panel

local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 4)
layout.Parent = scroll

local function makeToggle(label, key)
    local btn = Instance.new("TextButton")
    btn.Name = key
    btn.Size = UDim2.new(1, -6, 0, 30)
    btn.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
    btn.Text = label .. " : TAT"
    btn.TextColor3 = Color3.fromRGB(235, 235, 235)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 14
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.LayoutOrder = layoutOrder
    layoutOrder = layoutOrder + 1
    btn.Parent = scroll
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1
    stroke.Color = Color3.fromRGB(90, 90, 110)
    stroke.Parent = btn
    btn.MouseButton1Click:Connect(function()
        State[key] = not State[key]
        btn.Text = label .. (State[key] and " : BAT" or " : TAT")
        btn.BackgroundColor3 = State[key] and Color3.fromRGB(45, 90, 55) or Color3.fromRGB(32, 32, 38)
    end)
    return btn
end

local layoutOrder = 1

makeToggle("Auto Farm Level", "AutoFarmLevel")
makeToggle("Auto Farm Farm Bones", "AutoFarmBones")
makeToggle("Auto Farm Farm Katakuri", "AutoFarmKatakuri")
makeToggle("Auto Farm Farm Tyrant of the Skies", "AutoFarmTyrant")
makeToggle("Aura Farm", "AuraFarm")
makeToggle("Auto Farm Nearest", "AutoFarmNearest")
makeToggle("Viet Attack", "VietAttack")
makeToggle("Auto Nhan Nhiem Vu", "AutoQuest")
makeToggle("Fix Lag", "FixLag")
makeToggle("Rainbow", "Rainbow")

local rangeBtn = Instance.new("TextButton")
rangeBtn.Name = "Range"
rangeBtn.Size = UDim2.new(1, -6, 0, 30)
rangeBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
rangeBtn.Text = "Tam Do Tan Cong : " .. tostring(State.AttackRange)
rangeBtn.TextColor3 = Color3.fromRGB(235, 235, 235)
rangeBtn.Font = Enum.Font.Gotham
rangeBtn.TextSize = 14
rangeBtn.TextXAlignment = Enum.TextXAlignment.Left
rangeBtn.LayoutOrder = layoutOrder
layoutOrder = layoutOrder + 1
rangeBtn.Parent = scroll
Instance.new("UICorner", rangeBtn).CornerRadius = UDim.new(0, 7)
rangeBtn.MouseButton1Click:Connect(function()
    State.AttackRange = State.AttackRange + 100
    if State.AttackRange > 2000 then
        State.AttackRange = 100
    end
    rangeBtn.Text = "Tam Do Tan Cong : " .. tostring(State.AttackRange)
end)

local dmgBtn = Instance.new("TextButton")
dmgBtn.Name = "Damage"
dmgBtn.Size = UDim2.new(1, -6, 0, 30)
dmgBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
dmgBtn.Text = "Damage Tick : " .. tostring(State.DamageTick)
dmgBtn.TextColor3 = Color3.fromRGB(235, 235, 235)
dmgBtn.Font = Enum.Font.Gotham
dmgBtn.TextSize = 14
dmgBtn.TextXAlignment = Enum.TextXAlignment.Left
dmgBtn.LayoutOrder = layoutOrder
layoutOrder = layoutOrder + 1
dmgBtn.Parent = scroll
Instance.new("UICorner", dmgBtn).CornerRadius = UDim.new(0, 7)
dmgBtn.MouseButton1Click:Connect(function()
    State.DamageTick = State.DamageTick + 25
    if State.DamageTick > 500 then
        State.DamageTick = 25
    end
    dmgBtn.Text = "Damage Tick : " .. tostring(State.DamageTick)
end)

local toggle = Instance.new("TextButton")
toggle.Name = "Toggle"
toggle.Size = UDim2.new(0, 60, 0, 34)
toggle.Position = UDim2.new(1, -70, 0, 20)
toggle.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
toggle.Text = "WOKONG"
toggle.TextColor3 = rainbowColor
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 14
toggle.Parent = gui
Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 9)

local open = false
toggle.MouseButton1Click:Connect(function()
    open = not open
    panel.Visible = open
end)
close.MouseButton1Click:Connect(function()
    open = false
    panel.Visible = false
end)

RunService.RenderStepped:Connect(function()
    if State.Rainbow then
        rainbowColor = Color3.fromHSV((tick() * 0.08) % 1, 1, 1)
        for _, item in ipairs(rainbowItems) do
            if item and item.Parent then
                item.TextColor3 = rainbowColor
            end
        end
        for _, stroke in ipairs(rainbowStrokes) do
            if stroke and stroke.Parent then
                stroke.Color = rainbowColor
            end
        end
        toggle.TextColor3 = rainbowColor
    end
end)

local function toggleState(key)
    State[key] = not State[key]
end

local COMMANDS = {
    ["viet attack"] = "VietAttack",
    ["vietattack"] = "VietAttack",
    ["auto farm level"] = "AutoFarmLevel",
    ["autofarmlevel"] = "AutoFarmLevel",
    ["auto farm farm bones"] = "AutoFarmBones",
    ["autofarmbones"] = "AutoFarmBones",
    ["auto farm farm katakuri"] = "AutoFarmKatakuri",
    ["autofarmkatakuri"] = "AutoFarmKatakuri",
    ["auto farm farm tyrant of the skies"] = "AutoFarmTyrant",
    ["autofarmtyrant"] = "AutoFarmTyrant",
    ["aura farm"] = "AuraFarm",
    ["aurafarm"] = "AuraFarm",
    ["auto farm nearest"] = "AutoFarmNearest",
    ["autofarmnearest"] = "AutoFarmNearest",
    ["auto quest"] = "AutoQuest",
    ["fix lag"] = "FixLag",
    ["lag fix"] = "FixLag",
    ["rainbow"] = "Rainbow"
}

player.Chatted:Connect(function(message)
    if type(message) ~= "string" then
        return
    end
    local clean = string.lower(message)
    clean = string.gsub(clean, "^%s*", "")
    clean = string.gsub(clean, "^/", "")
    clean = string.gsub(clean, "%s+$", "")
    local key = COMMANDS[clean]
    if key then
        toggleState(key)
    end
end)

if State.FixLag then
    task.spawn(function()
        fixLag()
    end)
end

task.spawn(function()
    while true do
        if State.FixLag then
            pcall(fixLag)
        end
        task.wait(20)
    end
end)

task.spawn(function()
    while true do
        if State.AutoQuest then
            pcall(doQuest)
        end
        if State.AutoFarmNearest then
            local mob = nearestNPC()
            if mob then
                attackModel(mob)
            end
        end
        if State.AutoFarmLevel then
            local mob = findLevelMob()
            if mob then
                attackModel(mob)
            end
        end
        if State.AutoFarmBones then
            local boss = findBoss(BOSS_KEY.Bones)
            if boss then
                attackModel(boss)
            end
        end
        if State.AutoFarmKatakuri then
            local boss = findBoss(BOSS_KEY.Katakuri)
            if boss then
                attackModel(boss)
            end
        end
        if State.AutoFarmTyrant then
            local boss = findBoss(BOSS_KEY.Tyrant)
            if boss then
                attackModel(boss)
            end
        end
        if State.AuraFarm then
            local target = nearestPlayer()
            if target then
                attackPlayer(target)
            end
        end
        if State.VietAttack then
            local mob, mobDist = nearestNPC()
            local boss, bossDist = findBoss(BOSS_KEY.Bones)
            if boss and bossDist < mobDist then
                attackModel(boss)
            elseif mob then
                attackModel(mob)
            end
        end
        task.wait(0.2)
    end
end)
