local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

local autofarm = false

-- Создание интерфейса
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local Title = Instance.new("TextLabel")
local ToggleButton = Instance.new("TextButton")
local UICorner = Instance.new("UICorner")
local ButtonCorner = Instance.new("UICorner")

ScreenGui.Name = "BABFT_Autofarm"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false

-- Рамка меню
MainFrame.Size = UDim2.new(0, 150, 0, 110)
MainFrame.Position = UDim2.new(0.4, 0, 0.3, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true -- На мобилках Delta это стандартно поддерживается для GUI
MainFrame.Parent = ScreenGui

UICorner.CornerRadius = UDim.new(0, 12)
UICorner.Parent = MainFrame

-- Заголовок
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.SourceSansBold
Title.Text = "BABFT FARM"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 20
Title.Parent = MainFrame

-- Кнопка переключения
ToggleButton.Size = UDim2.new(0, 120, 0, 45)
ToggleButton.Position = UDim2.new(0.1, 0, 0.45, 0)
ToggleButton.BackgroundColor3 = Color3.fromRGB(255, 38, 38)
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.Text = "FARM: OFF"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.TextSize = 18
ToggleButton.Parent = MainFrame

ButtonCorner.CornerRadius = UDim.new(0, 8)
ButtonCorner.Parent = ToggleButton

-- Функция плавного полета (Tween)
local function tweenTo(targetCFrame, speed)
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
    local hrp = LocalPlayer.Character.HumanoidRootPart
    local distance = (hrp.Position - targetCFrame.Position).Magnitude
    local duration = distance / speed
    
    local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear)
    local tween = TweenService:Create(hrp, tweenInfo, {CFrame = targetCFrame})
    tween:Play()
    tween.Completed:Wait()
end

-- Основной цикл автофарма
task.spawn(function()
    while true do
        task.wait(1)
        if autofarm then
            pcall(function()
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                
                if hrp and hum and hum.Health > 0 then
                    -- Отключаем урон от падения и физику, чтобы не сбивало летящие камни
                    task.spawn(function()
                        while autofarm and char and hrp.Parent do
                            RunService.Stepped:Wait()
                            for _, part in pairs(char:GetDescendants()) do
                                if part:IsA("BasePart") then
                                    part.CanCollide = false
                                end
                            end
                        end
                    end)
                    
                    -- Пролетаем по всем 10 стадиям (локациям) по очереди
                    for i = 1, 10 do
                        if not autofarm then break end
                        local stage = workspace.TheStages:FindFirstChild("CaveStage" .. i)
                        if stage then
                            -- Летим к центру текущей стадии на безопасной скорости (около 150)
                            local targetPos = stage.DarknessZone.CFrame + Vector3.new(0, 40, 0) -- летим чуть выше препятствий
                            tweenTo(targetPos, 150)
                        end
                    end
                    
                    -- Летим к концу (к сундуку)
                    if autofarm then
                        local endZone = workspace:FindFirstChild("BoatStages") and workspace.BoatStages:FindFirstChild("NormalStages") and workspace.BoatStages.NormalStages:FindFirstChild("TheEnd")
                        if endZone then
                            -- Летим к финишной локации
                            tweenTo(endZone.GoldenChest.Trigger.CFrame + Vector3.new(0, 10, 0), 120)
                            task.wait(1) -- Пауза для стабильности античита
                            
                            -- Касаемся сундука
                            tweenTo(endZone.GoldenChest.Trigger.CFrame, 30)
                            task.wait(8) -- Ждем респавна после получения золота
                        end
                    end
                end
            end)
        end
    end
end)

-- Переключение кнопки
ToggleButton.MouseButton1Click:Connect(function()
    autofarm = not autofarm
    if autofarm then
        ToggleButton.Text = "FARM: ON"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(38, 255, 38)
    else
        ToggleButton.Text = "FARM: OFF"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(255, 38, 38)
    end
end)
