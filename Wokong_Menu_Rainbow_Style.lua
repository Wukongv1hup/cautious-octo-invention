-- WOKONG • SUN WUKONG RAINBOW MENU (UI-only)
-- Upload the generated circular logo to Roblox and replace LOGO_ASSET_ID below.
-- Buttons are visual toggles only; they do not automate gameplay.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local guiParent = player:WaitForChild("PlayerGui")

local old = guiParent:FindFirstChild("Wokong")
if old then old:Destroy() end

local LOGO_ASSET_ID = "rbxassetid://0" -- replace with uploaded logo asset ID
local gui = Instance.new("ScreenGui")
gui.Name = "Wokong"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = guiParent

local open = Instance.new("ImageButton")
open.Name = "OpenButton"; open.Size = UDim2.fromOffset(72,72)
open.Position = UDim2.new(1,-90,0,130); open.BackgroundColor3 = Color3.fromRGB(20,20,27)
open.Image = LOGO_ASSET_ID; open.ScaleType = Enum.ScaleType.Fit; open.Parent = gui
Instance.new("UICorner",open).CornerRadius = UDim.new(1,0)
local openStroke = Instance.new("UIStroke",open); openStroke.Thickness=3

local panel = Instance.new("Frame")
panel.Name="Panel"; panel.Size=UDim2.new(0.78,0,0.72,0)
panel.Position=UDim2.new(0.5,0,0.5,0); panel.AnchorPoint=Vector2.new(0.5,0.5)
panel.ClipsDescendants=true; panel.BackgroundColor3=Color3.fromRGB(17,18,25)
panel.BackgroundTransparency=0.05; panel.Visible=false; panel.Parent=gui
Instance.new("UICorner",panel).CornerRadius=UDim.new(0,22)
local border=Instance.new("UIStroke",panel); border.Thickness=3

local logo = Instance.new("ImageLabel")
logo.Name="Logo"; logo.Size=UDim2.fromOffset(0,0); logo.Position=UDim2.fromOffset(14,12)
logo.BackgroundTransparency=1; logo.Image=LOGO_ASSET_ID; logo.Parent=panel
Instance.new("UICorner",logo).CornerRadius=UDim.new(1,0)

local title = Instance.new("TextLabel")
title.Name="Title"; title.Size=UDim2.new(1,-80,0,28); title.Position=UDim2.fromOffset(18,12)
title.BackgroundTransparency=1; title.Text="WOKONG"; title.TextColor3=Color3.fromRGB(255,40,100)
title.Font=Enum.Font.GothamBold; title.TextSize=20; title.TextXAlignment=Enum.TextXAlignment.Left; title.Parent=panel
local subtitle=Instance.new("TextLabel")
subtitle.Size=UDim2.new(1,-80,0,28); subtitle.Position=UDim2.fromOffset(18,40)
subtitle.BackgroundTransparency=1; subtitle.Text="SUN WUKONG • RAINBOW  (drag)"
subtitle.TextColor3=Color3.fromRGB(255,40,100); subtitle.Font=Enum.Font.GothamBold
subtitle.TextSize=14; subtitle.TextXAlignment=Enum.TextXAlignment.Left; subtitle.Parent=panel

local close=Instance.new("TextButton")
close.Name="Close"; close.Size=UDim2.fromOffset(42,42); close.Position=UDim2.new(1,-54,0,12)
close.BackgroundColor3=Color3.fromRGB(72,25,34); close.Text="X"; close.TextColor3=Color3.new(1,1,1)
close.Font=Enum.Font.GothamBold; close.TextSize=18; close.Parent=panel
Instance.new("UICorner",close).CornerRadius=UDim.new(0,12)

local scroll=Instance.new("ScrollingFrame")
scroll.Name="List"; scroll.Size=UDim2.new(1,-24,1,-92); scroll.Position=UDim2.fromOffset(12,82)
scroll.BackgroundTransparency=1; scroll.BorderSizePixel=0; scroll.ScrollBarThickness=4
scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y; scroll.CanvasSize=UDim2.new(); scroll.Parent=panel
local layout=Instance.new("UIListLayout",scroll); layout.Padding=UDim.new(0,9); layout.SortOrder=Enum.SortOrder.LayoutOrder
local toggles={}; local order=0
local names={"Auto Farm Level","Auto Farm Bones","Auto Farm Katakuri","Auto Farm Tyrant","Aura Farm"}
for _,name in ipairs(names) do
 order+=1
 local b=Instance.new("TextButton"); b.Name="Toggle_"..name:gsub("%W","_")
 b.Size=UDim2.new(1,-4,0,58); b.BackgroundColor3=Color3.fromRGB(34,34,43)
 b.Text=name.."  (OFF)"; b.TextColor3=Color3.fromRGB(245,245,245)
 b.Font=Enum.Font.GothamBold; b.TextSize=17; b.LayoutOrder=order; b.Parent=scroll
 Instance.new("UICorner",b).CornerRadius=UDim.new(0,13)
 local s=Instance.new("UIStroke",b); s.Thickness=1; s.Transparency=0.75
 toggles[name]=false
 b.Activated:Connect(function()
  toggles[name]=not toggles[name]
  b.Text=name..(toggles[name] and "  (ON)" or "  (OFF)")
  b.BackgroundColor3=toggles[name] and Color3.fromRGB(50,48,66) or Color3.fromRGB(34,34,43)
 end)
end
open.Activated:Connect(function() panel.Visible=not panel.Visible end)
close.Activated:Connect(function() panel.Visible=false end)

-- Drag the panel from its header area (title/logo region).
local dragging, startInput, startPos=false,nil,nil
panel.InputBegan:Connect(function(input)
 if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
  if input.Position.Y-panel.AbsolutePosition.Y<=64 then dragging=true; startInput=input.Position; startPos=panel.Position end
 end
end)
UserInputService.InputChanged:Connect(function(input)
 if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
  local d=input.Position-startInput
  panel.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
 end
end)
UserInputService.InputEnded:Connect(function(input)
 if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end
end)

local hue=0
RunService.RenderStepped:Connect(function(dt)
 hue=(hue+dt*0.15)%1; local c=Color3.fromHSV(hue,1,1)
 border.Color=c; openStroke.Color=c
end)
