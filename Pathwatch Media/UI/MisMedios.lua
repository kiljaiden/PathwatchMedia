-- Pathwatch Media · página para añadir medios propios
local _, PWM = ...
local UI = PWM.UI
local W, C = UI.W, UI.C
local R = PWM.Registro

UI:Pagina("mios", "Mis medios", "Interface\\Icons\\INV_Misc_Bag_10_Blue", function(p)
    local tipo = "fuente"
    local ancho = UI.ANCHO_PAG

    W.Seccion(p, "Añadir un medio tuyo", 0, 0, ancho)
    local info = W.Parrafo(p,
        "1. Copia el archivo en |cffe8a33dInterface\\AddOns\\Pathwatch Media\\Personal\\|r, en la carpeta de su tipo " ..
        "(Fuentes, Sonidos, Barras, Fondos o Bordes).  2. Escribe aquí su nombre de archivo y pulsa Añadir.\n" ..
        "Si copiaste el archivo con el juego abierto, cierra el juego y vuelve a entrar: hasta entonces no lo ve.", ancho, 12)
    info:SetPoint("TOPLEFT", 0, -26)

    local opciones = {}
    for _, k in ipairs(R.ORDEN) do opciones[#opciones + 1] = { k, R.TIPOS[k].texto .. "  (Personal\\" .. R.TIPOS[k].carpeta .. ")" } end
    local et1 = W.Texto(p, 12, C.tinta); et1:SetPoint("TOPLEFT", 0, -76); et1:SetText("Tipo")
    local dTipo = W.Desplegable(p, 220, W.OpcionesFijas(opciones), function() return tipo end, function(v) tipo = v; p:Probar(true) end)
    dTipo:SetPoint("TOPLEFT", 0, -92)
    local et2 = W.Texto(p, 12, C.tinta); et2:SetPoint("TOPLEFT", 230, -76); et2:SetText("Archivo (con extensión)")
    local eArch = W.Entrada(p, 210, 22); eArch:SetPoint("TOPLEFT", 230, -92)
    local et3 = W.Texto(p, 12, C.tinta); et3:SetPoint("TOPLEFT", 450, -76); et3:SetText("Nombre que verás (opcional)")
    local eNom = W.Entrada(p, 236, 22); eNom:SetPoint("TOPLEFT", 450, -92)

    -- prueba / vista previa
    local vista = CreateFrame("Frame", nil, p)
    vista:SetPoint("TOPLEFT", 0, -124); W.Tam(vista, 440, 64)
    W.Borde(vista, C.oroOscuro, 1, nil, { 0, 0, 0, 0.55 })
    local vTex = vista:CreateTexture(nil, "ARTWORK")
    vTex:SetPoint("TOPLEFT", 4, -4); vTex:SetPoint("BOTTOMRIGHT", -4, 4)
    local vTxt = W.Texto(vista, 18, C.claro)
    vTxt:SetPoint("CENTER"); vTxt:SetJustifyH("CENTER")
    local vB = CreateFrame("Frame", nil, vista)
    vB:SetPoint("TOPLEFT", 10, -10); vB:SetPoint("BOTTOMRIGHT", -10, 10)
    local estado = W.Texto(p, 12, C.tintaSuave, UI.NEGRITA)
    estado:SetPoint("TOPLEFT", vista, "TOPRIGHT", 10, -4); estado:SetWidth(236)

    function p:Probar(silencio)
        vTex:Hide(); vB:Hide(); vTxt:SetFont(UI.LETRA, 13); vTxt:SetText("")
        local archivo = (eArch:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if archivo == "" then estado:SetText(""); return end
        local ruta = R:RutaPersonal(tipo, archivo)
        local lsm = R.TIPOS[tipo].lsm
        local ok = UI.Explorador.Existe(lsm, ruta)
        if tipo == "fuente" then
            if vTxt:SetFont(ruta, 20) then vTxt:SetText("Ánimo, banda: 12345") else vTxt:SetFont(UI.LETRA, 13) end
        elseif tipo == "sonido" then
            if not silencio then PWM:Sonar(ruta) end
            vTxt:SetText(silencio and "Pulsa Probar para escucharlo" or "¿Lo has oído? Si no, revisa el nombre.")
        elseif tipo == "borde" then
            vB:SetBackdrop({ edgeFile = ruta, edgeSize = 16 }); vB:SetBackdropBorderColor(1, 0.8, 0.4); vB:Show()
        else
            vTex:SetTexture(ruta); vTex:SetVertexColor(1, 1, 1); vTex:Show()
            if tipo == "barra" then vTex:SetVertexColor(0.91, 0.64, 0.24) end
        end
        if ok == true then
            estado:SetTextColor(C.bien[1], C.bien[2], C.bien[3]); estado:SetText("Archivo encontrado.")
        elseif ok == false then
            estado:SetTextColor(C.mal[1], C.mal[2], C.mal[3])
            estado:SetText("No lo encuentro en Personal\\" .. R.TIPOS[tipo].carpeta .. ". Revisa el nombre y la extensión, " ..
                "o reinicia el juego si lo acabas de copiar.")
        else
            estado:SetTextColor(C.tintaSuave[1], C.tintaSuave[2], C.tintaSuave[3]); estado:SetText("")
        end
    end
    eArch:SetScript("OnTextChanged", function() p:Probar(true) end)

    local bProbar = W.Boton(p, "Probar", 110, function() p:Probar(false) end)
    bProbar:SetPoint("TOPLEFT", vista, "BOTTOMLEFT", 0, -8)
    local bAnadir = W.Boton(p, "Añadir", 110, function()
        local nombre = R:Anadir(tipo, eArch:GetText(), eNom:GetText())
        if nombre then
            PWM:Print("Añadido «" .. nombre .. "». Ya aparece en WeakAuras, DBM, Plater, etc.")
            eArch:SetText(""); eNom:SetText("")
            p:Pintar()
        end
    end)
    bAnadir:SetPoint("LEFT", bProbar, "RIGHT", 6, 0)

    -- lista de lo añadido
    W.Seccion(p, "Tus medios", 0, -232, ancho)
    local lista = W.Lista(p, 24, function(fila)
        fila.tipo = W.Texto(fila, 11, C.rojo, UI.NEGRITA); fila.tipo:SetPoint("LEFT", 6, 0); fila.tipo:SetWidth(60)
        fila.nom = W.Texto(fila, 13, C.tinta, UI.NEGRITA); fila.nom:SetPoint("LEFT", 70, 0); fila.nom:SetWidth(200)
        fila.arch = W.Texto(fila, 11, C.tintaSuave); fila.arch:SetPoint("LEFT", 275, 0); fila.arch:SetWidth(220)
        fila.quitar = W.Boton(fila, "Quitar", 70, function(self)
            local d = self:GetParent().dato
            if d.indice then R:Quitar(d.indice); p:Pintar(); UI:PedirRecarga() end
        end, 20)
        fila.quitar:SetPoint("RIGHT", -4, 0)
        fila.oir = W.Icono(fila, "Interface\\Common\\VoiceChat-Speaker", 18, function(self)
            local d = self:GetParent().dato
            PWM:Sonar(R:RutaPersonal(d.tipo, d.archivo))
        end)
        fila.oir:SetPoint("RIGHT", fila.quitar, "LEFT", -6, 0)
    end, function(fila, d)
        fila.tipo:SetText(R.TIPOS[d.tipo] and R.TIPOS[d.tipo].texto or d.tipo)
        local ok = UI.Explorador.Existe(R.TIPOS[d.tipo].lsm, R:RutaPersonal(d.tipo, d.archivo))
        fila.nom:SetText(R:NombrePersonal(d.tipo, d.archivo, d.nombre) .. (ok == false and "  |cffff6b5c(no encontrado)|r" or ""))
        fila.arch:SetText(d.indice and d.archivo or (d.archivo .. "  |cff8f96a3· en MisMedios.lua|r"))
        if d.indice then fila.quitar:Show() else fila.quitar:Hide() end
        if d.tipo == "sonido" then fila.oir:Show() else fila.oir:Hide() end
    end)
    lista:SetPoint("TOPLEFT", 0, -258)
    lista:SetPoint("BOTTOMRIGHT", 0, 0)

    function p:Pintar()
        local l = {}
        for i, m in ipairs(PWM.db.personal) do l[#l + 1] = { tipo = m.tipo, archivo = m.archivo, nombre = m.nombre, indice = i } end
        for _, m in ipairs(R.desdeArchivo) do l[#l + 1] = { tipo = m[1], archivo = m[2], nombre = m[3] } end
        lista:Fijar(l)
    end
    p:SetScript("OnShow", function() p:Pintar() end)
    p:Pintar()
end, "Añade tus propias letras, sonidos, barras, fondos y bordes.")
