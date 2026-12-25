-- Pathwatch Media · letras del juego (interfaz, nombres y daño). La del chat es de Centinela.
local _, PWM = ...
local F = PWM:Modulo("Fuentes")
local LSM = PWM.LSM

local originales = {}   -- [objeto] = { ruta, tamaño, contorno }

local function ruta(nombre)
    return nombre and LSM:Fetch("font", nombre, true)
end

-- Recorre todos los objetos de letra globales (GameFontNormal, SystemFont_*, etc.)
local function objetosDeLetra()
    local lista = {}
    for _, v in pairs(_G) do
        if type(v) == "table" and type(rawget(v, 0)) == "userdata" and type(v.GetObjectType) == "function" then
            local ok, tipo = pcall(v.GetObjectType, v)
            if ok and tipo == "Font" then lista[#lista + 1] = v end
        end
    end
    return lista
end

function F:AplicarInterfaz()
    local db = PWM.db.fuentes
    local r = ruta(db.interfaz)
    if not db.activa or not r then return end
    local escala = db.escala or 1
    for _, obj in ipairs(objetosDeLetra()) do
        local orig = originales[obj]
        if not orig then
            local p, t, c = obj:GetFont()
            if p and t then
                orig = { p, t, c }
                originales[obj] = orig
            end
        end
        if orig then
            local contorno = db.contorno
            if contorno == "" or contorno == nil then contorno = orig[3]
            elseif contorno == "NINGUNO" then contorno = "" end
            obj:SetFont(r, math.floor(orig[2] * escala + 0.5), contorno)
        end
    end
end

-- Nombres sobre las cabezas y números de daño: el juego los lee al entrar al mundo,
-- por eso se fijan al cargar el addon y piden volver a entrar con el personaje.
function F:AplicarGlobales()
    local db = PWM.db.fuentes
    if not db.activa then return end
    local rn, rd = ruta(db.nombres), ruta(db.dano)
    if rn then UNIT_NAME_FONT = rn; NAMEPLATE_FONT = rn end
    if rd then DAMAGE_TEXT_FONT = rd end
    local ri = ruta(db.interfaz)
    if ri then STANDARD_TEXT_FONT = ri end
end

function F:Aplicar()
    self:AplicarInterfaz()
end

function F:Iniciar()
    -- Las letras propias ya están registradas (Registro va antes en el .toc)
    self:AplicarGlobales()
end

function F:AlEntrar()
    self:Aplicar()
    -- Interfaces de Blizzard que se cargan más tarde (subasta, talentos...)
    PWM:On("ADDON_LOADED", function(_, cual)
        if cual and cual:find("^Blizzard_") then F:AplicarInterfaz() end
    end)
end
