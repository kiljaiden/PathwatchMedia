-- Pathwatch Media · Texto de combate (4.1)
-- Ocho zonas de texto con los números de tu combate. Código propio, escrito desde cero.
-- Los golpes seguidos del mismo hechizo se suman en la línea que ya está en pantalla en vez de llenar la zona.
--   PWM.Combate:Poner(zona, texto, color, icono)     escribe una línea (para otros addons)
--   PWM.Combate:Probar() · :Mover(si) · :Aplicar()   PWM.Combate.Perfiles: perfiles por personaje
-- Creado por Don Arequipa - Líder de la Comunidad Wargames
local _, PWM = ...
local X = PWM:Modulo("Combate")
local floor, max, min, sin = math.floor, math.max, math.min, math.sin
local band = bit.band

-- clave, nombre, explicación, color de la caja al mover
X.ZONAS = {
    { "hecho", "Lo que haces", "Tu daño y tu sanación, y los de tu mascota.", { 1, 0.78, 0.30 } },
    { "critico", "Críticos", "Tus golpes críticos, más grandes.", { 1, 0.50, 0.20 } },
    { "recibido", "Lo que recibes", "Daño que te hacen, fallos, esquivas y bloqueos.", { 1, 0.30, 0.28 } },
    { "curado", "Te curan", "La sanación que recibes y de quién.", { 0.35, 0.90, 0.40 } },
    { "poder", "Recursos", "Maná, ira, energía y poder rúnico que ganas.", { 0.40, 0.65, 1 } },
    { "procs", "Activaciones", "Los procs de tu clase.", { 0.85, 0.55, 1 } },
    { "general", "Avisos", "Vida baja, cortes, perjuicios…", { 0.95, 0.95, 0.95 } },
    { "botin", "Botín", "Objetos, dinero, honor y reputación.", { 0.55, 0.85, 0.80 } },
}
X.ANIMACIONES = { { "recta", "Recta" }, { "arco", "En arco" }, { "fija", "Sin moverse" } }
X.SENTIDOS = { { "arriba", "Hacia arriba" }, { "abajo", "Hacia abajo" } }
X.LADOS = { { "LEFT", "Izquierda" }, { "CENTER", "Centro" }, { "RIGHT", "Derecha" } }

local function zona(x, y, w, h, tam, lado, sentido, anim)
    return { on = true, x = x, y = y, ancho = w, alto = h, tam = tam, lado = lado, sentido = sentido or "arriba", anim = anim or "recta" }
end
local SERIE = {
    activo = true, igualmente = false, quitarJuego = true,
    letra = "", contorno = "OUTLINE", iconos = true, corto = true, dura = 3.2,
    fusion = 1.5, minDano = 0, minCura = 0, escuela = true, exceso = false, periodico = true, mascota = true, nombres = true,
    vida = 35, mana = 20,
    zonas = {
        hecho = zona(275, -25, 170, 170, 16, "LEFT"), critico = zona(275, 130, 170, 130, 24, "LEFT"),
        recibido = zona(-275, -25, 170, 170, 16, "RIGHT"), curado = zona(-275, 130, 170, 130, 16, "RIGHT"),
        poder = zona(0, -150, 160, 50, 14, "CENTER"), procs = zona(0, 165, 260, 50, 20, "CENTER", "arriba", "fija"),
        general = zona(-275, 235, 170, 70, 14, "RIGHT"), botin = zona(275, 235, 200, 70, 14, "LEFT"),
    },
}
X.SERIE = SERIE
PWM.defecto.combate = SERIE

local function DB() return PWM.db.combate end
X.DB = DB

-- ------------------------------------------------------------ rivales
local RIVALES = { { "xCT+", "xCT+" }, { "xCT", "xCT" }, { "MikScrollingBattleText", "MSBT" }, { "Parrot", "Parrot" }, { "sct", "SCT" }, { "SCT", "SCT" }, { "xCT_Plus", "xCT+" } }
function X:Rival()
    for _, r in ipairs(RIVALES) do if IsAddOnLoaded(r[1]) then return r[2], r[1] end end
    if type(_G.xCT_Plus) == "table" then return "xCT+", "xCT+" end
end
--- Encendido de verdad: activo y sin otro addon que haga lo mismo (salvo que se pida usarlo igualmente)
function X:EnMarcha()
    local d = DB()
    return d.activo and (d.igualmente or not self:Rival()) and true or false
end

-- ------------------------------------------------------------ números del juego
local CV = { "enableCombatText", "CombatDamage", "CombatHealing", "CombatLogPeriodicSpells", "PetMeleeDamage" }
local function textoDelJuego(v)
    if not CombatText_UpdateDisplayedMessages then return end
    SHOW_COMBAT_TEXT = v
    pcall(CombatText_UpdateDisplayedMessages)
end
function X:JuegoFuera()
    if PWM.db.combateJuego then return end
    local g = {}
    for _, c in ipairs(CV) do local ok, v = pcall(GetCVar, c); if ok and v then g[c] = v; pcall(SetCVar, c, "0") end end
    PWM.db.combateJuego = g
    textoDelJuego("0")
end
function X:JuegoVuelve()
    local g = PWM.db.combateJuego
    if not g then return end
    for c, v in pairs(g) do pcall(SetCVar, c, v) end
    PWM.db.combateJuego = nil
    textoDelJuego(g.enableCombatText or "0")
end

-- ------------------------------------------------------------ dibujo
local marcos = {}                 -- [zona] = marco, con .vivas (la más nueva, la primera) y .libres
X.marcos = marcos
local motor = CreateFrame("Frame"); motor:Hide()
local moviendo = false

local function letra()
    local d = DB()
    local f = d.letra ~= "" and PWM.LSM:Fetch("font", d.letra, true) or PWM.UI.NUMEROS
    return f, d.contorno == "NO" and "" or d.contorno
end

local function nuevaLinea(m)
    local l = CreateFrame("Frame", nil, m)
    l:SetWidth(10); l:SetHeight(10); l:SetFrameLevel(m:GetFrameLevel() + 4)      -- por encima de la caja de mover
    l.t = l:CreateFontString(nil, "OVERLAY")
    l.i = l:CreateTexture(nil, "ARTWORK"); l.i:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    return l
end

local function vestir(l, z)
    local f, c = letra()
    if not l.t:SetFont(f, z.tam, c) then l.t:SetFont(PWM.UI.NUMEROS, z.tam, c) end
    l.t:SetShadowColor(0, 0, 0, c == "" and 1 or 0); l.t:SetShadowOffset(1, -1)
    l.i:SetWidth(z.tam); l.i:SetHeight(z.tam)
    l.t:ClearAllPoints(); l.i:ClearAllPoints()
    -- el icono va siempre por dentro: del lado del personaje
    if z.lado == "LEFT" then l.i:SetPoint("LEFT", l, "LEFT", 0, 0); l.t:SetPoint("LEFT", l, "LEFT", 0, 0)
    elseif z.lado == "RIGHT" then l.i:SetPoint("RIGHT", l, "RIGHT", 0, 0); l.t:SetPoint("RIGHT", l, "RIGHT", 0, 0)
    else l.t:SetPoint("CENTER", l, "CENTER", 0, 0); l.i:SetPoint("RIGHT", l.t, "LEFT", -4, 0) end
    l.vestida = z.tam
end

local function conIcono(l, z, icono)
    if icono and DB().iconos then
        l.i:SetTexture(icono); l.i:Show()
        if z.lado ~= "CENTER" then local s = z.lado == "LEFT" and 1 or -1; l.t:SetPoint(z.lado, l, z.lado, s * (z.tam + 4), 0) end
    else
        l.i:Hide()
        if z.lado ~= "CENTER" then l.t:SetPoint(z.lado, l, z.lado, 0, 0) end
    end
end

local function soltar(m, i)
    local l = table.remove(m.vivas, i)
    l:Hide(); l.clave = nil
    m.libres[#m.libres + 1] = l
end

--- Escribe una línea. extra = { clave = para sumar, valor = número, pintar = función(total, veces) -> texto, golpe = 1.5 }
function X:Poner(cual, texto, color, icono, extra)
    local m, z = marcos[cual], DB().zonas[cual]
    if not m or not z or not z.on or (moviendo and not (extra and extra.muestra)) then return end
    local ahora = GetTime()
    if extra and extra.clave then
        for _, l in ipairs(m.vivas) do
            if l.clave == extra.clave and ahora - l.ultimo <= DB().fusion and ahora - l.nace < 6 then
                l.total, l.veces, l.ultimo, l.edad = l.total + (extra.valor or 0), l.veces + 1, ahora, min(l.edad, 0.3)
                if extra.pintar then l.t:SetText(extra.pintar(l.total, l.veces)) end
                l.golpe = max(l.golpe, 1.18)
                return l
            end
        end
    end
    local paso = z.tam + 4
    local caben = max(1, floor(z.alto / paso))
    while #m.vivas >= caben do soltar(m, #m.vivas) end
    local l = table.remove(m.libres) or nuevaLinea(m)
    vestir(l, z); conIcono(l, z, icono)
    color = color or m.color
    l.t:SetTextColor(color[1], color[2], color[3])
    l.t:SetText(texto)
    l.clave, l.total, l.veces = extra and extra.clave, extra and extra.valor or 0, 1
    l.nace, l.ultimo, l.edad, l.golpe = ahora, ahora, 0, extra and extra.golpe or 1
    l.y = z.anim == "fija" and 0 or -paso * 0.6
    table.insert(m.vivas, 1, l)
    l:SetAlpha(0); l:Show(); motor:Show()
    return l
end

local function colocar(m, z, l, i, dt)
    local paso = z.tam + 4
    local meta = (i - 1) * paso
    if z.anim == "fija" then l.y = meta else l.y = l.y + (meta - l.y) * min(1, dt * 9) end
    l.golpe = l.golpe > 1 and max(1, l.golpe - dt * 3.5) or 1
    local g = l.golpe
    local x = 0
    if z.anim == "arco" then
        x = sin(max(0, min(1, l.y / max(1, z.alto - paso))) * math.pi) * z.ancho * 0.28
        if z.lado == "RIGHT" then x = -x elseif z.lado == "CENTER" then x = 0 end
    end
    l:SetScale(g)
    l:ClearAllPoints()
    local y = l.y + paso / 2
    if z.sentido == "abajo" then l:SetPoint(z.lado, m, z.lado == "CENTER" and "TOP" or ("TOP" .. z.lado), x / g, -y / g)
    else l:SetPoint(z.lado, m, z.lado == "CENTER" and "BOTTOM" or ("BOTTOM" .. z.lado), x / g, y / g) end
end

motor:SetScript("OnUpdate", function(self, dt)
    dt = min(dt, 0.1)
    local dura, algo = DB().dura, false
    for cual, m in pairs(marcos) do
        local z = DB().zonas[cual]
        for i = #m.vivas, 1, -1 do
            local l = m.vivas[i]
            if not moviendo or l.edad < 0.5 then l.edad = l.edad + dt end      -- al mover, los ejemplos se quedan
            if l.edad >= dura then soltar(m, i)
            else
                algo = true
                local a = 1
                if l.edad < 0.12 then a = l.edad / 0.12 elseif l.edad > dura - 0.6 then a = (dura - l.edad) / 0.6 end
                l:SetAlpha(max(0, a))
                colocar(m, z, l, i, dt)
            end
        end
    end
    if not algo then self:Hide() end
end)

function X:Vaciar() for _, m in pairs(marcos) do for i = #m.vivas, 1, -1 do soltar(m, i) end end end

-- ------------------------------------------------------------ mover
local function crearZona(def)
    local m = CreateFrame("Frame", "PathwatchMediaCombate_" .. def[1], UIParent)
    m:SetFrameStrata("MEDIUM"); m:SetClampedToScreen(true); m:SetMovable(true)
    m.vivas, m.libres, m.color, m.def = {}, {}, def[4], def
    marcos[def[1]] = m
    return m
end
local function asa(m)
    if m.asa then return m.asa end
    local W, c = PWM.UI.W, m.color
    local a = CreateFrame("Button", nil, m); a:SetAllPoints(m); a:SetFrameLevel(m:GetFrameLevel() + 1)
    W.Borde(a, c, 1, nil, { c[1] * 0.18, c[2] * 0.18, c[3] * 0.18, 0.5 })
    a.t = W.Texto(a, 12, c, PWM.UI.NEGRITA); a.t:SetPoint("TOP", 0, -3); a.t:SetText(m.def[2])
    a:RegisterForDrag("LeftButton"); a:EnableMouseWheel(true)
    local function guardar()
        m:StopMovingOrSizing()
        local z = DB().zonas[m.def[1]]
        local cx, cy = m:GetCenter(); local ux, uy = UIParent:GetCenter()
        if cx then z.x, z.y = floor(cx - ux + 0.5), floor(cy - uy + 0.5) end
        m:SetUserPlaced(false); X:Aplicar()
    end
    a:SetScript("OnDragStart", function() m:StartMoving() end)
    a:SetScript("OnDragStop", guardar); a:SetScript("OnHide", function() if m:IsShown() then m:StopMovingOrSizing() end end)
    a:SetScript("OnMouseWheel", function(_, d)
        local z = DB().zonas[m.def[1]]
        if IsShiftKeyDown() then z.alto = max(30, min(500, z.alto + d * 10)) elseif IsControlKeyDown() then z.ancho = max(60, min(600, z.ancho + d * 10))
        else z.tam = max(8, min(48, z.tam + d)) end
        X:Aplicar(); X:Muestra(m.def[1])
    end)
    W.Ayuda(a, m.def[2] .. "\nArrastra para mover. Rueda: tamaño de la letra. Mayús + rueda: alto. Ctrl + rueda: ancho.")
    m.asa = a
    return a
end

function X:Moviendo() return moviendo end
-- mientras se mueve, la ventana se esconde y queda una barra con «Listo»
local barra, volver
function X:Barrita(si)
    local W, C = PWM.UI.W, PWM.UI.C
    local v = _G.PathwatchMediaVentana
    if si then
        volver = v and v:IsShown()
        if volver then v:Hide() end
        if not barra then
            barra = CreateFrame("Frame", nil, UIParent); W.Tam(barra, 560, 40); barra:SetPoint("TOP", 0, -90); barra:SetFrameStrata("DIALOG")
            W.Borde(barra, C.oro, 1, nil, { 0.04, 0.042, 0.05, 0.95 })
            local t = W.Texto(barra, 12, C.tinta); t:SetPoint("LEFT", 12, 0); t:SetWidth(420); t:SetJustifyH("LEFT")
            t:SetText("Arrastra las cajas. Rueda: tamaño de letra. Mayús + rueda: alto. Ctrl + rueda: ancho.")
            local b = W.Boton(barra, "Listo", 100, function() X:Mover(false) end, 24); b:SetPoint("RIGHT", -10, 0)
        end
        barra:Show()
    elseif barra then
        barra:Hide()
        if volver and not InCombatLockdown() then PWM.UI:Mostrar("combate") end
        volver = nil
    end
end
function X:Mover(si)
    if si == nil then si = not moviendo end
    if si and InCombatLockdown() then PWM:Print("No se pueden mover las zonas en combate.") return end
    moviendo = si and true or false
    self:Vaciar(); self:Aplicar()
    if moviendo then for _, d in ipairs(self.ZONAS) do self:Muestra(d[1]) end end
    self:Barrita(moviendo)
end

-- ------------------------------------------------------------ textos de ejemplo
local EJ = {
    hecho = { { "4.218", 48461 }, { "+6.130", 48782 }, { "2.904 x3", 48465 } }, critico = { { "18.940", 48461 }, { "+21.300", 48782 } },
    recibido = { { "-3.210", 47475 }, { "Esquiva" }, { "-870", 48441 } }, curado = { { "+5.420 Jaina", 48071 }, { "+1.180", 48441 } },
    poder = { { "+860 maná" } }, procs = { { "¡Pirotecnia!", 48108 } }, general = { { "En combate" }, { "Cortas: Descarga de Escarcha", 1766 } }, botin = { { "Emblema de Escarcha x2" }, { "+3 oro 20 plata" } },
}
function X:Muestra(cual)
    local m = marcos[cual]; if not m then return end
    for i = #m.vivas, 1, -1 do soltar(m, i) end
    for _, e in ipairs(EJ[cual]) do
        local ic = e[2] and select(3, GetSpellInfo(e[2]))
        self:Poner(cual, e[1], nil, ic, { muestra = true, golpe = cual == "critico" and 1.5 or nil })
    end
end
function X:Probar() for i, d in ipairs(self.ZONAS) do PWM.Despues((i - 1) * 0.25, function() X:Muestra(d[1]) end) end end

-- ------------------------------------------------------------ formato
local function miles(n)
    local s = tostring(floor(n + 0.5))
    repeat local k; s, k = s:gsub("^(%-?%d+)(%d%d%d)", "%1.%2") until k == 0
    return s
end
local function num(n)
    if DB().corto then
        if n >= 1e6 then return (("%.2f M"):format(n / 1e6):gsub("%.", ",")) end
        if n >= 1e5 then return floor(n / 1e3 + 0.5) .. " k" end
        if n >= 1e4 then return (("%.1f k"):format(n / 1e3):gsub("%.", ",")) end
    end
    return miles(n)
end
X.Numero = num
local ESCUELA = { [1] = { 1, 0.92, 0.70 }, [2] = { 1, 0.90, 0.50 }, [4] = { 1, 0.52, 0.18 }, [8] = { 0.45, 0.95, 0.35 }, [16] = { 0.50, 0.85, 1 }, [32] = { 0.72, 0.50, 1 }, [64] = { 1, 0.55, 0.95 } }
local function colorEscuela(e, otro)
    if not DB().escuela then return otro end
    e = tonumber(e) or 1
    for _, b in ipairs({ 64, 32, 16, 8, 4, 2, 1 }) do if band(e, b) > 0 then return ESCUELA[b] end end
    return otro
end
local iconos = {}
local function icono(id)
    if not id then return end
    if iconos[id] == nil then iconos[id] = select(3, GetSpellInfo(id)) or false end
    return iconos[id] or nil
end
local GOLPE = "Interface\\Icons\\INV_Sword_04"
local FALLO = { MISS = "Fallo", DODGE = "Esquiva", PARRY = "Parada", BLOCK = "Bloqueo", RESIST = "Resiste", ABSORB = "Absorbido", IMMUNE = "Inmune", DEFLECT = "Desviado", REFLECT = "Reflejado", EVADE = "Evade" }
local VERDE, ROJO, GRIS, AZUL, ORO = { 0.35, 0.95, 0.45 }, { 1, 0.32, 0.28 }, { 0.75, 0.77, 0.82 }, { 0.45, 0.68, 1 }, { 1, 0.82, 0.35 }
local PODER = { [0] = { "maná", { 0.40, 0.62, 1 } }, [1] = { "ira", { 1, 0.35, 0.25 } }, [2] = { "enfoque", { 1, 0.65, 0.35 } }, [3] = { "energía", { 1, 0.92, 0.35 } }, [6] = { "poder rúnico", { 0.35, 0.85, 1 } } }

local function veces(n) return n > 1 and (" |cffb0b4bcx" .. n .. "|r") or "" end
local function corta(n) return (tostring(n or ""):match("^[^%-]+") or "") end

-- ------------------------------------------------------------ registro de combate
local yo, clase
local procs = {}
local MIA = COMBATLOG_OBJECT_AFFILIATION_MINE or 1

local function sale(cantidad, exceso, escuela, critico, id, cura, deMascota, nombre)
    local d = DB()
    if cura and not d.exceso then cantidad = cantidad - (exceso or 0) end
    if cantidad <= 0 or cantidad < (cura and d.minCura or d.minDano) then return end
    local signo = cura and "+" or ""
    local col = cura and VERDE or deMascota and GRIS or colorEscuela(escuela, ORO)
    X:Poner(critico and "critico" or "hecho", signo .. num(cantidad), col, id and icono(id) or GOLPE, {
        clave = (nombre or "golpe") .. (cura and "+" or "-") .. (deMascota and "m" or ""), valor = cantidad, golpe = critico and 1.6 or nil,
        pintar = function(t, n) return signo .. num(t) .. veces(n) end })
end
local function entra(cantidad, escuela, critico, id, nombre)
    if cantidad <= 0 then return end
    X:Poner("recibido", "-" .. num(cantidad), critico and ROJO or colorEscuela(escuela, ROJO), id and icono(id) or GOLPE, {
        clave = nombre or "golpe", valor = cantidad, golpe = critico and 1.5 or nil, pintar = function(t, n) return "-" .. num(t) .. veces(n) end })
end

local function registro(_, _, _, ev, deG, deN, deF, aG, aN, _, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
    local mio = deG == yo
    local mascota = not mio and deF and band(deF, MIA) > 0 and DB().mascota
    local ami = aG == yo or (aG and UnitHasVehicleUI and UnitHasVehicleUI("player") and aG == UnitGUID("vehicle"))
    if not (mio or mascota or ami) then return end
    if ev == "SWING_DAMAGE" then                       -- cantidad, exceso, escuela, resistido, bloqueado, absorbido, crítico
        if ami then entra(a1, a3, a7) elseif mio or mascota then sale(a1, a2, a3, a7, nil, false, mascota, "golpe") end
    elseif ev == "SPELL_DAMAGE" or ev == "RANGE_DAMAGE" or ev == "SPELL_PERIODIC_DAMAGE" or ev == "DAMAGE_SHIELD" then
        if ami then entra(a4, a6, a10, a1, a2)
        elseif ev ~= "SPELL_PERIODIC_DAMAGE" or DB().periodico then sale(a4, a5, a6, a10, a1, false, mascota, a2) end
    elseif ev == "SPELL_HEAL" or ev == "SPELL_PERIODIC_HEAL" then   -- id, nombre, escuela, cantidad, exceso, absorbido, crítico
        local peri = ev == "SPELL_PERIODIC_HEAL"
        if (mio or mascota) and not ami and (not peri or DB().periodico) then sale(a4, a5, a3, a7, a1, true, mascota, a2) end
        if ami then
            local real = DB().exceso and a4 or a4 - (a5 or 0)
            if real > 0 and real >= DB().minCura then
                local quien = DB().nombres and not mio and deN and ("  |cffb0b4bc" .. corta(deN) .. "|r") or ""
                X:Poner("curado", "+" .. num(real) .. quien, VERDE, icono(a1), { clave = a2 .. (deN or ""), valor = real, golpe = a7 and 1.4 or nil,
                    pintar = function(t, n) return "+" .. num(t) .. veces(n) .. quien end })
            end
        end
    elseif ev == "SWING_MISSED" then
        if ami then X:Poner("recibido", FALLO[a1] or a1, GRIS) elseif mio then X:Poner("hecho", FALLO[a1] or a1, GRIS, GOLPE) end
    elseif ev == "SPELL_MISSED" or ev == "RANGE_MISSED" or ev == "SPELL_PERIODIC_MISSED" then
        if ami then X:Poner("recibido", FALLO[a4] or a4, GRIS, icono(a1)) elseif mio then X:Poner("hecho", FALLO[a4] or a4, GRIS, icono(a1)) end
    elseif ev == "ENVIRONMENTAL_DAMAGE" then
        if ami then entra(a2, a4, a8, nil, "entorno") end
    elseif ev == "SPELL_ENERGIZE" or ev == "SPELL_PERIODIC_ENERGIZE" then
        local p = ami and PODER[a5]
        if p and a4 > 0 then
            X:Poner("poder", "+" .. num(a4) .. " " .. p[1], p[2], icono(a1), { clave = "p" .. a5, valor = a4, pintar = function(t) return "+" .. num(t) .. " " .. p[1] end })
        end
    elseif ev == "SPELL_INTERRUPT" then
        if mio or mascota then X:Poner("general", "Cortas: " .. (a5 or "?"), ORO, icono(a4), { golpe = 1.4 }) elseif ami then X:Poner("general", "Te cortan: " .. (a5 or "?"), ROJO, icono(a4), { golpe = 1.4 }) end
    elseif ev == "SPELL_DISPEL" or ev == "SPELL_STOLEN" then
        if mio or mascota then X:Poner("general", (ev == "SPELL_STOLEN" and "Robas: " or "Quitas: ") .. (a5 or "?"), AZUL, icono(a4)) end
    elseif ev == "SPELL_AURA_APPLIED" then
        if aG == yo then
            if a4 == "DEBUFF" and not mio then X:Poner("general", a2, ROJO, icono(a1), { clave = "d" .. a2 })
            elseif a4 == "BUFF" and procs[a2] then X:Poner("procs", a2, nil, icono(a1), { clave = "a" .. a2, golpe = 1.6 }) end
        end
    elseif ev == "PARTY_KILL" then
        if mio then X:Poner("general", "Matas a " .. (aN or "?"), ORO) end
    end
end
X.Registro = registro

-- ------------------------------------------------------------ lo demás
-- convierte un texto del juego («Recibes botín: %sx%d.») en un patrón
local function patron(s)
    if type(s) ~= "string" then return end
    s = s:gsub("%%%d%$", "%%"):gsub("([%(%)%.%*%+%-%[%]%^%$%?])", "%%%1")
    return "^" .. s:gsub("%%s", "(.+)"):gsub("%%d", "(%%d+)") .. "$"
end
local LOOT = {}
for _, k in ipairs({ "LOOT_ITEM_SELF_MULTIPLE", "LOOT_ITEM_PUSHED_SELF_MULTIPLE", "LOOT_ITEM_CREATED_SELF_MULTIPLE", "LOOT_ITEM_SELF", "LOOT_ITEM_PUSHED_SELF", "LOOT_ITEM_CREATED_SELF" }) do
    local p = patron(_G[k]); if p then LOOT[#LOOT + 1] = p end
end
local REP_MAS, REP_MENOS = patron(FACTION_STANDING_INCREASED), patron(FACTION_STANDING_DECREASED)
local bajo = {}
local function umbral(que, valor, tope, limite, texto, color)
    if tope <= 0 or limite <= 0 then return end
    local pct = valor / tope * 100
    if pct <= limite and valor > 0 then
        if not bajo[que] then bajo[que] = true; X:Poner("general", texto, color, nil, { golpe = 1.6 }) end
    elseif pct > limite + 8 then bajo[que] = nil end
end

local EV = {}
EV.PLAYER_REGEN_DISABLED = function() if moviendo then X:Mover(false) end; X:Poner("general", "En combate", ROJO, nil, { golpe = 1.4 }) end
EV.PLAYER_REGEN_ENABLED = function() X:Poner("general", "Fuera de combate", VERDE) end
EV.UNIT_HEALTH = function(u) if u == "player" then umbral("vida", UnitHealth(u), UnitHealthMax(u), DB().vida, "¡Vida baja!", ROJO) end end
EV.UNIT_MANA = function(u) if u == "player" and UnitPowerType(u) == 0 then umbral("mana", UnitPower(u, 0), UnitPowerMax(u, 0), DB().mana, "¡Maná bajo!", AZUL) end end
EV.COMBAT_TEXT_UPDATE = function(tipo, hechizo)
    if tipo == "SPELL_ACTIVE" and hechizo then X:Poner("procs", hechizo, nil, select(3, GetSpellInfo(hechizo)), { clave = "a" .. hechizo, golpe = 1.6 }) end
end
EV.CHAT_MSG_LOOT = function(msg)
    for _, p in ipairs(LOOT) do
        local cosa, n = msg:match(p)
        if cosa then
            local hex, nom = cosa:match("|c%x%x(%x%x%x%x%x%x)|Hitem.-|h%[(.-)%]|h")
            local id = cosa:match("item:(%d+)")
            local c = hex and { tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255 }
            nom = nom or cosa
            X:Poner("botin", nom .. (n and " x" .. n or ""), c, id and GetItemIcon and GetItemIcon(tonumber(id)), { clave = "o" .. nom, valor = tonumber(n) or 1,
                pintar = function(t) return nom .. (t > 1 and " x" .. t or "") end })
            return
        end
    end
end
EV.CHAT_MSG_MONEY = function(msg) local t = msg:match("%d.*"); if t then X:Poner("botin", "+" .. t:gsub("%.$", ""), ORO, "Interface\\Icons\\INV_Misc_Coin_01") end end
EV.CHAT_MSG_COMBAT_HONOR_GAIN = function(msg) local n = msg:match("(%d+)[^%d]*$"); if n then X:Poner("botin", "+" .. n .. " honor", AZUL, nil, { clave = "honor", valor = tonumber(n), pintar = function(t) return "+" .. num(t) .. " honor" end }) end end
EV.CHAT_MSG_COMBAT_FACTION_CHANGE = function(msg)
    local f, n = msg:match(REP_MAS or "^$"); if f then X:Poner("botin", "+" .. n .. " " .. f, VERDE) return end
    f, n = msg:match(REP_MENOS or "^$"); if f then X:Poner("botin", "-" .. n .. " " .. f, ROJO) end
end

function X.Evento(e, ...) return EV[e](...) end
local oido = CreateFrame("Frame")
oido:SetScript("OnEvent", function(self, ev, ...)
    if ev == "COMBAT_LOG_EVENT_UNFILTERED" then registro(self, ev, ...) else EV[ev](...) end
end)

-- ------------------------------------------------------------ aplicar
function X:Aplicar()
    local va, d = self:EnMarcha(), DB()
    for _, def in ipairs(self.ZONAS) do
        local m, z = marcos[def[1]] or crearZona(def), d.zonas[def[1]]
        m:SetWidth(z.ancho); m:SetHeight(z.alto)
        m:ClearAllPoints(); m:SetPoint("CENTER", UIParent, "CENTER", z.x, z.y)
        for _, l in ipairs(m.vivas) do if l.vestida ~= z.tam then vestir(l, z); conIcono(l, z, l.i:IsShown() and l.i:GetTexture() or nil) end end
        if moviendo and z.on then asa(m):Show() elseif m.asa then m.asa:Hide() end
    end
    if va then
        if not oido.puesto then
            oido.puesto = true
            oido:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
            for e in pairs(EV) do oido:RegisterEvent(e) end
        end
    elseif oido.puesto then oido.puesto = nil; oido:UnregisterAllEvents(); if not moviendo then self:Vaciar() end end
    if va and d.quitarJuego then self:JuegoFuera() else self:JuegoVuelve() end
end

function X:DeSerie(cual)
    local z = DB().zonas[cual]
    for k, v in pairs(SERIE.zonas[cual]) do z[k] = v end
    self:Aplicar()
end

function X:Iniciar()
    self.Perfiles = PWM.Perfiles
    PWM.Perfiles:Init({ addon = "PathwatchCombate", db = PWM.db.combate, serie = SERIE, aplicar = function()
        X:Vaciar(); X:Aplicar(); if X.AlCambiar then X.AlCambiar() end
    end })
end

function X:AlEntrar()
    yo, clase = UnitGUID("player"), select(2, UnitClass("player"))
    for _, p in ipairs(PWM.Procs.LISTA[clase] or {}) do local n = GetSpellInfo(p.id); if n then procs[n] = true end end
    self:Aplicar()
    -- al salir se devuelven los números del juego: si quitas Pathwatch Media, el juego queda como estaba
    PWM:On("PLAYER_LOGOUT", function() X:JuegoVuelve() end)
end

-- Registro común de estilo (lo administra JaidenUI+). "" y 1 son los valores de serie.
do
    local E = _G.WargamesEstilo or {}; _G.WargamesEstilo = E; E.addons = E.addons or {}
    E.addons["Pathwatch Media: combate"] = { nombre = "Texto de combate", de = "Pathwatch Media",
        claves = function() return { font = true } end,
        leer = function()
            if not (PWM.db and PWM.db.combate) then return end
            local n = DB().letra; return { font = n ~= "" and PWM.LSM:Fetch("font", n, true) or "" }
        end,
        poner = function(t)
            if not (PWM.db and PWM.db.combate and t.font) then return end
            local n = ""
            if t.font ~= "" then for _, x in ipairs(PWM.LSM:List("font")) do if PWM.LSM:Fetch("font", x) == t.font then n = x end end end
            DB().letra = n; X:Vaciar()
        end,
    }
end
