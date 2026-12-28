--[[ Void UI v2 - Exemplo com todas as funções ]]
local URL = "https://raw.githubusercontent.com/slowzzx4-8/Ui-library/refs/heads/main/Void%20Ui%20Library.lua"
local VoidUI = loadstring(game:HttpGet(URL))()

local white = Color3.fromRGB(255, 255, 255)

local Window = VoidUI:CreateWindow({
    Name = "Void UI",
    Author = "By Slowzzx4",
    Icon = "layout-dashboard",       -- nome lucide ou ID de imagem
    Theme = "Azul",
    ToggleKey = Enum.KeyCode.F,
    Size = UDim2.fromOffset(520, 340),
    Resizable = true,
})
Window:OnDestroy(function() print("UI fechada") end)

-- ELEMENTOS -----------------------------------------------------------
local Main = Window:Tab({ Title = "Elementos", Icon = "layout-grid" })
Main:Section({ Title = "Controles" })

local Btn = Main:Button({ Title = "Botão", Desc = "Mostra uma notificação", Icon = "mouse-pointer-click",
    Callback = function() Window:Notify({ Title = "Botão", Content = "Clicado!", Duration = 3 }) end })

local Tog = Main:Toggle({ Title = "Toggle", Icon = "power", Flag = "toggle", Default = false,
    Callback = function(v) print("Toggle:", v) end })

Main:Toggle({ Title = "Toggle com confirmação", Flag = "confirm",
    Confirm = { Title = "Ativar?", Desc = "Essa opção pede confirmação." },
    Callback = function(v) print("Confirmado:", v) end })

local Sld = Main:Slider({ Title = "Slider", Icon = "gauge", Min = 0, Max = 100, Step = 5, Default = 50, Flag = "slider",
    Callback = function(v) print("Slider:", v) end })

local Drop = Main:Dropdown({ Title = "Dropdown", Options = { "Opção 1", "Opção 2" }, Default = "Opção 1", Flag = "drop",
    Callback = function(v) print("Escolha:", v) end })

Main:Dropdown({ Title = "Dropdown múltiplo", Multi = true, Options = { "A", "B", "C" }, Flag = "multi",
    Callback = function(v) print(table.concat(v, ", ")) end })

local Inp = Main:Input({ Title = "Input", Placeholder = "Seu texto", Flag = "input",
    Callback = function(v) print("Texto:", v) end })

Main:Keybind({ Title = "Keybind", Default = "G", Flag = "key",
    Callback = function(k) print("Nova tecla:", k) end,
    OnPress = function() print("Tecla pressionada") end })

Main:Colorpicker({ Title = "Cor", Default = Color3.fromRGB(0, 214, 105), Flag = "color",
    Callback = function(c) print(c:ToHex()) end })

Main:Divider()
Main:Label({ Title = "Label simples", Icon = "info" })
Main:Paragraph({ Title = "Parágrafo", Content = "Texto longo quebra em várias linhas automaticamente." })
local Img = Main:Image({ Image = "rbxassetid://0", Height = 100 }) -- troque pelo ID da sua imagem

Main:Button({ Title = "Testar métodos", Callback = function()
    Btn:SetTitle("Botão renomeado")
    Btn:SetDesc("Descrição nova")
    Tog:Set(not Tog:Get())
    Sld:Set(80)
    Drop:Refresh({ "Novo 1", "Novo 2", "Novo 3" })
    Drop:Set("Novo 1")
    Inp:Set("Olá")
    Img:SetImage("rbxassetid://0")
    Img:SetVisible(true)
end })

local Temp = Main:Label({ Title = "Este item pode ser removido" })
Main:Button({ Title = "Remover item", Callback = function() Temp:Destroy() end })

-- APARÊNCIA -----------------------------------------------------------
local Look = Window:Tab({ Title = "Aparência", Icon = "palette" })

Look:Dropdown({ Title = "Tema (10 cores)", Icon = "palette", Options = VoidUI.ThemeNames, Default = "Azul", Flag = "theme",
    Callback = function(v) Window:SetTheme(v) end })
Look:Colorpicker({ Title = "Cor de destaque", Callback = function(c) Window:SetAccent(c) end })
Look:Colorpicker({ Title = "Cor das letras", Default = white, Callback = function(c) Window:SetTextColor(c) end })
Look:Colorpicker({ Title = "Cor dos ícones", Default = white, Callback = function(c) Window:SetIconColor(c) end })
Look:Colorpicker({ Title = "Cor do fundo", Default = Color3.fromRGB(14, 14, 16), Callback = function(c) Window:SetBackgroundColor(c) end })
Look:Input({ Title = "Imagem de fundo", Placeholder = "ID da imagem",
    Callback = function(v) Window:SetBackgroundImage(tonumber(v), 0.7) end })
Look:Input({ Title = "Ícone da janela", Placeholder = "nome ou ID",
    Callback = function(v) if v ~= "" then Window:SetIcon(tonumber(v) or v) end end })
Look:Input({ Title = "Título", Callback = function(v) if v ~= "" then Window:SetTitle(v) end end })
Look:Input({ Title = "Autor", Callback = function(v) Window:SetAuthor(v) end })
Look:Slider({ Title = "Transparência %", Min = 0, Max = 60, Callback = function(v) Window:SetTransparency(v / 100) end })
Look:Slider({ Title = "Escala %", Min = 70, Max = 130, Default = 100, Callback = function(v) Window:SetScale(v / 100) end })

-- CONFIG --------------------------------------------------------------
local Config = Window:Tab({ Title = "Config", Icon = "settings" })

Config:Keybind({ Title = "Tecla da UI", Default = "F",
    Callback = function(k) Window:SetToggleKey(Enum.KeyCode[k]) end })
Config:Button({ Title = "Salvar", Icon = "save", Callback = function()
    Window:Notify({ Title = "Config", Content = Window:SaveConfig("VoidUI") and "Salva" or "Executor sem suporte" })
end })
Config:Button({ Title = "Carregar", Icon = "folder-open", Callback = function()
    Window:Notify({ Title = "Config", Content = Window:LoadConfig("VoidUI") and "Carregada" or "Nada salvo" })
end })
Config:Button({ Title = "Minimizar", Callback = function()
    Window:Close()
    task.delay(2, function() Window:Open() end)
end })
Config:Button({ Title = "Destruir GUI", Icon = "trash-2", Callback = function()
    Window:Confirm({ Title = "Destruir GUI?", Desc = "Essa ação fecha a interface.",
        CancelText = "Voltar", ConfirmText = "Destruir",
        OnConfirm = function() Window:Destroy() end })
end })

Window:SelectTab(1)
