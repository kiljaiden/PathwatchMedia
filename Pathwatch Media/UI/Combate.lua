-- Pathwatch Media · página «Texto de combate»
local _, PWM = ...
local UI = PWM.UI
local W, C = UI.W, UI.C
local H = UI.HEX
local ANCHO = UI.ANCHO_PAG

UI:Pagina("combate", "Texto de combate", "Interface\\Icons\\Ability_Warrior_BloodFrenzy", function(p)
    local X = PWM.Combate
    local DB = X.DB
    local IZQ = 262
    local elegida = "hecho"
    p.ctl = {}
    local function pon(c, x, y) c:SetPoint("TOPLEFT", x, y); p.ctl[#p.ctl + 1] = c; return c end
    local function aplicar() X:Aplicar() end

    -- ---------------------------------------------- arriba: estado y botones
    local cab = W.Tarjeta(p, "Texto de combate", "Interface\\Icons\\Ability_Warrior_BloodFrenzy")
    cab:SetPoint("TOPLEFT"); cab:SetPoint("TOPRIGHT"); cab:SetHeight(94)
    local q = cab.cuerpo
    pon(W.Interruptor(q, "Encendido", function() return DB().activo end, function(v) DB().activo = v; aplicar(); p:Refrescar() end), 0, -4)
    pon(W.Interruptor(q, "Quitar los números del juego", function() return DB().quitarJuego end, function(v) DB().quitarJuego = v; aplicar() end,
        "Oculta los números que pone el propio juego para no verlos dos veces. Vuelven solos si apagas esto o sales del juego."), 130, -4)
    local mover = W.Boton(q, "Mover las zonas", 150, function() X:Mover(true) end, 24); mover:SetPoint("TOPRIGHT", 0, 0)
    local probar = W.Boton(q, "Probar", 90, function() X:Probar() end, 24); probar:SetPoint("RIGHT", mover, "LEFT", -6, 0)
    p.aviso = W.Texto(q, 12, C.tintaSuave); p.aviso:SetPoint("TOPLEFT", 0, -32); p.aviso:SetWidth(ANCHO - 220); p.aviso:SetJustifyH("LEFT")
    p.igual = W.Boton(q, "Usar este igualmente", 170, function() DB().igualmente = not DB().igualmente; aplicar(); p:Refrescar() end, 22); p.igual:SetPoint("TOPRIGHT", 0, -28)

    -- ---------------------------------------------- izquierda: zonas
    local zs = W.Tarjeta(p, "Zonas"); zs:SetPoint("TOPLEFT", 0, -102); zs:SetPoint("BOTTOMLEFT", 0, 0); zs:SetWidth(IZQ)
    p.filas = {}
    for i, d in ipairs(X.ZONAS) do
        local f = CreateFrame("Button", nil, zs.cuerpo); W.Tam(f, IZQ - 20, 40); f:SetPoint("TOPLEFT", 0, -(i - 1) * 43)
        f.sel = f:CreateTexture(nil, "BACKGROUND"); f.sel:SetAllPoints(); f.sel:SetTexture(UI.TEX.blanco); f.sel:SetVertexColor(1, 0.7, 0.3, 0.12)
        local hl = f:CreateTexture(nil, "HIGHLIGHT"); hl:SetAllPoints(); hl:SetTexture(UI.TEX.blanco); hl:SetVertexColor(1, 0.7, 0.3, 0.07)
        local r = f:CreateTexture(nil, "ARTWORK"); W.Tam(r, 3, 32); r:SetPoint("LEFT", 0, 0); r:SetTexture(UI.TEX.blanco); r:SetVertexColor(d[4][1], d[4][2], d[4][3])
        local sw = W.Interruptor(f, "", function() return DB().zonas[d[1]].on end, function(v) DB().zonas[d[1]].on = v; aplicar() end); sw:SetPoint("RIGHT", -6, 0); sw:SetHitRectInsets(0, 0, 0, 0)
        p.ctl[#p.ctl + 1] = sw
        local n = W.Texto(f, 13, C.tinta, UI.NEGRITA); n:SetPoint("TOPLEFT", 10, -4); n:SetText(d[2])
        local t = W.Texto(f, 10, C.tintaSuave); t:SetPoint("TOPLEFT", 10, -20); t:SetWidth(IZQ - 78); t:SetHeight(12); t:SetJustifyH("LEFT"); t:SetText(d[3]); W.Ayuda(f, d[3])
        f:SetScript("OnClick", function() elegida = d[1]; PlaySound("igMainMenuOptionCheckBoxOn"); X:Muestra(elegida); p:Refrescar() end)
        f.clave = d[1]; p.filas[i] = f
    end

    -- ---------------------------------------------- derecha: la zona elegida
    local x0, wd = IZQ + 12, ANCHO - IZQ - 12
    local za = W.Tarjeta(p, ""); za:SetPoint("TOPLEFT", x0, -102); za:SetPoint("RIGHT", 0, 0); za:SetHeight(150); p.za = za
    local z = za.cuerpo
    local mitad = math.floor((wd - 34) / 2)
    local tercio = math.floor((wd - 40) / 3)
    local function Z() return DB().zonas[elegida] end
    local function cambia(k) return function(v) Z()[k] = v; aplicar(); X:Muestra(elegida) end end
    pon(W.Deslizador(z, "Tamaño", 8, 48, 1, function() return Z().tam end, cambia("tam"), nil, tercio), 0, 0)
    pon(W.Deslizador(z, "Ancho", 60, 600, 10, function() return Z().ancho end, cambia("ancho"), nil, tercio), tercio + 10, 0)
    pon(W.Deslizador(z, "Alto", 30, 500, 10, function() return Z().alto end, cambia("alto"), nil, tercio), (tercio + 10) * 2, 0)
    local function rotulo(t, x, y, padre) local e = W.Texto(padre, 11, C.tintaSuave); e:SetPoint("TOPLEFT", x, y); e:SetText(t) end
    rotulo("Movimiento", 0, -48, z); rotulo("Sentido", tercio + 10, -48, z); rotulo("Texto pegado a", (tercio + 10) * 2, -48, z)
    pon(W.Desplegable(z, tercio, W.OpcionesFijas(X.ANIMACIONES), function() return Z().anim end, cambia("anim")), 0, -62)
    pon(W.Desplegable(z, tercio, W.OpcionesFijas(X.SENTIDOS), function() return Z().sentido end, cambia("sentido")), tercio + 10, -62)
    pon(W.Desplegable(z, tercio, W.OpcionesFijas(X.LADOS), function() return Z().lado end, cambia("lado")), (tercio + 10) * 2, -62)
    local serie = W.Boton(z, "Zona de serie", 120, function() X:DeSerie(elegida); X:Muestra(elegida); p:Refrescar() end, 20); serie:SetPoint("BOTTOMRIGHT", 0, -2)

    -- ---------------------------------------------- derecha: para todas
    local ge = W.Tarjeta(p, "Para todas las zonas"); ge:SetPoint("TOPLEFT", x0, -260); ge:SetPoint("BOTTOMRIGHT", 0, 0)
    local g = ge.cuerpo
    local function V(k) return function() return DB()[k] end, function(v) DB()[k] = v; aplicar() end end
    local function desl(t, a, b, paso, k, fmt, x, y) local o, f = V(k); pon(W.Deslizador(g, t, a, b, paso, o, f, fmt, tercio), x, y) end
    local function seg(v) return v == 0 and "nunca" or (("%.1f s"):format(v):gsub("%.", ",")) end
    local function pct(v) return v == 0 and "nunca" or v .. " %" end
    rotulo("Letra", 0, 0, g); rotulo("Contorno", tercio + 10, 0, g); rotulo("Perfil", (tercio + 10) * 2, 0, g)
    pon(W.Desplegable(g, tercio, W.OpcionesLSM("font", true), function() return DB().letra ~= "" and DB().letra or nil end, function(v) DB().letra = v or ""; X:Vaciar(); X:Muestra(elegida) end, "font"), 0, -14)
    pon(W.Desplegable(g, tercio, W.OpcionesFijas({ { "OUTLINE", "Fino" }, { "THICKOUTLINE", "Grueso" }, { "NO", "Sombra" } }), function() return DB().contorno end, function(v) DB().contorno = v; X:Vaciar(); X:Muestra(elegida) end), tercio + 10, -14)
    pon(W.Desplegable(g, tercio, function()
        local l = {}
        for _, n in ipairs(X.Perfiles:Lista()) do l[#l + 1] = { n, n } end
        l[#l + 1] = { "+", "|cffe8a33dNuevo para este personaje|r" }
        return l
    end, function() return X.Perfiles:Actual() end, function(v)
        local ok, e
        if v == "+" then ok, e = X.Perfiles:Crear(UnitName("player")) else ok, e = X.Perfiles:Usar(v) end
        if not ok then PWM:Print(e) end
        p:Refrescar()
    end), (tercio + 10) * 2, -14)
    desl("Duración", 1, 8, 0.2, "dura", seg, 0, -48); desl("Sumar golpes seguidos", 0, 4, 0.1, "fusion", seg, tercio + 10, -48)
    desl("Avisar de vida baja", 0, 80, 5, "vida", pct, (tercio + 10) * 2, -48)
    desl("Daño mínimo", 0, 5000, 50, "minDano", nil, 0, -92); desl("Sanación mínima", 0, 5000, 50, "minCura", nil, tercio + 10, -92)
    desl("Avisar de maná bajo", 0, 80, 5, "mana", pct, (tercio + 10) * 2, -92)
    local SW = {
        { "iconos", "Iconos", "El icono del hechizo junto al número." }, { "escuela", "Color por escuela", "Fuego naranja, escarcha azul, sombra violeta…" },
        { "corto", "Números cortos", "12,3 k en vez de 12.300." }, { "periodico", "Daño y sanación con el tiempo", "Los tics de tus efectos." },
        { "mascota", "Mascota y tótems", "En gris, junto a lo tuyo." }, { "exceso", "Contar la sanación de más", "Suma también lo que se perdió por estar la vida llena." },
        { "nombres", "Quién te cura", "El nombre junto a la sanación que recibes." },
    }
    for i, s in ipairs(SW) do
        local o, f = V(s[1])
        pon(W.Interruptor(g, s[2], o, f, s[3]), ((i - 1) % 2) * (mitad + 10), -140 - math.floor((i - 1) / 2) * 24)
    end

    function p:Refrescar()
        for _, c in ipairs(self.ctl) do if c.Refrescar then c:Refrescar() end end
        for _, f in ipairs(self.filas) do W.Tam(f, IZQ - 20, 40); if f.clave == elegida then f.sel:Show() else f.sel:Hide() end end
        for _, d in ipairs(X.ZONAS) do if d[1] == elegida then za.titulo:SetText(d[2]) end end
        local riv = X:Rival()
        if riv then
            self.igual:Show(); self.igual.txt:SetText(DB().igualmente and ("Dejárselo a " .. riv) or "Usar este igualmente")
            self.aviso:SetText(DB().igualmente and (H.mal .. riv .. " también está activo:|r verás los números dos veces si no lo apagas.") or ("Lo lleva " .. H.acento .. riv .. "|r. Este se queda en pausa para no repetir números."))
        else
            self.igual:Hide()
            self.aviso:SetText(DB().activo and "Los golpes seguidos del mismo hechizo se suman en una sola línea." or "Apagado: el juego pone sus números de siempre.")
        end
    end
    X.AlCambiar = function() if p:IsVisible() then p:Refrescar() end end
    p:SetScript("OnShow", p.Refrescar)
    p:Refrescar()
end, "Daño, sanación, procs y botín en pantalla.")
