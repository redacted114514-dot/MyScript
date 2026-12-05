-- ==========================================
-- 修复版：防封连炸水晶 (带缓存刷新)
-- ==========================================
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Network = require(ReplicatedStorage.Shared.Network)
local CrystalRenderer = require(ReplicatedStorage.Client.Controller_4.CrystalRenderer)
local player = game.Players.LocalPlayer

local ScreenGui = Instance.new("ScreenGui", player.PlayerGui)
local Btn = Instance.new("TextButton", ScreenGui)
Btn.Size = UDim2.new(0, 140, 0, 45)
Btn.Position = UDim2.new(0, 20, 0.35, 0)
Btn.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
Btn.Text = "修复版连炸 [关]"
Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
Btn.Font = Enum.Font.GothamBold
Btn.Parent = ScreenGui
Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)

local isAutoHit = false
Btn.MouseButton1Click:Connect(function()
    isAutoHit = not isAutoHit
    Btn.Text = isAutoHit and "修复版连炸 [开]" or "修复版连炸 [关]"
    Btn.BackgroundColor3 = isAutoHit and Color3.fromRGB(30, 200, 30) or Color3.fromRGB(200, 30, 30)
end)

task.spawn(function()
    while task.wait(0.05) do -- 改成 0.05 秒（一秒20次），给服务器喘息的时间，防拉黑
        if isAutoHit then
            local crystalList = CrystalRenderer.getCrystalList()
            if crystalList then
                for _, crystal in pairs(crystalList) do
                    if crystal and crystal.id then
                        pcall(function()
                            -- 一次只发一个包，避免瞬间被服务器CD拦截
                            Network.Fire("client_request_crystal_hit", crystal.id)
                        end)
                    end
                end
            end
        end
    end
end)