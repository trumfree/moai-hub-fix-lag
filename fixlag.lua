-- Moai Hub: Super Lag Fix for Mobile (Version 2.0 Ultra)
local function OptimizeGraphics()
    local Lighting = game:GetService("Lighting")
    local Terrain = game:GetService("Workspace"):FindFirstChildOfClass("Terrain")

    -- 1. Giảm thiểu hiệu ứng môi trường (Mobile Focus)
    Terrain.WaterWaveSize = 0
    Terrain.WaterWaveSpeed = 0
    Terrain.WaterReflectance = 0
    Terrain.WaterTransparency = 0
    Terrain.WaterColor = Color3.fromRGB(0, 0, 0) -- Làm đen nước cho nhẹ
    
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9
    Lighting.Brightness = 0 -- Giảm độ sáng tổng thể để tiết kiệm năng lượng
    Lighting.ClockTime = 14 -- Cố định thời gian giữa trưa
    
    -- 2. "Tàn sát" hiệu ứng hậu kỳ và hạt
    for _, v in pairs(game:GetDescendants()) do
        if v:IsA("BlurEffect") or v:IsA("SunRaysEffect") or v:IsA("ColorCorrectionEffect") or v:IsA("BloomEffect") or v:IsA("DepthOfFieldEffect") then
            v.Enabled = false
        elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
            v.Enabled = false
        elseif v:IsA("Explosion") then
            v.Visible = false
        elseif v:IsA("Decal") or v:IsA("Texture") then
            v.Transparency = 1 -- Làm trong suốt vân bề mặt
        end
    end

    -- 3. Cố định vật liệu sang Nhựa Phẳng (Phần quan trọng nhất)
    for _, v in pairs(game:GetDescendants()) do
        if v:IsA("BasePart") then
            v.Material = Enum.Material.SmoothPlastic
            v.Reflectance = 0
            v.CastShadow = false -- Tắt bóng của từng vật thể
        end
    end

    -- 4. Tự động xóa Object ở quá xa (Object Culling)
    -- Chức năng này sẽ xóa các vật thể ngoài tầm nhìn của Camera
    local RunService = game:GetService("RunService")
    local CurrentCamera = workspace.CurrentCamera
    
    RunService.Heartbeat:Connect(function()
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and not obj:IsDescendantOf(game.Players.LocalPlayer.Character) then
                local vector, onScreen = CurrentCamera:WorldToScreenPoint(obj.Position)
                if not onScreen then
                    -- Ẩn object nếu nó nằm ngoài màn hình
                    obj.Transparency = 1
                else
                    obj.Transparency = 0
                end
            end
        end
    end)

    print("Moai Hub: Super Lag Fix (Mobile) Enabled!")
end

OptimizeGraphics()
