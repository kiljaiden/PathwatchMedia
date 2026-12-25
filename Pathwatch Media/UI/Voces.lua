-- Pathwatch Media · página de voces
local _, PWM = ...
local UI = PWM.UI
local W, C = UI.W, UI.C

UI:Pagina("voces", "Voces", "Interface\\Icons\\Spell_Holy_Silence", function(p)
    local db = PWM.db
    local categoria, buscar = nil, ""

    W.Seccion(p, "Paquete de voces en español", 0, 0, 420)
    local voz = W.Desplegable(p, 130, W.OpcionesFijas({ { "Laura", "Voz de Laura" }, { "Pablo", "Voz de Pablo" } }),
        function() return db.voz end, function(v) db.voz = v; p:Filtrar() end)
    voz:SetPoint("TOPLEFT", 0, -28)
    W.Ayuda(voz, "Voz que usan el Narrador, los recordatorios y los sonidos del juego.")

    local cats = function()
        local l, vistos = { { nil, "Todas las categorías" } }, {}
        for _, f in ipairs(PWM.Catalogo.frases) do
            if not vistos[f[1]] then vistos[f[1]] = true; l[#l + 1] = { f[1], f[1] } end
        end
        return l
    end
    local dCat = W.Desplegable(p, 160, cats, function() return categoria end, function(v) categoria = v; p:Filtrar() end)
    dCat:SetPoint("LEFT", voz, "RIGHT", 6, 0)
    local caja = W.Entrada(p, 118, 22)
    caja:SetPoint("LEFT", dCat, "RIGHT", 6, 0)
    caja:SetScript("OnTextChanged", function(self) buscar = (self:GetText() or ""):lower(); p:Filtrar() end)

    local copiar = W.Copiable(p, 420)
    local lista = W.Lista(p, 24, function(fila)
        fila.oir = W.Icono(fila, "Interface\\Common\\VoiceChat-Speaker", 18, function(self)
            PWM.Voz:Decir(self:GetParent().dato[2])
        end)
        fila.oir:SetPoint("LEFT", 4, 0)
        fila.txt = W.Texto(fila, 13, C.tinta, UI.NEGRITA)
        fila.txt:SetPoint("LEFT", 28, 0); fila.txt:SetWidth(190)
        fila.cat = W.Texto(fila, 11, C.tintaSuave)
        fila.cat:SetPoint("LEFT", 222, 0); fila.cat:SetWidth(110)
        fila.clave = W.Texto(fila, 11, C.rojo)
        fila.clave:SetPoint("LEFT", 334, 0)
        fila:SetScript("OnClick", function(self)
            local d = self.dato
            PWM.Voz:Decir(d[2])
            local e = PWM.Registro.voces[db.voz][d[2]]
            copiar:Fijar(e and e.nombre or "")
            p.lista.elegido = d
            p.lista:Pintar()
        end)
    end, function(fila, d)
        fila.txt:SetText(d[3]); fila.cat:SetText(d[1]); fila.clave:SetText(d[2])
    end)
    lista:SetPoint("TOPLEFT", 0, -58)
    W.Tam(lista, 420, 380)
    p.lista = lista
    local et = W.Texto(p, 11, C.tintaSuave)
    et:SetPoint("TOPLEFT", lista, "BOTTOMLEFT", 0, -6)
    et:SetText("Nombre para WeakAuras, DBM, Plater... (Ctrl+C):")
    copiar:SetPoint("TOPLEFT", et, "BOTTOMLEFT", 0, -3)

    function p:Filtrar()
        local l = {}
        for _, f in ipairs(PWM.Catalogo.frases) do
            if (not categoria or f[1] == categoria)
                and (buscar == "" or f[3]:lower():find(buscar, 1, true) or f[2]:lower():find(buscar, 1, true)) then
                l[#l + 1] = f
            end
        end
        lista:Fijar(l)
    end
    p:Filtrar()

    -- a la derecha: ficha de la frase y cómo usarla
    local x = 440
    local ancho = UI.ANCHO_PAG - x
    local t = W.Tarjeta(p, "Cómo usar las voces", "Interface\\Icons\\INV_Misc_Book_09")
    t:SetPoint("TOPLEFT", x, 0); t:SetPoint("BOTTOMRIGHT")
    local q = t.cuerpo
    local onda = q:CreateTexture(nil, "ARTWORK")
    onda:SetTexture(UI.TEX.onda); onda:SetPoint("TOPLEFT", 0, -2); onda:SetPoint("TOPRIGHT", 0, -2); onda:SetHeight(40)
    onda:SetVertexColor(0.91, 0.64, 0.24, 0.8)
    local H = UI.HEX
    local ay = W.Parrafo(q, "Pulsa una frase para oírla y copiar su nombre.\n\n" ..
        "En DBM, Centinela, WeakAuras o Plater, elige el sonido por su nombre (" .. H.acento .. "PW Laura: …|r).\n\n" ..
        "Para decir una frase en una macro:\n" .. H.acento .. "/pwm decir AddsPronto|r\n\n" ..
        "En el código de una WeakAura:\n" .. H.acento .. "PWMWA.Decir(\"AddsPronto\")|r\n\n" ..
        "La columna ámbar es la clave de cada frase.\n\n" ..
        "Las voces las usan también el Narrador, los Recordatorios y los Sonidos del juego.", ancho - 20, 12)
    ay:SetPoint("TOPLEFT", 0, -52)
    local b1 = W.Boton(q, "Narrador", 130, function() UI:Mostrar("narrador") end)
    b1:SetPoint("BOTTOMLEFT", 0, 0)
    local b2 = W.Boton(q, "Sonidos del juego", 140, function() UI:Mostrar("eventos") end)
    b2:SetPoint("LEFT", b1, "RIGHT", 6, 0)
end, "Más de 200 frases en español con dos voces, Laura y Pablo, para tus avisos.")
