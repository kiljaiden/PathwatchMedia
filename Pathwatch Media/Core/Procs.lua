-- Pathwatch Media · Narrador de procs: solo la voz.
-- Los destellos en pantalla son de Wargames Rotation Helper; aquí se dice el proc en voz alta.
local _, PWM = ...
local P = PWM:Modulo("Procs")

-- id del beneficio, frase; forma, color y lado quedan de la 3.x (sin uso); pilas = acumulaciones mínimas
P.LISTA = {
    MAGE = {
        { id = 48108, voz = "Pirotecnia", forma = "Llamas", color = { 1, 0.45, 0.1 }, lado = "ambos" },
        { id = 44401, voz = "Proyectiles", forma = "MediaLuna", color = { 0.75, 0.45, 1 }, lado = "izq" },
        { id = 57761, voz = "Congelacion", forma = "MediaLuna", color = { 0.4, 0.75, 1 }, lado = "der" },
    },
    PALADIN = {
        { id = 59578, voz = "ArteGuerra", forma = "MediaLuna", color = { 1, 0.85, 0.35 }, lado = "ambos" },
        { id = 54149, voz = "Instantaneo", forma = "Runas", color = { 1, 0.95, 0.6 }, lado = "arriba" },
    },
    SHAMAN = {
        { id = 53817, voz = "Voragine", forma = "Rayo", color = { 0.35, 0.65, 1 }, lado = "ambos", pilas = 5 },
    },
    DRUID = {
        { id = 48517, voz = "EclipseSolar", forma = "MediaLuna", color = { 1, 0.7, 0.2 }, lado = "izq" },
        { id = 48518, voz = "EclipseLunar", forma = "MediaLuna", color = { 0.55, 0.65, 1 }, lado = "der" },
    },
    WARLOCK = {
        { id = 17941, voz = "Ocaso", forma = "MediaLuna", color = { 0.7, 0.3, 1 }, lado = "ambos" },
        { id = 34936, voz = "Contragolpe", forma = "Llamas", color = { 1, 0.35, 0.15 }, lado = "izq" },
        { id = 63167, voz = "Diezmar", forma = "Garras", color = { 0.9, 0.3, 0.1 }, lado = "der" },
        { id = 71165, voz = "Nucleo", forma = "Llamas", color = { 1, 0.55, 0.1 }, lado = "der" },
    },
    DEATHKNIGHT = {
        { id = 59052, voz = "Niebla", forma = "MediaLuna", color = { 0.6, 0.85, 1 }, lado = "izq" },
        { id = 51124, voz = "MaquinaMatar", forma = "Garras", color = { 0.7, 0.9, 1 }, lado = "der" },
    },
    WARRIOR = {
        { id = 52437, voz = "MuerteSubita", forma = "Garras", color = { 1, 0.25, 0.2 }, lado = "ambos" },
        { id = 46916, voz = "Golpe", forma = "MediaLuna", color = { 1, 0.6, 0.2 }, lado = "ambos" },
    },
    HUNTER = {
        { id = 56453, voz = "Carga2", forma = "Garras", color = { 0.5, 1, 0.4 }, lado = "ambos" },
    },
    PRIEST = {
        { id = 33151, voz = "Luz", forma = "Runas", color = { 1, 1, 0.75 }, lado = "arriba" },
    },
}

local _, clase = UnitClass("player")
local activos = {}   -- [id] = true mientras dura

local function revisar()
    local db = PWM.db.procs
    if not db.activa then return end
    for _, p in ipairs(P.LISTA[clase] or {}) do
        if p.nombre and not db.apagados[p.id] then
            local nombre, _, _, pilas = UnitBuff("player", p.nombre)
            local ahora = nombre and (not p.pilas or (pilas or 0) >= p.pilas)
            if ahora and not activos[p.id] then
                activos[p.id] = true
                PWM.Voz:Decir(p.voz)
            elseif not ahora and activos[p.id] then
                activos[p.id] = nil
            end
        end
    end
end

function P:Probar()
    local lista = P.LISTA[clase] or P.LISTA.MAGE
    for i, p in ipairs(lista) do
        PWM.Despues((i - 1) * 1.6, function() PWM.Voz:Decir(p.voz) end)
    end
end

function P:AlEntrar()
    for _, lista in pairs(P.LISTA) do
        for _, p in ipairs(lista) do p.nombre = GetSpellInfo(p.id) end
    end
    PWM:On("UNIT_AURA", function(_, unidad) if unidad == "player" then revisar() end end)
    revisar()
end
