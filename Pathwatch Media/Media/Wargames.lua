-- Pathwatch Media · Colección Wargames
-- Los medios que antes traía Wargames Suite (hasta la 7.0.0). Se registran con sus nombres de siempre
-- ("Pathwatch Plano", "Pathwatch Fanfarria"...) para que las auras y perfiles que ya los usan sigan funcionando.
local _, PWM = ...
PWM.CatalogoWargames = {
  statusbar = {
    {"Barras/Plano.tga", "Plano"}, {"Barras/Suave.tga", "Suave"}, {"Barras/Brillo.tga", "Brillo"},
    {"Barras/Biselado.tga", "Biselado"}, {"Barras/Rayas.tga", "Rayas"}, {"Barras/Gradiente.tga", "Gradiente"},
    {"Barras/Minimal.tga", "Minimal"}, {"Barras/Ruido.tga", "Ruido"}, {"Barras/Cristal.tga", "Cristal"},
    {"Barras/Lineas.tga", "Líneas"}, {"Barras/Seda.tga", "Seda"}, {"Barras/Doble.tga", "Doble"},
  },
  background = {
    {"Fondos/Solido.tga", "Sólido"}, {"Fondos/Rejilla.tga", "Rejilla"}, {"Fondos/Puntos.tga", "Puntos"},
    {"Fondos/Diagonal.tga", "Diagonal"}, {"Fondos/Ruido.tga", "Ruido"}, {"Fondos/Panal.tga", "Panal"},
    {"Fondos/Vineta.tga", "Viñeta"},
  },
  border = {
    {"Bordes/Fino.tga", "Fino"}, {"Bordes/Medio.tga", "Medio"}, {"Bordes/Grueso.tga", "Grueso"},
    {"Bordes/Redondeado.tga", "Redondeado"}, {"Bordes/Sombra.tga", "Sombra"},
  },
  sound = {
    {"Sonidos/Aviso.wav", "Aviso"}, {"Sonidos/DoblePitido.wav", "Doble pitido"}, {"Sonidos/Campana.wav", "Campana"},
    {"Sonidos/Ascendente.wav", "Ascendente"}, {"Sonidos/Descendente.wav", "Descendente"}, {"Sonidos/Alarma.wav", "Alarma"},
    {"Sonidos/GongSuave.wav", "Gong suave"}, {"Sonidos/Clic.wav", "Clic"}, {"Sonidos/Error.wav", "Error"},
    {"Sonidos/Cristal.wav", "Cristal"}, {"Sonidos/Pulso.wav", "Pulso"}, {"Sonidos/Fanfarria.wav", "Fanfarria"},
    {"Sonidos/Anuncio.mp3", "Anuncio"}, {"Sonidos/Amenaza.wav", "Amenaza"}, {"Sonidos/Salvacion.wav", "Salvación"},
    {"Sonidos/Redireccion.wav", "Redirección"}, {"Sonidos/Secretos.wav", "Secretos del oficio"},
  },
  -- planos de 1 px (texturas del juego)
  extra = {
    {"background", "Plano", "Interface\\Buttons\\WHITE8X8"},
    {"border", "Píxel", "Interface\\Buttons\\WHITE8X8"},
  },
}
