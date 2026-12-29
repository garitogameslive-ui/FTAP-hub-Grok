--[[
    FTAP-hub-Grok | Hub Principal
    Abas: Player | Física/Grab | ESP | Teleporte | Sistema
    Persistência JSON • Toasts • F8 • Bolinha arrastável
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- ===================== CONFIG =====================
local CONFIG_FILE = "FTAPHubGrok_Config.json"
local DEFAULT_CONFIG = {
    WalkSpeed = 16,
    JumpPower = 50,
    FlySpeed = 50,
    FlingPower = 10000,
    GrabStrength = 5000,
    ESPEnabled = false,
    ESPName = true,
    ESPBox = true,
    ESPTracer = false,
    ESPDistance = true,
    Noclip = false,
    InfiniteJump = false,
    Theme = "Dark",
    Position = {X = 0.5, Y = 0.5},
    Minimized = false
}

local Config = table.clone(DEFAULT_CONFIG)

local function saveConfig()
    pcall(function()
        if writefile then
            writefile(CONFIG_FILE, HttpService:JSONEncode(Config))
        end
    end)
end

local function loadConfig()
    pcall(function()
        if isfile and isfile(CONFIG_FILE) and readfile then
            local data = HttpService:JSONDecode(readfile(CONFIG_FILE))
            for k, v in pairs(data) do
                Config[k] = v
            end
        end
    end)
end

local function restoreDefaults()
    for k, v in pairs(DEFAULT_CONFIG) do
        Config[k] = v
    end
    saveConfig()
end

loadConfig()

-- ===================== UTIL =====================
local function Create(class, props, children)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    for _, child in ipairs(children or {}) do
        child.Parent = obj
    end
    return obj
end

local function Round(n, places)
    local m = 10 ^ (places or 0)
    return math.floor(n * m + 0.5) / m
end

-- ===================== TOAST SYSTEM =====================
local ToastContainer = Create("Frame", {
    Name = "Toasts",
    Size = UDim2.new(0, 320, 1, 0),
    Position = UDim2.new(1, -340, 0, 20),
    BackgroundTransparency = 1,
    Parent = getgenv().FTAPHubGrok_ScreenGui or CoreGui:FindFirstChild("FTAPHubGrok")
})

local function Notify(title, text, duration)
    duration = duration or 3.5
    local toast = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = Color3.fromRGB(22, 22, 28),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = ToastContainer
    }, {
        Create("UICorner", {CornerRadius = UDim.new(0, 10)}),
        Create("UIStroke", {Color = Color3.fromRGB(168, 85, 247), Thickness = 1.2, Transparency = 0.4}),
        Create("TextLabel", {
            Name = "Title",
            Size = UDim2.new(1, -20, 0, 22),
            Position = UDim2.new(0, 12, 0, 8),
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = Color3.fromRGB(168, 85, 247),
            Font = Enum.Font.GothamBold,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left
        }),
        Create("TextLabel", {
            Name = "Body",
            Size = UDim2.new(1, -20, 0, 36),
            Position = UDim2.new(0, 12, 0, 30),
            BackgroundTransparency = 1,
            Text = text,
            TextColor3 = Color3.fromRGB(220, 220, 230),
            Font = Enum.Font.Gotham,
            TextSize = 13,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left
        })
    })

    TweenService:Create(toast, TweenInfo.new(0.35, Enum.EasingStyle.Back), {
        Size = UDim2.new(1, 0, 0, 70)
    }):Play()

    task.delay(duration, function()
        TweenService:Create(toast, TweenInfo.new(0.3), {
            Size = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1
        }):Play()
        task.wait(0.35)
        toast:Destroy()
    end)
end

-- ===================== MAIN WINDOW =====================
local ScreenGui = getgenv().FTAPHubGrok_ScreenGui or CoreGui:FindFirstChild("FTAPHubGrok")
if not ScreenGui then
    warn("[FTAP-hub-Grok] ScreenGui não encontrado. Execute o loader primeiro.")
    return
end

local Main = Create("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(520, 380),
    Position = UDim2.fromScale(Config.Position.X or 0.5, Config.Position.Y or 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Color3.fromRGB(14, 14, 20),
    BorderSizePixel = 0,
    Visible = not Config.Minimized,
    Parent = ScreenGui
}, {
    Create("UICorner", {CornerRadius = UDim.new(0, 14)}),
    Create("UIStroke", {Color = Color3.fromRGB(168, 85, 247), Thickness = 1.5, Transparency = 0.35})
})

-- Header
local Header = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundColor3 = Color3.fromRGB(20, 18, 28),
    BorderSizePixel = 0,
    Parent = Main
}, {
    Create("UICorner", {CornerRadius = UDim.new(0, 14)}),
    Create("Frame", { -- corrige canto inferior
        Size = UDim2.new(1, 0, 0, 14),
        Position = UDim2.new(0, 0, 1, -14),
        BackgroundColor3 = Color3.fromRGB(20, 18, 28),
        BorderSizePixel = 0
    })
})

local Title = Create("TextLabel", {
    Size = UDim2.new(1, -100, 1, 0),
    Position = UDim2.new(0, 16, 0, 0),
    BackgroundTransparency = 1,
    Text = "FTAP-hub-Grok",
    TextColor3 = Color3.fromRGB(240, 240, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = Header
})

local MinimizeBtn = Create("TextButton", {
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.new(1, -70, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Color3.fromRGB(40, 40, 55),
    Text = "−",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    Parent = Header
}, {Create("UICorner", {CornerRadius = UDim.new(0, 8)})})

local CloseBtn = Create("TextButton", {
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.new(1, -32, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Color3.fromRGB(180, 50, 70),
    Text = "×",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    Parent = Header
}, {Create("UICorner", {CornerRadius = UDim.new(0, 8)})})

-- Ícone da hub
local HubIcon = Create("ImageLabel", {
    Size = UDim2.fromOffset(26, 26),
    Position = UDim2.new(0, 12, 0.5, 0),
    AnchorPoint = Vector2.new(0, 0.5),
    BackgroundTransparency = 1,
    Image = "rbxassetid://12434169015",
    Parent = Header
})
Title.Position = UDim2.new(0, 44, 0, 0)

-- ===================== TABS =====================
local TabBar = Create("Frame", {
    Size = UDim2.new(1, -24, 0, 36),
    Position = UDim2.new(0, 12, 0, 50),
    BackgroundTransparency = 1,
    Parent = Main
})

local Content = Create("Frame", {
    Size = UDim2.new(1, -24, 1, -100),
    Position = UDim2.new(0, 12, 0, 92),
    BackgroundTransparency = 1,
    Parent = Main
})

local Tabs = {}
local CurrentTab = nil

local TabNames = {
    {id = "Player", label = "Player"},
    {id = "Fisica", label = "Física / Grab"},
    {id = "ESP", label = "ESP"},
    {id = "Teleporte", label = "Teleporte"},
    {id = "Sistema", label = "Sistema"}
}

local function switchTab(id)
    for name, page in pairs(Tabs) do
        page.Visible = (name == id)
    end
    for _, btn in ipairs(TabBar:GetChildren()) do
        if btn:IsA("TextButton") then
            local active = btn.Name == id
            btn.BackgroundColor3 = active and Color3.fromRGB(168, 85, 247) or Color3.fromRGB(32, 32, 42)
            btn.TextColor3 = active and Color3.new(1, 1, 1) or Color3.fromRGB(180, 180, 200)
        end
    end
    CurrentTab = id
end

for i, tab in ipairs(TabNames) do
    local btn = Create("TextButton", {
        Name = tab.id,
        Size = UDim2.new(1 / #TabNames, -4, 1, 0),
        Position = UDim2.new((i - 1) / #TabNames, 2, 0, 0),
        BackgroundColor3 = Color3.fromRGB(32, 32, 42),
        Text = tab.label,
        TextColor3 = Color3.fromRGB(180, 180, 200),
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        Parent = TabBar
    }, {Create("UICorner", {CornerRadius = UDim.new(0, 8)})})

    btn.MouseButton1Click:Connect(function()
        switchTab(tab.id)
    end)

    Tabs[tab.id] = Create("ScrollingFrame", {
        Name = tab.id,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Color3.fromRGB(168, 85, 247),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        Parent = Content
    }, {
        Create("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder
        }),
        Create("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8)})
    })
end

switchTab("Player")

-- ===================== COMPONENTES UI =====================
local function Section(parent, title)
    return Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Color3.fromRGB(168, 85, 247),
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = parent
    })
end

local function Toggle(parent, text, default, callback)
    local frame = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Color3.fromRGB(24, 24, 32),
        BorderSizePixel = 0,
        Parent = parent
    }, {Create("UICorner", {CornerRadius = UDim.new(0, 8)})})

    Create("TextLabel", {
        Size = UDim2.new(1, -60, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Color3.fromRGB(230, 230, 240),
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = frame
    })

    local btn = Create("TextButton", {
        Size = UDim2.fromOffset(42, 22),
        Position = UDim2.new(1, -52, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = default and Color3.fromRGB(168, 85, 247) or Color3.fromRGB(50, 50, 60),
        Text = "",
        Parent = frame
    }, {Create("UICorner", {CornerRadius = UDim.new(1, 0)})})

    local circle = Create("Frame", {
        Size = UDim2.fromOffset(18, 18),
        Position = default and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = Color3.new(1, 1, 1),
        Parent = btn
    }, {Create("UICorner", {CornerRadius = UDim.new(1, 0)})})

    local state = default
    btn.MouseButton1Click:Connect(function()
        state = not state
        TweenService:Create(btn, TweenInfo.new(0.2), {
            BackgroundColor3 = state and Color3.fromRGB(168, 85, 247) or Color3.fromRGB(50, 50, 60)
        }):Play()
        TweenService:Create(circle, TweenInfo.new(0.2), {
            Position = state and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
        }):Play()
        callback(state)
    end)
    return frame
end

local function Slider(parent, text, min, max, default, callback)
    local frame = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 52),
        BackgroundColor3 = Color3.fromRGB(24, 24, 32),
        BorderSizePixel = 0,
        Parent = parent
    }, {Create("UICorner", {CornerRadius = UDim.new(0, 8)})})

    local label = Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 20),
        Position = UDim2.new(0, 12, 0, 6),
        BackgroundTransparency = 1,
        Text = text .. ": " .. tostring(default),
        TextColor3 = Color3.fromRGB(230, 230, 240),
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = frame
    })

    local bar = Create("Frame", {
        Size = UDim2.new(1, -24, 0, 6),
        Position = UDim2.new(0, 12, 0, 34),
        BackgroundColor3 = Color3.fromRGB(45, 45, 55),
        BorderSizePixel = 0,
        Parent = frame
    }, {Create("UICorner", {CornerRadius = UDim.new(1, 0)})})

    local fill = Create("Frame", {
        Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(168, 85, 247),
        BorderSizePixel = 0,
        Parent = bar
    }, {Create("UICorner", {CornerRadius = UDim.new(1, 0)})})

    local dragging = false
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local rel = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            local value = Round(min + (max - min) * rel, 0)
            fill.Size = UDim2.new(rel, 0, 1, 0)
            label.Text = text .. ": " .. tostring(value)
            callback(value)
        end
    end)
    return frame
end

local function Button(parent, text, callback)
    local btn = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Color3.fromRGB(40, 38, 55),
        Text = text,
        TextColor3 = Color3.fromRGB(240, 240, 255),
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        Parent = parent
    }, {Create("UICorner", {CornerRadius = UDim.new(0, 8)})})
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- ===================== PLAYER TAB =====================
do
    local page = Tabs.Player
    Section(page, "Movimento")

    Slider(page, "WalkSpeed", 16, 200, Config.WalkSpeed, function(v)
        Config.WalkSpeed = v
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.WalkSpeed = v
        end
        saveConfig()
    end)

    Slider(page, "JumpPower", 50, 300, Config.JumpPower, function(v)
        Config.JumpPower = v
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.JumpPower = v
            LocalPlayer.Character.Humanoid.UseJumpPower = true
        end
        saveConfig()
    end)

    Toggle(page, "Infinite Jump", Config.InfiniteJump, function(v)
        Config.InfiniteJump = v
        saveConfig()
    end)

    Toggle(page, "Noclip", Config.Noclip, function(v)
        Config.Noclip = v
        saveConfig()
    end)

    Section(page, "Voo")
    Slider(page, "Fly Speed", 20, 200, Config.FlySpeed, function(v)
        Config.FlySpeed = v
        saveConfig()
    end)

    local flying = false
    local flyBV, flyBG

    Button(page, "Ativar / Desativar Fly", function()
        flying = not flying
        local char = LocalPlayer.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChild("Humanoid")
        if not hrp or not hum then return end

        if flying then
            flyBV = Instance.new("BodyVelocity")
            flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            flyBV.Velocity = Vector3.zero
            flyBV.Parent = hrp

            flyBG = Instance.new("BodyGyro")
            flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
            flyBG.P = 9e4
            flyBG.Parent = hrp

            hum.PlatformStand = true
            Notify("Fly", "Voo ativado", 2)
        else
            if flyBV then flyBV:Destroy() end
            if flyBG then flyBG:Destroy() end
            hum.PlatformStand = false
            Notify("Fly", "Voo desativado", 2)
        end
    end)

    RunService.RenderStepped:Connect(function()
        if flying and flyBV and LocalPlayer.Character then
            local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            local dir = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
            flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * Config.FlySpeed or Vector3.zero
            if flyBG then flyBG.CFrame = Camera.CFrame end
        end
    end)
end

-- ===================== FÍSICA / GRAB =====================
do
    local page = Tabs.Fisica
    Section(page, "Fling")

    Slider(page, "Fling Power", 1000, 50000, Config.FlingPower, function(v)
        Config.FlingPower = v
        saveConfig()
    end)

    local flinging = false
    Button(page, "Fling no Player mais próximo", function()
        local closest, dist = nil, math.huge
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr \~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                local d = (plr.Character.HumanoidRootPart.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                if d < dist then
                    closest = plr
                    dist = d
                end
            end
        end
        if closest and closest.Character then
            local target = closest.Character.HumanoidRootPart
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local bv = Instance.new("BodyVelocity")
                bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                bv.Velocity = (target.Position - hrp.Position).Unit * Config.FlingPower + Vector3.new(0, Config.FlingPower * 0.4, 0)
                bv.Parent = hrp
                task.delay(0.15, function() bv:Destroy() end)
                Notify("Fling", "Fling em " .. closest.Name, 2)
            end
        else
            Notify("Fling", "Nenhum jogador próximo", 2)
        end
    end)

    Section(page, "Grab")
    Slider(page, "Grab Strength", 500, 20000, Config.GrabStrength, function(v)
        Config.GrabStrength = v
        saveConfig()
    end)

    local grabbing = false
    local grabTarget = nil
    Button(page, "Grab (segura o player mais próximo)", function()
        grabbing = not grabbing
        if not grabbing then
            grabTarget = nil
            Notify("Grab", "Solto", 2)
            return
        end
        local closest, dist = nil, 25
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr \~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                local d = (plr.Character.HumanoidRootPart.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                if d < dist then
                    closest = plr
                    dist = d
                end
            end
        end
        if closest then
            grabTarget = closest
            Notify("Grab", "Segurando " .. closest.Name, 2)
        else
            grabbing = false
            Notify("Grab", "Ninguém no alcance", 2)
        end
    end)

    RunService.Heartbeat:Connect(function()
        if grabbing and grabTarget and grabTarget.Character and LocalPlayer.Character then
            local targetHRP = grabTarget.Character:FindFirstChild("HumanoidRootPart")
            local myHRP = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if targetHRP and myHRP then
                local bv = targetHRP:FindFirstChild("FTAPGrabBV") or Instance.new("BodyVelocity")
                bv.Name = "FTAPGrabBV"
                bv.MaxForce = Vector3.new(Config.GrabStrength, Config.GrabStrength, Config.GrabStrength)
                bv.Velocity = (myHRP.Position + myHRP.CFrame.LookVector * 4 - targetHRP.Position) * 8
                bv.Parent = targetHRP
            end
        end
    end)
end

-- ===================== ESP =====================
local ESPObjects = {}

local function clearESP()
    for _, obj in pairs(ESPObjects) do
        if obj and obj.Parent then obj:Destroy() end
    end
    table.clear(ESPObjects)
end

local function createESP(plr)
    if plr == LocalPlayer then return end
    local char = plr.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local billboard = Create("BillboardGui", {
        Name = "FTAPESP",
        Adornee = hrp,
        Size = UDim2.fromOffset(120, 40),
        StudsOffset = Vector3.new(0, 3.2, 0),
        AlwaysOnTop = true,
        Parent = ScreenGui
    })

    local nameLabel = Create("TextLabel", {
        Size = UDim2.fromScale(1, 0.55),
        BackgroundTransparency = 1,
        Text = plr.Name,
        TextColor3 = Color3.fromRGB(200, 160, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextStrokeTransparency = 0.4,
        Parent = billboard
    })

    local distLabel = Create("TextLabel", {
        Size = UDim2.fromScale(1, 0.45),
        Position = UDim2.fromScale(0, 0.55),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = Color3.fromRGB(180, 180, 200),
        Font = Enum.Font.Gotham,
        TextSize = 11,
        Parent = billboard
    })

    ESPObjects[plr] = billboard

    local conn
    conn = RunService.RenderStepped:Connect(function()
        if not Config.ESPEnabled or not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then
            if billboard then billboard.Enabled = false end
            return
        end
        billboard.Enabled = true
        nameLabel.Visible = Config.ESPName
        if Config.ESPDistance and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local d = (plr.Character.HumanoidRootPart.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
            distLabel.Text = math.floor(d) .. " studs"
            distLabel.Visible = true
        else
            distLabel.Visible = false
        end
    end)
end

do
    local page = Tabs.ESP
    Section(page, "Visual")

    Toggle(page, "ESP Ativado", Config.ESPEnabled, function(v)
        Config.ESPEnabled = v
        if v then
            for _, plr in ipairs(Players:GetPlayers()) do
                createESP(plr)
            end
        else
            clearESP()
        end
        saveConfig()
        Notify("ESP", v and "Ativado" or "Desativado", 2)
    end)

    Toggle(page, "Mostrar Nomes", Config.ESPName, function(v)
        Config.ESPName = v
        saveConfig()
    end)

    Toggle(page, "Mostrar Distância", Config.ESPDistance, function(v)
        Config.ESPDistance = v
        saveConfig()
    end)

    Players.PlayerAdded:Connect(function(plr)
        plr.CharacterAdded:Connect(function()
            task.wait(1)
            if Config.ESPEnabled then createESP(plr) end
        end)
    end)
    Players.PlayerRemoving:Connect(function(plr)
        if ESPObjects[plr] then
            ESPObjects[plr]:Destroy()
            ESPObjects[plr] = nil
        end
    end)
end

-- ===================== TELEPORTE =====================
do
    local page = Tabs.Teleporte
    Section(page, "Jogadores")

    local function refreshPlayers()
        for _, child in ipairs(page:GetChildren()) do
            if child:IsA("TextButton") and child.Name == "TPBtn" then
                child:Destroy()
            end
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr \~= LocalPlayer then
                Button(page, "TP → " .. plr.Name, function()
                    if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character then
                        LocalPlayer.Character:PivotTo(plr.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0))
                        Notify("Teleporte", "Teleportado para " .. plr.Name, 2)
                    end
                end).Name = "TPBtn"
            end
        end
    end

    Button(page, "Atualizar lista", refreshPlayers)
    refreshPlayers()

    Section(page, "Rápidos")
    Button(page, "TP para cima (+50 studs)", function()
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character:PivotTo(LocalPlayer.Character.HumanoidRootPart.CFrame + Vector3.new(0, 50, 0))
        end
    end)
end

-- ===================== SISTEMA =====================
do
    local page = Tabs.Sistema
    Section(page, "Configurações")

    Button(page, "Salvar configurações", function()
        saveConfig()
        Notify("Sistema", "Configurações salvas", 2)
    end)

    Button(page, "Restaurar padrões", function()
        restoreDefaults()
        Notify("Sistema", "Padrões restaurados (reinicie a hub)", 3)
    end)

    Button(page, "Copiar Discord / Créditos", function()
        if setclipboard then
            setclipboard("FTAP-hub-Grok | made by giselecorreglian")
            Notify("Sistema", "Copiado para a área de transferência", 2)
        else
            Notify("Sistema", "made by giselecorreglian", 3)
        end
    end)

    Section(page, "Sobre")
    Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 60),
        BackgroundTransparency = 1,
        Text = "FTAP-hub-Grok\nMultiplataforma • Persistência JSON\nF8 para abrir/fechar",
        TextColor3 = Color3.fromRGB(160, 160, 180),
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextWrapped = true,
        Parent = page
    })
end

-- ===================== MINIMIZE BALL =====================
local Ball = Create("ImageButton", {
    Name = "MinimizeBall",
    Size = UDim2.fromOffset(52, 52),
    Position = UDim2.new(1, -70, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Color3.fromRGB(20, 18, 28),
    Image = "rbxassetid://12434169015",
    ScaleType = Enum.ScaleType.Fit,
    Visible = Config.Minimized,
    Parent = ScreenGui
}, {
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}),
    Create("UIStroke", {Color = Color3.fromRGB(168, 85, 247), Thickness = 2})
})

-- Arrastar bolinha
local ballDragging = false
local ballOffset = Vector2.zero
Ball.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        ballDragging = true
        ballOffset = Vector2.new(input.Position.X - Ball.AbsolutePosition.X, input.Position.Y - Ball.AbsolutePosition.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        ballDragging = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if ballDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local cam = workspace.CurrentCamera
        local pos = Vector2.new(input.Position.X - ballOffset.X, input.Position.Y - ballOffset.Y)
        Ball.Position = UDim2.fromOffset(pos.X, pos.Y)
    end
end)

local function setMinimized(state)
    Config.Minimized = state
    Main.Visible = not state
    Ball.Visible = state
    saveConfig()
end

MinimizeBtn.MouseButton1Click:Connect(function()
    setMinimized(true)
end)

Ball.MouseButton1Click:Connect(function()
    if not ballDragging then
        setMinimized(false)
    end
end)

CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
    Notify("FTAP-hub-Grok", "Hub fechada", 2)
end)

-- Arrastar janela principal
local mainDragging = false
local mainDragStart, mainStartPos
Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        mainDragging = true
        mainDragStart = input.Position
        mainStartPos = Main.Position
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        mainDragging = false
        Config.Position = {X = Main.Position.X.Scale, Y = Main.Position.Y.Scale}
        saveConfig()
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if mainDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - mainDragStart
        Main.Position = UDim2.new(
            mainStartPos.X.Scale,
            mainStartPos.X.Offset + delta.X,
            mainStartPos.Y.Scale,
            mainStartPos.Y.Offset + delta.Y
        )
    end
end)

-- F8 toggle
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.F8 then
        if Main.Visible then
            setMinimized(true)
        else
            setMinimized(false)
        end
    end
end)

-- Loops de suporte
RunService.Stepped:Connect(function()
    if Config.Noclip and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if Config.InfiniteJump and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- Aplicar configs ao respawn
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.6)
    local hum = char:WaitForChild("Humanoid", 3)
    if hum then
        hum.WalkSpeed = Config.WalkSpeed
        hum.JumpPower = Config.JumpPower
        hum.UseJumpPower = true
    end
end)

-- Notificação inicial
task.delay(2.2, function()
    Notify("FTAP-hub-Grok", "Hub carregada • F8 para abrir/fechar", 4)
end)

print("[FTAP-hub-Grok] Hub pronta.")
