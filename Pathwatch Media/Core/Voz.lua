-- Pathwatch Media · voces y Narrador (voz de la cuenta atrás que lanzan otros)
local _, PWM = ...
local V = PWM:Modulo("Voz")
local LSM = PWM.LSM

-- Reproduce un archivo o un sonido de LibSharedMedia por nombre
function PWM:Sonar(nombreOruta)
    if not nombreOruta or nombreOruta == "" then return end
    local ruta = nombreOruta
    if not ruta:find("\\") then ruta = LSM:Fetch("sound", nombreOruta, true) or nombreOruta end
    if PWM.UI and PWM.UI.Pulso then PWM.UI.Pulso() end
    if PWM.Mezclador and PWM.Mezclador.Bajar then PWM.Mezclador:Bajar() end
    return PlaySoundFile(ruta, PWM.db and PWM.db.canal or "Master")
end

-- Dice una frase del paquete de voces: clave del catálogo (p. ej. "AddsPronto")
function V:Decir(clave, voz)
    if not clave or clave == "" then return end
    voz = voz or PWM.db.voz
    local tabla = PWM.Registro.voces[voz] or PWM.Registro.voces.Laura
    local f = tabla and tabla[clave]
    if not f then
        -- también se acepta el texto visible ("Esbirros pronto")
        for _, e in pairs(tabla or {}) do
            if e.texto:lower() == clave:lower() then f = e break end
        end
    end
    if f then return PWM:Sonar(f.ruta) end
end

function V:Ruta(clave, voz)
    local tabla = PWM.Registro.voces[voz or PWM.db.voz]
    return tabla and tabla[clave] and tabla[clave].ruta
end

-- ------------------------------------------------------------ Narrador: voz de la cuenta atrás de otros
-- Pathwatch Media no lanza pulls ni pone números en pantalla (eso es de Centinela y de Pathwatch Raid Tools):
-- solo escucha la cuenta atrás que llega por la banda y la dice con la voz elegida.
-- Modo "auto": calla si hay cargado un boss mod que ya dice la cuenta atrás con voz.
V.HABLAN = { "Centinela_BossMods", "DBM-Core", "BigWigs" }

function V:OtroHabla()
    for _, a in ipairs(V.HABLAN) do if IsAddOnLoaded(a) then return a end end
end

function V:DebeHablar()
    local c = PWM.db.cuenta
    if not c.activa or c.modo == "nunca" then return false end
    if c.modo == "auto" and V:OtroHabla() then return false end
    return true
end

local tareas = {}
local function limpiar()
    for _, t in ipairs(tareas) do PWM.Cancelar(t) end
    wipe(tareas)
end

function V:Cuenta(segundos, prueba)
    limpiar()
    local c = PWM.db.cuenta
    if not prueba and not V:DebeHablar() then return end
    if not segundos or segundos <= 0 then return end
    local desde = math.min(c.desde or 5, 10)
    for n = 1, desde do
        if segundos - n >= 0 then
            tareas[#tareas + 1] = PWM.Despues(segundos - n, function() V:Decir(tostring(n)) end)
        end
    end
    tareas[#tareas + 1] = PWM.Despues(segundos, function()
        if c.alFinal ~= "" then V:Decir(c.alFinal) end
    end)
end

-- Prueba local (no envía nada a la banda)
function V:Probar(segundos) self:Cuenta(segundos or 6, true) end

local ultimo = 0
local function recibido(seg)
    -- DBM, BigWigs y Centinela pueden llegar a la vez: se ignora el duplicado
    if GetTime() - ultimo < 0.5 and seg ~= 0 then return end
    ultimo = GetTime()
    if seg == 0 then
        if #tareas > 0 then V:Decir("Cancelado") end
        limpiar()
    else
        V:Cuenta(seg)
    end
end

function V:Iniciar()
    PWM:On("CHAT_MSG_ADDON", function(_, prefijo, msg)
        if prefijo == "D4" then
            local s = msg:match("^PT\t(%d+)")
            if s then recibido(tonumber(s)) end
        elseif prefijo == "DBMv4-PT" then
            local s = msg:match("^(%d+)")
            if s then recibido(tonumber(s)) end
        elseif prefijo == "CentinelaBM" then
            local s = msg:match("^PT\t(%d+)")
            if s then recibido(tonumber(s)) end
        elseif prefijo == "BigWigs" then
            local s = msg:match("[Pp]ull%D*(%d+)")
            if s then recibido(tonumber(s)) end
        end
    end)
end
