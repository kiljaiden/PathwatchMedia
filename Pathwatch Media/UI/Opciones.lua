-- Pathwatch Media · páginas de opciones (letras del juego, narrador, recordatorios, WeakAuras, ajustes)
local _, PWM = ...
local UI = PWM.UI
local W, C = UI.W, UI.C
local H = UI.HEX
local ANCHO = UI.ANCHO_PAG
local MITAD = math.floor((ANCHO - 14) / 2)

-- Coloca controles en columna
local function columna(p, x, y)
    local col = { x = x, y = y }
    function col:Poner(f, alto, dx)
        f:SetPoint("TOPLEFT", p, "TOPLEFT", self.x + (dx or 0), self.y)
        self.y = self.y - (alto or 26)
        return f
    end
    function col:Saltar(n) self.y = self.y - n end
    return col
end

local function Etiqueta(p, texto)
    local t = W.Texto(p, 12, C.tintaSuave); t:SetText(texto); return t
end

local function Oir(p, clave)
    return W.Icono(p, "Interface\\Common\\VoiceChat-Speaker", 18, function() PWM.Voz:Decir(clave) end, "Escuchar")
end

-- ============================================================ letras del juego
UI:Pagina("letras", "Letras del juego", "Interface\\Icons\\INV_Inscription_Tradeskill01", function(p)
    local db = PWM.db.fuentes
    local izq = W.Tarjeta(p, "Letras del juego", "Interface\\Icons\\INV_Inscription_Tradeskill01")
    izq:SetPoint("TOPLEFT"); izq:SetPoint("BOTTOMLEFT"); izq:SetWidth(MITAD)
    local q = izq.cuerpo
    local col = columna(q, 0, -2)
    col:Poner(W.Interruptor(q, "Usar mis letras en el juego", function() return db.activa end, function(v)
        db.activa = v
        if v then PWM.Fuentes:Aplicar() else UI:PedirRecarga() end
    end), 30)

    local function fila(titulo, clave, ayuda)
        col:Poner(Etiqueta(q, titulo .. (ayuda and ("  " .. H.suave .. "· " .. ayuda .. "|r") or "")), 16)
        col:Poner(W.Desplegable(q, MITAD - 24, W.OpcionesLSM("font", true), function() return db[clave] end, function(v)
            db[clave] = v
            p:Vista()
        end, "font"), 32)
    end
    fila("Interfaz (ventanas, botones, tooltips, marcos)", "interfaz", "al momento")
    fila("Nombres sobre las cabezas", "nombres", "al volver a entrar")
    fila("Números de daño y sanación", "dano", "al volver a entrar")
    col:Saltar(2)
    col:Poner(W.Deslizador(q, "Tamaño de la interfaz", 0.8, 1.3, 0.05, function() return db.escala end,
        function(v) db.escala = v end, function(v) return math.floor(v * 100 + 0.5) .. " %" end, MITAD - 24), 46)
    col:Poner(Etiqueta(q, "Contorno"), 16)
    col:Poner(W.Desplegable(q, MITAD - 24, W.OpcionesFijas({ { "", "El que trae cada texto" }, { "NINGUNO", "Sin contorno" },
        { "OUTLINE", "Contorno fino" }, { "THICKOUTLINE", "Contorno grueso" } }),
        function() return db.contorno end, function(v) db.contorno = v end), 38)
    local b = W.Boton(q, "Aplicar", 120, function()
        db.activa = true
        PWM.Fuentes:Aplicar()
        PWM:Print("Letras aplicadas. Para volver a las de siempre, apaga el interruptor y recarga.")
    end)
    col:Poner(b, 34)
    local b2 = W.Boton(q, "Recargar", 120, function() ReloadUI() end)
    b2:SetPoint("LEFT", b, "RIGHT", 6, 0)
    local nota = W.Parrafo(q, "La letra del chat la lleva Centinela, y la de cada addon de la comunidad, su botón «Letra».", MITAD - 24, 11)
    nota:SetPoint("BOTTOMLEFT", 0, 0)

    local der = W.Tarjeta(p, "Vista previa", "Interface\\Icons\\INV_Misc_Spyglass_03")
    der:SetPoint("TOPRIGHT"); der:SetPoint("BOTTOMRIGHT"); der:SetWidth(MITAD)
    local v = der.cuerpo
    local fondo = v:CreateTexture(nil, "BACKGROUND"); fondo:SetAllPoints(); fondo:SetTexture(UI.TEX.blanco); fondo:SetVertexColor(0, 0, 0, 0.45)
    local v1 = W.Texto(v, 16, C.claro); v1:SetPoint("TOPLEFT", 14, -16); v1:SetWidth(MITAD - 50)
    local v2 = W.Texto(v, 13, C.tintaSuave); v2:SetPoint("TOPLEFT", v1, "BOTTOMLEFT", 0, -8); v2:SetWidth(MITAD - 50)
    local v3 = W.Texto(v, 16, { 0.3, 1, 0.3 }); v3:SetPoint("TOPLEFT", v2, "BOTTOMLEFT", 0, -26)
    local v3b = W.Texto(v, 12, { 1, 0.3, 0.3 }); v3b:SetPoint("TOPLEFT", v3, "BOTTOMLEFT", 0, -4)
    local v4 = W.Texto(v, 30, { 1, 0.85, 0.2 }); v4:SetPoint("TOPLEFT", v3b, "BOTTOMLEFT", 0, -24)
    local v5 = W.Texto(v, 20, { 0.4, 1, 0.4 }); v5:SetPoint("TOPLEFT", v4, "BOTTOMLEFT", 30, -6)
    local function pon(fs, nombre, t, txt)
        local r = nombre and PWM.LSM:Fetch("font", nombre, true)
        if not (r and fs:SetFont(r, t, "OUTLINE")) then fs:SetFont(STANDARD_TEXT_FONT, t, "OUTLINE") end
        fs:SetText(txt)
    end
    function p:Vista()
        pon(v1, db.interfaz, 16, "Ciudadela de la Corona de Hielo")
        pon(v2, db.interfaz, 13, "Objeto de banda · Ligado al recogerlo · Nivel de objeto 277")
        pon(v3, db.nombres, 16, "Don Arequipa")
        pon(v3b, db.nombres, 12, "<Wargames>")
        pon(v4, db.dano, 30, "12.345")
        pon(v5, db.dano, 20, "+8.210")
    end
    p:Vista()
end, "Cambia la letra de la interfaz, de los nombres y de los números de daño.")

-- ============================================================ narrador
UI:Pagina("narrador", "Narrador", "Interface\\Icons\\Spell_Holy_Silence", function(p)
    local c = PWM.db.cuenta
    local izq = W.Tarjeta(p, "Cuenta atrás de pull con voz", "Interface\\Icons\\Ability_Warrior_Charge")
    izq:SetPoint("TOPLEFT"); izq:SetPoint("BOTTOMLEFT"); izq:SetWidth(MITAD)
    local q = izq.cuerpo
    local col = columna(q, 0, -2)
    col:Poner(W.Parrafo(q, "Cuando alguien lanza la cuenta atrás (con DBM, BigWigs, Centinela o Pathwatch Raid Tools), " ..
        "el Narrador la dice con la voz de Pathwatch. No lanza pulls ni pone números en pantalla: eso ya lo hacen ellos.", MITAD - 24, 12), 62)
    col:Poner(W.Interruptor(q, "Decir la cuenta atrás", function() return c.activa end, function(v) c.activa = v end), 30)
    col:Poner(Etiqueta(q, "Cuándo hablar"), 16)
    col:Poner(W.Desplegable(q, MITAD - 24, W.OpcionesFijas({
        { "auto", "Solo si ningún boss mod la dice ya (recomendado)" }, { "siempre", "Siempre" }, { "nunca", "Nunca" } }),
        function() return c.modo end, function(v) c.modo = v; p:Estado() end), 32)
    local estado = W.Parrafo(q, "", MITAD - 24, 11); col:Poner(estado, 34)
    col:Poner(W.Deslizador(q, "Contar desde", 3, 10, 1, function() return c.desde end, function(v) c.desde = v end, "%d", MITAD - 24), 46)
    col:Poner(Etiqueta(q, "Al llegar a cero"), 16)
    col:Poner(W.Desplegable(q, MITAD - 24, W.OpcionesFijas({ { "Pull", "«¡Pull!»" }, { "Ya", "«¡Ya!»" }, { "", "Nada" } }),
        function() return c.alFinal end, function(v) c.alFinal = v end), 36)
    col:Poner(W.Boton(q, "Probar (solo tú)", 150, function() PWM.Voz:Probar(6) end), 30)
    function p:Estado()
        local otro = PWM.Voz:OtroHabla()
        if c.modo == "auto" and otro then
            estado:SetText(H.suave .. otro .. " ya dice la cuenta atrás: el Narrador calla.|r")
        elseif c.modo == "nunca" then
            estado:SetText(H.suave .. "Apagado.|r")
        else
            estado:SetText(H.bien .. "El Narrador dirá la cuenta atrás con la voz de " .. PWM.db.voz .. ".|r")
        end
    end
    p:Estado()

    local der = W.Tarjeta(p, "Voz de tus procs", "Interface\\Icons\\Spell_Fire_Fireball02")
    der:SetPoint("TOPRIGHT"); der:SetPoint("BOTTOMRIGHT"); der:SetWidth(MITAD)
    local r = der.cuerpo
    local db = PWM.db.procs
    local col2 = columna(r, 0, -2)
    col2:Poner(W.Interruptor(r, "Decir mis procs en voz alta", function() return db.activa end, function(v) db.activa = v end), 30)
    col2:Poner(W.Parrafo(r, "Los destellos en pantalla los pone Wargames Rotation Helper; aquí solo la voz.", MITAD - 24, 11), 34)
    local _, clase = UnitClass("player")
    local lista = PWM.Procs.LISTA[clase]
    if not lista then
        col2:Poner(W.Parrafo(r, "Tu clase no tiene procs en la lista.", MITAD - 24, 12), 20)
    else
        for _, pr in ipairs(lista) do
            local nombre, _, icono = GetSpellInfo(pr.id)
            local ic = r:CreateTexture(nil, "ARTWORK")
            W.Tam(ic, 22, 22); col2:Poner(ic, 0); ic:SetTexture(icono); ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            local cb = W.Casilla(r, (nombre or ("#" .. pr.id)) .. (pr.pilas and (" (" .. pr.pilas .. " acumulaciones)") or ""),
                function() return not db.apagados[pr.id] end, function(v) db.apagados[pr.id] = (not v) or nil end)
            col2:Poner(cb, 0, 30)
            local o = Oir(r, pr.voz); o:SetPoint("TOPRIGHT", r, "TOPRIGHT", 0, col2.y - 2)
            col2:Saltar(30)
        end
    end
    local pr = W.Boton(r, "Probar todas", 130, function() PWM.Procs:Probar() end)
    pr:SetPoint("BOTTOMLEFT", 0, 0)
end, "Pone voz a la cuenta atrás que lanzan otros y a los procs de tu clase.")

-- ============================================================ recordatorios
UI:Pagina("avisos", "Recordatorios", "Interface\\Icons\\INV_Misc_PocketWatch_01", function(p)
    local db = PWM.db.avisos
    local t = W.Tarjeta(p, "Recordatorios con voz", "Interface\\Icons\\INV_Misc_PocketWatch_01")
    t:SetAllPoints()
    t.der:SetText("Solo para ti: nadie más los oye")
    local q = t.cuerpo
    local _, clase = UnitClass("player")
    local y = -4
    local function item(clave, texto, voz, ayuda, soloClase)
        if soloClase and soloClase ~= clase then return end
        local c = W.Interruptor(q, texto, function() return db[clave] end, function(v) db[clave] = v end)
        c:SetPoint("TOPLEFT", 0, y)
        local o = Oir(q, voz); o:SetPoint("TOPLEFT", 300, y + 1)
        local a = W.Texto(q, 11, C.tintaSuave); a:SetPoint("TOPLEFT", 326, y - 1); a:SetWidth(ANCHO - 350); a:SetText(ayuda)
        y = y - 32
    end
    item("noLiberes", "No liberes el espíritu", "NoLiberes", "Al morir dentro de una mazmorra o banda.")
    item("piedra", "Usa la piedra de salud", "UsaPiedra", "En combate, con poca vida y una piedra lista en las bolsas.")
    item("agro", "Agro", "Agro", "Si no eres tanque y te ataca un enemigo; si eres tanque, cuando lo pierdes.")
    item("consumibles", "Comida y frasco", "Frasco", "En la comprobación de banda, si te falta el beneficio de comida o el frasco.")
    item("reparar", "Reparar", "Reparar", "Al entrar en una instancia con el equipo por debajo del 30 %.")
    item("senal", "Falta Señal de la Luz", "Senal", "Paladín en banda y en combate: nadie lleva tu Señal.", "PALADIN")
    item("escudo", "Falta Escudo sagrado", "EscudoSagrado", "Paladín sanador: nadie lleva tu Escudo sagrado.", "PALADIN")
    item("marca", "Marca del cazador", "Marca", "Al elegir a un jefe en combate sin la Marca.", "HUNTER")
    item("pestilencia", "Pestilencia fallida", "Pestilencia", "Cuando tu Pestilencia falla.", "DEATHKNIGHT")
    local s = W.Deslizador(q, "Vida para avisar de la piedra", 10, 60, 5, function() return db.piedraUmbral end,
        function(v) db.piedraUmbral = v end, "%d %%", 300)
    s:SetPoint("TOPLEFT", 0, y - 10)
    local nota = W.Parrafo(q, "La revisión de consumibles de toda la banda es de Pathwatch Raid Tools; esto solo te lo dice a ti, con voz.", ANCHO - 30, 11)
    nota:SetPoint("BOTTOMLEFT", 0, 0)
end, "Avisos con voz que solo oyes tú: piedra, agro, comida, reparar, Señal…")

-- ============================================================ WeakAuras
local DOC = [[
-- Pathwatch Media para WeakAuras: todas las funciones están en PWMWA.

-- Voces y sonidos
PWMWA.Decir("AddsPronto")              -- dice una frase (clave de la página Voces)
PWMWA.Decir("Calavera", "Pablo")       -- con otra voz
PWMWA.Sonar("PW Alerta: Campana")      -- cualquier sonido de LibSharedMedia
PWMWA.Sonar("Pathwatch Fanfarria")     -- también los de la Colección Wargames
PWMWA.Fetch("statusbar", "PW Cristal") -- ruta de cualquier medio

-- Rol del jugador: "tank", "healer", "melee" o "caster"
PWMWA.MiRol()                          -- evento al cambiar: PWM_ROL

-- Texto
PWMWA.Icono("Spell_Holy_Heal", 16)     -- |T...|t recortado
PWMWA.NombreCorto(nombre, clase, 6)    -- nombre corto con color de clase
PWMWA.Tiempo(segundos)                 -- 1:05 · 12 · 2.4
PWMWA.Redondear(3.14159, 2)            -- "3.14"

-- Crecimiento personalizado de grupos dinámicos
function(posiciones, regiones)
  PWMWA.FilaCentrada(posiciones, regiones, 2, { w = 40, h = 40 })
end
-- PWMWA.DosFilas(pos, reg, sep, { {w=40,h=40}, {w=30,h=30} }, porFila, maximo)
-- PWMWA.RejillaArriba(pos, reg, sep, porFila, { 32, 40 }, maximo) -- 40 en 1440p o más
-- PWMWA.Circulo(pos, reg, radio, anguloInicial)

-- ¿Ya puedo renovar el DoT sin cortar el anterior?
PWMWA.SeguroRelanzar("target", { 47811, 47813 }, true)
-- En disparadores con estados:  return PWMWA.EstadoRelanzar(allstates, "target", { 48125 }, false)

-- Botón pulsable encima de un aura (fuera de combate)
PWMWA.Boton(aura_env, "MiBotonUnico", "spell", 48469)  -- "spell", "item" o "macro"
]]

UI:Pagina("wa", "WeakAuras", "Interface\\Icons\\Spell_Arcane_ArcanePotency", function(p)
    local db = PWM.db.wa
    local t = W.Tarjeta(p, "Utilidades para WeakAuras", "Interface\\Icons\\Spell_Arcane_ArcanePotency")
    t:SetAllPoints()
    local q = t.cuerpo
    local c = W.Interruptor(q, "Hacer funcionar las auras de Merfin sin Merfin Plus", function() return db.merfin end,
        function(v) db.merfin = v; UI:PedirRecarga() end,
        "Muchas auras de MerfinUI llaman a funciones de Merfin Plus. Con esto, Pathwatch Media les da esas funciones (escritas de nuevo) y puedes desactivar Merfin Plus.")
    c:SetPoint("TOPLEFT", 0, -2)
    local estado = W.Texto(q, 12, C.tintaSuave)
    estado:SetPoint("TOPLEFT", 0, -28)
    local rol = W.Texto(q, 12, C.tinta, UI.NEGRITA)
    rol:SetPoint("TOPLEFT", 0, -46)
    local abrir = W.Boton(q, "Abrir WeakAuras", 150, function() PWM.WA.AbrirWeakAuras() end)
    abrir:SetPoint("TOPRIGHT", 0, -2)
    p:SetScript("OnShow", function()
        local wa = PWM.WA
        if IsAddOnLoaded("MerfinPlus") then
            estado:SetText("Merfin Plus está cargado: sus auras usan su propio addon.")
        elseif wa.merfinActivo then
            estado:SetText(H.bien .. "Activo:|r las auras de Merfin funcionan con Pathwatch Media.")
        else
            estado:SetText("Desactivado.")
        end
        local nombres = { tank = "Tanque", healer = "Sanador", melee = "Cuerpo a cuerpo", caster = "Lanzador" }
        rol:SetText("Tu rol detectado: " .. (nombres[wa.miRol] or wa.miRol or "?"))
    end)

    local marco = CreateFrame("ScrollFrame", nil, q)
    marco:SetPoint("TOPLEFT", 0, -70); marco:SetPoint("BOTTOMRIGHT", 0, 0)
    W.Borde(marco, C.oroOscuro, 1, nil, { 0.015, 0.016, 0.02, 0.95 })
    local caja = CreateFrame("EditBox", nil, marco)
    caja:SetMultiLine(true)
    caja:SetAutoFocus(false)
    caja:SetFont(PWM.Archivo("Media/Fuentes/ShareTechMono-Regular.ttf"), 12)
    caja:SetTextColor(0.85, 0.9, 0.88)
    caja:SetWidth(ANCHO - 44)
    caja:SetTextInsets(10, 10, 8, 8)
    caja:SetText(DOC)
    caja:SetScript("OnTextChanged", function(self, usuario) if usuario then self:SetText(DOC) end end)
    caja:SetScript("OnEscapePressed", caja.ClearFocus)
    marco:SetScrollChild(caja)
    marco:EnableMouseWheel(true)
    marco:SetScript("OnMouseWheel", function(self, d)
        local max = math.max(0, caja:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math.max(0, math.min(max, self:GetVerticalScroll() - d * 40)))
    end)
    p:GetScript("OnShow")(p)
end, "Funciones para tus auras (PWMWA) y las de Merfin sin Merfin Plus.")

-- ============================================================ ajustes
UI:Pagina("ajustes", "Ajustes", "Interface\\Icons\\Trade_Engineering", function(p)
    local db = PWM.db
    local izq = W.Tarjeta(p, "Qué publica Pathwatch Media", "Interface\\Icons\\INV_Misc_Bag_10_Blue")
    izq:SetPoint("TOPLEFT"); izq:SetPoint("BOTTOMLEFT"); izq:SetWidth(MITAD)
    izq.der:SetText("en LibSharedMedia")
    local q = izq.cuerpo
    local col = columna(q, 0, -2)
    local reg = db.registrar
    local function cas(texto, clave)
        col:Poner(W.Interruptor(q, texto, function() return reg[clave] end, function(v) reg[clave] = v; UI:PedirRecarga() end), 28)
    end
    local c = PWM.Catalogo
    local cw = PWM.CatalogoWargames
    cas("Letras (" .. #c.fuentes .. ")", "fuentes")
    cas("Barras (" .. #c.barras .. ")", "barras")
    cas("Fondos (" .. #c.fondos .. ")", "fondos")
    cas("Bordes (" .. #c.bordes .. ")", "bordes")
    cas("Alertas (" .. #c.alertas .. ")", "alertas")
    local n = 0
    for _, k in ipairs({ "statusbar", "background", "border", "sound" }) do n = n + #cw[k] end
    cas("Colección Wargames (" .. (n + #cw.extra) .. ", «Pathwatch …»)", "wargames")
    col:Poner(W.Parrafo(q, "La Colección Wargames son los medios que traía Wargames Suite, con sus nombres de siempre: tus auras y perfiles los siguen encontrando.", MITAD - 24, 11), 42)
    col:Poner(Etiqueta(q, "Voces en las listas de sonidos (" .. #c.frases .. " frases por voz)"), 16)
    col:Poner(W.Desplegable(q, MITAD - 24, W.OpcionesFijas({ { "ambas", "Laura y Pablo" }, { "Laura", "Solo Laura" }, { "Pablo", "Solo Pablo" }, { "ninguna", "Ninguna" } }),
        function() return reg.voces end, function(v) reg.voces = v; UI:PedirRecarga() end), 32)
    col:Poner(Etiqueta(q, "Prefijo de los nombres (Intro para guardar)"), 16)
    local e = W.Entrada(q, 120, 22)
    e:SetText(db.prefijo or "")
    e:SetScript("OnEnterPressed", function(self) db.prefijo = self:GetText(); self:ClearFocus(); UI:PedirRecarga() end)
    col:Poner(e, 26)

    local der = W.Tarjeta(p, "Sonido, ventana y botón", "Interface\\Icons\\Trade_Engineering")
    der:SetPoint("TOPRIGHT"); der:SetPoint("BOTTOMRIGHT"); der:SetWidth(MITAD)
    local r = der.cuerpo
    local col2 = columna(r, 0, -2)
    col2:Poner(Etiqueta(r, "Canal de sonido de Pathwatch"), 16)
    col2:Poner(W.Desplegable(r, MITAD - 24, W.OpcionesFijas({ { "Master", "General (suena con efectos apagados)" }, { "SFX", "Efectos" },
        { "Ambience", "Ambiente" }, { "Music", "Música" } }), function() return db.canal end, function(v) db.canal = v end), 36)
    col2:Poner(W.Interruptor(r, "Botón en el minimapa", function() return not db.minimapa.oculto end,
        function(v) db.minimapa.oculto = not v; PWM.Minimapa:Actualizar() end), 34)
    if PWM.Letra then
        col2:Poner(Etiqueta(r, "Letra de esta ventana (común a los addons de la comunidad)"), 18)
        local lc = { texto = C.tinta, tenue = C.tintaSuave, acento = C.oro, fondo = { 0.02, 0.022, 0.028, 0.95 }, panel = { 0.06, 0.065, 0.075, 1 } }
        PWM.Letra:Controls(r, 0, col2.y, lc, true, MITAD - 24)
        col2:Saltar(156)
    end
    local rec = W.Boton(r, "Recargar interfaz", 160, function() ReloadUI() end)
    rec:SetPoint("BOTTOMLEFT", 0, 26)
    local cmd = W.Parrafo(r, "Comandos: " .. H.acento .. "/pwm|r abre el estudio · " .. H.acento .. "/pwm ayuda|r muestra el resto.", MITAD - 24, 11)
    cmd:SetPoint("BOTTOMLEFT", 0, 0)
end, "Qué medios se publican, canal de sonido, letra de la ventana y botón del minimapa.")
