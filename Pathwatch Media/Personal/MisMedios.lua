-- =====================================================================
--  Pathwatch Media · TUS MEDIOS
--  Este archivo es tuyo: al reinstalar el addon nunca se sobrescribe.
-- =====================================================================
--  1. Copia el archivo en la carpeta que toca, dentro de Personal:
--       Fuentes  -> letras .ttf
--       Sonidos  -> sonidos .ogg, .mp3 o .wav
--       Barras   -> texturas de barra .tga o .blp
--       Fondos   -> fondos .tga o .blp
--       Bordes   -> bordes .tga o .blp
--  2. Añade una línea abajo:  Tipo("archivo", "Nombre que verás")
--     Si no pones nombre, se usa el del archivo.
--  3. Si el juego estaba abierto cuando copiaste el archivo, CIÉRRALO y
--     vuelve a entrar (el juego no ve archivos nuevos hasta reiniciarse).
--     Después de editar solo este archivo basta con /reload.
--
--  También puedes añadirlos desde el juego: /pwm -> Mis medios.
--
--  Las texturas .tga deben medir potencias de 2 (32, 64, 128, 256, 512...).
-- =====================================================================
local _, PWM = ...
local Fuente, Sonido, Barra, Fondo, Borde = PWM.Mis.Fuente, PWM.Mis.Sonido, PWM.Mis.Barra, PWM.Mis.Fondo, PWM.Mis.Borde

-- Ejemplos (quita los dos guiones del principio para activarlos):
-- Fuente("MiLetra.ttf", "Mi letra")
-- Sonido("Gong.ogg", "Mi gong")
-- Barra("Lisa.tga", "Mi barra lisa")
-- Fondo("Madera.tga", "Madera")
-- Borde("Fino.tga", "Borde fino")
-- Sonido("Banda/Calavera.mp3", "Calavera")   -- también vale una subcarpeta

