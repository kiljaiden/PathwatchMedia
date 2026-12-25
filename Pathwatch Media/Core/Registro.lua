-- Pathwatch Media · registro de medios en LibSharedMedia
local _, PWM = ...
local R = PWM:Modulo("Registro")
local LSM = PWM.LSM

-- Tipos: clave interna -> tipo de LibSharedMedia y carpeta en Personal\
R.TIPOS = {
    fuente = { lsm = "font", carpeta = "Fuentes", texto = "Letra" },
    sonido = { lsm = "sound", carpeta = "Sonidos", texto = "Sonido" },
    barra  = { lsm = "statusbar", carpeta = "Barras", texto = "Barra" },
    fondo  = { lsm = "background", carpeta = "Fondos", texto = "Fondo" },
    borde  = { lsm = "border", carpeta = "Bordes", texto = "Borde" },
}
R.ORDEN = { "fuente", "barra", "fondo", "borde", "sonido" }

R.propios = {}      -- [tipoLSM][nombre] = true  (todo lo que registra este addon)
R.voces = {}        -- [voz][clave] = { nombre LSM, ruta, texto, categoría }

local function registrar(tipoLSM, nombre, ruta)
    local mask = tipoLSM == "font" and LSM.LOCALE_BIT_western or nil
    LSM:Register(tipoLSM, nombre, ruta, mask)
    R.propios[tipoLSM] = R.propios[tipoLSM] or {}
    R.propios[tipoLSM][nombre] = true
end

-- ------------------------------------------------------------ medios personales
-- Personal\MisMedios.lua llama a estas funciones al cargar; se registran en Iniciar.
local pendientes = {}
R.desdeArchivo = pendientes
PWM.Mis = {}
for clave in pairs(R.TIPOS) do
    local tipo = clave
    PWM.Mis[clave:gsub("^%l", string.upper)] = function(archivo, nombre)
        if type(archivo) ~= "string" or archivo == "" then return end
        pendientes[#pendientes + 1] = { tipo, archivo, nombre }
    end
end

-- Ruta completa de un archivo personal (acepta subcarpetas con / o \)
function R:RutaPersonal(tipo, archivo)
    return PWM.ruta .. "Personal\\" .. R.TIPOS[tipo].carpeta .. "\\" .. archivo:gsub("/", "\\")
end

function R:NombrePersonal(tipo, archivo, nombre)
    if nombre and nombre ~= "" then return nombre end
    return (archivo:match("([^\\/]+)$") or archivo):gsub("%.%w+$", "")
end

function R:RegistrarPersonal(tipo, archivo, nombre)
    if not R.TIPOS[tipo] then return end
    nombre = self:NombrePersonal(tipo, archivo, nombre)
    registrar(R.TIPOS[tipo].lsm, nombre, self:RutaPersonal(tipo, archivo))
    return nombre
end

-- ------------------------------------------------------------ catálogo propio
function R:Iniciar()
    local db = PWM.db
    local c = PWM.Catalogo
    local p = db.prefijo or ""
    local reg = db.registrar

    if reg.fuentes then
        for _, f in ipairs(c.fuentes) do registrar("font", p .. f[2], PWM.Archivo("Media/Fuentes/" .. f[1])) end
    end
    if reg.barras then
        for _, f in ipairs(c.barras) do registrar("statusbar", p .. f[2], PWM.Archivo("Media/" .. f[1])) end
    end
    if reg.fondos then
        for _, f in ipairs(c.fondos) do registrar("background", p .. f[2], PWM.Archivo("Media/" .. f[1])) end
    end
    if reg.bordes then
        for _, f in ipairs(c.bordes) do registrar("border", p .. f[2], PWM.Archivo("Media/" .. f[1])) end
    end
    if reg.alertas then
        for _, f in ipairs(c.alertas) do registrar("sound", p .. "Alerta: " .. f[2], PWM.Archivo("Media/" .. f[1])) end
    end

    -- Colección Wargames (antes en Wargames Suite): nombres de siempre, "Pathwatch ..."
    local cw = PWM.CatalogoWargames
    if reg.wargames and cw then
        for _, tipo in ipairs({ "statusbar", "background", "border", "sound" }) do
            for _, f in ipairs(cw[tipo]) do registrar(tipo, "Pathwatch " .. f[2], PWM.Archivo("Media/Wargames/" .. f[1])) end
        end
        for _, e in ipairs(cw.extra) do registrar(e[1], "Pathwatch " .. e[2], e[3]) end
    end

    -- Voces: siempre se conocen (las usan la cuenta atrás, los procs y los avisos);
    -- solo se publican en LibSharedMedia las que el usuario elige.
    for _, voz in ipairs(c.voces) do
        R.voces[voz] = {}
        local publicar = reg.voces == "ambas" or reg.voces == voz
        for _, fr in ipairs(c.frases) do
            local cat, clave, texto = fr[1], fr[2], fr[3]
            local ruta = PWM.Archivo("Media/Sonidos/Voz/" .. voz .. "/" .. clave .. ".wav")
            local nombre = p .. voz .. ": " .. texto
            R.voces[voz][clave] = { nombre = nombre, ruta = ruta, texto = texto, cat = cat }
            if publicar then registrar("sound", nombre, ruta) end
        end
    end

    -- Personales: los del archivo y los añadidos desde el juego
    for _, m in ipairs(pendientes) do self:RegistrarPersonal(m[1], m[2], m[3]) end
    for _, m in ipairs(db.personal) do self:RegistrarPersonal(m.tipo, m.archivo, m.nombre) end
end

function R:EsPropio(tipoLSM, nombre)
    return R.propios[tipoLSM] and R.propios[tipoLSM][nombre]
end

-- Añadir desde el juego (queda guardado y se registra en cada carga)
function R:Anadir(tipo, archivo, nombre)
    archivo = archivo and archivo:gsub("^%s+", ""):gsub("%s+$", "")
    if not R.TIPOS[tipo] or not archivo or archivo == "" then return end
    nombre = self:NombrePersonal(tipo, archivo, nombre)
    for _, m in ipairs(PWM.db.personal) do
        if m.tipo == tipo and m.nombre == nombre then
            m.archivo = archivo
            return self:RegistrarPersonal(tipo, archivo, nombre)
        end
    end
    table.insert(PWM.db.personal, { tipo = tipo, archivo = archivo, nombre = nombre })
    return self:RegistrarPersonal(tipo, archivo, nombre)
end

function R:Quitar(indice)
    table.remove(PWM.db.personal, indice)
end
