-- LocalScript
-- StarterPlayerScripts

local TeleportService = game:GetService("TeleportService")
local AssetService = game:GetService("AssetService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local gameId = game.GameId

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "AutoPlacesPanel"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 370, 0, 430)
frame.Position = UDim2.new(0.5, -185, 0.5, -215)
frame.BackgroundColor3 = Color3.fromRGB(20,20,20)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

Instance.new("UICorner", frame).CornerRadius = UDim.new(0,12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,40)
title.BackgroundTransparency = 1
title.Text = "AUTO PLACE FINDER"
title.Font = Enum.Font.GothamBold
title.TextSize = 22
title.TextColor3 = Color3.new(1,1,1)
title.Parent = frame

local scrolling = Instance.new("ScrollingFrame")
scrolling.Size = UDim2.new(1,-10,1,-50)
scrolling.Position = UDim2.new(0,5,0,45)
scrolling.BackgroundTransparency = 1
scrolling.ScrollBarThickness = 6
scrolling.CanvasSize = UDim2.new(0,0,0,0)
scrolling.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0,5)
layout.Parent = scrolling

local function createButton(name, placeId)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1,-5,0,50)
	button.BackgroundColor3 = Color3.fromRGB(35,35,35)
	button.TextColor3 = Color3.new(1,1,1)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 18
	button.Text = name.." | "..placeId
	button.Parent = scrolling

	Instance.new("UICorner", button).CornerRadius = UDim.new(0,10)

	button.MouseButton1Click:Connect(function()
		TeleportService:Teleport(placeId, player)
	end)
end

layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	scrolling.CanvasSize = UDim2.new(0,0,0,layout.AbsoluteContentSize.Y + 10)
end)

-- Автопоиск плейсов
local success, pages = pcall(function()
	return AssetService:GetGamePlacesAsync(gameId)
end)

if success and pages then
	repeat
		local current = pages:GetCurrentPage()

		for _, place in ipairs(current) do
			createButton(place.Name, place.PlaceId)
		end

		if not pages.IsFinished then
			pages:AdvanceToNextPageAsync()
		end
	until pages.IsFinished
else
	createButton("ERROR LOADING PLACES", game.PlaceId)
end
