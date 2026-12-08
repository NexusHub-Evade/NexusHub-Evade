
local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer

local Window = Rayfield:CreateWindow({
    Name = "NexusHub-Evade",
    LoadingTitle = "NexusHub-Evade",
    LoadingSubtitle = "tiktok:emo.gtico.treveso",
    ConfigurationSaving = {
        Enabled = false
    }
})

local Tab = Window:CreateTab("Principal", 4483362458)

-- CONFIGURAÇÕES
local AutoJump = false
local FireEnabled = false
local SelectedColor = "Azul"

local CharacterFire = nil
local LastTrailTime = 0
local LastTrailPosition = nil

-- CORES
local Colors = {
    ["Azul"] = Color3.fromRGB(0, 100, 255),
    ["Azul claro"] = Color3.fromRGB(0, 220, 255),
    ["Azul escuro"] = Color3.fromRGB(0, 0, 120),
    ["Verde"] = Color3.fromRGB(0, 255, 40),
    ["Verde limão"] = Color3.fromRGB(150, 255, 0),
    ["Amarelo"] = Color3.fromRGB(255, 230, 0),
    ["Laranja"] = Color3.fromRGB(255, 100, 0),
    ["Vermelho"] = Color3.fromRGB(255, 0, 0),
    ["Rosa"] = Color3.fromRGB(255, 30, 160),
    ["Rosa claro"] = Color3.fromRGB(255, 150, 200),
    ["Roxo"] = Color3.fromRGB(150, 0, 255),
    ["Lilás"] = Color3.fromRGB(200, 150, 255),
    ["Branco"] = Color3.fromRGB(255, 255, 255),
    ["Cinza"] = Color3.fromRGB(120, 120, 120),
    ["Preto"] = Color3.fromRGB(25, 25, 25)
}

-- COR ATUAL
local function GetColor()
    if SelectedColor == "RGB" then
        return Color3.fromHSV((os.clock() * 0.4) % 1, 1, 1)
    elseif SelectedColor == "Arco-íris" then
        return Color3.fromHSV((os.clock() * 0.8) % 1, 1, 1)
    end

    return Colors[SelectedColor] or Colors["Azul"]
end

-- BOTÃO AUTO JUMP FLUTUANTE
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NexusAutoJump"
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 10
ScreenGui.Parent = Player:WaitForChild("PlayerGui")

local Button = Instance.new("TextButton")
Button.Name = "AutoJumpButton"

-- TAMANHO ATUALIZADO
Button.Size = UDim2.fromOffset(180, 36)
Button.Position = UDim2.new(0.5, -90, 0.15, 0)
Button.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
Button.TextColor3 = Color3.fromRGB(255, 255, 255)
Button.Text = "Auto Jump: OFF"
Button.TextSize = 14
Button.Font = Enum.Font.GothamBold
Button.Active = true
Button.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 8)
Corner.Parent = Button

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(255, 255, 255)
Stroke.Transparency = 0.7
Stroke.Thickness = 1
Stroke.Parent = Button

local function UpdateButton()
    if AutoJump then
        Button.Text = "Auto Jump: ON"
        Button.BackgroundColor3 = Color3.fromRGB(65, 190, 90)
    else
        Button.Text = "Auto Jump: OFF"
        Button.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    end
end

-- ARRASTAR E CLICAR
local Dragging = false
local DragInput = nil
local DragStart = nil
local StartPosition = nil
local HasMoved = false

Button.InputBegan:Connect(function(Input)
    if Input.UserInputType == Enum.UserInputType.MouseButton1
    or Input.UserInputType == Enum.UserInputType.Touch then

        Dragging = true
        HasMoved = false
        DragStart = Input.Position
        StartPosition = Button.Position

        if Input.UserInputType == Enum.UserInputType.Touch then
            DragInput = Input
        end
    end
end)

Button.InputChanged:Connect(function(Input)
    if Input.UserInputType == Enum.UserInputType.MouseMovement
    or Input.UserInputType == Enum.UserInputType.Touch then
        DragInput = Input
    end
end)

UserInputService.InputChanged:Connect(function(Input)
    if not Dragging or not DragStart then return end

    if Input == DragInput then
        local Delta = Input.Position - DragStart

        if Delta.Magnitude > 5 then
            HasMoved = true
        end

        Button.Position = UDim2.new(
            StartPosition.X.Scale,
            StartPosition.X.Offset + Delta.X,
            StartPosition.Y.Scale,
            StartPosition.Y.Offset + Delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(Input)
    if not Dragging then return end

    if Input.UserInputType == Enum.UserInputType.MouseButton1
    or Input.UserInputType == Enum.UserInputType.Touch then

        Dragging = false

        if not HasMoved then
            AutoJump = not AutoJump
            UpdateButton()
        end

        DragInput = nil
    end
end)

-- REMOVER FOGO
local function RemoveCharacterFire()
    if CharacterFire then
        CharacterFire:Destroy()
        CharacterFire = nil
    end
end

-- FOGO NO PERSONAGEM
local function CreateCharacterFire()
    RemoveCharacterFire()

    local Character = Player.Character
    if not Character then return end

    local Root = Character:FindFirstChild("HumanoidRootPart")
    if not Root then return end

    local Attachment = Instance.new("Attachment")
    Attachment.Name = "NexusCharacterFire"
    Attachment.Position = Vector3.new(0, 0, 1.3)
    Attachment.Parent = Root

    local Fire = Instance.new("ParticleEmitter")
    Fire.Name = "NexusFlames"
    Fire.Texture = "rbxasset://textures/particles/fire_main.dds"

    Fire.Color = ColorSequence.new(GetColor())
    Fire.LightEmission = 1
    Fire.LightInfluence = 0

    Fire.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1.8),
        NumberSequenceKeypoint.new(0.4, 2.8),
        NumberSequenceKeypoint.new(1, 0)
    })

    Fire.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.05),
        NumberSequenceKeypoint.new(0.7, 0.25),
        NumberSequenceKeypoint.new(1, 1)
    })

    Fire.Lifetime = NumberRange.new(0.7, 1.2)
    Fire.Rate = 40
    Fire.Speed = NumberRange.new(2, 4)
    Fire.SpreadAngle = Vector2.new(30, 30)
    Fire.Acceleration = Vector3.new(0, 4, 0)
    Fire.Drag = 2
    Fire.RotSpeed = NumberRange.new(-80, 80)

    Fire.Parent = Attachment
    CharacterFire = Attachment
end

-- RASTRO DE FOGO
local function CreateTrail(Position)
    local Part = Instance.new("Part")

    Part.Name = "NexusFireTrail"
    Part.Size = Vector3.new(1, 1, 1)
    Part.Position = Position - Vector3.new(0, 2.5, 0)
    Part.Anchored = true
    Part.CanCollide = false
    Part.CanTouch = false
    Part.CanQuery = false
    Part.Transparency = 1
    Part.Parent = workspace

    local Attachment = Instance.new("Attachment")
    Attachment.Parent = Part

    local Fire = Instance.new("ParticleEmitter")
    Fire.Texture = "rbxasset://textures/particles/fire_main.dds"
    Fire.Color = ColorSequence.new(GetColor())
    Fire.LightEmission = 1
    Fire.LightInfluence = 0

    Fire.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1.5),
        NumberSequenceKeypoint.new(0.5, 2.5),
        NumberSequenceKeypoint.new(1, 0)
    })

    Fire.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.1),
        NumberSequenceKeypoint.new(1, 1)
    })

    Fire.Lifetime = NumberRange.new(0.8, 1.8)
    Fire.Speed = NumberRange.new(2, 4)
    Fire.SpreadAngle = Vector2.new(30, 30)
    Fire.Acceleration = Vector3.new(0, 3, 0)
    Fire.RotSpeed = NumberRange.new(-80, 80)

    Fire.Rate = 0
    Fire.Parent = Attachment
    Fire:Emit(15)

    task.delay(2.5, function()
        if Part and Part.Parent then
            Part:Destroy()
        end
    end)
end

-- CORES DO FOGO
Tab:CreateDropdown({
    Name = "Escolher Cor do Fogo",
    Options = {
        "Azul",
        "Azul claro",
        "Azul escuro",
        "Verde",
        "Verde limão",
        "Amarelo",
        "Laranja",
        "Vermelho",
        "Rosa",
        "Rosa claro",
        "Roxo",
        "Lilás",
        "Branco",
        "Cinza",
        "Preto",
        "RGB",
        "Arco-íris"
    },
    CurrentOption = {"Azul"},
    MultipleOptions = false,
    Flag = "FireColor",

    Callback = function(Options)
        SelectedColor = Options[1]

        if FireEnabled then
            CreateCharacterFire()
        end
    end
})

-- ATIVAR FOGO E RASTRO
Tab:CreateToggle({
    Name = "Ativar Fogo + Rastro",
    CurrentValue = false,
    Flag = "FireToggle",

    Callback = function(Value)
        FireEnabled = Value

        if Value then
            CreateCharacterFire()
            LastTrailPosition = nil
        else
            RemoveCharacterFire()
            LastTrailPosition = nil
        end
    end
})

-- FOV
Tab:CreateSlider({
    Name = "FOV",
    Range = {1, 500},
    Increment = 1,
    Suffix = "°",
    CurrentValue = 70,
    Flag = "FOV",

    Callback = function(Value)
        local Camera = workspace.CurrentCamera

        if Camera then
            Camera.FieldOfView = math.clamp(Value, 1, 120)
        end
    end
})

-- RESTAURAR FOV
Tab:CreateButton({
    Name = "Restaurar FOV",

    Callback = function()
        local Camera = workspace.CurrentCamera

        if Camera then
            Camera.FieldOfView = 70
        end
    end
})

-- SISTEMA PRINCIPAL
RunService.Heartbeat:Connect(function()
    local Character = Player.Character
    if not Character then return end

    local Humanoid = Character:FindFirstChildOfClass("Humanoid")
    local Root = Character:FindFirstChild("HumanoidRootPart")

    -- PULO AUTOMÁTICO
    if AutoJump and Humanoid and Humanoid.Health > 0 then
        Humanoid.Jump = true
    end

    -- RASTRO DE FOGO
    if FireEnabled and Root then
        local Position = Root.Position

        if not LastTrailPosition then
            LastTrailPosition = Position
        end

        local Distance = (Position - LastTrailPosition).Magnitude

        if Distance >= 2.5 and os.clock() - LastTrailTime >= 0.12 then
            CreateTrail(Position)
            LastTrailPosition = Position
            LastTrailTime = os.clock()
        end
    end

    -- ATUALIZAR CORES RGB
    if FireEnabled and CharacterFire then
        local Emitter = CharacterFire:FindFirstChild("NexusFlames")

        if Emitter then
            Emitter.Color = ColorSequence.new(GetColor())
        end
    end
end)

-- RENASCIMENTO
Player.CharacterAdded:Connect(function()
    LastTrailPosition = nil

    task.wait(2)

    if FireEnabled then
        CreateCharacterFire()
    end
end)

-- NOTIFICAÇÃO
Rayfield:Notify({
    Title = "NexusHub-Evade",
    Content = "NexusHub-Evade carregado com sucesso!",
    Duration = 4
})
