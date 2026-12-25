-- Pathwatch Media · páginas «Sonidos del juego» y «Mezclador»
local _, PWM = ...
local UI = PWM.UI
local W, C = UI.W, UI.C
local H = UI.HEX
local ANCHO = UI.ANCHO_PAG

-- opciones de sonido: frases del paquete de voces + todos los sonidos de LibSharedMedia
local function OpcionesSonido()
    local l = {}
    local voces = PWM.Registro.voces[PWM.db.voz] or {}
    local claves = {}
    for clave, e in pairs(voces) do claves[#claves + 1] = { clave, e } end
    table.sort(claves, function(a, b) return a[2].texto < b[2].texto end)
    for _, c in ipairs(claves) do l[#l + 1] = { "voz:" .. c[1], "Voz: " .. c[2].texto } end
    for _, n in ipairs(PWM.LSM:List("sound")) do l[#l + 1] = { n, n } end
    return l
end
UI.OpcionesSonido = OpcionesSonido

-- ============================================================ sonidos del juego
UI:Pagina("eventos", "Sonidos del juego", "Interface\\Icons\\INV_Misc_Bell_01", function(p)
    local E = PWM.Eventos
    local t = W.Tarjeta(p, "Sonidos del juego", "Interface\\Icons\\INV_Misc_Bell_01")
    t:SetAllPoints()
    t.der:SetText("Elige un sonido o una frase para cada cosa que pasa")
    local q = t.cuerpo
    local ALTO = 30
    local mitad = math.floor((ANCHO - 34) / 2)
    for i, e in ipairs(E.LISTA) do
        local colN = (i - 1) % 2
        local filaN = math.floor((i - 1) / 2)
        local x, y = colN * (mitad + 14), -filaN * ALTO
        local a = E:Ajuste(e[1])
        local ic = q:CreateTexture(nil, "ARTWORK")
        W.Tam(ic, 20, 20); ic:SetPoint("TOPLEFT", x, y - 1); ic:SetTexture(e[3]); ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        local sw = W.Interruptor(q, e[2], function() return a.on end, function(v) a.on = v; p:Contar() end, e[5])
        sw:SetPoint("TOPLEFT", x + 26, y - 3)
        local d = W.Desplegable(q, 150, OpcionesSonido, function() return a.sonido end, function(v)
            a.sonido = v; E.Sonar(v)
        end, "sound")
        d:SetPoint("TOPLEFT", x + mitad - 176, y)
        local o = W.Icono(q, "Interface\\Common\\VoiceChat-Speaker", 18, function() E:Probar(e[1]) end, "Escuchar")
        o:SetPoint("TOPLEFT", x + mitad - 20, y - 2)
    end
    local nota = W.Parrafo(q, "No avisa de las colas de mazmorra ni de campo de batalla (eso lo hacen Centinela y Campañas de Guerra), " ..
        "ni de la amenaza (Pathwatch Raid Tools). Cada aviso suena como mucho una vez cada 2 segundos.", ANCHO - 30, 11)
    nota:SetPoint("BOTTOMLEFT", 0, 0)
    function p:Contar()
        local n = 0
        for _, e in ipairs(E.LISTA) do if E:Ajuste(e[1]).on then n = n + 1 end end
        UI:Marca("eventos", n > 0 and tostring(n) or "")
    end
    p:Contar()
end, "Un sonido o una frase para susurros, invitaciones, logros, botín épico, correo…")

-- ============================================================ mezclador
UI:Pagina("mezclador", "Mezclador", "Interface\\Icons\\INV_Gizmo_GoblinBoomBox_01", function(p)
    local M = PWM.Mezclador
    local db = PWM.db.mezclador
    local IZQ = 300

    -- perfiles
    local t = W.Tarjeta(p, "Perfiles de sonido", "Interface\\Icons\\INV_Gizmo_GoblinBoomBox_01")
    t:SetPoint("TOPLEFT"); t:SetPoint("BOTTOMLEFT"); t:SetWidth(IZQ)
    local lista = W.Lista(t.cuerpo, 38, function(fila)
        fila.ico = fila:CreateTexture(nil, "ARTWORK"); W.Tam(fila.ico, 28, 28); fila.ico:SetPoint("LEFT", 4, 0)
        fila.ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        fila.nom = W.Texto(fila, 13, C.tinta, UI.NEGRITA); fila.nom:SetPoint("TOPLEFT", 40, -4)
        fila.desc = W.Texto(fila, 10, C.tintaSuave); fila.desc:SetPoint("BOTTOMLEFT", 40, 4); fila.desc:SetWidth(IZQ - 80)
        fila:SetScript("OnClick", function(self)
            M:Aplicar(self.dato, true)
            p.lista.elegido = self.dato
            p:Refrescar()
        end)
    end, function(fila, d)
        fila.ico:SetTexture(d.icono)
        fila.nom:SetText(d.nombre .. (db.actual == d.nombre and ("  " .. H.acento .. "· puesto|r") or ""))
        fila.desc:SetText(d.desc or "")
    end)
    lista:SetPoint("TOPLEFT"); lista:SetPoint("BOTTOMRIGHT", 0, 92)
    p.lista = lista
    local et = W.Texto(t.cuerpo, 11, C.tintaSuave); et:SetPoint("BOTTOMLEFT", 0, 70); et:SetText("Guardar lo que suena ahora como perfil:")
    local nombre = W.Entrada(t.cuerpo, IZQ - 110, 22); nombre:SetPoint("BOTTOMLEFT", 0, 44)
    local guardar = W.Boton(t.cuerpo, "Guardar", 90, function()
        local n = nombre:GetText()
        if M:Guardar(n) then nombre:SetText(""); nombre:ClearFocus(); PWM:Print("Perfil de sonido guardado: " .. n); p:Refrescar() end
    end, 22)
    guardar:SetPoint("LEFT", nombre, "RIGHT", 6, 0)
    local borrar = W.Boton(t.cuerpo, "Borrar el perfil elegido", IZQ - 20, function()
        local d = lista.elegido
        if not d then return end
        for _, f in ipairs(M.FIJOS) do if f == d then PWM:Print("Los perfiles fijos no se pueden borrar.") return end end
        M:Borrar(d.nombre); lista.elegido = nil; p:Refrescar()
    end, 24)
    borrar:SetPoint("BOTTOMLEFT", 0, 6)

    -- volúmenes en directo
    local der = W.Tarjeta(p, "Ahora mismo", "Interface\\Icons\\INV_Misc_Ear_Human_01")
    der:SetPoint("TOPLEFT", IZQ + 14, 0); der:SetPoint("BOTTOMRIGHT")
    local q = der.cuerpo
    local ancho = ANCHO - IZQ - 40
    local y = -2
    p.controles = {}
    for _, c in ipairs(M.CANALES) do
        local s = W.Deslizador(q, c[3], 0, 1, 0.05, function() return tonumber(GetCVar(c[2])) or 0 end,
            function(v) SetCVar(c[2], v) end, function(v) return math.floor(v * 100 + 0.5) .. " %" end, ancho)
        s:SetPoint("TOPLEFT", 0, y); y = y - 44
        p.controles[#p.controles + 1] = s
    end
    y = y - 4
    for _, c in ipairs(M.INTERRUPTORES) do
        local sw = W.Interruptor(q, c[3], function() return GetCVar(c[2]) == "1" end, function(v) SetCVar(c[2], v and "1" or "0") end)
        sw:SetPoint("TOPLEFT", 0, y); y = y - 26
        p.controles[#p.controles + 1] = sw
    end
    y = y - 10
    local auto = W.Interruptor(q, "Cambiar solo al entrar y salir de una banda", function() return db.auto end, function(v) db.auto = v end)
    auto:SetPoint("TOPLEFT", 0, y); y = y - 28
    local function nombres()
        local l = {}
        for _, pf in ipairs(M:Lista()) do l[#l + 1] = { pf.nombre, pf.nombre } end
        return l
    end
    local e1 = W.Texto(q, 11, C.tintaSuave); e1:SetPoint("TOPLEFT", 0, y); e1:SetText("En banda")
    local e2 = W.Texto(q, 11, C.tintaSuave); e2:SetPoint("TOPLEFT", math.floor(ancho / 2) + 6, y); e2:SetText("Fuera")
    y = y - 14
    local d1 = W.Desplegable(q, math.floor(ancho / 2) - 6, nombres, function() return db.enBanda end, function(v) db.enBanda = v end)
    d1:SetPoint("TOPLEFT", 0, y)
    local d2 = W.Desplegable(q, math.floor(ancho / 2) - 6, nombres, function() return db.fuera end, function(v) db.fuera = v end)
    d2:SetPoint("TOPLEFT", math.floor(ancho / 2) + 6, y)
    y = y - 34
    local baja = W.Interruptor(q, "Bajar la música mientras habla Pathwatch", function() return db.bajarMusica end, function(v) db.bajarMusica = v end,
        "La música baja al 30 % mientras suena una voz o un aviso de Pathwatch y vuelve sola a los 2,5 segundos.")
    baja:SetPoint("TOPLEFT", 0, y)
    local nota = W.Parrafo(q, "Para cambiar de perfil desde una macro: " .. H.acento .. "/pwm mezcla Banda|r", ancho, 11)
    nota:SetPoint("BOTTOMLEFT", 0, 0)

    function p:Refrescar()
        lista:Fijar(M:Lista(), true)
        for _, c in ipairs(self.controles) do c:Refrescar() end
    end
    p:SetScript("OnShow", p.Refrescar)
    p:Refrescar()
end, "Perfiles de volumen de un clic (Banda, Grabar vídeo, Silencio…) y cambio automático en banda.")
