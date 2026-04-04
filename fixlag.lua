-- [[ MOAI HUB: SILENT AIM & HITBOX EXPANDER ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = workspace.CurrentCamera

-- CẤU HÌNH SIÊU CẤP
_G.MoaiConfig = {
    SilentAim = true,
    HitboxSize = 15, -- Kích thước Hitbox (10-20 là vừa, cao quá dễ bị kick)
    HitboxTransparency = 0.5, -- Độ trong suốt của khối Hitbox đỏ
    TeamCheck = true, -- Không bắn đồng đội
    FOV = 250
}

-- 1. VÒNG TRÒN FOV (Dùng để xác định vùng Silent Aim)
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1
FOVCircle.Color = Color3.fromRGB(255, 0, 0)
FOVCircle.Transparency = 0.5
FOVCircle.Filled = false
FOVCircle.Visible = true
FOVCircle.Radius = _G.MoaiConfig.FOV

-- 2. HÀM TÌM MỤC TIÊU GẦN CHUỘT NHẤT
local function GetClosestTarget()
    local target = nil
    local shortestDistance = _G.MoaiConfig.FOV

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            if _G.MoaiConfig.TeamCheck and p.Team == LocalPlayer.Team then continue end
            
            local pos, onScreen = Camera:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)
            if onScreen then
                local distance = (Vector2.new(pos.X, pos.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
                if distance < shortestDistance then
                    target = p
                    shortestDistance = distance
                end
            end
        end
    end
    return target
end

-- 3. CƠ CHẾ SILENT AIM (Hooking Index)
-- Cơ chế này giúp đạn tự bay vào mục tiêu kể cả khi bạn không chỉ thẳng tâm vào họ
local mt = getrawmetatable(game)
local oldIndex = mt.__index
setreadonly(mt, false)

mt.__index = newcclosure(function(self, idx)
    if self == Mouse and (idx == "Hit" or idx == "Target") and _G.MoaiConfig.SilentAim then
        local target = GetClosestTarget()
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            return (idx == "Hit" and target.Character.HumanoidRootPart.CFrame or target.Character.HumanoidRootPart)
        end
    end
    return oldIndex(self, idx)
end)
setreadonly(mt, true)

-- 4. TĂNG HITBOX ĐỐI THỦ (Phóng to người chơi khác)
RunService.RenderStepped:Connect(function()
    FOVCircle.Position = Vector2.new(Mouse.X, Mouse.Y + 36)
    
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            if _G.MoaiConfig.TeamCheck and p.Team == LocalPlayer.Team then 
                p.Character.HumanoidRootPart.Size = Vector3.new(2, 2, 1) -- Reset kích thước đồng đội
                p.Character.HumanoidRootPart.CanCollide = true
                continue 
            end
            
            local hrp = p.Character.HumanoidRootPart
            hrp.Size = Vector3.new(_G.MoaiConfig.HitboxSize, _G.MoaiConfig.HitboxSize, _G.MoaiConfig.HitboxSize)
            hrp.Transparency = _G.MoaiConfig.HitboxTransparency
            hrp.Color = Color3.fromRGB(255, 0, 0)
            hrp.Material = Enum.Material.Neon
            hrp.CanCollide = false -- Tránh việc bạn bị đâm vào hitbox khổng lồ này
        end
    end
end)

print("🗿 MOAI HUB: SILENT AIM & BIG HITBOX ACTIVATED!")
