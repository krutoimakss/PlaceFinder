-- Замени только строку телепортации на старый метод:

btn.MouseButton1Click:Connect(function()
    if isCurrent then
        status.Text = "⚠ Вы уже здесь!"
        return
    end

    btn.Active = false
    btn.BackgroundColor3 = Color3.fromRGB(20, 60, 100)
    label.Text = "   ⏳ Телепортация..."
    status.Text = "🚀 Переход в: " .. name

    -- Старый метод — работает с LocalScript
    local ok, err = pcall(function()
        TeleportService:Teleport(placeId)  -- без player, просто placeId
    end)

    if not ok then
        status.Text = "❌ " .. tostring(err):sub(1, 60)
        btn.Active = true
        btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        label.Text = "   " .. name .. "\n   ID: " .. tostring(placeId)
    end
end)
