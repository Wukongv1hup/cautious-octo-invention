-- WOKONG GUI (stable mobile layout demo)
-- UI-only toggles: this file does not automate gameplay, damage players, or teleport.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

local pg = player:WaitForChild("PlayerGui")
local old = pg:FindFirstChild("Wokong")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "Wokong"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = pg

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.new(0, 300, 0, 360)
panel.Position = UDim2.new(1, -310, 0, 16)
panel.BackgroundColor3 = Color3.fromRGB(20,20,24)
panel.BackgroundTransparency = 0.08
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0,12)
local stroke = Instance.new("UIStroke", panel); stroke.Thickness = 2

local header = Instance.new("TextButton")
header.Name = "Header"
header.Size = UDim2.new(1,-50,0,56)
header.Position = UDim2.new(0,10,0,4)
header.BackgroundTransparency = 1
header.Text = "WOKONG\nSUN WUKONG • RAINBOW  (drag)"
header.TextColor3 = Color3.fromRGB(255,255,255)
header.Font = Enum.Font.GothamBold
header.TextSize = 15
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = panel

local close = Instance.new("TextButton")
close.Name = "Close"
close.Size = UDim2.new(0,34,0,30)
close.Position = UDim2.new(1,-40,0,8)
close.BackgroundColor3 = Color3.fromRGB(70,25,30)
close.Text = "X"; close.TextColor3 = Color3.new(1,1,1)
close.Font = Enum.Font.GothamBold; close.TextSize = 16
close.Parent = panel
Instance.new("UICorner", close).CornerRadius = UDim.new(0,8)

local scroll = Instance.new("ScrollingFrame")
scroll.Name = "List"
scroll.Size = UDim2.new(1,-20,1,-72)
scroll.Position = UDim2.new(0,10,0,64)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 4
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new(0,0,0,0)
scroll.Parent = panel
local layout = Instance.new("UIListLayout", scroll)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0,6)
local order = 1
local toggles = {}
local function addToggle(label)
  local b = Instance.new("TextButton")
  b.Name = label:gsub("%W","_")
  b.Size = UDim2.new(1,-6,0,38)
  b.BackgroundColor3 = Color3.fromRGB(34,34,42)
  b.Text = label .. "  [OFF]"
  b.TextColor3 = Color3.fromRGB(240,240,240)
  b.Font = Enum.Font.Gotham; b.TextSize = 14
  b.LayoutOrder = order; order += 1
  b.Parent = scroll
  Instance.new("UICorner", b).CornerRadius = UDim.new(0,8)
  local s = Instance.new("UIStroke", b); s.Thickness = 1
  b.Activated:Connect(function()
    toggles[label] = not toggles[label]
    b.Text = label .. (toggles[label] and "  [ON]" or "  [OFF]")
    b.BackgroundColor3 = toggles[label] and Color3.fromRGB(40,90,55) or Color3.fromRGB(34,34,42)
  end)
end
for _,name in ipairs({"Auto Farm Level","Auto Farm Bones","Auto Farm Katakuri","Auto Farm Tyrant","Aura Farm","Auto Farm Nearest","Viet Attack","Auto Quest","Fix Lag","Rainbow"}) do addToggle(name) end

local openBtn = Instance.new("TextButton")
openBtn.Name = "OpenButton"
openBtn.Size = UDim2.new(0,100,0,40)
openBtn.Position = UDim2.new(1,-110,0,16)
openBtn.BackgroundColor3 = Color3.fromRGB(30,30,36)
openBtn.Text = "WOKONG"
openBtn.TextColor3 = Color3.new(1,1,1)
openBtn.Font = Enum.Font.GothamBold; openBtn.TextSize = 15
openBtn.Parent = gui
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0,10)
openBtn.Activated:Connect(function() panel.Visible = not panel.Visible end)
close.Activated:Connect(function() panel.Visible = false end)

-- Drag panel with mouse or touch using header
local dragging, dragStart, startPos = false, nil, nil
header.InputBegan:Connect(function(input)
  if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
    dragging = true; dragStart = input.Position; startPos = panel.Position
  end
end)
UserInputService.InputChanged:Connect(function(input)
  if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
    local delta = input.Position - dragStart
    panel.Position = UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y)
  end
end)
UserInputService.InputEnded:Connect(function(input)
  if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)

-- Responsive sizing for small screens
local function fit()
  local camera = workspace.CurrentCamera
  if not camera then return end
  local v = camera.ViewportSize
  panel.Size = UDim2.new(0, math.min(300, math.max(230, v.X-24)), 0, math.min(360, math.max(240, v.Y-80)))
  if panel.Position.X.Offset == 0 then panel.Position = UDim2.new(0,12,0,12) end
end
fit()
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit) end

local hue = 0
RunService.RenderStepped:Connect(function(dt)
  if toggles["Rainbow"] then
    hue = (hue + dt*0.15) % 1
    local c = Color3.fromHSV(hue,1,1)
    stroke.Color = c; header.TextColor3 = c; openBtn.TextColor3 = c
  end
end)
