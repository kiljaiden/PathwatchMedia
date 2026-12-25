-- Pathwatch Media · portada del estudio y botón del minimapa
local _, PWM = ...
local UI = PWM.UI
local W, C = UI.W, UI.C
local H = UI.HEX
local ANCHO = UI.ANCHO_PAG

UI:Pagina("inicio", "Inicio", "Interface\\Icons\\INV_Misc_Book_09", function(p)
    -- estandarte con la onda
    local hero = CreateFrame("Frame", nil, p)
    hero:SetPoint("TOPLEFT"); hero:SetPoint("TOPRIGHT"); hero:SetHeight(120)
    W.Borde(hero, C.oroOscuro, 1, UI.TEX.panel, { 1, 1, 1, 1 })
    local brillo = hero:CreateTexture(nil, "BORDER"); brillo:SetTexture(UI.TEX.brillo); brillo:SetBlendMode("ADD")
    brillo:SetPoint("CENTER", hero, "RIGHT", -90, 0); W.Tam(brillo, 300, 300); brillo:SetVertexColor(0.91, 0.64, 0.24, 0.35)
    local onda = hero:CreateTexture(nil, "ARTWORK"); onda:SetTexture(UI.TEX.onda); onda:SetBlendMode("ADD")
    onda:SetPoint("LEFT", 260, -4); onda:SetPoint("RIGHT", -150, -4); onda:SetHeight(70); onda:SetVertexColor(0.91, 0.64, 0.24, 0.55)
    local onda2 = hero:CreateTexture(nil, "ARTWORK"); onda2:SetTexture(UI.TEX.onda); onda2:SetBlendMode("ADD"); onda2:SetTexCoord(1, 0, 0, 1)
    onda2:SetPoint("LEFT", 300, -4); onda2:SetPoint("RIGHT", -170, -4); onda2:SetHeight(50); onda2:SetVertexColor(0.36, 0.85, 0.80, 0.35)
    local logo = hero:CreateTexture(nil, "OVERLAY"); logo:SetTexture(UI.TEX.logo); W.Tam(logo, 100, 100); logo:SetPoint("RIGHT", -40, 0)
    local t1 = W.Texto(hero, 28, C.claro, UI.TITULO); t1:SetPoint("TOPLEFT", 18, -16); t1:SetText("BIENVENIDO AL ESTUDIO")
    local t2 = W.Parrafo(hero, "Letras, barras, fondos, bordes, sonidos y más de 200 frases en español para todos tus addons " ..
        "(WeakAuras, Centinela, Plater, ElvUI…). Pruébalos, combínalos en el Taller y ponle voz a tu juego.", 400, 12, C.tintaSuave)
    t2:SetPoint("TOPLEFT", t1, "BOTTOMLEFT", 0, -6)
    local vt = 0
    hero:SetScript("OnUpdate", function(_, dt)
        vt = vt + dt
        onda:SetAlpha(0.45 + 0.2 * math.sin(vt * 2.1)); onda2:SetAlpha(0.3 + 0.2 * math.sin(vt * 1.4 + 1))
    end)

    -- contadores
    local tipos = { { "font", "Letras", "explorador" }, { "statusbar", "Barras", "explorador" }, { "background", "Fondos", "explorador" },
                    { "border", "Bordes", "explorador" }, { "sound", "Sonidos", "explorador" }, { "voz", "Frases", "voces" } }
    local anchoT = (ANCHO - 5 * 8) / 6
    local tarjetas = {}
    for i, t in ipairs(tipos) do
        local f = CreateFrame("Button", nil, p)
        W.Tam(f, anchoT, 66)
        f:SetPoint("TOPLEFT", (i - 1) * (anchoT + 8), -132)
        W.Borde(f, C.oroOscuro, 1, UI.TEX.tarjeta, { 1, 1, 1, 1 })
        f.num = W.Texto(f, 30, C.oro, UI.NUMEROS); f.num:SetPoint("TOP", 0, -6); f.num:SetJustifyH("CENTER")
        f.txt = W.Texto(f, 12, C.claro, UI.NEGRITA); f.txt:SetPoint("BOTTOM", 0, 18); f.txt:SetJustifyH("CENTER")
        f.sub = W.Texto(f, 10, C.tintaSuave); f.sub:SetPoint("BOTTOM", 0, 5); f.sub:SetJustifyH("CENTER")
        local hl = f:CreateTexture(nil, "HIGHLIGHT"); hl:SetAllPoints(); hl:SetTexture(UI.TEX.blanco); hl:SetVertexColor(1, 1, 1, 0.05)
        f:SetScript("OnClick", function() UI:Mostrar(t[3]) end)
        f.tipo, f.nombre = t[1], t[2]
        tarjetas[i] = f
    end

    -- estado y accesos
    local MITAD = math.floor((ANCHO - 12) / 2)
    local est = W.Tarjeta(p, "Estado del estudio", "Interface\\Icons\\INV_Misc_PocketWatch_01")
    est:SetPoint("TOPLEFT", 0, -210); est:SetPoint("BOTTOMLEFT"); est:SetWidth(MITAD)
    local estado = W.Parrafo(est.cuerpo, "", MITAD - 24, 12, C.tinta)
    estado:SetPoint("TOPLEFT")

    local acc = W.Tarjeta(p, "Ir a…", "Interface\\Icons\\Ability_Hunter_Pathfinding")
    acc:SetPoint("TOPRIGHT", 0, -210); acc:SetPoint("BOTTOMRIGHT"); acc:SetWidth(MITAD)
    local atajos = {
        { "Explorador", "explorador", "Interface\\Icons\\INV_Misc_Spyglass_03" }, { "Taller", "taller", "Interface\\Icons\\Trade_Engineering" },
        { "Voces", "voces", "Interface\\Icons\\Spell_Holy_Silence" }, { "Narrador", "narrador", "Interface\\Icons\\Ability_Warrior_Charge" },
        { "Sonidos del juego", "eventos", "Interface\\Icons\\INV_Misc_Bell_01" }, { "Mezclador", "mezclador", "Interface\\Icons\\INV_Gizmo_GoblinBoomBox_01" },
        { "Letras del juego", "letras", "Interface\\Icons\\INV_Inscription_Tradeskill01" }, { "WeakAuras", "wa", "Interface\\Icons\\Spell_Arcane_ArcanePotency" },
    }
    local aw = math.floor((MITAD - 30) / 2)
    for i, a in ipairs(atajos) do
        local b = W.Boton(acc.cuerpo, "", aw, function() UI:Mostrar(a[2]) end, 34)
        b:SetPoint("TOPLEFT", ((i - 1) % 2) * (aw + 8), -math.floor((i - 1) / 2) * 40)
        local ic = b:CreateTexture(nil, "OVERLAY"); W.Tam(ic, 22, 22); ic:SetPoint("LEFT", 8, 0); ic:SetTexture(a[3]); ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        b.txt:ClearAllPoints(); b.txt:SetPoint("LEFT", ic, "RIGHT", 8, 0); b.txt:SetText(a[1])
    end
    local pie = W.Parrafo(acc.cuerpo, "Letras con licencia SIL Open Font License. Texturas, sonidos y voces creados para Pathwatch Media.", MITAD - 24, 10)
    pie:SetPoint("BOTTOMLEFT", 0, 0)

    function p:Actualizar()
        local R = PWM.Registro
        for _, f in ipairs(tarjetas) do
            if f.tipo == "voz" then
                f.num:SetText(#PWM.Catalogo.frases * #PWM.Catalogo.voces)
                f.txt:SetText(f.nombre); f.sub:SetText("Laura y Pablo")
            else
                local total = #PWM.LSM:List(f.tipo)
                local propios = 0
                for _ in pairs(R.propios[f.tipo] or {}) do propios = propios + 1 end
                f.num:SetText(total); f.txt:SetText(f.nombre); f.sub:SetText(propios .. " de Pathwatch")
            end
        end
        local l = {}
        local rotos, porOrigen = UI.Explorador.ContarRotos()
        if rotos > 0 then
            local partes = {}
            for o, n in pairs(porOrigen) do partes[#partes + 1] = o .. " (" .. n .. ")" end
            l[#l + 1] = H.mal .. rotos .. " medios apuntan a archivos que no existen:|r " .. table.concat(partes, ", ") .. ". Míralos en el Explorador (Rotos)."
        else
            l[#l + 1] = H.bien .. "Todos los medios registrados encuentran su archivo.|r"
        end
        local otros = {}
        for _, a in ipairs({ "SharedMedia", "SharedMediaAdditionalFonts", "SharedMediaRetail", "MerfinPlus", "SharedMedia_FojiCore", "SharedMedia_WGMedia" }) do
            if IsAddOnLoaded(a) then otros[#otros + 1] = a end
        end
        if #otros > 0 then l[#l + 1] = H.suave .. "Otros addons de medios: " .. table.concat(otros, ", ") .. ".|r" end
        if PWM.db.registrar.wargames then l[#l + 1] = H.acento .. "Colección Wargames|r publicada con sus nombres de siempre («Pathwatch …»)." end
        l[#l + 1] = " "
        local c = PWM.db.cuenta
        local otro = PWM.Voz:OtroHabla()
        l[#l + 1] = "Voz: " .. H.acento .. PWM.db.voz .. "|r"
        l[#l + 1] = "Narrador de pull: " .. ((not c.activa or c.modo == "nunca") and "apagado" or (c.modo == "auto" and otro) and ("cede a " .. otro) or H.bien .. "habla|r")
        l[#l + 1] = "Voz de procs: " .. (PWM.db.procs.activa and H.bien .. "sí|r" or "no")
        local n = 0
        for _, e in ipairs(PWM.Eventos.LISTA) do if PWM.Eventos:Ajuste(e[1]).on then n = n + 1 end end
        l[#l + 1] = "Sonidos del juego encendidos: " .. n .. " de " .. #PWM.Eventos.LISTA
        l[#l + 1] = "Perfil de sonido: " .. (PWM.db.mezclador.actual or "el del juego") .. (PWM.db.mezclador.auto and "  (cambia solo en banda)" or "")
        l[#l + 1] = "Letras del juego: " .. (PWM.db.fuentes.activa and (PWM.db.fuentes.interfaz or "sin elegir") or "las de siempre")
        l[#l + 1] = "Kits del Taller: " .. #PWM.db.kits
        estado:SetText(table.concat(l, "\n"))
    end
    p:SetScript("OnShow", p.Actualizar)
    p:Actualizar()
end, "Resumen del estudio: cuántos medios tienes, qué está encendido y accesos rápidos.")

-- ------------------------------------------------------------ botón del minimapa
local M = PWM:Modulo("Minimapa")

function M:Colocar()
    local a = math.rad(PWM.db.minimapa.angulo or 200)
    self.boton:ClearAllPoints()
    self.boton:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * 80, math.sin(a) * 80)
end

function M:Actualizar()
    if PWM.db.minimapa.oculto then self.boton:Hide() else self.boton:Show(); self:Colocar() end
end

function M:AlEntrar()
    local b = CreateFrame("Button", "PathwatchMediaMinimapa", Minimap)
    self.boton = b
    W.Tam(b, 32, 32)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(8)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:RegisterForDrag("LeftButton")
    local ico = b:CreateTexture(nil, "BACKGROUND")
    W.Tam(ico, 22, 22); ico:SetPoint("CENTER", 0, 1)
    ico:SetTexture("Interface\\AddOns\\Pathwatch Media\\Media\\Interfaz\\Emblema")
    local borde = b:CreateTexture(nil, "OVERLAY")
    W.Tam(borde, 54, 54); borde:SetPoint("TOPLEFT")
    borde:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    b:SetScript("OnClick", function(_, boton)
        if boton == "RightButton" then UI:Mostrar("voces")
        elseif IsShiftKeyDown() then UI:Mostrar("taller")
        elseif IsControlKeyDown() then UI:Mostrar("mezclador")
        else UI:Alternar() end
    end)
    b:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local e = Minimap:GetEffectiveScale()
            PWM.db.minimapa.angulo = math.deg(math.atan2(cy / e - my, cx / e - mx))
            M:Colocar()
        end)
    end)
    b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("Pathwatch Media", 0.91, 0.64, 0.24)
        GameTooltip:AddLine("Clic: abrir el estudio", 1, 1, 1)
        GameTooltip:AddLine("Clic derecho: voces · Mayús+clic: Taller · Ctrl+clic: Mezclador", 0.8, 0.8, 0.8)
        GameTooltip:AddLine("Arrastrar: mover", 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    self:Actualizar()
end
