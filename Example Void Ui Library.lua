--[[
    Void UI Library - Exemplo oficial
    Autor: Slowzzx4
    Tecla padrão para abrir/fechar: F
]]

local LIBRARY_URL = "https://raw.githubusercontent.com/slowzzx4-8/Ui-library/refs/heads/main/Void%20Ui%20Library.lua"

local ok, VoidUI = pcall(function()
    return loadstring(game:HttpGet(LIBRARY_URL))()
end)
if not ok or not VoidUI then
    return warn("[Void UI] Falha ao carregar a biblioteca: " .. tostring(VoidUI))
end

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Colors = {
    Blue = Color3.fromRGB(96, 165, 250),
    Green = Color3.fromRGB(74, 222, 128),
    Yellow = Color3.fromRGB(250, 204, 21),
    Red = Color3.fromRGB(248, 113, 113),
    Pink = Color3.fromRGB(244, 114, 182),
}

local running = true

-- Janela ------------------------------------------------------------
local Window = VoidUI:CreateWindow({
    Name = "Void UI",
    Author = "By Slowzzx4",
    Icon = "layout-dashboard",
    Theme = "Black",
    SideBarWidth = 160,
    ToggleKey = Enum.KeyCode.F,
    User = { Enabled = true, Anonymous = false },
})

Window:OnDestroy(function()
    running = false
end)

Window:EditOpenButton({
    Icon = "layout-dashboard",
    Size = UDim2.new(0, 48, 0, 48),
    CornerRadius = UDim.new(0, 10),
    StrokeThickness = 1.2,
    BorderColor = Color3.fromRGB(40, 40, 40),
})

local function getHumanoid()
    local character = LocalPlayer.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

-- Aba: Status -------------------------------------------------------
local StatusTab = Window:Tab({ Title = "Status", Icon = "activity", Border = true })
StatusTab:Section({ Title = "Jogador", Icon = "user" })

local function row(label, value, icon, color)
    return { Label = label, Value = value, Icon = icon, ValueColor = color, IconColor = color }
end

local Stats = StatusTab:StatsFrame({
    Title = "Status em tempo real",
    Icon = "user",
    Rows = {
        row("Usuário", LocalPlayer.Name, "user", Colors.Blue),
        row("Vida", "...", "heart", Colors.Green),
        row("Jogadores", "...", "users", Colors.Yellow),
        row("Horário", "--:--:--", "clock", Colors.Pink),
    },
})

-- Aba: Jogador ------------------------------------------------------
local PlayerTab = Window:Tab({ Title = "Jogador", Icon = "circle-user", Border = true })
PlayerTab:Section({ Title = "Movimento", Icon = "activity" })

PlayerTab:Slider({
    Title = "Velocidade",
    Flag = "walkspeed",
    Value = { Min = 16, Max = 100, Default = 16 },
    Callback = function(value)
        local humanoid = getHumanoid()
        if humanoid then humanoid.WalkSpeed = value end
    end,
})

PlayerTab:Toggle({
    Title = "Pulo alto",
    Desc = "Pede confirmação antes de ativar",
    Flag = "highjump",
    Default = false,
    Confirm = {
        Title = "Pulo alto",
        Warning = "AVISO",
        Desc = "Deseja ativar o pulo alto?",
        CancelText = "Cancelar",
        ConfirmText = "Ativar",
    },
    Callback = function(enabled)
        local humanoid = getHumanoid()
        if humanoid then
            humanoid.UseJumpPower = true
            humanoid.JumpPower = enabled and 100 or 50
        end
    end,
})

-- Aba: Configurações ------------------------------------------------
local SettingsTab = Window:Tab({ Title = "Config", Icon = "palette", Border = true })
SettingsTab:Section({ Title = "Aparência", Icon = "palette" })

local function colorButton(title, iconColor, textColor)
    SettingsTab:Button({
        Title = title,
        Callback = function()
            Window:SetIconColor(iconColor)
            Window:SetTextColor(textColor)
        end,
    })
end

colorButton("Tema verde e azul", "#4ade80", "#60a5fa")
colorButton("Tema rosa e branco", "#fb7185", "#FFFFFF")
colorButton("Restaurar cores", "#c8c8c8", "#FFFFFF")

SettingsTab:Section({ Title = "Preferências", Icon = "shield-alert" })

SettingsTab:Keybind({
    Title = "Tecla da UI",
    Value = "F",
    Flag = "togglekey",
    Callback = function(keyName)
        local key = Enum.KeyCode[keyName]
        -- espera a tecla ser solta para não fechar a UI na hora
        task.delay(0.2, function()
            Window:SetToggleKey(key)
        end)
    end,
})

SettingsTab:Button({
    Title = "Salvar configurações",
    Callback = function() Window:SaveConfig("VoidUI") end,
})

SettingsTab:Button({
    Title = "Carregar configurações",
    Callback = function() Window:LoadConfig("VoidUI") end,
})

Window:SelectTab(1)

-- Atualização dos status (para quando a UI é destruída) -------------
task.spawn(function()
    while running do
        local humanoid = getHumanoid()
        if humanoid then
            local hp, max = math.floor(humanoid.Health), math.floor(humanoid.MaxHealth)
            local ratio = max > 0 and hp / max or 0
            local color = ratio < 0.3 and Colors.Red or ratio < 0.6 and Colors.Yellow or Colors.Green
            Stats:SetRow(2, hp .. " / " .. max, color)
        end
        Stats:SetRow(3, #Players:GetPlayers() .. " / " .. Players.MaxPlayers)
        Stats:SetRow(4, os.date("%H:%M:%S"))
        task.wait(1)
    end
end)

Window:Notify({ Title = "Void UI", Content = "Carregada. Pressione F para abrir ou fechar.", Duration = 4 })
