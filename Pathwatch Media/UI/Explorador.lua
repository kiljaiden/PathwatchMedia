-- Pathwatch Media · explorador de todos los medios de LibSharedMedia
local _, PWM = ...
local UI = PWM.UI
local W, C = UI.W, UI.C
local LSM = PWM.LSM

local E = {}
UI.Explorador = E

E.TIPOS = {
    { "font", "Letras" }, { "statusbar", "Barras" }, { "background", "Fondos" },
    { "border", "Bordes" }, { "sound", "Sonidos" },
}

-- ------------------------------------------------------------ comprobación de archivos
-- SetTexture/SetFont devuelven 1 si el archivo existe. Se calibra con un archivo
-- propio y uno inexistente; si el cliente no lo informa, no se marca nada como roto.
local probador, probadorF, calibrado
local estado = {}  -- [ruta] = true (bien) | false (falta)

local function calibrar()
    probador = UIParent:CreateTexture(nil, "BACKGROUND")
    probador:Hide()
    local holder = CreateFrame("Frame", nil, UIParent)
    holder:Hide()
    probadorF = holder:CreateFontString(nil, "OVERLAY")
    local bueno = probador:SetTexture(PWM.Archivo("Media/Barras/Plana.tga"))
    local malo = probador:SetTexture("Interface\\AddOns\\NoExiste\\nada.tga")
    local buenoF = probadorF:SetFont(UI.LETRA, 12)
    local maloF = probadorF:SetFont("Interface\\AddOns\\NoExiste\\nada.ttf", 12)
    calibrado = { tex = (bueno and not malo) and true or false, letra = (buenoF and not maloF) and true or false }
end

function E.Existe(tipo, ruta)
    if type(ruta) ~= "string" then return nil end
    if not calibrado then calibrar() end
    if estado[ruta] ~= nil then return estado[ruta] end
    local r
    if tipo == "font" then
        if not calibrado.letra then return nil end
        r = probadorF:SetFont(ruta, 12) and true or false
    elseif tipo == "sound" then
        return nil
    else
        if not calibrado.tex then return nil end
        r = probador:SetTexture(ruta) and true or false
    end
    estado[ruta] = r
    return r
end

function E.Origen(ruta)
    if type(ruta) ~= "string" then return "Juego" end
    return ruta:match("^[Ii][Nn][Tt][Ee][Rr][Ff][Aa][Cc][Ee][\\/][Aa][Dd][Dd][Oo][Nn][Ss][\\/]([^\\/]+)") or "Juego"
end

-- Todas las entradas de un tipo: { nombre, ruta, origen, existe, duplicados }
function E.Entradas(tipo)
    local hash = LSM:HashTable(tipo)
    local porRuta = {}
    for nombre, ruta in pairs(hash) do
        local k = type(ruta) == "string" and ruta:lower() or tostring(ruta)
        porRuta[k] = (porRuta[k] or 0) + 1
    end
    local l = {}
    for _, nombre in ipairs(LSM:List(tipo)) do
        local ruta = hash[nombre]
        local k = type(ruta) == "string" and ruta:lower() or tostring(ruta)
        l[#l + 1] = { nombre = nombre, ruta = ruta, origen = E.Origen(ruta), dup = porRuta[k] or 1 }
    end
    return l
end

-- Medios rotos de todos los tipos (para el resumen de Inicio)
function E.ContarRotos()
    local total, porOrigen = 0, {}
    for _, t in ipairs(E.TIPOS) do
        if t[1] ~= "sound" then
            for _, e in ipairs(E.Entradas(t[1])) do
                if E.Existe(t[1], e.ruta) == false then
                    total = total + 1
                    porOrigen[e.origen] = (porOrigen[e.origen] or 0) + 1
                end
            end
        end
    end
    return total, porOrigen
end

local function favs(tipo)
    local f = PWM.db.favoritos
    f[tipo] = f[tipo] or {}
    return f[tipo]
end

-- ------------------------------------------------------------ página
UI:Pagina("explorador", "Explorador", "Interface\\Icons\\INV_Misc_Spyglass_03", function(p)
    local tipo = "font"
    local filtroOrigen, soloFav, soloRotos, buscar = nil, false, false, ""
    local entradas = {}
    local elegido

    -- pestañas de tipo
    local pest = {}
    for i, t in ipairs(E.TIPOS) do
        local b = W.Boton(p, t[2], 92, function() tipo = t[1]; elegido = nil; filtroOrigen = nil; p:Recargar() end, 24)
        b:SetPoint("TOPLEFT", (i - 1) * 96, 0)
        pest[t[1]] = b
    end
    local cuenta = W.Texto(p, 12, C.tintaSuave)
    cuenta:SetPoint("TOPRIGHT", 0, -6)
    cuenta:SetJustifyH("RIGHT")

    local caja = W.Entrada(p, 190, 22)
    caja:SetPoint("TOPLEFT", 0, -32)
    local lupa = W.Texto(caja, 11, C.tintaSuave)
    lupa:SetPoint("LEFT", 7, 0); lupa:SetText("Buscar...")
    caja:SetScript("OnTextChanged", function(self)
        buscar = (self:GetText() or ""):lower()
        if buscar == "" then lupa:Show() else lupa:Hide() end
        p:Filtrar()
    end)

    local origenes = function()
        local vistos, l = {}, { { nil, "Todos los orígenes" } }
        for _, e in ipairs(E.Entradas(tipo)) do
            if not vistos[e.origen] then vistos[e.origen] = true; l[#l + 1] = { e.origen, e.origen } end
        end
        table.sort(l, function(a, b) if not a[1] then return true elseif not b[1] then return false end return a[2] < b[2] end)
        return l
    end
    local dOrigen = W.Desplegable(p, 170, origenes, function() return filtroOrigen end, function(v) filtroOrigen = v; p:Filtrar() end)
    dOrigen:SetPoint("LEFT", caja, "RIGHT", 8, 0)
    local cFav = W.Casilla(p, "Favoritos", function() return soloFav end, function(v) soloFav = v; p:Filtrar() end)
    cFav:SetPoint("LEFT", dOrigen, "RIGHT", 10, 0)
    local cRot = W.Casilla(p, "Rotos", function() return soloRotos end, function(v) soloRotos = v; p:Filtrar() end,
        "Muestra solo los medios cuyo archivo no existe (por ejemplo, un addon que registra rutas equivocadas).")
    cRot:SetPoint("LEFT", cFav, "RIGHT", 82, 0)

    -- lista
    local lista = W.Lista(p, 34, function(fila)
        fila.estrella = W.Icono(fila, "Interface\\Common\\ReputationStar", 16, function(self)
            local d = self:GetParent().dato
            local f = favs(tipo)
            f[d.nombre] = not f[d.nombre] or nil
            p.lista:Pintar()
        end, "Favorito")
        fila.estrella:SetPoint("LEFT", 4, 0)
        fila.estrella.tex:SetTexCoord(0, 0.5, 0, 0.5)
        fila.nombre = W.Texto(fila, 13, C.tinta, UI.NEGRITA)
        fila.nombre:SetPoint("TOPLEFT", 26, -3); fila.nombre:SetWidth(190)
        fila.origen = W.Texto(fila, 10, C.tintaSuave)
        fila.origen:SetPoint("BOTTOMLEFT", 26, 3); fila.origen:SetWidth(190)
        fila.muestraT = fila:CreateTexture(nil, "ARTWORK")
        fila.muestraT:SetPoint("TOPLEFT", 222, -5); fila.muestraT:SetPoint("BOTTOMRIGHT", -30, 5)
        fila.muestraB = CreateFrame("Frame", nil, fila)
        fila.muestraB:SetPoint("TOPLEFT", 222, -3); fila.muestraB:SetPoint("BOTTOMRIGHT", -30, 3)
        fila.muestraL = W.Texto(fila, 16, C.tinta)
        fila.muestraL:SetPoint("LEFT", 222, 0); fila.muestraL:SetPoint("RIGHT", -30, 0)
        fila.oir = W.Icono(fila, "Interface\\Common\\VoiceChat-Speaker", 20, function(self)
            PWM:Sonar(self:GetParent().dato.ruta)
        end, "Escuchar")
        fila.oir:SetPoint("LEFT", 224, 0)
        fila.aviso = fila:CreateTexture(nil, "OVERLAY")
        W.Tam(fila.aviso, 16, 16)
        fila.aviso:SetPoint("RIGHT", -8, 0)
        fila:SetScript("OnClick", function(self)
            elegido = self.dato
            p.lista.elegido = elegido
            p.lista:Pintar()
            p:Detalle()
            if tipo == "sound" then PWM:Sonar(elegido.ruta) end
        end)
    end, function(fila, d)
        fila.nombre:SetText(d.nombre)
        local origen = d.origen
        if d.dup > 1 then origen = origen .. "  |cffd08a50(misma ruta que otros " .. (d.dup - 1) .. ")|r" end
        fila.origen:SetText(origen)
        fila.estrella.tex:SetDesaturated(not favs(tipo)[d.nombre])
        fila.estrella:SetAlpha(favs(tipo)[d.nombre] and 1 or 0.35)
        fila.muestraT:Hide(); fila.muestraB:Hide(); fila.muestraL:Hide(); fila.oir:Hide()
        local ok = E.Existe(tipo, d.ruta)
        if ok == false then
            fila.aviso:SetTexture("Interface\\DialogFrame\\UI-Dialog-Icon-AlertNew"); fila.aviso:Show()
        else
            fila.aviso:Hide()
        end
        if tipo == "font" then
            fila.muestraL:Show()
            if ok ~= false and d.ruta and fila.muestraL:SetFont(d.ruta, 16) then
                fila.muestraL:SetText("Ánimo, banda: 1234567890")
            else
                fila.muestraL:SetFont(UI.LETRA, 12); fila.muestraL:SetText("|cffff6b5carchivo no encontrado|r")
            end
        elseif tipo == "statusbar" then
            fila.muestraT:SetTexture(d.ruta); fila.muestraT:SetVertexColor(0.91, 0.64, 0.24); fila.muestraT:Show()
        elseif tipo == "background" then
            fila.muestraT:SetTexture(d.ruta); fila.muestraT:SetVertexColor(1, 1, 1); fila.muestraT:Show()
        elseif tipo == "border" then
            fila.muestraB:SetBackdrop({ edgeFile = d.ruta, edgeSize = 12 })
            fila.muestraB:SetBackdropBorderColor(0.91, 0.64, 0.24)
            fila.muestraB:Show()
        elseif tipo == "sound" then
            fila.oir:Show()
        end
    end)
    lista:SetPoint("TOPLEFT", 0, -62)
    lista:SetPoint("BOTTOMRIGHT", -256, 0)
    p.lista = lista

    -- detalle
    local det = CreateFrame("Frame", nil, p)
    det:SetPoint("TOPLEFT", lista, "TOPRIGHT", 8, 0)
    det:SetPoint("BOTTOMRIGHT")
    W.Borde(det, C.oroOscuro, 1, UI.TEX.panel, { 1, 1, 1, 0.92 })
    local dNombre = W.Texto(det, 15, C.rojo, UI.NEGRITA)
    dNombre:SetPoint("TOPLEFT", 10, -10); dNombre:SetWidth(228)
    local dInfoOrigen = W.Texto(det, 11, C.tintaSuave)
    dInfoOrigen:SetPoint("TOPLEFT", dNombre, "BOTTOMLEFT", 0, -4); dInfoOrigen:SetWidth(228)
    local vista = CreateFrame("Frame", nil, det)
    vista:SetPoint("TOPLEFT", 10, -56); vista:SetPoint("TOPRIGHT", -10, -56)
    vista:SetHeight(150)
    W.Borde(vista, C.oroOscuro, 1, nil, { 0, 0, 0, 0.55 })
    local vTex = vista:CreateTexture(nil, "ARTWORK")
    local vLetra = W.Texto(vista, 22, C.claro)
    vLetra:SetPoint("TOPLEFT", 8, -8); vLetra:SetPoint("BOTTOMRIGHT", -8, 8)
    vLetra:SetJustifyV("MIDDLE"); vLetra:SetJustifyH("CENTER")
    local vBorde = CreateFrame("Frame", nil, vista)
    vBorde:SetPoint("TOPLEFT", 24, -24); vBorde:SetPoint("BOTTOMRIGHT", -24, 24)
    local estadoTxt = W.Texto(det, 12, C.bien, UI.NEGRITA)
    estadoTxt:SetPoint("TOPLEFT", vista, "BOTTOMLEFT", 0, -8)
    local etRuta = W.Texto(det, 11, C.tintaSuave); etRuta:SetPoint("TOPLEFT", estadoTxt, "BOTTOMLEFT", 0, -8); etRuta:SetText("Ruta (Ctrl+C para copiar):")
    local cRuta = W.Copiable(det, 228); cRuta:SetPoint("TOPLEFT", etRuta, "BOTTOMLEFT", 0, -3)
    local etNom = W.Texto(det, 11, C.tintaSuave); etNom:SetPoint("TOPLEFT", cRuta, "BOTTOMLEFT", 0, -6); etNom:SetText("Nombre en LibSharedMedia:")
    local cNom = W.Copiable(det, 228); cNom:SetPoint("TOPLEFT", etNom, "BOTTOMLEFT", 0, -3)
    local bAccion = W.Boton(det, "", 228, function(self) if self.accion then self.accion() end end)
    bAccion:SetPoint("BOTTOMLEFT", 10, 10)
    local bFav = W.Boton(det, "Favorito", 228, function()
        if not elegido then return end
        local f = favs(tipo)
        f[elegido.nombre] = not f[elegido.nombre] or nil
        lista:Pintar(); p:Detalle()
    end)
    bFav:SetPoint("BOTTOMLEFT", bAccion, "TOPLEFT", 0, 6)

    function p:Detalle()
        local d = elegido
        if not d then
            dNombre:SetText("Elige un medio")
            dInfoOrigen:SetText("Pulsa una fila de la lista para verlo en grande. Los sonidos suenan al pulsarlos.")
            vTex:Hide(); vLetra:Hide(); vBorde:Hide(); estadoTxt:SetText("")
            cRuta:Fijar(""); cNom:Fijar(""); bAccion:Hide(); bFav:Hide()
            return
        end
        dNombre:SetText(d.nombre)
        dInfoOrigen:SetText("Origen: " .. d.origen .. (PWM.Registro:EsPropio(tipo, d.nombre) and "  ·  |cffe8a33dpropio|r" or ""))
        cRuta:Fijar(tostring(d.ruta)); cNom:Fijar(d.nombre)
        vTex:Hide(); vLetra:Hide(); vBorde:Hide()
        local ok = E.Existe(tipo, d.ruta)
        if ok == false then
            estadoTxt:SetTextColor(C.mal[1], C.mal[2], C.mal[3]); estadoTxt:SetText("El archivo no existe en esa ruta")
        elseif ok == true then
            estadoTxt:SetTextColor(C.bien[1], C.bien[2], C.bien[3]); estadoTxt:SetText("Archivo encontrado")
        else
            estadoTxt:SetTextColor(C.tintaSuave[1], C.tintaSuave[2], C.tintaSuave[3]); estadoTxt:SetText("")
        end
        if d.dup > 1 then estadoTxt:SetText(estadoTxt:GetText() .. "  ·  ruta repetida en " .. d.dup .. " nombres") end
        bFav:Show()
        bFav:SetText(favs(tipo)[d.nombre] and "Quitar de favoritos" or "Añadir a favoritos")
        bAccion:Show(); bAccion.accion = nil
        if tipo == "font" then
            vLetra:Show()
            if not (d.ruta and vLetra:SetFont(d.ruta, 22)) then vLetra:SetFont(UI.LETRA, 14) end
            vLetra:SetText("La Ciudadela de la Corona de Hielo\n¡Pull en 5! 12.345 daño")
            bAccion:SetText("Usar como letra de la interfaz")
            bAccion.accion = function()
                PWM.db.fuentes.activa = true
                PWM.db.fuentes.interfaz = d.nombre
                PWM.Fuentes:Aplicar()
                PWM:Print("Letra de la interfaz:", d.nombre)
            end
        elseif tipo == "statusbar" then
            vTex:ClearAllPoints(); vTex:SetPoint("LEFT", 12, 0); vTex:SetPoint("RIGHT", -12, 0); vTex:SetHeight(30)
            vTex:SetTexture(d.ruta); vTex:SetVertexColor(0.91, 0.64, 0.24); vTex:Show()
            bAccion:SetText("Probar en el Taller")
            bAccion.accion = function() UI.Taller.Usar("barra", d.nombre) end
        elseif tipo == "background" then
            vTex:ClearAllPoints(); vTex:SetPoint("TOPLEFT", 2, -2); vTex:SetPoint("BOTTOMRIGHT", -2, 2)
            vTex:SetTexture(d.ruta); vTex:SetVertexColor(1, 1, 1); vTex:Show()
            bAccion:SetText("Probar en el Taller")
            bAccion.accion = function() UI.Taller.Usar("fondo", d.nombre) end
        elseif tipo == "border" then
            vBorde:SetBackdrop({ edgeFile = d.ruta, edgeSize = 16 })
            vBorde:SetBackdropBorderColor(1, 0.8, 0.4)
            vBorde:Show()
            bAccion:SetText("Probar en el Taller")
            bAccion.accion = function() UI.Taller.Usar("borde", d.nombre) end
        elseif tipo == "sound" then
            vLetra:Show(); vLetra:SetFont(UI.LETRA, 14); vLetra:SetText("Sonido")
            bAccion:SetText("Escuchar")
            bAccion.accion = function() PWM:Sonar(d.ruta) end
        end
    end

    function p:Filtrar()
        local l = {}
        local f = favs(tipo)
        for _, e in ipairs(entradas) do
            if (not filtroOrigen or e.origen == filtroOrigen)
                and (not soloFav or f[e.nombre])
                and (not soloRotos or E.Existe(tipo, e.ruta) == false)
                and (buscar == "" or e.nombre:lower():find(buscar, 1, true) or e.origen:lower():find(buscar, 1, true)) then
                l[#l + 1] = e
            end
        end
        -- favoritos primero
        table.sort(l, function(a, b)
            local fa, fb = f[a.nombre] and 1 or 0, f[b.nombre] and 1 or 0
            if fa ~= fb then return fa > fb end
            return a.nombre:lower() < b.nombre:lower()
        end)
        lista:Fijar(l)
        cuenta:SetText(#l .. " de " .. #entradas)
    end

    function p:Recargar()
        entradas = E.Entradas(tipo)
        for k, b in pairs(pest) do
            if k == tipo then b.txt:SetTextColor(C.oro[1], C.oro[2], C.oro[3]) else b.txt:SetTextColor(C.claro[1], C.claro[2], C.claro[3]) end
        end
        dOrigen:Refrescar()
        self:Filtrar()
        self:Detalle()
    end

    p:SetScript("OnShow", function(self) self:Recargar() end)
    p:Recargar()
end, "Todos los medios de todos tus addons: verlos, oírlos, buscar rotos y marcar favoritos.")

-- Abre el explorador con el filtro de rotos (desde Inicio)
function E.AbrirRotos()
    UI:Mostrar("explorador")
end
