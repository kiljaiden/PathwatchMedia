-- Pathwatch Media · ventana principal (estilo «Estudio», 4.0)
-- Cabecera con onda y ecualizador vivo (salta cada vez que suena algo de Pathwatch), barra lateral por grupos,
-- buscador de páginas y pie con la dedicatoria.
local _, PWM = ...
local UI = PWM.UI
local W, C = UI.W, UI.C

UI.paginas = {}
UI.ANCHO, UI.ALTO = 1000, 650
UI.LATERAL, UI.CAB = 210, 78
UI.ANCHO_PAG = UI.ANCHO - UI.LATERAL - 40   -- ancho útil de una página

-- grupos de la barra lateral (orden de aparición)
UI.GRUPOS = {
    { "medios", "Medios" },
    { "sonido", "Sonido y voz" },
    { "interfaz", "Interfaz" },
}
local GRUPO_DE = {
    inicio = "medios", explorador = "medios", taller = "medios", mios = "medios",
    voces = "sonido", narrador = "sonido", eventos = "sonido", mezclador = "sonido", avisos = "sonido",
    combate = "interfaz", letras = "interfaz", wa = "interfaz", ajustes = "interfaz",
}
local ORDEN = { "inicio", "explorador", "taller", "mios", "voces", "narrador", "eventos", "mezclador", "avisos", "combate", "letras", "wa", "ajustes" }

-- Registra una página: construir(marco) se llama la primera vez que se abre
function UI:Pagina(clave, titulo, icono, construir, desc)
    self.paginas[#self.paginas + 1] = { clave = clave, titulo = titulo, icono = icono, construir = construir, desc = desc }
end

local ventana

-- El ecualizador de la cabecera salta con cada sonido de Pathwatch
function UI.Pulso(k)
    if ventana and ventana:IsShown() and ventana.eq then ventana.eq:Golpe(k) end
end

local function ordenar()
    local pos = {}
    for i, k in ipairs(ORDEN) do pos[k] = i end
    table.sort(UI.paginas, function(a, b) return (pos[a.clave] or 99) < (pos[b.clave] or 99) end)
end

local function crear()
    ordenar()
    local db = PWM.db.ventana
    local f = CreateFrame("Frame", "PathwatchMediaVentana", UIParent)
    ventana = f
    W.Tam(f, UI.ANCHO, UI.ALTO)
    f:SetPoint(db.punto or "CENTER", UIParent, db.punto or "CENTER", db.x or 0, db.y or 0)
    f:SetFrameStrata("HIGH")
    f:SetToplevel(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    W.Borde(f, { 0.30, 0.31, 0.36 }, 1, UI.TEX.panel, { 1, 1, 1, 1 })
    tinsert(UISpecialFrames, "PathwatchMediaVentana")

    -- sombra exterior
    local sombra = CreateFrame("Frame", nil, f)
    sombra:SetPoint("TOPLEFT", -12, 12); sombra:SetPoint("BOTTOMRIGHT", 12, -12)
    sombra:SetFrameLevel(math.max(0, f:GetFrameLevel() - 1))
    sombra:SetBackdrop({ edgeFile = PWM.Archivo("Media/Bordes/Sombra.tga"), edgeSize = 16 })
    sombra:SetBackdropBorderColor(0, 0, 0, 0.9)

    -- ---------------------------------------------------------------- cabecera
    local cab = CreateFrame("Frame", nil, f)
    cab:SetPoint("TOPLEFT", 1, -1); cab:SetPoint("TOPRIGHT", -1, -1)
    cab:SetHeight(UI.CAB)
    local fondo = cab:CreateTexture(nil, "BACKGROUND")
    fondo:SetAllPoints(); fondo:SetTexture(UI.TEX.cabecera)
    local filo = cab:CreateTexture(nil, "ARTWORK")
    filo:SetTexture(UI.TEX.filo); filo:SetHeight(12)
    filo:SetPoint("BOTTOMLEFT", 0, -6); filo:SetPoint("BOTTOMRIGHT", 0, -6)
    cab:EnableMouse(true)
    cab:RegisterForDrag("LeftButton")
    cab:SetScript("OnDragStart", function() f:StartMoving() end)
    cab:SetScript("OnDragStop", function()
        f:StopMovingOrSizing()
        local p, _, _, x, y = f:GetPoint()
        db.punto, db.x, db.y = p, x, y
    end)

    -- logo con halo que respira
    local halo = cab:CreateTexture(nil, "BORDER")
    W.Tam(halo, 120, 120); halo:SetPoint("LEFT", -14, -2)
    halo:SetTexture(UI.TEX.brillo); halo:SetBlendMode("ADD"); halo:SetVertexColor(0.91, 0.64, 0.24, 0.5)
    local logo = cab:CreateTexture(nil, "ARTWORK")
    W.Tam(logo, 68, 68); logo:SetPoint("LEFT", 12, -2)
    logo:SetTexture(UI.TEX.logo)
    local t = 0
    cab:SetScript("OnUpdate", function(_, dt)
        t = t + dt
        halo:SetAlpha(0.35 + 0.2 * math.sin(t * 1.6))
    end)

    local titulo = W.Texto(cab, 34, C.claro, UI.TITULO)
    titulo:SetPoint("TOPLEFT", logo, "TOPRIGHT", 12, -4)
    titulo:SetText("PATHWATCH |cffe8a33dMEDIA|r")
    titulo:SetShadowOffset(1, -1)
    local sub = W.Texto(cab, 12, C.tintaSuave)
    sub:SetPoint("TOPLEFT", titulo, "BOTTOMLEFT", 2, -2)
    sub:SetText("El estudio de sonido e imagen de tu interfaz  ·  v" .. PWM.version)

    -- ecualizador vivo
    f.eq = W.Ecualizador(cab, 18, 126, 34)
    f.eq:SetPoint("BOTTOMLEFT", titulo, "BOTTOMRIGHT", 22, 4)

    f.migas = W.Texto(cab, 16, C.oro, UI.TITULO)
    f.migas:SetPoint("RIGHT", -46, 6)
    f.migas:SetJustifyH("RIGHT")
    f.desc = W.Texto(cab, 11, C.tintaSuave)
    f.desc:SetPoint("TOPRIGHT", f.migas, "BOTTOMRIGHT", 0, -2)
    f.desc:SetJustifyH("RIGHT"); f.desc:SetWidth(320)

    local cerrar = CreateFrame("Button", nil, cab, "UIPanelCloseButton")
    cerrar:SetPoint("TOPRIGHT", -4, -4)
    cerrar:SetScript("OnClick", function() f:Hide() end)

    -- ---------------------------------------------------------------- barra lateral
    local nav = CreateFrame("Frame", nil, f)
    nav:SetPoint("TOPLEFT", 1, -UI.CAB - 1)
    nav:SetPoint("BOTTOMLEFT", 1, 1)
    nav:SetWidth(UI.LATERAL)
    local lat = nav:CreateTexture(nil, "BACKGROUND"); lat:SetAllPoints(); lat:SetTexture(UI.TEX.lateral)

    -- buscador de páginas
    local buscar = W.Entrada(nav, UI.LATERAL - 20, 22)
    buscar:SetPoint("TOPLEFT", 10, -12)
    local lupa = W.Texto(buscar, 12, C.tintaSuave); lupa:SetPoint("LEFT", 6, 0); lupa:SetText("Buscar…")
    buscar:SetScript("OnEditFocusGained", function() lupa:Hide() end)
    buscar:SetScript("OnEditFocusLost", function(self) if self:GetText() == "" then lupa:Show() end end)

    f.botones = {}
    f.cabeceras = {}
    local function boton(p)
        local b = CreateFrame("Button", nil, nav)
        W.Tam(b, UI.LATERAL - 12, 28)
        b.fondo = b:CreateTexture(nil, "BACKGROUND")
        b.fondo:SetAllPoints(); b.fondo:SetTexture(UI.TEX.seleccion); b.fondo:Hide()
        b.ico = b:CreateTexture(nil, "ARTWORK")
        W.Tam(b.ico, 20, 20); b.ico:SetPoint("LEFT", 10, 0)
        b.ico:SetTexture(p.icono); b.ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        b.txt = W.Texto(b, 13, C.tinta, UI.NEGRITA)
        b.txt:SetPoint("LEFT", b.ico, "RIGHT", 9, 0)
        b.txt:SetText(p.titulo)
        b.marca = W.Texto(b, 10, C.oro, UI.NEGRITA)
        b.marca:SetPoint("RIGHT", -8, 0)
        local hl = b:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints(); hl:SetTexture(UI.TEX.blanco); hl:SetVertexColor(1, 1, 1, 0.05)
        b:SetScript("OnClick", function() PlaySound("igCharacterInfoTab"); UI:Mostrar(p.clave) end)
        if p.desc then W.Ayuda(b, p.desc) end
        b.pagina = p
        return b
    end
    for _, p in ipairs(UI.paginas) do f.botones[p.clave] = boton(p) end
    for _, g in ipairs(UI.GRUPOS) do
        local h = W.Texto(nav, 12, { 0.62, 0.5, 0.3 }, UI.TITULO)
        h:SetText(g[2]:upper())
        f.cabeceras[g[1]] = h
    end

    function f:Colocar()
        local q = (buscar:GetText() or ""):lower()
        local y = -46
        for _, g in ipairs(UI.GRUPOS) do
            local visibles = {}
            for _, p in ipairs(UI.paginas) do
                if (GRUPO_DE[p.clave] or "interfaz") == g[1]
                    and (q == "" or p.titulo:lower():find(q, 1, true) or (p.desc or ""):lower():find(q, 1, true)) then
                    visibles[#visibles + 1] = p
                end
            end
            local h = f.cabeceras[g[1]]
            if #visibles > 0 then
                h:ClearAllPoints(); h:SetPoint("TOPLEFT", 14, y - 6); h:Show()
                y = y - 26
                for _, p in ipairs(visibles) do
                    local b = f.botones[p.clave]
                    b:ClearAllPoints(); b:SetPoint("TOPLEFT", 6, y); b:Show()
                    y = y - 29
                end
                y = y - 6
            else
                h:Hide()
            end
            for _, p in ipairs(UI.paginas) do
                if (GRUPO_DE[p.clave] or "interfaz") == g[1] then
                    local vis = false
                    for _, v in ipairs(visibles) do if v == p then vis = true end end
                    if not vis then f.botones[p.clave]:Hide() end
                end
            end
        end
    end
    buscar:SetScript("OnTextChanged", function() f:Colocar() end)
    buscar:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
        for _, p in ipairs(UI.paginas) do
            if f.botones[p.clave]:IsShown() then UI:Mostrar(p.clave) return end
        end
    end)
    f:Colocar()

    local pie = W.Texto(nav, 10, { 0.55, 0.5, 0.42 })
    pie:SetPoint("BOTTOMLEFT", 12, 12); pie:SetWidth(UI.LATERAL - 24)
    pie:SetText("Creado por Don Arequipa\nLíder de la Comunidad Wargames")

    -- ---------------------------------------------------------------- zona de páginas
    local cuerpo = CreateFrame("Frame", nil, f)
    cuerpo:SetPoint("TOPLEFT", nav, "TOPRIGHT", 20, -18)
    cuerpo:SetPoint("BOTTOMRIGHT", -20, 16)
    f.cuerpo = cuerpo

    f:SetScript("OnShow", function() PlaySound("igCharacterInfoOpen"); f.eq:Golpe(1) end)
    f:SetScript("OnHide", function() PlaySound("igCharacterInfoClose") end)
    f:Hide()

    -- letra común de los addons de la comunidad
    if PWM.Letra then
        PWM.Letra:Add(f, { escala = true })
        PWM.Letra:Add("PathwatchMediaMenu")
    end
end

-- Marca pequeña a la derecha de una entrada (p. ej. un número)
function UI:Marca(clave, texto)
    if ventana and ventana.botones[clave] then ventana.botones[clave].marca:SetText(texto or "") end
end

function UI:Mostrar(clave)
    if not ventana then crear() end
    clave = clave or self.actual or "inicio"
    local elegida
    for _, p in ipairs(self.paginas) do
        if p.clave == clave then elegida = p end
    end
    elegida = elegida or self.paginas[1]
    for _, p in ipairs(self.paginas) do
        local b = ventana.botones[p.clave]
        if p == elegida then
            if not p.marco then
                p.marco = CreateFrame("Frame", nil, ventana.cuerpo)
                p.marco:SetAllPoints()
                p.construir(p.marco)
            end
            p.marco:Show()
            b.fondo:Show()
            b.txt:SetTextColor(C.oro[1], C.oro[2], C.oro[3])
        else
            if p.marco then p.marco:Hide() end
            b.fondo:Hide()
            b.txt:SetTextColor(C.tinta[1], C.tinta[2], C.tinta[3])
        end
    end
    self.actual = elegida.clave
    ventana.migas:SetText(elegida.titulo:upper())
    ventana.desc:SetText(elegida.desc or "")
    ventana:Show()
end

function UI:Alternar(clave)
    if ventana and ventana:IsShown() and (not clave or clave == self.actual) then
        ventana:Hide()
    else
        self:Mostrar(clave)
    end
end

-- Diálogo para recargar la interfaz
StaticPopupDialogs["PATHWATCHMEDIA_RECARGAR"] = {
    text = "Pathwatch Media: este cambio se aplica al recargar la interfaz. ¿Recargar ahora?",
    button1 = "Recargar", button2 = "Más tarde",
    OnAccept = function() ReloadUI() end,
    timeout = 0, whileDead = true, hideOnEscape = true,
}
function UI:PedirRecarga() StaticPopup_Show("PATHWATCHMEDIA_RECARGAR") end
