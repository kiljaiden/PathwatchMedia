-- Pathwatch Media · Mezclador
-- Perfiles de sonido del juego de un clic (volúmenes y canales), cambio automático al entrar en banda
-- y, si se quiere, la música baja un momento mientras habla Pathwatch.
local _, PWM = ...
local M = PWM:Modulo("Mezclador")

-- valores: maestro, efectos, música, ambiente (0..1); música, ambiente, voz de errores, sonido en segundo plano (bool)
M.CANALES = {
    { "maestro", "Sound_MasterVolume", "General" },
    { "efectos", "Sound_SFXVolume", "Efectos" },
    { "musica", "Sound_MusicVolume", "Música" },
    { "ambiente", "Sound_AmbienceVolume", "Ambiente" },
}
M.INTERRUPTORES = {
    { "conMusica", "Sound_EnableMusic", "Música encendida" },
    { "conAmbiente", "Sound_EnableAmbience", "Ambiente encendido" },
    { "conErrores", "Sound_EnableErrorSpeech", "Voz de errores («Aún no puedo hacer eso»)" },
    { "fondo", "Sound_EnableSoundWhenGameIsInBG", "Sonido con el juego minimizado" },
}
M.FIJOS = {
    { nombre = "Normal", icono = "Interface\\Icons\\INV_Misc_Ear_Human_01", desc = "Todo como lo trae el juego.",
      maestro = 1, efectos = 1, musica = 0.4, ambiente = 0.6, conMusica = true, conAmbiente = true, conErrores = true, fondo = false },
    { nombre = "Banda", icono = "Interface\\Icons\\Achievement_Dungeon_Icecrown_IcecrownEntrance", desc = "Sin música, ambiente bajo, efectos y voces claros.",
      maestro = 1, efectos = 1, musica = 0, ambiente = 0.25, conMusica = false, conAmbiente = true, conErrores = false, fondo = true },
    { nombre = "Ciudad", icono = "Interface\\Icons\\Spell_Arcane_TeleportDalaran", desc = "Música y ambiente para pasear.",
      maestro = 0.9, efectos = 0.8, musica = 0.6, ambiente = 0.8, conMusica = true, conAmbiente = true, conErrores = true, fondo = false },
    { nombre = "Grabar vídeo", icono = "Interface\\Icons\\INV_Misc_Spyglass_02", desc = "Para grabar: sin música (derechos), sin voz de errores, ambiente suave.",
      maestro = 1, efectos = 0.9, musica = 0, ambiente = 0.45, conMusica = false, conAmbiente = true, conErrores = false, fondo = true },
    { nombre = "Silencio", icono = "Interface\\Icons\\Spell_Holy_Silence", desc = "Solo efectos bajos: para cuando hay gente durmiendo.",
      maestro = 0.35, efectos = 0.6, musica = 0, ambiente = 0, conMusica = false, conAmbiente = false, conErrores = false, fondo = false },
}

local function num(cvar) return tonumber(GetCVar(cvar)) or 0 end
local function bool(cvar) return GetCVar(cvar) == "1" end

-- Estado actual del juego como un perfil
function M:Actual()
    local p = {}
    for _, c in ipairs(M.CANALES) do p[c[1]] = num(c[2]) end
    for _, c in ipairs(M.INTERRUPTORES) do p[c[1]] = bool(c[2]) end
    return p
end

function M:Lista()
    local l = {}
    for _, p in ipairs(M.FIJOS) do l[#l + 1] = p end
    for _, p in ipairs(PWM.db.mezclador.perfiles) do l[#l + 1] = p end
    return l
end

function M:Buscar(nombre)
    nombre = (nombre or ""):lower()
    for _, p in ipairs(self:Lista()) do if p.nombre:lower() == nombre then return p end end
end

function M:Aplicar(nombreOperfil, avisar)
    local p = type(nombreOperfil) == "table" and nombreOperfil or self:Buscar(nombreOperfil)
    if not p then PWM:Print("No hay ningún perfil de sonido llamado «" .. tostring(nombreOperfil) .. "».") return end
    for _, c in ipairs(M.CANALES) do if p[c[1]] then SetCVar(c[2], p[c[1]]) end end
    for _, c in ipairs(M.INTERRUPTORES) do if p[c[1]] ~= nil then SetCVar(c[2], p[c[1]] and "1" or "0") end end
    PWM.db.mezclador.actual = p.nombre
    if avisar then PWM:Print("Perfil de sonido: |cffe8a33d" .. p.nombre .. "|r") end
    if PWM.UI and PWM.UI.Marca then PWM.UI:Marca("mezclador", p.nombre) end
    return true
end

function M:Guardar(nombre)
    nombre = strtrim(nombre or "")
    if nombre == "" then return end
    for _, f in ipairs(M.FIJOS) do if f.nombre:lower() == nombre:lower() then
        PWM:Print("«" .. f.nombre .. "» es un perfil fijo: elige otro nombre.") return end end
    local p = self:Actual()
    p.nombre, p.icono, p.desc = nombre, "Interface\\Icons\\INV_Misc_Note_01", "Perfil tuyo."
    local lista = PWM.db.mezclador.perfiles
    for i, q in ipairs(lista) do if q.nombre:lower() == nombre:lower() then lista[i] = p; return p end end
    lista[#lista + 1] = p
    return p
end

function M:Borrar(nombre)
    local lista = PWM.db.mezclador.perfiles
    for i = #lista, 1, -1 do if lista[i].nombre == nombre then table.remove(lista, i) end end
end

-- ------------------------------------------------------------ bajar la música mientras habla Pathwatch
local bajada, volver
function M:Bajar()
    local db = PWM.db and PWM.db.mezclador
    if not (db and db.bajarMusica) or not bool("Sound_EnableMusic") then return end
    if not bajada then
        bajada = num("Sound_MusicVolume")
        SetCVar("Sound_MusicVolume", bajada * 0.3)
    end
    if volver then PWM.Cancelar(volver) end
    volver = PWM.Despues(2.5, function()
        if bajada then SetCVar("Sound_MusicVolume", bajada) end
        bajada, volver = nil, nil
    end)
end

-- ------------------------------------------------------------ cambio automático al entrar o salir de banda
function M:AlEntrar()
    local db = PWM.db.mezclador
    local enBanda
    local function revisar()
        if not db.auto then return end
        local _, tipo = IsInInstance()
        local ahora = tipo == "raid"
        if ahora ~= enBanda then
            enBanda = ahora
            M:Aplicar(ahora and db.enBanda or db.fuera, true)
        end
    end
    PWM:On("PLAYER_ENTERING_WORLD", revisar)
    PWM:On("ZONE_CHANGED_NEW_AREA", revisar)
    -- por si se cerró el juego con la música bajada
    PWM:On("PLAYER_LOGOUT", function() if bajada then SetCVar("Sound_MusicVolume", bajada) end end)
end
