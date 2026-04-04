-- [[ MOAI HUB: PREMIUM EDITION ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- CẤU HÌNH (Bạn có thể sửa tại đây)
local Config = {
    Aimbot = true,
    SilentAim = true,
    ESP = true,
    WallCheck = true,
    FOV = 200,
    Smoothness = 0.1, -- Càng thấp càng mượt
    TargetPart = "HumanoidRootPart" -- "Head" nếu muốn headshot liên tục
}

-- 1. TẠO UI TỐI GIẢN (Draggable - Có thể kéo đi được)
local ScreenGui = Instance.new("ScreenGui", game:GetService("CoreGui"))
local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 180, 0, 120)
MainFrame.Position = UDim2.new(0, 50, 0.5, -60)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
MainFrame.BorderSizePixel = 2
MainFrame.BorderColor3 = Color3.fromRGB(255, 255, 255)
MainFrame.Active = true
MainFrame.Draggable = true -- Chỉ dành cho PC

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 30)
Title.Text = "MOAI HUB 🗿"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.Code
Title.TextSize = 16

local function CreateBtn(name, pos, callback)
    local btn = Instance.new("TextButton", MainFrame)
    btn.Size = UDim2.new(0.9, 0, 0, 25)
    btn.Position = UDim2.new(0.05, 0, 0, pos)
    btn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    btn.TextColor3 = Color3.fromRGB(255, 0, 0)
    btn.Text = name .. ": ON"
    btn.Font = Enum.Font.Code
    btn.MouseButton1Click:Connect(function()
        callback(btn)
    end)
    return btn
end

-- 2. HÀM KIỂM TRA TƯỜNG (Wall Check)
local function IsVisible(targetPart)
    if not Config.WallCheck then return true end
    local castPoints = {Camera.CFrame.Position, targetPart.Position}
    local ignoreList = {LocalPlayer.Character, targetPart.Parent}
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = ignoreList
    params.FilterType = Enum.RaycastFilterType.Blacklist
    
    local result = workspace:Raycast(castPoints[1], castPoints[2] - castPoints[1], params)
    return result == nil
end

-- 3. HÀM TÌM MỤC TIÊU TỐT NHẤT
local function GetTarget()
    local target = nil
    local dist = math.huge
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild(Config.TargetPart) then
            local part = p.Character[Config.TargetPart]
            local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
            if onScreen and IsVisible(part) then
                local mag = (Vector2.new(pos.X, pos.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
                if mag < dist and mag < Config.FOV then
                    target = p
                    dist = mag
                end
            end
        end
    end
    return target
end

-- 4. ESP BOX (PC XỊN NÊN CHẠY MƯỢT)
local function CreateESP(player)
    local box = Drawing.new("Square")
    box.Visible = false
    box.Color = Color3.fromRGB(255, 0, 0)
    box.Thickness = 1
    box.Filled = false

    RunService.RenderStepped:Connect(function()
        if Config.ESP and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player ~= LocalPlayer then
            local rootPart = player.Character.HumanoidRootPart
            local pos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
            if onScreen then
                local size = 2000 / pos.Z -- Box to nhỏ theo khoảng cách
                box.Size = Vector2.new(size, size * 1.5)
                box.Position = Vector2.new(pos.X - size/2, pos.Y - size/2)
                box.Visible = true
            else box.Visible = false end
        else box.Visible = false end
    end)
end
for _, p in pairs(Players:GetPlayers()) do CreateESP(p) end
Players.PlayerAdded:Connect(CreateESP)

-- 5. LOGIC ĐIỀU KHIỂN
CreateBtn("AIM", 40, function(b) 
    Config.Aimbot = not Config.Aimbot 
    b.Text = "AIM: " .. (Config.Aimbot and "ON" or "OFF")
end)

CreateBtn("ESP", 75, function(b) 
    Config.ESP = not Config.ESP 
    b.Text = "ESP: " .. (Config.ESP and "ON" or "OFF")
end)

-- VÒNG LẶP AIMBOT
RunService.RenderStepped:Connect(function()
    if Config.Aimbot then
        local target = GetTarget()
        if target then
            local targetPos = target.Character[Config.TargetPart].Position
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, targetPos), Config.Smoothness)
        end
    end
end)

print("🗿 MOAI HUB PREMIUM ACTIVATED - PC VERSION")
