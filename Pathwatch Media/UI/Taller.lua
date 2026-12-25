-- Pathwatch Media · Taller
-- Combina una letra, una barra, un fondo, un borde y un sonido sobre una maqueta viva (marco de unidad, barras,
-- aura con tiempo y texto de aviso), guarda la combinación como kit y copia los nombres para tus addons.
local _, PWM = ...
local UI = PWM.UI
local W, C = UI.W, UI.C
local H = UI.HEX
local ANCHO = UI.ANCHO_PAG
local LSM = PWM.LSM

local T = {}
UI.Taller = T

local COLORES = {
    { "Ámbar", { 0.91, 0.64, 0.24 } }, { "Vida", { 0.2, 0.8, 0.25 } }, { "Clase", nil },
    { "Hielo", { 0.4, 0.75, 1 } }, { "Sangre", { 0.8, 0.15, 0.12 } }, { "Sombra", { 0.55, 0.35, 0.9 } },
}

local function D()
    local d = PWM.db.taller
    local p = PWM.db.prefijo or ""
    if d.letra == nil then d.letra = p .. "Fira Condensada Negrita" end
    if d.tam == nil then d.tam = 14 end
    if d.barra == nil then d.barra = p .. "Satinada" end
    if d.fondo == nil then d.fondo = p .. "Pizarra" end
    if d.borde == nil then d.borde = p .. "Línea suave" end
    if d.grosor == nil then d.grosor = 8 end
    if d.sonido == nil then d.sonido = p .. "Alerta: Campana" end
    if d.color == nil then d.color = 1 end
    return d
end

local function ruta(tipo, nombre) return nombre and LSM:Fetch(tipo, nombre, true) end

-- Desde el explorador: "barra" | "fondo" | "borde" | "letra" | "sonido"
function T.Usar(campo, nombre)
    D()[campo] = nombre
    UI:Mostrar("taller")
    if T.pagina then T.pagina:Pintar() end
end

local function Color()
    local d = D()
    local c = COLORES[d.color] or COLORES[1]
    if c[2] then return c[2] end
    local _, clase = UnitClass("player")
    local cc = RAID_CLASS_COLORS[clase]
    return { cc.r, cc.g, cc.b }
end

UI:Pagina("taller", "Taller", "Interface\\Icons\\Trade_Engineering", function(p)
    T.pagina = p
    local d = D()
    local IZQ = 300

    -- ---------------------------------------------------------------- controles
    local t = W.Tarjeta(p, "Ingredientes", "Interface\\Icons\\INV_Misc_Gear_01")
    t:SetPoint("TOPLEFT"); t:SetPoint("BOTTOMLEFT"); t:SetWidth(IZQ)
    local q = t.cuerpo
    local y = -2
    local function campo(texto, tipo, clave)
        local e = W.Texto(q, 11, C.tintaSuave); e:SetPoint("TOPLEFT", 0, y); e:SetText(texto)
        local dd = W.Desplegable(q, IZQ - 20, W.OpcionesLSM(tipo), function() return d[clave] end, function(v)
            d[clave] = v; p:Pintar()
            if tipo == "sound" then PWM:Sonar(v) end
        end, tipo)
        dd:SetPoint("TOPLEFT", 0, y - 14)
        y = y - 44
        return dd
    end
    p.dd = {
        campo("Letra", "font", "letra"),
        campo("Barra", "statusbar", "barra"),
        campo("Fondo", "background", "fondo"),
        campo("Borde", "border", "borde"),
        campo("Sonido de aviso", "sound", "sonido"),
    }
    local sT = W.Deslizador(q, "Tamaño de letra", 9, 24, 1, function() return d.tam end, function(v) d.tam = v; p:Pintar() end, "%d", IZQ - 20)
    sT:SetPoint("TOPLEFT", 0, y); y = y - 42
    local sG = W.Deslizador(q, "Grosor del borde", 1, 24, 1, function() return d.grosor end, function(v) d.grosor = v; p:Pintar() end, "%d px", IZQ - 20)
    sG:SetPoint("TOPLEFT", 0, y); y = y - 44
    local e = W.Texto(q, 11, C.tintaSuave); e:SetPoint("TOPLEFT", 0, y); e:SetText("Color de la barra")
    y = y - 16
    local ancho = math.floor((IZQ - 20 - 5 * 4) / 6)
    p.muestras = {}
    for i, c in ipairs(COLORES) do
        local b = CreateFrame("Button", nil, q)
        W.Tam(b, ancho, 18); b:SetPoint("TOPLEFT", (i - 1) * (ancho + 4), y)
        W.Borde(b, C.oroOscuro, 1, nil, { 0, 0, 0, 1 })
        b.t = b:CreateTexture(nil, "ARTWORK"); b.t:SetPoint("TOPLEFT", 2, -2); b.t:SetPoint("BOTTOMRIGHT", -2, 2); b.t:SetTexture(UI.TEX.blanco)
        local col = c[2]
        if not col then local _, cl = UnitClass("player"); local cc = RAID_CLASS_COLORS[cl]; col = { cc.r, cc.g, cc.b } end
        b.t:SetVertexColor(col[1], col[2], col[3])
        W.Ayuda(b, c[1])
        b:SetScript("OnClick", function() d.color = i; p:Pintar() end)
        p.muestras[i] = b
    end
    y = y - 30
    local azar = W.Boton(q, "Sorpréndeme", IZQ - 20, function()
        local function uno(tipo) local l = LSM:List(tipo); return l[math.random(#l)] end
        d.letra, d.barra, d.fondo, d.borde, d.sonido = uno("font"), uno("statusbar"), uno("background"), uno("border"), uno("sound")
        d.color = math.random(#COLORES)
        p:Pintar(); PWM:Sonar(d.sonido)
    end, 26)
    azar:SetPoint("BOTTOMLEFT", 0, 0)
    W.Ayuda(azar, "Una combinación al azar con todo lo que tienes instalado.")

    -- ---------------------------------------------------------------- maqueta
    local der = W.Tarjeta(p, "Así quedaría", "Interface\\Icons\\INV_Misc_Spyglass_03")
    der:SetPoint("TOPLEFT", IZQ + 14, 0); der:SetPoint("TOPRIGHT"); der:SetHeight(300)
    local v = der.cuerpo
    local mesa = v:CreateTexture(nil, "BACKGROUND"); mesa:SetAllPoints(); mesa:SetTexture(UI.TEX.blanco); mesa:SetVertexColor(0.12, 0.13, 0.15, 1)

    -- marco de unidad
    local marco = CreateFrame("Frame", nil, v)
    marco:SetPoint("TOPLEFT", 20, -20); W.Tam(marco, 250, 66)
    local vida = CreateFrame("StatusBar", nil, marco)
    vida:SetPoint("TOPLEFT", 6, -6); vida:SetPoint("TOPRIGHT", -6, -6); vida:SetHeight(36)
    vida:SetMinMaxValues(0, 100); vida:SetValue(72)
    local mana = CreateFrame("StatusBar", nil, marco)
    mana:SetPoint("TOPLEFT", vida, "BOTTOMLEFT", 0, -2); mana:SetPoint("TOPRIGHT", vida, "BOTTOMRIGHT", 0, -2); mana:SetHeight(12)
    mana:SetMinMaxValues(0, 100); mana:SetValue(45)
    local nombre = vida:CreateFontString(nil, "OVERLAY"); nombre:SetPoint("LEFT", 6, 0)
    local pct = vida:CreateFontString(nil, "OVERLAY"); pct:SetPoint("RIGHT", -6, 0)

    -- barra de lanzamiento
    local cast = CreateFrame("StatusBar", nil, v)
    cast:SetPoint("TOPLEFT", marco, "BOTTOMLEFT", 0, -16); W.Tam(cast, 250, 22)
    cast:SetMinMaxValues(0, 1)
    local castBg = CreateFrame("Frame", nil, cast); castBg:SetPoint("TOPLEFT", -4, 4); castBg:SetPoint("BOTTOMRIGHT", 4, -4)
    castBg:SetFrameLevel(cast:GetFrameLevel() - 1)
    local castTxt = cast:CreateFontString(nil, "OVERLAY"); castTxt:SetPoint("LEFT", 6, 0)
    local castT = cast:CreateFontString(nil, "OVERLAY"); castT:SetPoint("RIGHT", -6, 0)
    local tc = 0
    cast:SetScript("OnUpdate", function(self, dt)
        tc = (tc + dt) % 2.5
        self:SetValue(tc / 2.5)
        castT:SetText(("%.1f"):format(2.5 - tc))
    end)

    -- aura con tiempo
    local aura = CreateFrame("Frame", nil, v)
    aura:SetPoint("TOPLEFT", marco, "TOPRIGHT", 22, 0); W.Tam(aura, 48, 48)
    local auraI = aura:CreateTexture(nil, "ARTWORK"); auraI:SetPoint("TOPLEFT", 3, -3); auraI:SetPoint("BOTTOMRIGHT", -3, 3)
    auraI:SetTexture("Interface\\Icons\\Spell_Nature_Bloodlust"); auraI:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local auraT = aura:CreateFontString(nil, "OVERLAY"); auraT:SetPoint("CENTER", 0, 0)
    local auraN = aura:CreateFontString(nil, "OVERLAY"); auraN:SetPoint("TOP", aura, "BOTTOM", 0, -4)
    local ta = 40
    aura:SetScript("OnUpdate", function(_, dt) ta = ta - dt; if ta < 0 then ta = 40 end; auraT:SetText(math.ceil(ta)) end)

    -- aviso grande
    local aviso = v:CreateFontString(nil, "OVERLAY"); aviso:SetPoint("BOTTOM", 0, 18)

    p.Pintar = function()
        local col = Color()
        local rb, rf, rbo, rl = ruta("statusbar", d.barra), ruta("background", d.fondo), ruta("border", d.borde), ruta("font", d.letra)
        local fondo = { bgFile = rf or UI.TEX.blanco, edgeFile = rbo, edgeSize = d.grosor,
            insets = { left = math.floor(d.grosor / 3), right = math.floor(d.grosor / 3), top = math.floor(d.grosor / 3), bottom = math.floor(d.grosor / 3) } }
        for _, f in ipairs({ marco, castBg, aura }) do
            f:SetBackdrop(fondo); f:SetBackdropColor(1, 1, 1, 1); f:SetBackdropBorderColor(0.9, 0.9, 0.92, 1)
        end
        vida:SetStatusBarTexture(rb or UI.TEX.blanco); vida:SetStatusBarColor(col[1], col[2], col[3])
        mana:SetStatusBarTexture(rb or UI.TEX.blanco); mana:SetStatusBarColor(0.2, 0.45, 1)
        cast:SetStatusBarTexture(rb or UI.TEX.blanco); cast:SetStatusBarColor(1, 0.72, 0.2)
        local function letra(fs, k, flags)
            if not (rl and fs:SetFont(rl, math.floor(d.tam * k + 0.5), flags or "OUTLINE")) then fs:SetFont(STANDARD_TEXT_FONT, math.floor(d.tam * k + 0.5), "OUTLINE") end
        end
        letra(nombre, 1); nombre:SetText(UnitName("player") or "Don Arequipa")
        letra(pct, 0.9); pct:SetText("72 %")
        letra(castTxt, 0.85); castTxt:SetText("Bola de Fuego")
        letra(castT, 0.85)
        letra(auraT, 1.2)
        letra(auraN, 0.75); auraN:SetText("Ansia")
        letra(aviso, 1.9, "THICKOUTLINE"); aviso:SetText("|cffff5040¡SAL DEL FUEGO!|r")
        for i, b in ipairs(p.muestras) do b:SetBackdropBorderColor(i == d.color and 1 or 0.22, i == d.color and 0.8 or 0.23, i == d.color and 0.4 or 0.27) end
        for _, dd in ipairs(p.dd) do dd:Refrescar() end
        p:Nombres()
    end

    -- ---------------------------------------------------------------- kits y nombres
    local k = W.Tarjeta(p, "Mis kits", "Interface\\Icons\\INV_Misc_Bag_08")
    k:SetPoint("TOPLEFT", der, "BOTTOMLEFT", 0, -10); k:SetPoint("BOTTOMRIGHT")
    local kq = k.cuerpo
    local kancho = ANCHO - IZQ - 34
    local lk = W.Lista(kq, 22, function(fila)
        fila.txt = W.Texto(fila, 12, C.tinta, UI.NEGRITA); fila.txt:SetPoint("LEFT", 6, 0)
        fila.sub = W.Texto(fila, 10, C.tintaSuave); fila.sub:SetPoint("LEFT", 150, 0); fila.sub:SetPoint("RIGHT", -24, 0)
        fila.x = W.Icono(fila, "Interface\\Buttons\\UI-StopButton", 14, function(self)
            local kit = self:GetParent().dato
            for i, x in ipairs(PWM.db.kits) do if x == kit then table.remove(PWM.db.kits, i) end end
            p:Kits()
        end, "Borrar el kit")
        fila.x:SetPoint("RIGHT", -4, 0)
        fila:SetScript("OnClick", function(self)
            for kk, vv in pairs(self.dato) do if kk ~= "nombre" then d[kk] = vv end end
            p:Pintar(); PWM:Sonar(d.sonido)
        end)
    end, function(fila, kit)
        fila.txt:SetText(kit.nombre)
        fila.sub:SetText((kit.letra or "?") .. " · " .. (kit.barra or "?"))
    end)
    lk:SetPoint("TOPLEFT"); lk:SetPoint("BOTTOMLEFT", 0, 56); lk:SetWidth(math.floor(kancho * 0.5))
    local en = W.Entrada(kq, math.floor(kancho * 0.5) - 80, 22); en:SetPoint("BOTTOMLEFT", 0, 28)
    local bg = W.Boton(kq, "Guardar", 74, function()
        local n = strtrim(en:GetText() or "")
        if n == "" then return end
        local kit = { nombre = n, letra = d.letra, tam = d.tam, barra = d.barra, fondo = d.fondo, borde = d.borde, grosor = d.grosor, sonido = d.sonido, color = d.color }
        for i, x in ipairs(PWM.db.kits) do if x.nombre == n then table.remove(PWM.db.kits, i) end end
        table.insert(PWM.db.kits, 1, kit)
        en:SetText(""); en:ClearFocus(); p:Kits()
    end, 22)
    bg:SetPoint("LEFT", en, "RIGHT", 6, 0)
    local nk = W.Texto(kq, 10, C.tintaSuave); nk:SetPoint("BOTTOMLEFT", 0, 6); nk:SetText("Pulsa un kit para cargarlo.")

    local x0 = math.floor(kancho * 0.5) + 12
    local en2 = W.Texto(kq, 11, C.tintaSuave); en2:SetPoint("TOPLEFT", x0, 0)
    en2:SetText("Nombres para pegar en tus addons (Ctrl+C):")
    local copias = {}
    for i = 1, 5 do
        local c = W.Copiable(kq, kancho - x0)
        c:SetPoint("TOPLEFT", x0, -16 - (i - 1) * 24)
        copias[i] = c
    end
    function p:Nombres()
        local l = { "Letra: " .. (d.letra or "") .. " (" .. d.tam .. ")", "Barra: " .. (d.barra or ""), "Fondo: " .. (d.fondo or ""),
                    "Borde: " .. (d.borde or "") .. " (" .. d.grosor .. " px)", "Sonido: " .. (d.sonido or "") }
        for i, c in ipairs(copias) do c:Fijar(l[i]) end
    end
    function p:Kits()
        lk:Fijar(PWM.db.kits)
        if #PWM.db.kits == 0 then nk:SetText("Aún no tienes kits: ponle nombre a esta combinación y guárdala.") else nk:SetText("Pulsa un kit para cargarlo.") end
    end

    p:Kits()
    p:Pintar()
end, "Prueba juntas una letra, una barra, un fondo, un borde y un sonido; guárdalas como kit.")
