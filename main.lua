--[[
    Roblox Universal UI Script
    Style: Dark theme with Green accents (Mobile/PC compatible)
    Features: Speed, Fly, Fullbright, Top-Right HUD, Draggable Menus
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- 防止重复加载
if CoreGui:FindFirstChild("GreenHackUI") then
    CoreGui.GreenHackUI:Destroy()
end

-- UI 颜色配置 (参考你的截图)
local Theme = {
    Background = Color3.fromRGB(25, 28, 30),
    Header = Color3.fromRGB(20, 22, 24),
    Accent = Color3.fromRGB(0, 255, 128), -- 截图中的亮绿色
    Text = Color3.fromRGB(255, 255, 255),
    SubText = Color3.fromRGB(180, 180, 180),
    ItemBg = Color3.fromRGB(35, 40, 45)
}

-- 功能状态变量
local Features = {
    Speed = false,
    SpeedValue = 50,
    Fly = false,
    Fullbright = false
}

-- ==========================================
-- 1. 创建 UI 基础组件
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GreenHackUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
-- 如果执行器支持，尽量塞进 CoreGui
pcall(function() ScreenGui.Parent = CoreGui end)
if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

-- 拖拽函数 (用于主菜单和HUD)
local function makeDraggable(frame, dragArea)
    local dragging, dragInput, dragStart, startPos
    dragArea = dragArea or frame
    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    dragArea.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            if dragging then
                local delta = input.Position - dragStart
                frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end
    end)
end

-- ==========================================
-- 2. 创建右上角 HUD (包含 速度/飞行/光亮)
-- ==========================================
local HUD = Instance.new("Frame")
HUD.Name = "RightHUD"
HUD.Size = UDim2.new(0, 120, 0, 200)
HUD.Position = UDim2.new(1, -130, 0, 50)
HUD.BackgroundTransparency = 1
HUD.Parent = ScreenGui

local HUDLayout = Instance.new("UIListLayout")
HUDLayout.Parent = HUD
HUDLayout.Padding = UDim.new(0, 5)

-- 生成 HUD 按钮的辅助函数
local function createHUDButton(text, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 25)
    btn.BackgroundColor3 = Theme.Background
    btn.Text = text
    btn.TextColor3 = color or Theme.Text
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 14
    btn.Parent = HUD
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent = btn
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = color or Theme.Accent
    stroke.Thickness = 1
    stroke.Transparency = 0.5
    stroke.Parent = btn
    
    return btn
end

-- 右上角快捷按钮
local hudSpeedBtn = createHUDButton("Speed: OFF", Theme.SubText)
local hudFlyBtn = createHUDButton("Fly: OFF", Theme.SubText)
local hudLightBtn = createHUDButton("Fullbright: OFF", Theme.SubText)

-- HUD 拖拽绑定
makeDraggable(HUD, hudSpeedBtn) -- 用其中一个按钮作为拖拽把手

-- ==========================================
-- 3. 创建主菜单
-- ==========================================
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainMenu"
MainFrame.Size = UDim2.new(0, 250, 0, 350)
MainFrame.Position = UDim2.new(0, 20, 0.5, -175)
MainFrame.BackgroundColor3 = Theme.Background
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 6)
MainCorner.Parent = MainFrame

-- 顶部标题栏
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 35)
Header.BackgroundColor3 = Theme.Header
Header.Parent = MainFrame
local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 6)
HeaderCorner.Parent = Header

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 1, 0)
Title.BackgroundTransparency = 1
Title.Text = "   ≡  GUI"
Title.TextColor3 = Theme.Accent
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 18
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

-- 标题栏拖拽
makeDraggable(MainFrame, Header)

-- 内容容器
local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -20, 1, -45)
Content.Position = UDim2.new(0, 10, 0, 40)
Content.BackgroundTransparency = 1
Content.ScrollBarThickness = 2
Content.ScrollBarImageColor3 = Theme.Accent
Content.CanvasSize = UDim2.new(0, 0, 0, 500) -- 随内容自动调整
Content.Parent = MainFrame

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.Parent = Content
ContentLayout.Padding = UDim.new(0, 5)
ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder

-- 生成菜单选项 (带折叠/展开按钮效果)
local function createMenuItem(name, parentFrame)
    local item = Instance.new("Frame")
    item.Size = UDim2.new(1, 0, 0, 35)
    item.BackgroundColor3 = Theme.Header
    item.Parent = parentFrame
    
    local itemBtn = Instance.new("TextButton")
    itemBtn.Size = UDim2.new(1, 0, 1, 0)
    itemBtn.BackgroundTransparency = 1
    itemBtn.Text = name
    itemBtn.TextColor3 = Theme.Accent
    itemBtn.Font = Enum.Font.SourceSansBold
    itemBtn.TextSize = 14
    itemBtn.TextXAlignment = Enum.TextXAlignment.Left
    itemBtn.Parent = item
    
    local itemCorner = Instance.new("UICorner")
    itemCorner.CornerRadius = UDim.new(0, 4)
    itemCorner.Parent = item
    
    return item, itemBtn
end

-- 创建具体功能开关 (Toggle)
local function createToggle(text, parentFrame, callback)
    local toggleFrame = Instance.new("Frame")
    toggleFrame.Size = UDim2.new(0.9, 0, 0, 25)
    toggleFrame.BackgroundTransparency = 1
    toggleFrame.Parent = parentFrame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Theme.SubText
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = toggleFrame
    
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 50, 0, 20)
    toggleBtn.Position = UDim2.new(1, -50, 0, 2)
    toggleBtn.BackgroundColor3 = Theme.ItemBg
    toggleBtn.Text = "OFF"
    toggleBtn.TextColor3 = Theme.Text
    toggleBtn.Font = Enum.Font.SourceSansBold
    toggleBtn.TextSize = 12
    toggleBtn.Parent = toggleFrame
    
    local tCorner = Instance.new("UICorner")
    tCorner.CornerRadius = UDim.new(0, 4)
    tCorner.Parent = toggleBtn
    
    local isToggled = false
    toggleBtn.MouseButton1Click:Connect(function()
        isToggled = not isToggled
        if isToggled then
            toggleBtn.Text = "ON"
            toggleBtn.BackgroundColor3 = Theme.Accent
            toggleBtn.TextColor3 = Color3.new(0,0,0)
        else
            toggleBtn.Text = "OFF"
            toggleBtn.BackgroundColor3 = Theme.ItemBg
            toggleBtn.TextColor3 = Theme.Text
        end
        if callback then callback(isToggled) end
    end)
end


-- ==========================================
-- 4. 核心功能逻辑
-- ==========================================

-- (1) 玩家加速 (Speed)
local function applySpeed(enable)
    local char = LocalPlayer.Character
    if not char then return end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if humanoid then
        if enable then
            humanoid.WalkSpeed = Features.SpeedValue
            hudSpeedBtn.Text = "Speed: ON"
            hudSpeedBtn.TextColor3 = Theme.Accent
        else
            humanoid.WalkSpeed = 16 -- 默认速度
            hudSpeedBtn.Text = "Speed: OFF"
            hudSpeedBtn.TextColor3 = Theme.SubText
        end
    end
end

-- 监听角色重生
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    applySpeed(Features.Speed)
    Features.Fly = false
    hudFlyBtn.Text = "Fly: OFF"
    hudFlyBtn.TextColor3 = Theme.SubText
end)

-- (2) 飞行 (Fly)
local flyConnection
local bodyVelocity, bodyGyro

local function toggleFly(enable)
    Features.Fly = enable
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not humanoid then return end

    if enable then
        hudFlyBtn.Text = "Fly: ON"
        hudFlyBtn.TextColor3 = Theme.Accent
        humanoid.PlatformStand = true

        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bodyVelocity.Velocity = Vector3.zero
        bodyVelocity.Parent = hrp

        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        bodyGyro.P = 10000
        bodyGyro.D = 500
        bodyGyro.Parent = hrp

        flyConnection = RunService.RenderStepped:Connect(function()
            if not Features.Fly or not hrp or not bodyVelocity then return end
            local camera = workspace.CurrentCamera
            bodyGyro.CFrame = camera.CFrame
            
            local dir = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.