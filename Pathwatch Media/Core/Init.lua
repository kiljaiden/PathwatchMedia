-- Pathwatch Media · núcleo
-- Copyright (c) 2026 Don Arequipa - Líder de la Comunidad Wargames. Todos los derechos reservados.
local NOMBRE, PWM = ...
_G.PathwatchMedia = PWM

PWM.nombre = NOMBRE
PWM.version = GetAddOnMetadata(NOMBRE, "Version") or "3"
PWM.ruta = "Interface\\AddOns\\" .. NOMBRE .. "\\"
PWM.LSM = LibStub("LibSharedMedia-3.0")

-- Ajustes por defecto (cuenta entera)
PWM.defecto = {
    prefijo = "PW ",
    registrar = { fuentes = true, barras = true, fondos = true, bordes = true, alertas = true, voces = "ambas", wargames = true },
    canal = "Master",
    voz = "Laura",
    favoritos = {},
    personal = {},          -- medios añadidos desde el juego: { tipo, archivo, nombre }
    minimapa = { angulo = 200, oculto = false },
    ventana = {},
    -- Narrador: pone voz a la cuenta atrás que lanzan otros (DBM, BigWigs, Centinela, PRT) y a tus procs
    cuenta = { activa = true, desde = 5, alFinal = "Pull", modo = "auto" },
    fuentes = { activa = false, interfaz = nil, escala = 1, contorno = "", nombres = nil, dano = nil },
    procs = { activa = true, apagados = {} },
    eventos = {},           -- [clave] = { on = bool, sonido = "nombre LSM" o "voz:Clave" }
    mezclador = { perfiles = {}, actual = nil, auto = false, enBanda = "Banda", fuera = "Normal", bajarMusica = false },
    kits = {},              -- combinaciones del Taller: { nombre, letra, tam, barra, fondo, borde, grosor, sonido, color }
    taller = {},
    letra = {},             -- letra común de los addons de la comunidad (Core/Letra.lua)
    avisos = { noLiberes = true, piedra = true, piedraUmbral = 35, agro = true, senal = true, escudo = true,
               marca = true, pestilencia = true, consumibles = true, reparar = true },
    wa = { merfin = true },
}

local function rellenar(dest, orig)
    for k, v in pairs(orig) do
        if type(v) == "table" then
            if type(dest[k]) ~= "table" then dest[k] = {} end
            rellenar(dest[k], v)
        elseif dest[k] == nil then
            dest[k] = v
        end
    end
end

-- ------------------------------------------------------------ eventos
local marco = CreateFrame("Frame")
PWM.marco = marco
local oyentes = {}

function PWM:On(evento, fn)
    if not oyentes[evento] then
        oyentes[evento] = {}
        marco:RegisterEvent(evento)
    end
    table.insert(oyentes[evento], fn)
end

marco:SetScript("OnEvent", function(_, evento, ...)
    local lista = oyentes[evento]
    if not lista then return end
    for i = 1, #lista do
        local ok, err = pcall(lista[i], evento, ...)
        if not ok then geterrorhandler()(err) end
    end
end)

-- ------------------------------------------------------------ temporizadores
local tareas = {}
local reloj = CreateFrame("Frame")
reloj:Hide()
reloj:SetScript("OnUpdate", function(self)
    local ahora = GetTime()
    for i = #tareas, 1, -1 do
        local t = tareas[i]
        if ahora >= t.cuando then
            if t.cada then t.cuando = ahora + t.cada else table.remove(tareas, i) end
            local ok, err = pcall(t.fn)
            if not ok then geterrorhandler()(err) end
        end
    end
    if #tareas == 0 then self:Hide() end
end)

-- Ejecuta fn dentro de 'seg' segundos. Devuelve una tarea que se puede cancelar.
function PWM.Despues(seg, fn)
    local t = { cuando = GetTime() + seg, fn = fn }
    table.insert(tareas, t)
    reloj:Show()
    return t
end

function PWM.Cada(seg, fn)
    local t = { cuando = GetTime() + seg, cada = seg, fn = fn }
    table.insert(tareas, t)
    reloj:Show()
    return t
end

function PWM.Cancelar(t)
    for i = #tareas, 1, -1 do
        if tareas[i] == t then table.remove(tareas, i) end
    end
end

-- ------------------------------------------------------------ utilidades
function PWM:Print(...)
    DEFAULT_CHAT_FRAME:AddMessage("|cffe8a33dPathwatch Media|r: " .. strjoin(" ", tostringall(...)))
end

function PWM.Archivo(rel)
    return PWM.ruta .. (rel:gsub("/", "\\"))
end

-- Módulos: cada uno puede tener :Iniciar() (con la base de datos ya cargada)
PWM.modulos = {}
function PWM:Modulo(nombre)
    local m = { nombre = nombre }
    self.modulos[#self.modulos + 1] = m
    self[nombre] = m
    return m
end

PWM:On("ADDON_LOADED", function(_, cual)
    if cual ~= NOMBRE then return end
    PWMediaDB = PWMediaDB or {}
    -- de la 3.x a la 4.0: el chat es de Centinela y los destellos de procs de Wargames Rotation Helper
    if (PWMediaDB.esquema or 3) < 4 then
        PWMediaDB.chat = nil
        if PWMediaDB.fuentes then PWMediaDB.fuentes.chat = nil end
        if PWMediaDB.procs then
            PWMediaDB.procs.destello, PWMediaDB.procs.voz = nil, nil
            PWMediaDB.procs.escala, PWMediaDB.procs.alfa, PWMediaDB.procs.distancia = nil, nil, nil
        end
        if PWMediaDB.cuenta then PWMediaDB.cuenta.enviarDBM, PWMediaDB.cuenta.mensaje = nil, nil end
        PWMediaDB.esquema = 4
    end
    rellenar(PWMediaDB, PWM.defecto)
    PWM.db = PWMediaDB
    if PWM.Letra then PWM.Letra:Init(function() return PWM.db.letra end) end
    for _, m in ipairs(PWM.modulos) do
        if m.Iniciar then
            local ok, err = pcall(m.Iniciar, m)
            if not ok then geterrorhandler()(err) end
        end
    end
end)

PWM:On("PLAYER_LOGIN", function()
    for _, m in ipairs(PWM.modulos) do
        if m.AlEntrar then
            local ok, err = pcall(m.AlEntrar, m)
            if not ok then geterrorhandler()(err) end
        end
    end
end)

-- ------------------------------------------------------------ comandos
SLASH_PATHWATCHMEDIA1 = "/pwm"
SLASH_PATHWATCHMEDIA2 = "/pwmedia"
SlashCmdList.PATHWATCHMEDIA = function(txt)
    local cmd, resto = (txt or ""):match("^%s*(%S*)%s*(.-)%s*$")
    cmd = cmd:lower()
    if cmd == "decir" or cmd == "voz" then
        PWM.Voz:Decir(resto)
    elseif cmd == "procs" then
        PWM.Procs:Probar()
    elseif cmd == "mezcla" or cmd == "perfil" then
        if resto == "" then PWM.UI:Mostrar("mezclador") else PWM.Mezclador:Aplicar(resto, true) end
    elseif cmd == "minimapa" then
        PWM.db.minimapa.oculto = not PWM.db.minimapa.oculto
        PWM.Minimapa:Actualizar()
    elseif cmd == "ayuda" then
        PWM:Print("/pwm — abre el estudio · /pwm <página> (explorador, taller, voces, narrador, eventos, mezclador, letras...) · " ..
            "/pwm decir <clave> — dice una frase · /pwm procs — prueba las voces de tus procs · " ..
            "/pwm mezcla <perfil> — pone un perfil de sonido · /pwm minimapa — muestra u oculta el botón")
    else
        PWM.UI:Alternar(cmd ~= "" and cmd or nil)
    end
end
