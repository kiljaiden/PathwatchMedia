-- Pathwatch Media · recordatorios con voz
local _, PWM = ...
local A = PWM:Modulo("Avisos")

local _, clase = UnitClass("player")
local ultimo = {}

-- Dice la frase como mucho una vez cada 'espera' segundos
local function decir(clave, espera)
    local ahora = GetTime()
    if ultimo[clave] and ahora - ultimo[clave] < (espera or 8) then return end
    ultimo[clave] = ahora
    PWM.Voz:Decir(clave)
end

local function enGrupo()
    return GetNumRaidMembers() > 0 or GetNumPartyMembers() > 0
end

local function unidadesGrupo()
    local l = { "player" }
    local n = GetNumRaidMembers()
    if n > 0 then
        for i = 1, n do l[#l + 1] = "raid" .. i end
    else
        for i = 1, GetNumPartyMembers() do l[#l + 1] = "party" .. i end
    end
    return l
end

-- Alguien del grupo tiene mi beneficio 'nombre'
local function alguienConMiBufo(nombre)
    for _, u in ipairs(unidadesGrupo()) do
        local _, _, _, _, _, _, _, origen = UnitBuff(u, nombre)
        if origen == "player" then return true end
    end
end

local function conozco(id)
    local nombre = GetSpellInfo(id)
    return nombre and GetSpellInfo(nombre) ~= nil, nombre
end

-- Piedras de salud (todas las versiones hasta Rasganorte)
local PIEDRAS = { 36892, 36893, 36894, 36889, 36890, 36891, 22103, 22104, 22105, 19004, 19005, 19006, 19007,
                  19008, 19009, 19010, 19011, 19012, 19013, 9421, 5509, 5510, 5511, 5512 }

local function tengoPiedraLista()
    for _, id in ipairs(PIEDRAS) do
        if GetItemCount(id) > 0 then
            local inicio = GetItemCooldown(id)
            return inicio == 0
        end
    end
end

-- Frascos de Rasganorte y Frasco del Norte
local FRASCOS = { 53758, 53755, 53760, 54212, 62380, 67016, 67017, 67018, 53752 }

local function revisarConsumibles()
    local comida = GetSpellInfo(57399) -- "Bien alimentado"
    if comida and not UnitBuff("player", comida) then
        decir("Comida", 3)
        PWM.Despues(1.6, function() A:RevisarFrasco() end)
    else
        A:RevisarFrasco()
    end
end

function A:RevisarFrasco()
    for _, id in ipairs(FRASCOS) do
        local n = GetSpellInfo(id)
        if n and UnitBuff("player", n) then return end
    end
    -- dos elixires (de batalla y guardián) también valen: se cuentan beneficios "Elixir"
    local elixires = 0
    for i = 1, 40 do
        local n = UnitBuff("player", i)
        if not n then break end
        if n:find("[Ee]lixir") then elixires = elixires + 1 end
    end
    if elixires < 2 then decir("Frasco", 3) end
end

local function durabilidadMinima()
    local minimo = 1
    for slot = 1, 18 do
        local actual, maximo = GetInventoryItemDurability(slot)
        if actual and maximo and maximo > 0 then minimo = math.min(minimo, actual / maximo) end
    end
    return minimo
end

function A:AlEntrar()
    local db = PWM.db.avisos

    PWM:On("PLAYER_DEAD", function()
        if db.noLiberes and enGrupo() and IsInInstance() then decir("NoLiberes", 5) end
    end)

    PWM:On("UNIT_HEALTH", function(_, u)
        if u ~= "player" or not db.piedra or not UnitAffectingCombat("player") then return end
        local pct = UnitHealth("player") / math.max(1, UnitHealthMax("player")) * 100
        if pct > 0 and pct < db.piedraUmbral and tengoPiedraLista() then decir("UsaPiedra", 12) end
    end)

    PWM:On("UNIT_THREAT_SITUATION_UPDATE", function(_, u)
        if u ~= "player" or not db.agro or not enGrupo() then return end
        local estado = UnitThreatSituation("player")
        local tanque = PWM.WA.miRol == "tank"
        if not tanque and estado == 3 then decir("Agro", 6) end
        if tanque and estado and estado < 2 and UnitAffectingCombat("player") and UnitExists("target")
            and UnitCanAttack("player", "target") then
            decir("SinAgro", 6)
        end
    end)

    PWM:On("READY_CHECK", function()
        if db.consumibles and IsInInstance() then revisarConsumibles() end
    end)

    PWM:On("PLAYER_ENTERING_WORLD", function()
        if db.reparar and IsInInstance() and durabilidadMinima() < 0.3 then
            PWM.Despues(4, function() decir("Reparar", 60) end)
        end
    end)

    -- Cazador: el jefe no tiene Marca del cazador
    if clase == "HUNTER" then
        local marca = GetSpellInfo(53338)
        local avisado = {}
        PWM:On("PLAYER_TARGET_CHANGED", function()
            if not db.marca or not marca or not UnitAffectingCombat("player") then return end
            if UnitClassification("target") == "worldboss" and not UnitDebuff("target", marca) then
                local guid = UnitGUID("target")
                if guid and not avisado[guid] then avisado[guid] = true; decir("Marca", 10) end
            end
        end)
    end

    -- Caballero de la Muerte: Pestilencia fallada
    if clase == "DEATHKNIGHT" then
        local peste = GetSpellInfo(50842)
        local yo = UnitGUID("player")
        PWM:On("COMBAT_LOG_EVENT_UNFILTERED", function(_, _, sub, origen, _, _, _, _, _, _, nombre)
            if sub == "SPELL_MISSED" and origen == yo and nombre == peste and db.pestilencia then
                decir("Pestilencia", 2)
            end
        end)
    end

    -- Paladín: Señal de la Luz y Escudo sagrado puestos en alguien
    if clase == "PALADIN" then
        local sinSenal, sinEscudo = 0, 0
        PWM.Cada(2, function()
            if not UnitAffectingCombat("player") or GetNumRaidMembers() == 0 then
                sinSenal, sinEscudo = 0, 0
                return
            end
            local conoceS, senal = conozco(53563)
            if db.senal and conoceS then
                sinSenal = alguienConMiBufo(senal) and 0 or sinSenal + 2
                if sinSenal >= 6 then decir("Senal", 20) end
            end
            local conoceE, escudo = conozco(53601)
            if db.escudo and conoceE and PWM.WA.miRol == "healer" then
                sinEscudo = alguienConMiBufo(escudo) and 0 or sinEscudo + 2
                if sinEscudo >= 10 then decir("EscudoSagrado", 30) end
            end
        end)
    end
end
