-- [[ MOAI HUB: RED CIRCLE AUTO-AIM & ESP ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- Cấu hình (Bạn có thể tự chỉnh)
local FOV_RADIUS = 150 -- Độ rộng của vòng tròn màu đỏ
local AIM_SMOOTHNESS = 0.2 -- Độ mượt khi xoay tâm (0.1 đến 1)

-- 1. Tạo vòng tròn FOV màu đỏ
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 2
FOVCircle.Color = Color3.fromRGB(255, 0, 0) -- Màu đỏ rực
FOVCircle.Filled = false
FOVCircle.Transparency = 0.8
FOVCircle.Visible = true
FOVCircle.Radius = FOV_RADIUS

-- 2. Hàm tìm người chơi gần tâm nhất
local function GetClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = math.huge

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid").Health > 0 then
            local pos, onScreen = Camera:WorldToViewportPoint(player.Character.HumanoidRootPart.Position)
            if onScreen then
                local distance = (Vector2.new(pos.X, pos.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
                if distance < shortestDistance and distance < FOV_RADIUS then
                    closestPlayer = player
                    shortestDistance = distance
                end
            end
        end
    end
    return closestPlayer
end

-- 3. Vòng lặp cập nhật (RenderStepped cho mượt)
RunService.RenderStepped:Connect(function()
    -- Luôn giữ vòng tròn ở giữa tâm chuột/màn hình
    FOVCircle.Position = Vector2.new(Mouse.X, Mouse.Y + 36) -- Offset 36 cho Roblox UI

    local target = GetClosestPlayer()
    if target then
        -- Auto Aim: Xoay Camera về phía mục tiêu
        local targetPos = target.Character.HumanoidRootPart.Position
        local lookVector = (targetPos - Camera.CFrame.p).Unit
        Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.p, targetPos), AIM_SMOOTHNESS)
        
        -- Hiệu ứng: Vòng tròn đổi sang màu xanh khi khóa mục tiêu (tùy chọn)
        FOVCircle.Color = Color3.fromRGB(255, 0, 0)
    else
        FOVCircle.Color = Color3.fromRGB(255, 0, 0)
    end
end)

print("🗿 MOAI HUB: RED CIRCLE AIMBOT ACTIVATED!")
