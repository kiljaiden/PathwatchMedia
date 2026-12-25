-- Pathwatch Media · estilo «Estudio» (4.0): grafito, ámbar y ondas de sonido
local _, PWM = ...
local UI = PWM:Modulo("UI")
local W = {}
UI.W = W

local A = PWM.Archivo
UI.LETRA = A("Media/Fuentes/FiraSansCondensed-Medium.ttf")
UI.NEGRITA = A("Media/Fuentes/FiraSansCondensed-Bold.ttf")
UI.TITULO = A("Media/Fuentes/BebasNeue-Regular.ttf")
UI.NUMEROS = A("Media/Fuentes/Rajdhani-Bold.ttf")
UI.TEX = {
    panel = A("Media/Interfaz/Panel.tga"),
    cabecera = A("Media/Interfaz/Cabecera.tga"),
    lateral = A("Media/Interfaz/Lateral.tga"),
    filo = A("Media/Interfaz/Filo.tga"),
    seleccion = A("Media/Interfaz/Seleccion.tga"),
    tarjeta = A("Media/Interfaz/Tarjeta.tga"),
    onda = A("Media/Interfaz/Onda.tga"),
    brillo = A("Media/Interfaz/Brillo.tga"),
    logo = A("Media/Interfaz/Logo.tga"),
    solido = A("Media/Bordes/Solido.tga"),
    blanco = A("Media/Fondos/Solido.tga"),
}
-- los nombres vienen de la 3.x (pergamino); los valores son los del estudio
UI.C = {
    tinta = { 0.88, 0.89, 0.92 },       -- texto normal
    tintaSuave = { 0.58, 0.61, 0.68 },  -- texto de ayuda
    rojo = { 0.95, 0.68, 0.28 },        -- títulos de sección (ámbar)
    oro = { 1, 0.78, 0.40 },            -- acento
    oroOscuro = { 0.22, 0.23, 0.27 },   -- bordes
    claro = { 0.96, 0.96, 0.98 },
    bien = { 0.45, 0.86, 0.50 },
    mal = { 1, 0.42, 0.36 },
    cian = { 0.36, 0.85, 0.80 },
    fondo = { 0.035, 0.038, 0.045 },
}
UI.HEX = { acento = "|cffe8a33d", cian = "|cff5cd9cc", suave = "|cff8f96a3", mal = "|cffff6b5c", bien = "|cff72db80" }
local C = UI.C

local function tam(f, w, h)
    if w then f:SetWidth(w) end
    if h then f:SetHeight(h) end
end
W.Tam = tam

-- Marco con borde fino dorado y fondo opcional
function W.Borde(f, color, grosor, fondo, fondoColor)
    f:SetBackdrop({
        bgFile = fondo or UI.TEX.blanco, tile = false,
        edgeFile = UI.TEX.solido, edgeSize = grosor or 1,
        insets = { left = grosor or 1, right = grosor or 1, top = grosor or 1, bottom = grosor or 1 },
    })
    local c = color or C.oroOscuro
    f:SetBackdropBorderColor(c[1], c[2], c[3], c[4] or 1)
    local b = fondoColor or { 0, 0, 0, 0 }
    f:SetBackdropColor(b[1], b[2], b[3], b[4] or 1)
end

function W.Texto(padre, tamLetra, color, letra, capa)
    local fs = padre:CreateFontString(nil, capa or "OVERLAY")
    fs:SetFont(letra or UI.LETRA, tamLetra or 13)
    local c = color or C.tinta
    fs:SetTextColor(c[1], c[2], c[3])
    fs:SetJustifyH("LEFT")
    return fs
end

-- Título de sección con filete de oro debajo
function W.Seccion(padre, texto, x, y, ancho)
    local t = W.Texto(padre, 15, C.rojo, UI.NEGRITA)
    t:SetPoint("TOPLEFT", x, y)
    t:SetText(texto)
    t:SetFont(UI.TITULO, 18)
    local l = padre:CreateTexture(nil, "ARTWORK")
    l:SetTexture(UI.TEX.blanco)
    l:SetHeight(1)
    l:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -3)
    l:SetWidth(ancho or 300)
    l:SetGradientAlpha("HORIZONTAL", 0.91, 0.64, 0.24, 0.9, 0.91, 0.64, 0.24, 0)
    return t
end

-- Párrafo con ajuste de línea
function W.Parrafo(padre, texto, ancho, tamLetra, color)
    local t = W.Texto(padre, tamLetra or 12, color or C.tintaSuave)
    t:SetWidth(ancho)
    t:SetJustifyV("TOP")
    t:SetText(texto)
    return t
end

-- ------------------------------------------------------------ botón de cuero
function W.Boton(padre, texto, ancho, alClic, alto)
    local b = CreateFrame("Button", nil, padre)
    tam(b, ancho or 120, alto or 24)
    W.Borde(b, { 0.30, 0.31, 0.36 }, 1, UI.TEX.tarjeta, { 1, 1, 1, 1 })
    b.txt = W.Texto(b, 13, C.claro, UI.NEGRITA)
    b.txt:SetPoint("CENTER", 0, 0)
    b.txt:SetJustifyH("CENTER")
    b.txt:SetText(texto)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture(UI.TEX.brillo)
    hl:SetPoint("TOPLEFT", 1, -1); hl:SetPoint("BOTTOMRIGHT", -1, 1)
    hl:SetBlendMode("ADD")
    hl:SetVertexColor(0.91, 0.64, 0.24, 0.35)
    b:SetScript("OnMouseDown", function(self) if self:IsEnabled() == 1 or self:IsEnabled() == true then self.txt:SetPoint("CENTER", 1, -1) end end)
    b:SetScript("OnMouseUp", function(self) self.txt:SetPoint("CENTER", 0, 0) end)
    b:SetScript("OnClick", function(self, ...) PlaySound("igMainMenuOptionCheckBoxOn"); if alClic then alClic(self, ...) end end)
    function b:SetText(t) self.txt:SetText(t) end
    function b:Activar(si)
        if si then self:Enable(); self.txt:SetTextColor(C.claro[1], C.claro[2], C.claro[3]); self:SetAlpha(1)
        else self:Disable(); self.txt:SetTextColor(0.5, 0.52, 0.56); self:SetAlpha(0.7) end
    end
    return b
end

-- Botón pequeño cuadrado con icono
function W.Icono(padre, textura, lado, alClic, ayuda)
    local b = CreateFrame("Button", nil, padre)
    tam(b, lado or 18, lado or 18)
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetAllPoints()
    b.tex:SetTexture(textura)
    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    b:SetScript("OnClick", alClic)
    if ayuda then W.Ayuda(b, ayuda) end
    return b
end

function W.Ayuda(f, texto)
    f:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(texto, 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    f:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

-- ------------------------------------------------------------ casilla
function W.Casilla(padre, texto, obtener, fijar, ayuda)
    local c = CreateFrame("CheckButton", nil, padre)
    tam(c, 18, 18)
    W.Borde(c, { 0.34, 0.35, 0.40 }, 1, nil, { 0.02, 0.022, 0.028, 0.95 })
    local marca = c:CreateTexture(nil, "OVERLAY")
    marca:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    marca:SetPoint("TOPLEFT", -4, 4); marca:SetPoint("BOTTOMRIGHT", 4, -4)
    marca:SetVertexColor(0.95, 0.68, 0.28)
    c:SetCheckedTexture(marca)
    c.txt = W.Texto(c, 13, C.tinta)
    c.txt:SetPoint("LEFT", c, "RIGHT", 6, 0)
    c.txt:SetText(texto)
    c:SetHitRectInsets(0, -(c.txt:GetStringWidth() + 8), 0, 0)
    c:SetScript("OnClick", function(self)
        PlaySound(self:GetChecked() and "igMainMenuOptionCheckBoxOn" or "igMainMenuOptionCheckBoxOff")
        fijar(self:GetChecked() and true or false)
    end)
    c:SetScript("OnShow", function(self) self:SetChecked(obtener()) end)
    c:SetChecked(obtener())
    if ayuda then W.Ayuda(c, ayuda) end
    function c:Refrescar() self:SetChecked(obtener()) end
    return c
end

-- ------------------------------------------------------------ deslizador
function W.Deslizador(padre, texto, minimo, maximo, paso, obtener, fijar, formato, ancho)
    local f = CreateFrame("Frame", nil, padre)
    tam(f, ancho or 220, 36)
    f.txt = W.Texto(f, 12, C.tinta)
    f.txt:SetPoint("TOPLEFT")
    f.val = W.Texto(f, 12, C.rojo, UI.NEGRITA)
    f.val:SetPoint("TOPRIGHT")
    local s = CreateFrame("Slider", nil, f)
    s:SetOrientation("HORIZONTAL")
    s:SetPoint("BOTTOMLEFT", 0, 2); s:SetPoint("BOTTOMRIGHT", 0, 2)
    s:SetHeight(10)
    W.Borde(s, { 0.30, 0.31, 0.36 }, 1, nil, { 0.02, 0.022, 0.028, 0.95 })
    local pulgar = s:CreateTexture(nil, "OVERLAY")
    pulgar:SetTexture(UI.TEX.blanco)
    pulgar:SetVertexColor(0.95, 0.68, 0.28)
    tam(pulgar, 8, 16)
    s:SetThumbTexture(pulgar)
    s:SetMinMaxValues(minimo, maximo)
    s:SetValueStep(paso)
    formato = formato or "%d"
    local function pintar(v)
        f.txt:SetText(texto)
        f.val:SetText(type(formato) == "function" and formato(v) or formato:format(v))
    end
    s:SetScript("OnValueChanged", function(self, v)
        v = math.floor(v / paso + 0.5) * paso
        pintar(v)
        if not f.cargando then fijar(v) end
    end)
    s:EnableMouseWheel(true)
    s:SetScript("OnMouseWheel", function(self, d) self:SetValue(self:GetValue() + d * paso) end)
    function f:Refrescar()
        self.cargando = true
        s:SetValue(obtener())
        pintar(obtener())
        self.cargando = nil
    end
    f:SetScript("OnShow", f.Refrescar)
    f:Refrescar()
    f.slider = s
    return f
end

-- ------------------------------------------------------------ campo de texto
function W.Entrada(padre, ancho, alto)
    local e = CreateFrame("EditBox", nil, padre)
    tam(e, ancho or 160, alto or 22)
    e:SetAutoFocus(false)
    e:SetFont(UI.LETRA, 13)
    e:SetTextColor(C.tinta[1], C.tinta[2], C.tinta[3])
    e:SetTextInsets(6, 6, 0, 0)
    W.Borde(e, { 0.30, 0.31, 0.36 }, 1, nil, { 0.02, 0.022, 0.028, 0.95 })
    e:SetScript("OnEscapePressed", e.ClearFocus)
    e:SetScript("OnEnterPressed", e.ClearFocus)
    e:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    return e
end

-- Campo de solo lectura para copiar (Ctrl+C)
function W.Copiable(padre, ancho)
    local e = W.Entrada(padre, ancho, 20)
    e:SetFont(UI.LETRA, 12)
    e:SetScript("OnTextChanged", function(self, usuario)
        if usuario and self.fijo then self:SetText(self.fijo); self:HighlightText() end
    end)
    function e:Fijar(t) self.fijo = t or ""; self:SetText(self.fijo); self:SetCursorPosition(0) end
    return e
end

-- ------------------------------------------------------------ lista virtual con barra
-- crear(fila) monta una fila vacía; pintar(fila, dato, indice) la rellena
function W.Lista(padre, altoFila, crear, pintar)
    local l = CreateFrame("Frame", nil, padre)
    l.altoFila = altoFila
    l.filas = {}
    l.datos = {}
    l.desde = 0
    W.Borde(l, C.oroOscuro, 1, nil, { 0, 0, 0, 0.35 })

    local barra = CreateFrame("Slider", nil, l)
    barra:SetOrientation("VERTICAL")
    barra:SetWidth(10)
    barra:SetPoint("TOPRIGHT", -2, -2); barra:SetPoint("BOTTOMRIGHT", -2, 2)
    W.Borde(barra, C.oroOscuro, 1, nil, { 0, 0, 0, 0.5 })
    local pulgar = barra:CreateTexture(nil, "OVERLAY")
    pulgar:SetTexture(UI.TEX.blanco)
    pulgar:SetVertexColor(0.55, 0.42, 0.22)
    tam(pulgar, 10, 30)
    barra:SetThumbTexture(pulgar)
    barra:SetValueStep(1)
    barra:SetMinMaxValues(0, 0)
    l.barra = barra

    local function visibles() return math.max(1, math.floor((l:GetHeight() - 4) / altoFila)) end

    function l:Pintar()
        local n = visibles()
        for i = 1, n do
            local fila = self.filas[i]
            if not fila then
                fila = CreateFrame("Button", nil, self)
                fila:SetHeight(altoFila)
                fila:SetPoint("TOPLEFT", 3, -2 - (i - 1) * altoFila)
                fila:SetPoint("RIGHT", barra, "LEFT", -2, 0)
                local hl = fila:CreateTexture(nil, "HIGHLIGHT")
                hl:SetTexture(UI.TEX.blanco); hl:SetAllPoints(); hl:SetVertexColor(1, 1, 1, 0.06)
                fila.sel = fila:CreateTexture(nil, "BACKGROUND")
                fila.sel:SetTexture(UI.TEX.blanco); fila.sel:SetAllPoints(); fila.sel:SetTexture(UI.TEX.seleccion)
                fila.sel:Hide()
                crear(fila)
                self.filas[i] = fila
            end
            local idx = self.desde + i
            local dato = self.datos[idx]
            if dato ~= nil then
                fila.dato, fila.indice = dato, idx
                pintar(fila, dato, idx)
                if self.elegido ~= nil and self.elegido == dato then fila.sel:Show() else fila.sel:Hide() end
                fila:Show()
            else
                fila.dato = nil
                fila:Hide()
            end
        end
        for i = n + 1, #self.filas do self.filas[i]:Hide() end
        local maximo = math.max(0, #self.datos - n)
        self.ajustando = true
        barra:SetMinMaxValues(0, maximo)
        barra:SetValue(self.desde)
        self.ajustando = nil
        if maximo == 0 then barra:Hide() else barra:Show() end
    end

    function l:Fijar(datos, mantener)
        self.datos = datos or {}
        if not mantener then self.desde = 0 end
        self.desde = math.max(0, math.min(self.desde, #self.datos - visibles()))
        self:Pintar()
    end

    barra:SetScript("OnValueChanged", function(_, v)
        if l.ajustando then return end
        l.desde = math.floor(v + 0.5)
        l:Pintar()
    end)
    l:EnableMouseWheel(true)
    l:SetScript("OnMouseWheel", function(self, d)
        local maximo = math.max(0, #self.datos - visibles())
        self.desde = math.max(0, math.min(maximo, self.desde - d * 3))
        self:Pintar()
    end)
    l:SetScript("OnSizeChanged", function(self) self:Pintar() end)
    l:SetScript("OnShow", function(self) self:Pintar() end)
    return l
end

-- ------------------------------------------------------------ desplegable
-- opciones(): lista de { valor, texto } ; tipoLSM opcional para previsualizar letras/barras/sonidos
local menu
local function crearMenu()
    menu = CreateFrame("Frame", "PathwatchMediaMenu", UIParent)
    menu:SetFrameStrata("FULLSCREEN_DIALOG")
    menu:SetClampedToScreen(true)
    tam(menu, 260, 300)
    W.Borde(menu, { 0.55, 0.42, 0.22 }, 1, UI.TEX.panel, { 1, 1, 1, 1 })
    menu:EnableMouse(true)
    menu.buscar = W.Entrada(menu, 240, 20)
    menu.buscar:SetPoint("TOPLEFT", 8, -8); menu.buscar:SetPoint("TOPRIGHT", -8, -8)
    menu.buscar:SetScript("OnTextChanged", function() menu:Filtrar() end)
    menu.lista = W.Lista(menu, 22, function(fila)
        fila.txt = W.Texto(fila, 13, C.tinta)
        fila.txt:SetPoint("LEFT", 6, 0); fila.txt:SetPoint("RIGHT", -26, 0)
        fila.barra = fila:CreateTexture(nil, "BORDER")
        fila.barra:SetPoint("TOPLEFT", 1, -2); fila.barra:SetPoint("BOTTOMRIGHT", -1, 2)
        fila.oir = W.Icono(fila, "Interface\\Common\\VoiceChat-Speaker", 16, function(self)
            local v = self:GetParent().dato[1] or ""
            if v:find("^voz:") then PWM.Voz:Decir(v:sub(5)) else PWM:Sonar(v) end
        end)
        fila.oir:SetPoint("RIGHT", -4, 0)
        fila:SetScript("OnClick", function(self)
            local m, dueno = menu, menu.dueno
            m.fijar(self.dato[1])
            m:Hide()
            if dueno and dueno.Refrescar then dueno:Refrescar() end
        end)
    end, function(fila, dato)
        fila.txt:SetText(dato[2])
        fila.txt:SetFont(UI.LETRA, 13)
        fila.barra:Hide(); fila.oir:Hide()
        local tipo = menu.tipo
        if tipo == "font" then
            local r = PWM.LSM:Fetch("font", dato[1], true)
            if r and not fila.txt:SetFont(r, 14) then fila.txt:SetFont(UI.LETRA, 13) end
        elseif tipo == "statusbar" or tipo == "background" then
            local r = PWM.LSM:Fetch(tipo, dato[1], true)
            if r then fila.barra:SetTexture(r); fila.barra:SetVertexColor(0.85, 0.6, 0.3, 0.75); fila.barra:Show() end
        elseif tipo == "sound" then
            fila.oir:Show()
        end
    end)
    menu.lista:SetPoint("TOPLEFT", 6, -34); menu.lista:SetPoint("BOTTOMRIGHT", -6, 6)
    menu:SetScript("OnHide", function(self) self.dueno = nil end)
    function menu:Filtrar()
        local q = (self.buscar:GetText() or ""):lower()
        local l = {}
        for _, o in ipairs(self.todas) do
            if q == "" or o[2]:lower():find(q, 1, true) then l[#l + 1] = o end
        end
        self.lista.elegido = nil
        for _, o in ipairs(l) do if o[1] == self.actual then self.lista.elegido = o end end
        self.lista:Fijar(l)
    end
    tinsert(UISpecialFrames, "PathwatchMediaMenu")
end

function W.Desplegable(padre, ancho, opciones, obtener, fijar, tipoLSM)
    local d = W.Boton(padre, "", ancho or 200, nil, 22)
    W.Borde(d, { 0.30, 0.31, 0.36 }, 1, nil, { 0.02, 0.022, 0.028, 0.95 })
    d.txt:ClearAllPoints()
    d.txt:SetPoint("LEFT", 8, 0); d.txt:SetPoint("RIGHT", -22, 0)
    d.txt:SetJustifyH("LEFT")
    d.txt:SetTextColor(C.tinta[1], C.tinta[2], C.tinta[3])
    local flecha = d:CreateTexture(nil, "OVERLAY")
    flecha:SetTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up")
    tam(flecha, 20, 20)
    flecha:SetPoint("RIGHT", -1, 0)
    d:SetScript("OnMouseDown", nil); d:SetScript("OnMouseUp", nil)
    function d:Refrescar()
        local v = obtener()
        local texto = v
        for _, o in ipairs(opciones()) do if o[1] == v then texto = o[2] end end
        self.txt:SetText(texto or "|cff7d828c(ninguno)|r")
        self.txt:SetTextColor(C.tinta[1], C.tinta[2], C.tinta[3])
    end
    d:SetScript("OnClick", function(self)
        if not menu then crearMenu() end
        if menu:IsShown() and menu.dueno == self then menu:Hide() return end
        menu.dueno = self
        menu.tipo = tipoLSM
        menu.fijar = fijar
        menu.actual = obtener()
        menu.todas = opciones()
        local alto = math.min(360, 46 + #menu.todas * 22)
        menu:SetHeight(alto)
        menu:SetWidth(math.max(220, self:GetWidth()))
        menu:ClearAllPoints()
        menu:SetPoint("TOPLEFT", self, "BOTTOMLEFT", 0, -2)
        menu.buscar:SetText("")
        if #menu.todas > 12 then menu.buscar:Show() menu.lista:SetPoint("TOPLEFT", 6, -34)
        else menu.buscar:Hide() menu.lista:SetPoint("TOPLEFT", 6, -6); menu:SetHeight(alto - 28) end
        menu:Show()
        menu:Filtrar()
        local elegido = menu.lista.elegido
        if elegido then
            for i, o in ipairs(menu.lista.datos) do
                if o == elegido then menu.lista.desde = math.max(0, i - 4); menu.lista:Pintar() break end
            end
        end
    end)
    d:SetScript("OnShow", d.Refrescar)
    d:Refrescar()
    return d
end

-- Opciones con todos los medios de un tipo de LibSharedMedia
function W.OpcionesLSM(tipo, conNinguno)
    return function()
        local l = {}
        if conNinguno then l[1] = { nil, "|cff7d828c(sin cambiar)|r" } end
        for _, n in ipairs(PWM.LSM:List(tipo)) do l[#l + 1] = { n, n } end
        return l
    end
end

function W.OpcionesFijas(lista)
    return function() return lista end
end


-- ------------------------------------------------------------ piezas nuevas (4.0)
-- Tarjeta con cabecera: f.cuerpo es la zona útil
function W.Tarjeta(padre, titulo, icono)
    local f = CreateFrame("Frame", nil, padre)
    W.Borde(f, C.oroOscuro, 1, UI.TEX.panel, { 1, 1, 1, 0.92 })
    local cab = f:CreateTexture(nil, "BORDER")
    cab:SetTexture(UI.TEX.tarjeta)
    cab:SetPoint("TOPLEFT", 1, -1); cab:SetPoint("TOPRIGHT", -1, -1); cab:SetHeight(26)
    local x = 10
    if icono then
        f.ico = f:CreateTexture(nil, "ARTWORK")
        tam(f.ico, 18, 18); f.ico:SetPoint("TOPLEFT", 8, -5)
        f.ico:SetTexture(icono); f.ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        x = 32
    end
    f.titulo = W.Texto(f, 15, C.claro, UI.TITULO)
    f.titulo:SetPoint("TOPLEFT", x, -6)
    f.titulo:SetText(titulo or "")
    f.der = W.Texto(f, 11, C.tintaSuave)
    f.der:SetPoint("TOPRIGHT", -10, -8); f.der:SetJustifyH("RIGHT")
    f.cuerpo = CreateFrame("Frame", nil, f)
    f.cuerpo:SetPoint("TOPLEFT", 10, -34); f.cuerpo:SetPoint("BOTTOMRIGHT", -10, 8)
    return f
end

-- Interruptor grande (pastilla) con texto
function W.Interruptor(padre, texto, obtener, fijar, ayuda)
    local b = CreateFrame("Button", nil, padre)
    tam(b, 34, 16)
    b.fondo = b:CreateTexture(nil, "BACKGROUND"); b.fondo:SetAllPoints(); b.fondo:SetTexture(UI.TEX.blanco)
    b.bola = b:CreateTexture(nil, "ARTWORK"); tam(b.bola, 12, 12); b.bola:SetTexture(UI.TEX.blanco)
    b.txt = W.Texto(b, 13, C.tinta); b.txt:SetPoint("LEFT", b, "RIGHT", 8, 0); b.txt:SetText(texto)
    b:SetHitRectInsets(0, -(b.txt:GetStringWidth() + 10), 0, 0)
    function b:Refrescar()
        local v = obtener()
        if v then
            self.fondo:SetVertexColor(0.91, 0.64, 0.24, 1); self.bola:SetVertexColor(1, 1, 1)
            self.bola:ClearAllPoints(); self.bola:SetPoint("RIGHT", -2, 0)
        else
            self.fondo:SetVertexColor(0.18, 0.19, 0.22, 1); self.bola:SetVertexColor(0.6, 0.62, 0.66)
            self.bola:ClearAllPoints(); self.bola:SetPoint("LEFT", 2, 0)
        end
    end
    b:SetScript("OnClick", function(self)
        local v = not obtener()
        PlaySound(v and "igMainMenuOptionCheckBoxOn" or "igMainMenuOptionCheckBoxOff")
        fijar(v); self:Refrescar()
    end)
    b:SetScript("OnShow", b.Refrescar)
    if ayuda then W.Ayuda(b, ayuda) end
    b:Refrescar()
    return b
end

-- Ecualizador animado (n barras). eq:Golpe() lo hace saltar; se calma solo.
function W.Ecualizador(padre, n, ancho, alto)
    local f = CreateFrame("Frame", nil, padre)
    tam(f, ancho, alto)
    f.barras, f.energia, f.t = {}, 0.15, 0
    local w = ancho / n
    for i = 1, n do
        local t = f:CreateTexture(nil, "ARTWORK")
        t:SetTexture(UI.TEX.blanco)
        t:SetWidth(math.max(1, w - 2))
        t:SetPoint("BOTTOMLEFT", (i - 1) * w, 0)
        t:SetGradientAlpha("VERTICAL", 0.91, 0.64, 0.24, 0.95, 1, 0.85, 0.55, 0.95)
        f.barras[i] = t
    end
    function f:Golpe(k) self.energia = math.min(1, self.energia + (k or 0.9)) end
    f:SetScript("OnUpdate", function(self, dt)
        self.t = self.t + dt
        self.energia = math.max(0.12, self.energia - dt * 0.55)
        for i, t in ipairs(self.barras) do
            local h = 0.5 + 0.5 * math.sin(self.t * (3 + i * 0.7) + i * 1.9) * math.sin(self.t * 1.3 + i)
            t:SetHeight(math.max(2, alto * self.energia * (0.25 + 0.75 * math.abs(h))))
        end
    end)
    return f
end
