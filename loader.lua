--[[
    FTAP-hub-Grok | Loader
    Multiplataforma • Anti-duplicata • Splash obrigatória
]]

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Anti-duplicata
local HUB_NAME = "FTAPHubGrok"
if CoreGui:FindFirstChild(HUB_NAME) or PlayerGui:FindFirstChild(HUB_NAME) then
    warn("[FTAP-hub-Grok] Já está carregado.")
    return
end

-- Criar ScreenGui principal
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = HUB_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999
ScreenGui.Parent = CoreGui

-- Proteção extra
pcall(function()
    if syn and syn.protect_gui then
        syn.protect_gui(ScreenGui)
    elseif gethui then
        ScreenGui.Parent = gethui()
    end
end)

-- Escala multiplataforma
local function getScale()
    local cam = workspace.CurrentCamera
    local size = cam and cam.ViewportSize or Vector2.new(1920, 1080)
    local base = math.min(size.X, size.Y)
    if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
        return math.clamp(base / 800, 0.55, 1.15)
    end
    return math.clamp(base / 1080, 0.7, 1.25)
end

local UIScale = Instance.new("UIScale")
UIScale.Scale = getScale()
UIScale.Parent = ScreenGui

workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
    UIScale.Scale = getScale()
end)

-- ===================== SPLASH =====================
local Splash = Instance.new("Frame")
Splash.Name = "Splash"
Splash.Size = UDim2.fromScale(1, 1)
Splash.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
Splash.BorderSizePixel = 0
Splash.ZIndex = 100
Splash.Parent = ScreenGui

local SplashCenter = Instance.new("Frame")
SplashCenter.Size = UDim2.fromOffset(420, 180)
SplashCenter.Position = UDim2.fromScale(0.5, 0.5)
SplashCenter.AnchorPoint = Vector2.new(0.5, 0.5)
SplashCenter.BackgroundTransparency = 1
SplashCenter.Parent = Splash

local MadeBy = Instance.new("TextLabel")
MadeBy.Name = "MadeBy"
MadeBy.Size = UDim2.fromScale(1, 0.4)
MadeBy.Position = UDim2.fromScale(0, 0.15)
MadeBy.BackgroundTransparency = 1
MadeBy.Text = "made by"
MadeBy.TextColor3 = Color3.fromRGB(255, 255, 255)
MadeBy.TextTransparency = 1
MadeBy.Font = Enum.Font.GothamMedium
MadeBy.TextSize = 28
MadeBy.Parent = SplashCenter

local Author = Instance.new("TextLabel")
Author.Name = "Author"
Author.Size = UDim2.fromScale(1, 0.45)
Author.Position = UDim2.fromScale(0, 0.45)
Author.BackgroundTransparency = 1
Author.Text = "giselecorreglian"
Author.TextColor3 = Color3.fromRGB(168, 85, 247) -- roxo
Author.TextTransparency = 1
Author.Font = Enum.Font.GothamBold
Author.TextSize = 36
Author.Parent = SplashCenter

-- Animação splash (duas etapas)
task.spawn(function()
    TweenService:Create(MadeBy, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        TextTransparency = 0
    }):Play()
    task.wait(0.85)
    TweenService:Create(Author, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        TextTransparency = 0
    }):Play()
    task.wait(1.35)
    TweenService:Create(Splash, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        BackgroundTransparency = 1
    }):Play()
    TweenService:Create(MadeBy, TweenInfo.new(0.4), {TextTransparency = 1}):Play()
    TweenService:Create(Author, TweenInfo.new(0.4), {TextTransparency = 1}):Play()
    task.wait(0.55)
    Splash:Destroy()
end)

-- Carrega o hub principal
local success, err = pcall(function()
    -- Em ambiente de executor, o hub.lua costuma ser carregado via loadstring / readfile
    -- Aqui deixamos a função global pronta para o hub.lua se registrar
    getgenv().FTAPHubGrok_ScreenGui = ScreenGui
    getgenv().FTAPHubGrok_UIScale = UIScale
end)

if not success then
    warn("[FTAP-hub-Grok] Loader erro:", err)
end

print("[FTAP-hub-Grok] Loader carregado com sucesso.")
