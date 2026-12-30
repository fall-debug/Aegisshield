--[[
    ====================================================================
    AEGIS-SHIELD PROTECTOR v1.0 — OBSIDIAN BLUE EDITION
    Author  : fall-debug
    Platform: Roblox Mobile & PC (100% Keyless Server Protector)
    Bio     : Keep your server safe from flinger
    ====================================================================
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- Bersihkan UI lama jika script dijalankan ulang
local guiParent = pcall(function() return CoreGui.Name end) and CoreGui or LocalPlayer:WaitForChild("PlayerGui")
if guiParent:FindFirstChild("AegisShieldProtector") then
    guiParent.AegisShieldProtector:Destroy()
end

-- Palet Warna Obsidian Blue
local THEME = {
    BgDark      = Color3.fromRGB(10, 14, 24),
    BgPanel     = Color3.fromRGB(16, 23, 38),
    BgCard      = Color3.fromRGB(22, 32, 54),
    BlueMain    = Color3.fromRGB(37, 99, 235),
    BlueGlow    = Color3.fromRGB(56, 189, 248),
    BlueDim     = Color3.fromRGB(29, 78, 216),
    TextMain    = Color3.fromRGB(241, 245, 249),
    TextMuted   = Color3.fromRGB(148, 163, 184),
    ActiveOn    = Color3.fromRGB(16, 185, 129),
    ActiveOff   = Color3.fromRGB(51, 65, 85),
    Danger      = Color3.fromRGB(244, 63, 94)
}

-- State Proteksi
local State = {
    SmartAntiFling = true,
    FlingDetector  = true,
    AntiVoid       = true,
    AntiSit        = true,
    AntiAFK        = true,
    SafeCFrame     = nil,
    BlockedCount   = 0
}

local function getChar()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    return char, char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("HumanoidRootPart")
end

-- ====================================================================
-- UI OBSIDIAN BLUE (COMPACT & MOBILE FRIENDLY)
-- ====================================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AegisShieldProtector"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = guiParent

-- Floating Shield Toggle (Posisi Kiri Atas agar tidak tabrakan HUD lain)
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "AegisToggle"
ToggleBtn.Size = UDim2.new(0, 48, 0, 48)
ToggleBtn.Position = UDim2.new(0, 14, 0.22, 0)
ToggleBtn.BackgroundColor3 = THEME.BgDark
ToggleBtn.Text = "🛡️"
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 20
ToggleBtn.TextColor3 = THEME.BlueGlow
ToggleBtn.Parent = ScreenGui
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = THEME.BlueGlow
ToggleStroke.Thickness = 2
ToggleStroke.Parent = ToggleBtn

-- Main Panel
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainPanel"
MainFrame.Size = UDim2.new(0, 310, 0, 330)
MainFrame.Position = UDim2.new(0.5, -155, 0.5, -165)
MainFrame.BackgroundColor3 = THEME.BgDark
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = THEME.BlueGlow
MainStroke.Thickness = 1.6
MainStroke.Parent = MainFrame

-- Universal Drag
local function makeDraggable(handle, target)
    local dragging, dragInput, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

makeDraggable(ToggleBtn, ToggleBtn)

-- Header
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 40)
Header.BackgroundColor3 = THEME.BgPanel
Header.BorderSizePixel = 0
Header.Parent = MainFrame
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 12)

local HeaderFix = Instance.new("Frame")
HeaderFix.Size = UDim2.new(1, 0, 0, 12)
HeaderFix.Position = UDim2.new(0, 0, 1, -12)
HeaderFix.BackgroundColor3 = THEME.BgPanel
HeaderFix.BorderSizePixel = 0
HeaderFix.Parent = Header

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -75, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "🛡️ AEGIS-SHIELD  |  PROTECTOR"
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 12
Title.TextColor3 = THEME.BlueGlow
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 26, 0, 24)
MinBtn.Position = UDim2.new(1, -60, 0.5, -12)
MinBtn.BackgroundColor3 = THEME.BgCard
MinBtn.Text = "—"
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 12
MinBtn.TextColor3 = THEME.BlueGlow
MinBtn.Parent = Header
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 24)
CloseBtn.Position = UDim2.new(1, -30, 0.5, -12)
CloseBtn.BackgroundColor3 = THEME.Danger
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.TextColor3 = THEME.TextMain
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

makeDraggable(Header, MainFrame)

-- Status Banner
local StatusBar = Instance.new("Frame")
StatusBar.Size = UDim2.new(1, -20, 0, 34)
StatusBar.Position = UDim2.new(0, 10, 0, 48)
StatusBar.BackgroundColor3 = THEME.BgCard
StatusBar.BorderSizePixel = 0
StatusBar.Parent = MainFrame
Instance.new("UICorner", StatusBar).CornerRadius = UDim.new(0, 8)

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -16, 1, 0)
StatusLabel.Position = UDim2.new(0, 8, 0, 0)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Status: Perlindungan Aktif | Fling Diblokir: 0"
StatusLabel.Font = Enum.Font.GothamSemibold
StatusLabel.TextSize = 11
StatusLabel.TextColor3 = THEME.ActiveOn
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = StatusBar

-- List Toggle Container
local ListFrame = Instance.new("Frame")
ListFrame.Size = UDim2.new(1, -20, 1, -122)
ListFrame.Position = UDim2.new(0, 10, 0, 90)
ListFrame.BackgroundTransparency = 1
ListFrame.Parent = MainFrame

local ListLayout = Instance.new("UIListLayout")
ListLayout.Padding = UDim.new(0, 8)
ListLayout.Parent = ListFrame

local function createToggleItem(titleText, descText, stateKey)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 36)
    card.BackgroundColor3 = THEME.BgPanel
    card.BorderSizePixel = 0
    card.Parent = ListFrame
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

    local cardStroke = Instance.new("UIStroke")
    cardStroke.Color = Color3.fromRGB(30, 45, 75)
    cardStroke.Thickness = 1
    cardStroke.Parent = card

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -75, 0, 18)
    lbl.Position = UDim2.new(0, 10, 0, 3)
    lbl.BackgroundTransparency = 1
    lbl.Text = titleText
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.TextColor3 = THEME.TextMain
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = card

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, -75, 0, 14)
    sub.Position = UDim2.new(0, 10, 0, 19)
    sub.BackgroundTransparency = 1
    sub.Text = descText
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 10
    sub.TextColor3 = THEME.TextMuted
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Parent = card

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 54, 0, 24)
    btn.Position = UDim2.new(1, -62, 0.5, -12)
    btn.BackgroundColor3 = State[stateKey] and THEME.ActiveOn or THEME.ActiveOff
    btn.Text = State[stateKey] and "ON" or "OFF"
    btn.Font = Enum.Font.GothamBlack
    btn.TextSize = 11
    btn.TextColor3 = THEME.TextMain
    btn.Parent = card
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    btn.MouseButton1Click:Connect(function()
        State[stateKey] = not State[stateKey]
        btn.BackgroundColor3 = State[stateKey] and THEME.ActiveOn or THEME.ActiveOff
        btn.Text = State[stateKey] and "ON" or "OFF"
    end)
end

createToggleItem("Smart Anti-Fling V3", "Netralisir tabrakan & rotasi ekstrem", "SmartAntiFling")
createToggleItem("Flinger Radar Alert", "Deteksi otomatis pemain berkecepatan tinggi", "FlingDetector")
createToggleItem("Anti-Void Recovery", "Teleport balik otomatis jika jatuh keluar map", "AntiVoid")
createToggleItem("Anti-Sit & Stun Guard", "Cegah karakter terduduk / terkunci paksa", "AntiSit")
createToggleItem("Anti-AFK Idle Guard", "Cegah kick otomatis saat diam 20 menit", "AntiAFK")

-- Footer
local Footer = Instance.new("TextLabel")
Footer.Size = UDim2.new(1, -20, 0, 20)
Footer.Position = UDim2.new(0, 10, 1, -24)
Footer.BackgroundTransparency = 1
Footer.Text = "by fall-debug • 100% Keyless Server Protector"
Footer.Font = Enum.Font.GothamSemibold
Footer.TextSize = 10
Footer.TextColor3 = THEME.TextMuted
Footer.Parent = MainFrame

-- ====================================================================
-- CORE PROTECTION ENGINE
-- ====================================================================
local lastAlertTime = 0

RunService.Heartbeat:Connect(function()
    local char, hum, root = getChar()
    if not char or not hum or not root then return end

    -- Simpan titik aman saat kaki menapak dan kecepatan stabil
    if hum.FloorMaterial ~= Enum.Material.Air and root.AssemblyLinearVelocity.Magnitude < 60 then
        State.SafeCFrame = root.CFrame
    end

    -- 1. Smart Anti-Fling
    if State.SmartAntiFling then
        if root.AssemblyLinearVelocity.Magnitude > 105 or root.AssemblyAngularVelocity.Magnitude > 55 then
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            if State.SafeCFrame then
                root.CFrame = State.SafeCFrame
            end
            State.BlockedCount += 1
            StatusLabel.Text = "Status: Fling Dinetralkan! | Total Diblokir: " .. State.BlockedCount
            StatusLabel.TextColor3 = THEME.BlueGlow
        end

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local pRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                if pRoot and State.FlingDetector then
                    if pRoot.AssemblyAngularVelocity.Magnitude > 90 or pRoot.AssemblyLinearVelocity.Magnitude > 140 then
                        if tick() - lastAlertTime > 4 then
                            lastAlertTime = tick()
                            StatusLabel.Text = "⚠️ Flinger Terdeteksi: " .. plr.DisplayName
                            StatusLabel.TextColor3 = THEME.Danger
                        end
                    end
                end
                for _, part in ipairs(plr.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end
    end

    -- 2. Anti-Void
    if State.AntiVoid and root.Position.Y < -65 then
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = State.SafeCFrame and (State.SafeCFrame + Vector3.new(0, 4, 0)) or CFrame.new(0, 50, 0)
        StatusLabel.Text = "Status: Diselamatkan oleh Anti-Void!"
        StatusLabel.TextColor3 = THEME.ActiveOn
    end

    -- 3. Anti-Sit
    if State.AntiSit and hum.Sit then
        hum.Sit = false
    end
end)

-- 4. Anti-AFK
LocalPlayer.Idled:Connect(function()
    if State.AntiAFK then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
        StatusLabel.Text = "Status: Anti-AFK mencegah disconnect."
    end
end)

-- UI Controls
ToggleBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

MinBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)

CloseBtn.MouseButton1Click:Connect(function()
    State.SmartAntiFling = false
    State.AntiVoid = false
    State.AntiSit = false
    State.AntiAFK = false
    ScreenGui:Destroy()
end)
