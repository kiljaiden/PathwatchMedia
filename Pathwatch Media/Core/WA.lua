-- Pathwatch Media · utilidades para WeakAuras
-- API propia en PathwatchMedia.WA (alias global PWMWA). Si Merfin Plus no está
-- cargado, se ofrece la misma interfaz pública en la tabla global Merfin para que
-- sus auras sigan funcionando. Todo el código está escrito desde cero.
local _, PWM = ...
local WA = PWM:Modulo("WA")
_G.PWMWA = WA

local floor, min, max = math.floor, math.min, math.max
local _, miClase = UnitClass("player")
WA.miClase = miClase

-- ------------------------------------------------------------ pequeñas ayudas
function WA.Redondear(valor, decimales)
    return string.format("%." .. (decimales or 0) .. "f", valor or 0)
end

-- Icono recortado para texto: WA.Icono("Spell_Holy_Heal", 16) o con ruta completa
function WA.Icono(icono, tam, rutaCompleta)
    local ruta = rutaCompleta or ("Interface\\Icons\\" .. (icono or "INV_Misc_QuestionMark"))
    tam = tam or 14
    return ("|T%s:%d:%d:0:0:64:64:5:59:5:59|t"):format(ruta, tam, tam)
end

function WA.ColorClase(clase)
    local c = (CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS)[clase or ""]
    if not c then return "ffffffff" end
    return ("ff%02x%02x%02x"):format(c.r * 255, c.g * 255, c.b * 255)
end

-- Nombre corto con color de clase
function WA.NombreCorto(nombre, clase, largo)
    if not nombre then return "" end
    local corto = largo and nombre:sub(1, largo) or nombre
    if not clase or not (RAID_CLASS_COLORS)[clase] then return corto end
    return "|c" .. WA.ColorClase(clase) .. corto .. "|r"
end

function WA.Tiempo(seg)
    if not seg or seg <= 0 then return "" end
    if seg >= 60 then return ("%d:%02d"):format(seg / 60, seg % 60) end
    if seg < 3 then return ("%.1f"):format(seg) end
    return ("%d"):format(seg + 0.5)
end

WA.Fetch = function(tipo, nombre) return PWM.LSM:Fetch(tipo, nombre, true) end
WA.Decir = function(clave, voz) return PWM.Voz:Decir(clave, voz) end
WA.Sonar = function(nombre) return PWM:Sonar(nombre) end

local function pantallaGrande()
    local _, alto = GetScreenWidth(), GetScreenHeight()
    local res = ({ GetScreenResolutions() })[GetCurrentResolution()]
    if res then
        local h = tonumber(res:match("x(%d+)"))
        if h then return h >= 1440 end
    end
    return alto >= 1440
end
WA.PantallaGrande = pantallaGrande

-- ------------------------------------------------------------ rol del jugador
-- Devuelve "tank", "healer", "melee" o "caster" (mismos valores que LibGroupTalents)
local function arbolPrincipal()
    local mejor, puntos = 1, -1
    for i = 1, GetNumTalentTabs() do
        local _, _, p = GetTalentTabInfo(i)
        if (p or 0) > puntos then mejor, puntos = i, p or 0 end
    end
    return mejor, puntos
end

local function enForma(spellId)
    local buscado = GetSpellInfo(spellId)
    for i = 1, GetNumShapeshiftForms() do
        local _, nombre, activa = GetShapeshiftFormInfo(i)
        if activa and nombre == buscado then return true end
    end
end

function WA.CalcularRol()
    local lgt = LibStub and LibStub("LibGroupTalents-1.0", true)
    if lgt then
        local r = lgt:GetUnitRole("player")
        if r then return r end
    end
    local arbol, puntos = arbolPrincipal()
    if puntos <= 0 then return "melee" end
    if miClase == "ROGUE" or miClase == "HUNTER" then return "melee" end
    if miClase == "MAGE" or miClase == "WARLOCK" then return "caster" end
    if miClase == "PRIEST" then return arbol == 3 and "caster" or "healer" end
    if miClase == "PALADIN" then return ({ "healer", "tank", "melee" })[arbol] end
    if miClase == "SHAMAN" then return ({ "caster", "melee", "healer" })[arbol] end
    if miClase == "WARRIOR" then return arbol == 3 and "tank" or "melee" end
    if miClase == "DRUID" then
        if arbol == 1 then return "caster" end
        if arbol == 3 then return "healer" end
        return (enForma(5487) or enForma(9634)) and "tank" or "melee"
    end
    if miClase == "DEATHKNIGHT" then
        return enForma(48263) and "tank" or "melee" -- Presencia de escarcha
    end
    return "melee"
end

WA.miRol = "UNKNOWN"
function WA.MiRol() return WA.miRol end

local function revisarRol()
    local nuevo = WA.CalcularRol()
    if nuevo and nuevo ~= WA.miRol then
        WA.miRol = nuevo
        if _G.Merfin and _G.Merfin.__pwm then _G.Merfin.myRole = nuevo end
        if WeakAuras and WeakAuras.ScanEvents then
            WeakAuras.ScanEvents("PWM_ROL", nuevo)
            if _G.Merfin and _G.Merfin.__pwm then
                WeakAuras.ScanEvents("WA_MERFIN_BACKEND", "ROLE_CHANGE", nuevo)
            end
        end
    end
end

-- ------------------------------------------------------------ crecimiento de grupos dinámicos
-- Se usan en "Crecimiento personalizado": function(newPositions, activeRegions) ... end

local function tamRegion(r, w, h)
    if r and r.region then
        if r.region.SetRegionWidth then r.region:SetRegionWidth(w) end
        if r.region.SetRegionHeight then r.region:SetRegionHeight(h) end
    end
end

local function opcionesAbiertas()
    return WeakAuras and WeakAuras.IsOptionsOpen and WeakAuras.IsOptionsOpen()
end

-- Fila centrada. tam = { w = , h = }
function WA.FilaCentrada(pos, regiones, sep, tam, maximo)
    local n = #regiones
    if maximo and opcionesAbiertas() then n = min(n, maximo) end
    local ancho = n * tam.w + max(0, n - 1) * sep
    local x0 = (tam.w - ancho) / 2
    for i = 1, n do
        tamRegion(regiones[i], tam.w, tam.h)
        pos[i] = { x0 + (i - 1) * (tam.w + sep), 0 }
    end
end

-- Dos filas hacia abajo, cada una centrada y con su tamaño: tams = { {w,h}, {w,h} }
function WA.DosFilas(pos, regiones, sep, tams, porFila, maximo)
    local total = min(#regiones, maximo or #regiones)
    local enPrimera = min(porFila, total)
    local enSegunda = min(porFila, total - enPrimera)
    local t1, t2 = tams[1], tams[2]
    for i = 1, total do
        if i <= porFila * 2 then
            local fila = i <= porFila and 1 or 2
            local col = (i - 1) % porFila
            local t, cuantos = (fila == 1) and t1 or t2, (fila == 1) and enPrimera or enSegunda
            local paso = t.w + sep
            local x = col * paso - (cuantos - 1) * paso / 2
            local y = fila == 1 and 0 or -(t1.h + sep)
            tamRegion(regiones[i], t.w, t.h)
            pos[i] = { x, y }
        end
    end
end

-- Rejilla que crece hacia arriba; tam = número o { normal, pantalla 1440p+ }
function WA.RejillaArriba(pos, regiones, sep, porFila, tam, maximo)
    if type(tam) == "table" then tam = pantallaGrande() and (tam[2] or tam[1]) or tam[1] end
    local total = min(#regiones, maximo or #regiones)
    local paso = tam + sep
    for i = 1, total do
        local fila = floor((i - 1) / porFila)
        local col = (i - 1) % porFila
        local enFila = min(porFila, total - fila * porFila)
        tamRegion(regiones[i], tam, tam)
        pos[i] = { col * paso - (enFila - 1) * paso / 2, fila * paso }
    end
end

-- Círculo: radio en píxeles, ángulo inicial en grados (0 = arriba)
function WA.Circulo(pos, regiones, radio, anguloInicial)
    local n = #regiones
    for i = 1, n do
        local a = math.rad((anguloInicial or 0) + (i - 1) * 360 / max(n, 1))
        pos[i] = { radio * math.sin(a), radio * math.cos(a) }
    end
end

-- ------------------------------------------------------------ anti-recorte de DoTs
-- true si ya es seguro relanzar: el debufo propio falta o caduca antes de que acabe
-- lo que estás haciendo (lanzamiento, canalización o tiempo global) más el lanzamiento.
local function buscarDebufo(unidad, ids)
    for _, id in ipairs(ids) do
        local nombre = GetSpellInfo(id)
        if nombre then
            local _, _, _, _, _, _, expira, origen = UnitDebuff(unidad, nombre)
            if expira and origen == "player" then return nombre, expira end
        end
    end
end

function WA.SeguroRelanzar(unidad, ids, conLanzamiento)
    if not UnitExists(unidad) then return nil end
    local nombre, expira = buscarDebufo(unidad, ids)
    if not nombre then return true end
    local ahora = GetTime()
    local queda = expira - ahora
    local lanz = 0
    if conLanzamiento then
        local _, _, _, _, _, _, ms = GetSpellInfo(nombre)
        lanz = (ms or 0) / 1000
    end
    local _, _, _, _, _, finLanz = UnitCastingInfo("player")
    if finLanz then return lanz + (finLanz / 1000 - ahora) > queda end
    local canal, _, _, _, inicioC, finC = UnitChannelInfo("player")
    if finC then
        local restante = finC / 1000 - ahora
        -- Drenar alma: basta con esperar al siguiente tic (5 tics)
        if miClase == "WARLOCK" and canal == GetSpellInfo(47855) then
            local tic = (finC - inicioC) / 1000 / 5
            restante = restante % tic
        end
        return lanz + restante > queda
    end
    local inicioGCD, durGCD = GetSpellCooldown(61304)
    local gcd = (inicioGCD and inicioGCD > 0) and (inicioGCD + durGCD - ahora) or 0
    return lanz + gcd > queda
end

-- Versión para disparadores personalizados con estados (allstates)
function WA.EstadoRelanzar(estados, unidad, ids, conLanzamiento)
    local seguro = WA.SeguroRelanzar(unidad, ids, conLanzamiento)
    local e = estados[""]
    if seguro and not (e and e.show) then
        estados[""] = { show = true, changed = true }
        return true
    elseif not seguro and e and e.show then
        e.show = false
        e.changed = true
        return true
    end
end

-- ------------------------------------------------------------ botones pulsables sobre auras
-- WA.Boton(aura_env, "NombreUnico", "spell"|"item"|"macro", valor)
function WA.Boton(env, nombreGlobal, tipo, valor)
    if not env or opcionesAbiertas() or InCombatLockdown() then return end
    local region = WeakAuras.GetRegion(env.id, env.cloneId)
    if not region then return end
    local b = env.button
    if not b then
        b = CreateFrame("Button", nombreGlobal, region, "SecureActionButtonTemplate")
        env.button = b
    end
    b:SetParent(region)
    b:ClearAllPoints()
    b:SetAllPoints(region)
    b:RegisterForClicks("AnyUp")
    b:SetAttribute("type", tipo)
    b:SetAttribute("spell", nil); b:SetAttribute("item", nil); b:SetAttribute("macrotext", nil)
    if tipo == "macro" then
        b:SetAttribute("macrotext", valor)
    elseif tipo == "item" then
        b:SetAttribute("item", type(valor) == "number" and ("item:" .. valor) or valor)
    elseif tipo == "spell" then
        b:SetAttribute("spell", type(valor) == "number" and GetSpellInfo(valor) or valor)
    end
    b:Show()
end

-- Alterna un estado visible al recibir 'evento' (útil para menús abiertos desde un botón)
function WA.Alternar(env, evento, estados, e, duracion)
    local ahora = GetTime()
    if e == "DROPDOWN_MENU_INITIALIZED" then
        env.menuCerrado = ahora
        return
    end
    if not env.menuCerrado or ahora - env.menuCerrado <= 0.1 or e ~= evento then return end
    if env.ultimo and ahora - env.ultimo < 0.5 then return end
    env.ultimo = ahora
    local s = estados[""]
    if s and s.show then
        s.show = false
        s.changed = true
    else
        duracion = duracion or 10
        estados[""] = { show = true, changed = true, progressType = "timed",
                        duration = duracion, expirationTime = ahora + duracion, autoHide = true }
    end
    return true
end

function WA.AbrirWeakAuras()
    if WeakAuras and WeakAuras.OpenOptions then WeakAuras.OpenOptions() end
end

-- ------------------------------------------------------------ compatibilidad con auras de Merfin
-- Mismos nombres públicos que usan sus auras; la implementación es la de arriba.
function WA:ActivarMerfin()
    if IsAddOnLoaded("MerfinPlus") or (_G.Merfin and not _G.Merfin.__pwm) then return false end
    local M = _G.Merfin or { __pwm = true }
    _G.Merfin = M
    M.myClass = miClase
    M.myRole = WA.miRol
    M.Round = WA.Redondear
    M.GetIconCropped = function(icono, tam, ruta) return WA.Icono(icono, tam, ruta) end
    M.GetShortColoredName = WA.NombreCorto
    M.GetMyRole = function() return WA.miRol end
    M.SetButtonTemplate = function(env, nombre, tipo, valor) return WA.Boton(env, nombre, tipo, valor) end
    M.DropdownMenuState = function(env, ev, estados, e) return WA.Alternar(env, ev, estados, e) end
    M.CenteredHorizontal = WA.FilaCentrada
    M.GridDown = WA.DosFilas
    M.GridUp = WA.RejillaArriba
    M.AnticlipCheck = function(estados, unidad, ids, conLanz) return WA.EstadoRelanzar(estados, unidad, ids, conLanz) end
    return true
end

function WA:Iniciar()
    if PWM.db.wa.merfin then self.merfinActivo = self:ActivarMerfin() end
end

function WA:AlEntrar()
    revisarRol()
    for _, ev in ipairs({ "PLAYER_TALENT_UPDATE", "ACTIVE_TALENT_GROUP_CHANGED", "UPDATE_SHAPESHIFT_FORM", "CHARACTER_POINTS_CHANGED" }) do
        PWM:On(ev, function() PWM.Despues(0.5, revisarRol) end)
    end
end
