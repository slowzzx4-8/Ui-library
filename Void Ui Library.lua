--[[ Void UI Library v2 - Dark ]]
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Http = game:GetService("HttpService")

local Icons
pcall(function()
    Icons = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua"))()
    Icons.SetIconsType("lucide")
end)

local rgb = Color3.fromRGB
local Library = {}
Library.ThemeNames = { "Azul", "Vermelho", "Verde", "Roxo", "Rosa", "Laranja", "Amarelo", "Ciano", "Lima", "Magenta" }
Library.Themes = {
    Azul = rgb(30,136,255), Vermelho = rgb(255,45,70), Verde = rgb(0,214,105), Roxo = rgb(150,80,255),
    Rosa = rgb(255,70,160), Laranja = rgb(255,130,20), Amarelo = rgb(255,205,0), Ciano = rgb(0,210,240),
    Lima = rgb(150,235,0), Magenta = rgb(230,40,230),
}

local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end
local function corner(o, r) new("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) return o end
local function tween(o, p, t) TweenService:Create(o, TweenInfo.new(t or 0.15, Enum.EasingStyle.Quint), p):Play() end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end

function Library:CreateWindow(cfg)
    cfg = cfg or {}
    local Window = { Flags = {} }
    local T = {
        Bg = rgb(14,14,16), Side = rgb(19,19,22), Element = rgb(26,26,30), Stroke = rgb(44,44,50),
        Text = rgb(255,255,255), Icon = rgb(255,255,255),
        Accent = Library.Themes[cfg.Theme or "Azul"] or Library.Themes.Azul,
    }
    local themed, refreshers, conns, destroyCbs = {}, {}, {}, {}
    local function paint(o, prop, key)
        o[prop] = T[key]
        table.insert(themed, { o, prop, key })
        return o
    end
    local function repaint()
        for _, d in ipairs(themed) do d[1][d[2]] = T[d[3]] end
        for _, f in ipairs(refreshers) do f() end
    end
    local function connect(signal, fn)
        local c = signal:Connect(fn)
        table.insert(conns, c)
        return c
    end

    local function frame(parent, props, key, radius)
        local f = new("Frame", props, parent)
        f.BorderSizePixel = 0
        if key then paint(f, "BackgroundColor3", key) else f.BackgroundTransparency = 1 end
        if radius then corner(f, radius) end
        return f
    end
    local function stroke(o) return paint(new("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o), "Color", "Stroke") end
    local function label(parent, text, props, size)
        local l = new("TextLabel", { BackgroundTransparency = 1, Text = text or "", TextSize = size or 13,
            Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd }, parent)
        for k, v in pairs(props or {}) do l[k] = v end
        return paint(l, "TextColor3", "Text")
    end
    local function button(parent, props)
        local b = new("TextButton", { BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false }, parent)
        for k, v in pairs(props or {}) do b[k] = v end
        return b
    end
    -- aceita nome lucide, número de asset ou "rbxassetid://..."
    local function setIcon(img, icon)
        img.ImageRectOffset, img.ImageRectSize, img.Image = Vector2.zero, Vector2.zero, ""
        if type(icon) == "number" then img.Image = "rbxassetid://" .. icon
        elseif type(icon) == "string" and icon:find("://") then img.Image = icon
        elseif icon and Icons then
            local d = Icons.GetIcon(icon)
            if type(d) == "string" then img.Image = d
            elseif type(d) == "table" then
                img.Image = d.Image or d[1] or ""
                img.ImageRectOffset = d.ImageRectOffset or Vector2.zero
                img.ImageRectSize = d.ImageRectSize or Vector2.zero
            end
        end
    end
    local function iconImage(parent, icon, size, pos)
        local i = new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size),
            Position = pos, AnchorPoint = Vector2.new(0, 0.5) }, parent)
        setIcon(i, icon)
        return paint(i, "ImageColor3", "Icon")
    end

    local gui = new("ScreenGui", { Name = "VoidUI", ResetOnSpawn = false, IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 50 },
        (gethui and gethui()) or game:GetService("CoreGui"))
    local size = cfg.Size or UDim2.fromOffset(520, 340)
    local root = frame(gui, { Size = size, AnchorPoint = Vector2.zero })
    local view = workspace.CurrentCamera.ViewportSize
    local scale = new("UIScale", { Scale = math.min(1, (view.X - 40) / size.X.Offset, (view.Y - 40) / size.Y.Offset) }, root)
    root.Position = UDim2.fromOffset((view.X - size.X.Offset * scale.Scale) / 2, (view.Y - size.Y.Offset * scale.Scale) / 2)

    local main = frame(root, { Size = UDim2.fromScale(1, 1), ClipsDescendants = true }, "Bg", 12)
    stroke(main)
    local bgImage = new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
        ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.8 }, main)
    corner(bgImage, 12)

    local function draggable(handle, target)
        local start, origin
        connect(handle.InputBegan, function(i)
            if isPress(i) then
                start, origin = i.Position, target.Position
                local c
                c = i.Changed:Connect(function()
                    if i.UserInputState == Enum.UserInputState.End then start = nil c:Disconnect() end
                end)
            end
        end)
        connect(UIS.InputChanged, function(i)
            if start and isMove(i) then
                local d = i.Position - start
                target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
            end
        end)
    end

    -- Topo
    local top = frame(main, { Size = UDim2.new(1, 0, 0, 42), Active = true })
    local winIcon = iconImage(top, cfg.Icon or "layout-dashboard", 18, UDim2.new(0, 14, 0.5, 0))
    local title = label(top, cfg.Name or "Void UI", { Position = UDim2.fromOffset(40, 6), Size = UDim2.new(1, -130, 0, 16) }, 14)
    local author = label(top, cfg.Author or "", { Position = UDim2.fromOffset(40, 22), Size = UDim2.new(1, -130, 0, 13), TextTransparency = 0.5 }, 11)
    frame(main, { Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 0, 1) }, "Stroke")
    draggable(top, root)

    local function topButton(icon, x, fn)
        local b = button(top, { Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, x, 0, 6) })
        iconImage(b, icon, 16, UDim2.new(0, 7, 0.5, 0))
        connect(b.MouseButton1Click, fn)
    end

    -- Linha de arrastar (embaixo) e arco de redimensionar (fora, rente à borda)
    local dragLine = button(root, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 4), Size = UDim2.fromOffset(140, 14) })
    frame(dragLine, { Position = UDim2.fromOffset(20, 4), Size = UDim2.fromOffset(100, 4), BackgroundTransparency = 0.35 }, "Text", 2)
    draggable(dragLine, root)

    local arc = button(root, { Position = UDim2.new(1, -12, 1, -12), Size = UDim2.fromOffset(20, 20), ClipsDescendants = true, Visible = cfg.Resizable ~= false })
    local ring = frame(arc, { Position = UDim2.fromOffset(-17, -17), Size = UDim2.fromOffset(34, 34) }, nil, 17)
    paint(new("UIStroke", { Thickness = 3, Transparency = 0.35 }, ring), "Color", "Text")
    local rStart, rSize
    connect(arc.InputBegan, function(i)
        if isPress(i) then rStart, rSize = i.Position, root.Size end
    end)
    connect(UIS.InputChanged, function(i)
        if rStart and isMove(i) then
            local d = (i.Position - rStart) / scale.Scale
            root.Size = UDim2.fromOffset(math.clamp(rSize.X.Offset + d.X, 420, 760), math.clamp(rSize.Y.Offset + d.Y, 260, 520))
        end
    end)
    connect(UIS.InputEnded, function(i) if isPress(i) then rStart = nil end end)

    -- Botão flutuante para reabrir
    local openBtn = button(gui, { Position = UDim2.new(0, 14, 0.3, 0), Size = UDim2.fromOffset(46, 46), BackgroundTransparency = 0, Visible = false })
    paint(openBtn, "BackgroundColor3", "Bg") corner(openBtn, 12) stroke(openBtn)
    local openIcon = iconImage(openBtn, cfg.Icon or "layout-dashboard", 22, UDim2.new(0, 12, 0.5, 0))
    draggable(openBtn, openBtn)
    local downAt
    connect(openBtn.MouseButton1Down, function() downAt = openBtn.Position end)

    function Window:Open() root.Visible = true openBtn.Visible = false end
    function Window:Close() root.Visible = false openBtn.Visible = true end
    connect(openBtn.MouseButton1Click, function() if openBtn.Position == downAt then Window:Open() end end)

    -- Confirmação no estilo da UI
    local modal
    function Window:Confirm(c)
        c = c or {}
        if modal then modal:Destroy() end
        Window:Open()
        modal = button(main, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(0,0,0), BackgroundTransparency = 0.4, ZIndex = 10, Modal = true })
        local this = modal
        local card = frame(this, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(300, 140), Active = true }, "Side", 12)
        stroke(card)
        iconImage(card, c.Icon or "triangle-alert", 20, UDim2.fromOffset(16, 25))
        label(card, c.Title or "Confirmar", { Position = UDim2.fromOffset(44, 15), Size = UDim2.new(1, -56, 0, 20) }, 15)
        label(card, c.Desc or "Tem certeza?", { Position = UDim2.fromOffset(16, 44), Size = UDim2.new(1, -32, 0, 40), TextWrapped = true, TextTransparency = 0.3 })
        local function choice(text, x, key, fn)
            local b = button(card, { Position = UDim2.new(x, x == 0 and 16 or 4, 1, -48), Size = UDim2.new(0.5, -20, 0, 34), BackgroundTransparency = 0 })
            paint(b, "BackgroundColor3", key) corner(b, 8)
            label(b, text, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
            b.MouseButton1Click:Connect(function()
                this:Destroy()
                if fn then task.spawn(fn) end
            end)
        end
        choice(c.CancelText or "Cancelar", 0, "Element", c.OnCancel)
        choice(c.ConfirmText or "Confirmar", 0.5, "Accent", c.OnConfirm)
    end

    function Window:OnDestroy(fn) table.insert(destroyCbs, fn) end
    function Window:Destroy()
        for _, c in ipairs(conns) do c:Disconnect() end
        for _, f in ipairs(destroyCbs) do task.spawn(f) end
        conns, destroyCbs = {}, {}
        gui:Destroy()
    end
    topButton("minus", -70, function() Window:Close() end)
    topButton("x", -36, function()
        Window:Confirm({ Title = "Fechar a interface?", Desc = "A UI será removida e os scripts ligados a ela vão parar.",
            ConfirmText = "Fechar", OnConfirm = function() Window:Destroy() end })
    end)

    -- Notificações
    local holder = frame(gui, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14), Size = UDim2.new(0, 250, 1, -28) })
    new("UIListLayout", { Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom }, holder)
    function Window:Notify(c)
        c = c or {}
        local n = frame(holder, { Size = UDim2.new(1, 0, 0, 58) }, "Side", 10)
        stroke(n)
        iconImage(n, c.Icon or "bell", 18, UDim2.new(0, 12, 0.5, 0))
        label(n, c.Title or "Aviso", { Position = UDim2.fromOffset(40, 9), Size = UDim2.new(1, -48, 0, 18) })
        label(n, c.Content or "", { Position = UDim2.fromOffset(40, 29), Size = UDim2.new(1, -48, 0, 18), TextTransparency = 0.35 }, 12)
        task.delay(c.Duration or 3, function() n:Destroy() end)
    end

    -- Aparência
    function Window:SetTheme(name) local c = Library.Themes[name] if c then T.Accent = c repaint() end end
    function Window:SetAccent(c) T.Accent = c repaint() end
    function Window:SetTextColor(c) T.Text = c repaint() end
    function Window:SetIconColor(c) T.Icon = c repaint() end
    function Window:SetBackgroundColor(c) T.Bg = c repaint() end
    function Window:SetBackgroundImage(id, transparency)
        bgImage.Image = type(id) == "number" and ("rbxassetid://" .. id) or (id or "")
        bgImage.ImageTransparency = transparency or 0.8
    end
    function Window:SetTransparency(v) main.BackgroundTransparency = v end
    function Window:SetTitle(t) title.Text = t end
    function Window:SetAuthor(t) author.Text = t end
    function Window:SetIcon(i) setIcon(winIcon, i) setIcon(openIcon, i) end
    function Window:SetScale(v) scale.Scale = v end

    local capturing = false
    local toggleKey = cfg.ToggleKey or Enum.KeyCode.F
    function Window:SetToggleKey(k) toggleKey = k end
    connect(UIS.InputBegan, function(i, processed)
        if not processed and not capturing and i.KeyCode == toggleKey then
            if root.Visible then Window:Close() else Window:Open() end
        end
    end)

    -- Configurações
    local function path(name) return (name or "VoidUI") .. ".json" end
    function Window:SaveConfig(name)
        if not writefile then return false end
        local data = {}
        for flag, el in pairs(Window.Flags) do
            local v = el:Get()
            data[flag] = typeof(v) == "Color3" and { hex = v:ToHex() } or v
        end
        return (pcall(writefile, path(name), Http:JSONEncode(data)))
    end
    function Window:LoadConfig(name)
        if not (readfile and isfile and isfile(path(name))) then return false end
        local ok, data = pcall(function() return Http:JSONDecode(readfile(path(name))) end)
        if not ok then return false end
        for flag, v in pairs(data) do
            local el = Window.Flags[flag]
            if el then el:Set(type(v) == "table" and v.hex and Color3.fromHex(v.hex) or v) end
        end
        return true
    end

    -- Abas
    local side = new("ScrollingFrame", { Position = UDim2.fromOffset(0, 43), Size = UDim2.new(0, 135, 1, -43), BorderSizePixel = 0,
        ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), BackgroundTransparency = 0.3 }, main)
    paint(side, "BackgroundColor3", "Side")
    local function list(o, pad)
        new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, o)
        new("UIPadding", { PaddingTop = UDim.new(0, pad), PaddingBottom = UDim.new(0, pad), PaddingLeft = UDim.new(0, pad), PaddingRight = UDim.new(0, pad) }, o)
    end
    list(side, 8)
    local tabs = {}
    local function select(tab)
        for _, t in ipairs(tabs) do
            t.page.Visible = t == tab
            t.btn.BackgroundTransparency = t == tab and 0 or 1
            t.bar.Visible = t == tab
        end
    end
    function Window:SelectTab(n) if tabs[n] then select(tabs[n]) end end

    function Window:Tab(c)
        local Tab = {}
        local btn = button(side, { Size = UDim2.new(1, 0, 0, 32), LayoutOrder = #tabs + 1 })
        paint(btn, "BackgroundColor3", "Element") corner(btn, 8)
        local bar = frame(btn, { Position = UDim2.fromOffset(0, 8), Size = UDim2.fromOffset(3, 16) }, "Accent", 2)
        iconImage(btn, c.Icon or "circle", 16, UDim2.new(0, 10, 0.5, 0))
        label(btn, c.Title or "Aba", { Position = UDim2.fromOffset(33, 0), Size = UDim2.new(1, -36, 1, 0) })
        local page = new("ScrollingFrame", { Position = UDim2.fromOffset(136, 43), Size = UDim2.new(1, -136, 1, -43), BackgroundTransparency = 1,
            BorderSizePixel = 0, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new() }, main)
        paint(page, "ScrollBarImageColor3", "Accent")
        list(page, 10)
        local entry = { btn = btn, bar = bar, page = page }
        table.insert(tabs, entry)
        connect(btn.MouseButton1Click, function() select(entry) end)
        select(tabs[1])

        local order = 0
        local function box(height, key)
            order += 1
            local f = frame(page, { Size = UDim2.new(1, 0, 0, height), LayoutOrder = order, ClipsDescendants = true }, key, 8)
            if key then stroke(f) end
            return f
        end
        local function row(o, height, reserve)
            local f = box(height or (o.Desc and 48 or 38), "Element")
            local x = 12
            if o.Icon then iconImage(f, o.Icon, 16, UDim2.fromOffset(12, o.Desc and 24 or 19)) x = 36 end
            local t = label(f, o.Title, { Position = UDim2.fromOffset(x, o.Desc and 7 or 10), Size = UDim2.new(1, -x - (reserve or 12), 0, 18) })
            local d = o.Desc and label(f, o.Desc, { Position = UDim2.fromOffset(x, 26), Size = UDim2.new(1, -x - (reserve or 12), 0, 14), TextTransparency = 0.45 }, 11)
            return f, t, d
        end
        local function element(f, t, d, api)
            function api:SetTitle(v) if t then t.Text = v end end
            function api:SetDesc(v) if d then d.Text = v end end
            function api:SetVisible(v) f.Visible = v end
            function api:Destroy() f:Destroy() end
            return api
        end
        -- elementos com valor: Get, Set, Flag e Callback
        local function valued(o, f, t, d, initial, render)
            local value = initial
            local api = element(f, t, d, {})
            function api:Get() return value end
            function api:Set(v, silent)
                value = v
                render(v)
                if not silent and o.Callback then task.spawn(o.Callback, v) end
            end
            render(value)
            table.insert(refreshers, function() render(value) end)
            if o.Flag then Window.Flags[o.Flag] = api end
            return api
        end

        function Tab:Section(o)
            local f = box(20)
            local t = label(f, o.Title, { Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, 0) }, 14)
            return element(f, t, nil, {})
        end
        function Tab:Divider() return element(box(1, "Stroke"), nil, nil, {}) end
        function Tab:Paragraph(o)
            local f = box(0, "Element")
            f.AutomaticSize = Enum.AutomaticSize.Y
            list(f, 10)
            local t = label(f, o.Title, { Size = UDim2.new(1, 0, 0, 16) })
            local d = label(f, o.Content or o.Desc, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextTruncate = Enum.TextTruncate.None, TextTransparency = 0.35, LayoutOrder = 1 }, 12)
            return element(f, t, d, {})
        end
        function Tab:Label(o)
            local f, t = row(o, 34)
            return element(f, t, nil, {})
        end
        function Tab:Image(o)
            local f = box(o.Height or 120, "Element")
            local img = new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop }, f)
            corner(img, 8)
            local api = element(f, nil, nil, {})
            function api:SetImage(id) img.Image = type(id) == "number" and ("rbxassetid://" .. id) or id end
            api:SetImage(o.Image or "")
            return api
        end
        function Tab:Button(o)
            local f, t, d = row(o, nil, 40)
            iconImage(f, "chevron-right", 16, UDim2.new(1, -28, 0.5, 0))
            local b = button(f, { Size = UDim2.fromScale(1, 1) })
            b.MouseButton1Click:Connect(function() if o.Callback then task.spawn(o.Callback) end end)
            return element(f, t, d, {})
        end
        function Tab:Toggle(o)
            local f, t, d = row(o, nil, 62)
            local track = new("Frame", { Position = UDim2.new(1, -52, 0.5, -11), Size = UDim2.fromOffset(40, 22), BorderSizePixel = 0 }, f)
            corner(track, 11)
            local knob = new("Frame", { Size = UDim2.fromOffset(16, 16), BackgroundColor3 = rgb(255,255,255), BorderSizePixel = 0 }, track)
            corner(knob, 8)
            local api = valued(o, f, t, d, o.Default == true, function(v)
                tween(track, { BackgroundColor3 = v and T.Accent or T.Stroke })
                tween(knob, { Position = UDim2.fromOffset(v and 21 or 3, 3) })
            end)
            local b = button(f, { Size = UDim2.fromScale(1, 1) })
            b.MouseButton1Click:Connect(function()
                if o.Confirm and not api:Get() then
                    local c = type(o.Confirm) == "table" and o.Confirm or {}
                    Window:Confirm({ Title = c.Title or o.Title, Desc = c.Desc, OnConfirm = function() api:Set(true) end })
                else
                    api:Set(not api:Get())
                end
            end)
            if o.Default and o.Callback then task.spawn(o.Callback, true) end
            return api
        end
        function Tab:Slider(o)
            local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
            local f, t = row({ Title = o.Title, Icon = o.Icon }, 52, 60)
            local num = label(f, "", { Position = UDim2.new(1, -62, 0, 10), Size = UDim2.fromOffset(50, 18), TextXAlignment = Enum.TextXAlignment.Right })
            local hit = button(f, { Position = UDim2.new(0, 12, 0, 30), Size = UDim2.new(1, -24, 0, 18) })
            local track = frame(hit, { Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 0, 6) }, "Stroke", 3)
            local fill = frame(track, { Size = UDim2.fromScale(0, 1) }, "Accent", 3)
            local api = valued(o, f, t, nil, math.clamp(o.Default or min, min, max), function(v)
                num.Text = tostring(v)
                fill.Size = UDim2.fromScale((v - min) / math.max(max - min, 1e-6), 1)
            end)
            local dragging = false
            local function move(i)
                local a = math.clamp((i.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                local v = math.clamp(min + math.floor((max - min) * a / step + 0.5) * step, min, max)
                if v ~= api:Get() then api:Set(v) end
            end
            connect(hit.InputBegan, function(i) if isPress(i) then dragging = true page.ScrollingEnabled = false move(i) end end)
            connect(UIS.InputChanged, function(i) if dragging and isMove(i) then move(i) end end)
            connect(UIS.InputEnded, function(i) if isPress(i) then dragging = false page.ScrollingEnabled = true end end)
            return api
        end
        local function expandable(o, value, render)
            local base = o.Desc and 48 or 38
            local f, t, d = row(o, base, 150)
            local shown = label(f, "", { Position = UDim2.new(1, -144, 0, 0), Size = UDim2.fromOffset(112, base), TextXAlignment = Enum.TextXAlignment.Right, TextTransparency = 0.25 }, 12)
            iconImage(f, "chevron-down", 14, UDim2.fromOffset(0, base / 2)).Position = UDim2.new(1, -24, 0, base / 2)
            local head = button(f, { Size = UDim2.new(1, 0, 0, base) })
            local body = frame(f, { Position = UDim2.fromOffset(8, base), Size = UDim2.new(1, -16, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
            new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, body)
            local open = false
            local function resize() f.Size = UDim2.new(1, 0, 0, open and base + body.AbsoluteSize.Y / scale.Scale + 8 or base) end
            head.MouseButton1Click:Connect(function() open = not open resize() end)
            body:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
            local api = valued(o, f, t, d, value, function(v) render(v, shown) end)
            local function close() open = false resize() end
            return api, body, close
        end
        local function item(parent, text, fn)
            local b = button(parent, { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 0 })
            paint(b, "BackgroundColor3", "Bg") corner(b, 6)
            local l = label(b, text, { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0) }, 12)
            b.MouseButton1Click:Connect(fn)
            return b, l
        end
        function Tab:Dropdown(o)
            local marks = {}
            local function selected(v, name)
                if o.Multi then return table.find(v, name) ~= nil end
                return v == name
            end
            local initial = o.Default
            if o.Multi then initial = initial or {} end
            local api, body, close = expandable(o, initial, function(v, shown)
                shown.Text = o.Multi and table.concat(v, ", ") or tostring(v or "-")
                for name, bar in pairs(marks) do bar.Visible = selected(v, name) bar.BackgroundColor3 = T.Accent end
            end)
            function api:Refresh(options)
                for _, ch in ipairs(body:GetChildren()) do if ch:IsA("TextButton") then ch:Destroy() end end
                marks = {}
                for _, name in ipairs(options) do
                    local b = item(body, name, function()
                        if o.Multi then
                            local copy = table.clone(api:Get())
                            local at = table.find(copy, name)
                            if at then table.remove(copy, at) else table.insert(copy, name) end
                            api:Set(copy)
                        else
                            api:Set(name)
                            close()
                        end
                    end)
                    marks[name] = new("Frame", { Position = UDim2.new(1, -16, 0.5, -4), Size = UDim2.fromOffset(8, 8),
                        BorderSizePixel = 0, BackgroundColor3 = T.Accent, Visible = selected(api:Get(), name) }, b)
                    corner(marks[name], 4)
                end
            end
            api:Refresh(o.Options or {})
            return api
        end
        function Tab:Colorpicker(o)
            local swatch
            local api, body, close = expandable(o, o.Default or Color3.new(1, 1, 1), function(v, shown)
                shown.Text = "#" .. v:ToHex():upper()
                if swatch then swatch.Text = shown.Text end
            end)
            local grid = frame(body, { Size = UDim2.new(1, 0, 0, 58), LayoutOrder = 1 })
            new("UIGridLayout", { CellSize = UDim2.fromOffset(26, 26), CellPadding = UDim2.fromOffset(6, 6) }, grid)
            local colors = { Color3.new(1, 1, 1) }
            for _, n in ipairs(Library.ThemeNames) do table.insert(colors, Library.Themes[n]) end
            for _, c in ipairs(colors) do
                local b = button(grid, { BackgroundColor3 = c, BackgroundTransparency = 0 })
                corner(b, 13)
                b.MouseButton1Click:Connect(function() api:Set(c) close() end)
            end
            swatch = new("TextBox", { BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 2, Text = "#" .. api:Get():ToHex():upper(), Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false }, body)
            paint(swatch, "BackgroundColor3", "Bg") paint(swatch, "TextColor3", "Text") corner(swatch, 6)
            swatch.FocusLost:Connect(function()
                local ok, c = pcall(Color3.fromHex, swatch.Text)
                if ok then api:Set(c) else swatch.Text = "#" .. api:Get():ToHex():upper() end
            end)
            return api
        end
        function Tab:Input(o)
            local f, t, d = row(o, nil, 160)
            local tb = new("TextBox", { BorderSizePixel = 0, Position = UDim2.new(1, -150, 0.5, -13), Size = UDim2.fromOffset(138, 26), Font = Enum.Font.Gotham, TextSize = 12,
                PlaceholderText = o.Placeholder or "Digite...", ClearTextOnFocus = false, Text = "", ClipsDescendants = true }, f)
            paint(tb, "BackgroundColor3", "Bg") paint(tb, "TextColor3", "Text") corner(tb, 6) stroke(tb)
            local api = valued(o, f, t, d, o.Default or "", function(v) tb.Text = v end)
            tb.FocusLost:Connect(function() api:Set(tb.Text) end)
            return api
        end
        function Tab:Keybind(o)
            local f, t, d = row(o, nil, 100)
            local b = button(f, { Position = UDim2.new(1, -90, 0.5, -13), Size = UDim2.fromOffset(78, 26), BackgroundTransparency = 0, Font = Enum.Font.GothamMedium, TextSize = 12 })
            paint(b, "BackgroundColor3", "Bg") paint(b, "TextColor3", "Text") corner(b, 6) stroke(b)
            -- Callback dispara quando a tecla é trocada; OnPress quando é pressionada
            local api = valued(o, f, t, d, o.Default or "G", function(v) b.Text = v end)
            local listening = false
            b.MouseButton1Click:Connect(function() listening, capturing = true, true b.Text = "..." end)
            connect(UIS.InputBegan, function(i, processed)
                if i.KeyCode == Enum.KeyCode.Unknown then return end
                if listening then
                    listening = false
                    api:Set(i.KeyCode.Name)
                    task.defer(function() capturing = false end)
                elseif not processed and i.KeyCode.Name == api:Get() and o.OnPress then
                    task.spawn(o.OnPress)
                end
            end)
            return api
        end
        return Tab
    end

    return Window
end

return Library
