-- [[ CONFIGURAÇÃO E OTIMIZAÇÃO ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Config = {
    Aimbot = false,
    ESP = false,
    FOV = 150, -- Distância máxima do mouse
    MenuVisible = true
}

-- [[ CRIAÇÃO DO CÍRCULO DE FOV ]]
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1
FOVCircle.Color = Color3.fromRGB(255, 255, 255)
FOVCircle.Transparency = 0.5
FOVCircle.Filled = false
FOVCircle.Visible = false

--- [[ INTERFACE DO USUÁRIO (MODERNA) ]] ---
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local UIListLayout = Instance.new("UIListLayout")
local Title = Instance.new("TextLabel")
local AimbotBtn = Instance.new("TextButton")
local ESPBtn = Instance.new("TextButton")
local FOVSlider = Instance.new("TextBox")

ScreenGui.Name = "PainelPremium"
ScreenGui.Parent = game:GetService("CoreGui")

MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.Position = UDim2.new(0.5, -75, 0.5, -100)
MainFrame.Size = UDim2.new(0, 150, 0, 180)
MainFrame.Active = true
MainFrame.Draggable = true

UIListLayout.Parent = MainFrame
UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
UIListLayout.Padding =集中.new(0, 5)

Title.Parent = MainFrame
Title.Size = UDim2.new(1, 0, 0, 30)
Title.Text = "MENU CHEAT"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.BackgroundColor3 = Color3.fromRGB(40, 40, 40)

local function CreateButton(txt, parent)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 35)
    btn.Text = txt
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Parent = parent
    return btn
end

AimbotBtn = CreateButton("Aimbot: OFF", MainFrame)
ESPBtn = CreateButton("ESP: OFF", MainFrame)

FOVSlider.Parent = MainFrame
FOVSlider.Size = UDim2.new(0.9, 0, 0, 30)
FOVSlider.PlaceholderText = "FOV (Distância)"
FOVSlider.Text = "150"
FOVSlider.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
FOVSlider.TextColor3 = Color3.new(1, 1, 1)

--- [[ LÓGICA DE ALVO ]] ---

local function GetClosestPlayer()
    local target = nil
    local shortestDistance = Config.FOV
    local mousePos = UserInputService:GetMouseLocation()

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
            local pos, onScreen = Camera:WorldToViewportPoint(player.Character.Head.Position)
            if onScreen then
                local distance = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude
                if distance < shortestDistance then
                    target = player
                    shortestDistance = distance
                end
            end
        end
    end
    return target
end

-- Gerenciador de ESP (Highlights)
local function UpdateESP()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local highlight = player.Character:FindFirstChild("ESPHighlight")
            if Config.ESP then
                if not highlight then
                    highlight = Instance.new("Highlight")
                    highlight.Name = "ESPHighlight"
                    highlight.Parent = player.Character
                    highlight.FillColor = Color3.fromRGB(255, 0, 0)
                    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                    highlight.FillAlpha = 0.5
                end
            else
                if highlight then highlight:Destroy() end
            end
        end
    end
end

--- [[ CONEXÕES ]] ---

AimbotBtn.MouseButton1Click:Connect(function()
    Config.Aimbot = not Config.Aimbot
    AimbotBtn.Text = "Aimbot: " .. (Config.Aimbot and "ON" or "OFF")
    AimbotBtn.BackgroundColor3 = Config.Aimbot and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(50, 50, 50)
    FOVCircle.Visible = Config.Aimbot
end)

ESPBtn.MouseButton1Click:Connect(function()
    Config.ESP = not Config.ESP
    ESPBtn.Text = "ESP: " .. (Config.ESP and "ON" or "OFF")
    ESPBtn.BackgroundColor3 = Config.ESP and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(50, 50, 50)
end)

FOVSlider.FocusLost:Connect(function()
    Config.FOV = tonumber(FOVSlider.Text) or 150
    FOVCircle.Radius = Config.FOV
end)

RunService.RenderStepped:Connect(function()
    -- Atualiza posição do círculo FOV
    FOVCircle.Position = UserInputService:GetMouseLocation()
    FOVCircle.Radius = Config.FOV
    
    if Config.Aimbot then
        local target = GetClosestPlayer()
        if target and target.Character then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
        end
    end
    
    if Config.ESP then
        UpdateESP()
    end
end)

-- Tecla Insert para fechar/abrir
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Insert then
        Config.MenuVisible = not Config.MenuVisible
        MainFrame.Visible = Config.MenuVisible
    end
end)
