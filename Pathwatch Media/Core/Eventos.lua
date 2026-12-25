-- Pathwatch Media · Sonidos del juego
-- Un sonido (cualquiera de LibSharedMedia) o una frase del paquete de voces para lo que pasa en el juego.
-- No toca las colas de mazmorra ni de campo de batalla (eso ya lo avisan Centinela y Campañas de Guerra),
-- ni la amenaza (Pathwatch Raid Tools). Todo viene apagado: cada uno enciende lo que quiere.
local _, PWM = ...
local E = PWM:Modulo("Eventos")

-- clave, texto, icono, sonido por defecto ("voz:Clave" = frase del paquete de voces), ayuda
E.LISTA = {
    { "susurro", "Susurro recibido", "Interface\\Icons\\INV_Letter_15", "PW Alerta: Campanilla", "Alguien te susurra (no suena con tus propias respuestas)." },
    { "invitacion", "Invitación a grupo", "Interface\\Icons\\Achievement_GuildPerk_EverybodysFriend", "PW Alerta: Arpa", "Te invitan a un grupo o banda." },
    { "hermandad", "Invitación a hermandad", "Interface\\Icons\\INV_Shirt_GuildTabard_01", "PW Alerta: Cuerno", "Te invitan a una hermandad." },
    { "listo", "Comprobación de banda", "Interface\\RaidFrame\\ReadyCheck-Ready", "voz:Listo", "Cuando alguien lanza la comprobación de banda." },
    { "comercio", "Comercio abierto", "Interface\\Icons\\INV_Misc_Coin_02", "PW Alerta: Moneda", "Se abre la ventana de comercio." },
    { "duelo", "Desafío a duelo", "Interface\\Icons\\Ability_DualWield", "PW Alerta: Tambor", "Alguien te desafía a un duelo." },
    { "resurreccion", "Te ofrecen resurrección", "Interface\\Icons\\Spell_Holy_Resurrection", "PW Alerta: Ascendente", "Un sanador te ofrece resucitar." },
    { "logro", "Logro conseguido", "Interface\\Icons\\Achievement_General", "PW Alerta: Fanfarria", "Al ganar un logro." },
    { "nivel", "Subida de nivel", "Interface\\Icons\\Spell_Holy_SurgeOfLight", "voz:Victoria", "Al subir de nivel." },
    { "epico", "Botín épico o legendario", "Interface\\Icons\\INV_Misc_Gem_Variety_01", "Pathwatch Fanfarria", "Recibes un objeto épico o legendario." },
    { "correo", "Correo nuevo", "Interface\\Icons\\INV_Letter_02", "PW Alerta: Burbuja", "Te llega correo nuevo." },
    { "combate", "Entrar en combate", "Interface\\Icons\\Ability_Warrior_OffensiveStance", "PW Alerta: Latido", "Al entrar en combate." },
    { "fuera", "Salir del combate", "Interface\\Icons\\Ability_Warrior_DefensiveStance", "PW Alerta: Clic", "Al salir del combate." },
    { "nombre", "Te nombran en el chat", "Interface\\Icons\\INV_Misc_Note_02", "PW Alerta: Pitido", "Tu nombre aparece en el chat de hermandad, grupo o banda." },
    { "muerte", "Mueres", "Interface\\Icons\\Ability_Rogue_FeignDeath", "PW Alerta: Descendente", "Cuando muere tu personaje." },
}
E.POR_CLAVE = {}
for _, e in ipairs(E.LISTA) do E.POR_CLAVE[e[1]] = e end

function E:Ajuste(clave)
    local db = PWM.db.eventos
    if not db[clave] then db[clave] = { on = false, sonido = E.POR_CLAVE[clave][4] } end
    return db[clave]
end

-- Hace sonar un nombre de LibSharedMedia o "voz:Clave"
function E.Sonar(nombre)
    if not nombre or nombre == "" then return end
    local clave = nombre:match("^voz:(.+)$")
    if clave then return PWM.Voz:Decir(clave) end
    return PWM:Sonar(nombre)
end

local ultimo = {}
function E:Disparar(clave)
    local a = self:Ajuste(clave)
    if not a.on then return end
    local ahora = GetTime()
    if ultimo[clave] and ahora - ultimo[clave] < 2 then return end
    ultimo[clave] = ahora
    E.Sonar(a.sonido)
end

function E:Probar(clave) E.Sonar(self:Ajuste(clave).sonido) end

function E:AlEntrar()
    local yo = UnitName("player")
    local function on(evento, clave, filtro)
        PWM:On(evento, function(_, ...) if not filtro or filtro(...) then E:Disparar(clave) end end)
    end
    on("CHAT_MSG_WHISPER", "susurro")
    on("PARTY_INVITE_REQUEST", "invitacion")
    on("GUILD_INVITE_REQUEST", "hermandad")
    on("READY_CHECK", "listo", function(quien) return quien ~= yo end)
    on("TRADE_SHOW", "comercio")
    on("DUEL_REQUESTED", "duelo")
    on("RESURRECT_REQUEST", "resurreccion")
    on("ACHIEVEMENT_EARNED", "logro")
    on("PLAYER_LEVEL_UP", "nivel")
    on("PLAYER_REGEN_DISABLED", "combate")
    on("PLAYER_REGEN_ENABLED", "fuera")
    on("PLAYER_DEAD", "muerte")

    -- botín propio épico (a335ee) o legendario (ff8000)
    local function patron(fmt)
        if not fmt then return nil end
        fmt = fmt:gsub("([%^%$%(%)%.%[%]%*%+%-%?])", "%%%1")
        return "^" .. fmt:gsub("%%s", ".+"):gsub("%%d", "%%d+")
    end
    local p1, p2 = patron(LOOT_ITEM_SELF), patron(LOOT_ITEM_SELF_MULTIPLE)
    PWM:On("CHAT_MSG_LOOT", function(_, msg)
        if not msg then return end
        local propio = (p1 and msg:find(p1)) or (p2 and msg:find(p2))
        if propio and (msg:find("|cffa335ee", 1, true) or msg:find("|cffff8000", 1, true)) then E:Disparar("epico") end
    end)

    -- correo: solo cuando pasa de no tener a tener
    local tenia = HasNewMail()
    PWM:On("UPDATE_PENDING_MAIL", function()
        local hay = HasNewMail()
        if hay and not tenia then E:Disparar("correo") end
        tenia = hay
    end)

    -- tu nombre en hermandad, grupo o banda (no en lo que escribes tú)
    local function nombre(_, msg, autor)
        if autor ~= yo and msg and msg:lower():find(yo:lower(), 1, true) then E:Disparar("nombre") end
    end
    for _, ev in ipairs({ "CHAT_MSG_GUILD", "CHAT_MSG_OFFICER", "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER",
                          "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_RAID_WARNING" }) do
        PWM:On(ev, nombre)
    end
end
