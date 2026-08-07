-- LocalScript | StarterPlayerScripts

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
frame.Size = UDim2.new(0, 370, 0, 450)
frame.Position = UDim2.new(0.5, -185, 0.5, -225)
frame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)

-- Заголовок
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 44)
title.BackgroundTransparency = 1
title.Text = "🔍 AUTO PLACE FINDER"
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.TextColor3 = Color3.new(1, 1, 1)
title.Parent = frame

-- Статус
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -10, 0, 22)
status.Position = UDim2.new(0, 5, 0, 44)
status.BackgroundTransparency = 1
status.Text = "⏳ Загрузка плейсов..."
status.Font = Enum.Font.Gotham
status.TextSize = 13
status.TextColor3 = Color3.fromRGB(160, 160, 160)
status.Parent = frame

-- Скролл
local scrolling = Instance.new("ScrollingFrame")
scrolling.Size = UDim2.new(1, -10, 1, -75)
scrolling.Position = UDim2.new(0, 5, 0, 70)
scrolling.BackgroundTransparency = 1
scrolling.ScrollBarThickness = 5
scrolling.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 80)
scrolling.CanvasSize = UDim2.new(0, 0, 0, 0)
scrolling.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.Parent = scrolling

layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	scrolling.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
end)

-- Кнопка закрытия
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -35, 0, 7)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
closeBtn.Text = "✕"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 16
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Parent = frame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)
closeBtn.MouseButton1Click:Connect(function()
	gui:Destroy()
end)

-- Создание кнопки плейса
local function createPlaceButton(name, placeId, order)
	local isCurrent = (placeId == game.PlaceId)

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -4, 0, 54)
	btn.BackgroundColor3 = isCurrent
		and Color3.fromRGB(30, 70, 30)
		or  Color3.fromRGB(30, 30, 30)
	btn.AutoButtonColor = false
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 15
	btn.Text = ""
	btn.LayoutOrder = order
	btn.Parent = scrolling
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

	-- Текст внутри кнопки
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -10, 1, 0)
	label.Position = UDim2.new(0, 10, 0, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 14
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextWrapped = true
	label.Text = (isCurrent and "▶  " or "   ") .. name .. "\n   ID: " .. tostring(placeId)
	label.Parent = btn

	if isCurrent then
		label.TextColor3 = Color3.fromRGB(100, 220, 100)
	end

	-- Hover эффект
	btn.MouseEnter:Connect(function()
		if not isCurrent then
			btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
		end
	end)
	btn.MouseLeave:Connect(function()
		if not isCurrent then
			btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
		end
	end)

	btn.MouseButton1Click:Connect(function()
		if isCurrent then
			status.Text = "⚠ Вы уже здесь!"
			return
		end

		-- Блокируем повторные нажатия
		btn.Active = false
		btn.BackgroundColor3 = Color3.fromRGB(20, 60, 100)
		label.Text = "   ⏳ Телепортация в " .. name .. "..."
		status.Text = "🚀 Переход в: " .. name

		-- НОВЫЙ метод телепортации
		local ok, err = pcall(function()
			TeleportService:TeleportAsync(placeId, { player })
		end)

		if not ok then
			warn("Teleport failed:", err)
			status.Text = "❌ Ошибка: " .. tostring(err):sub(1, 60)
			btn.BackgroundColor3 = Color3.fromRGB(80, 25, 25)
			label.Text = "   ⚠ " .. name .. "\n   ID: " .. tostring(placeId)

			-- Разблокируем кнопку через 3 сек
			task.delay(3, function()
				btn.Active = true
				btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
				label.Text = "   " .. name .. "\n   ID: " .. tostring(placeId)
			end)
		end
	end)
end

-- Загрузка плейсов
task.spawn(function()
	local ok, pages = pcall(function()
		return AssetService:GetGamePlacesAsync(gameId)
	end)

	if not ok or not pages then
		status.Text = "❌ Не удалось загрузить плейсы"
		-- Фолбэк — текущий плейс
		createPlaceButton("Текущий плейс (fallback)", game.PlaceId, 0)
		return
	end

	local count = 0

	repeat
		local pageOk, items = pcall(function()
			return pages:GetCurrentPage()
		end)

		if not pageOk then
			status.Text = "⚠ Ошибка чтения страницы"
			break
		end

		for _, place in ipairs(items) do
			-- Пропускаем плейсы без имени
			local placeName = (place.Name and place.Name ~= "") and place.Name or ("Place " .. place.PlaceId)
			createPlaceButton(placeName, place.PlaceId, count)
			count += 1
		end

		if not pages.IsFinished then
			local advOk, advErr = pcall(function()
				pages:AdvanceToNextPageAsync()
			end)
			if not advOk then
				warn("Page advance error:", advErr)
				break
			end
		end

	until pages.IsFinished

	if count == 0 then
		status.Text = "😕 Плейсы не найдены"
	else
		status.Text = "✅ Найдено плейсов: " .. count
	end
end)
