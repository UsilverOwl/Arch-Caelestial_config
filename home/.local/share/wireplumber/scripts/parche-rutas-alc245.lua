-- parche-rutas-alc245.lua  (El usuario, 2026-12-03)
--
-- PROBLEMA: el jack de 3,5 mm del ALC245 siempre figura como 'not available'
-- porque el BIOS no entrega el aviso de presencia. WirePlumber, ante un nodo
-- cuya RUTA ACTUAL dice available = "no", lo descarta por completo:
--
--   linking/find-best-target.lua:72   -> no lo acepta como destino de un flujo
--   default-nodes/rescan.lua:112      -> ni siquiera entra en la lista de
--                                        candidatos a salida por omision
--
-- Las dos pasan por lutils.haveAvailableRoutes() (lib/linking-utils.lua:367).
-- Consecuencia real: con los audifonos seleccionados, CUALQUIER programa que
-- empiece a sonar se queda sin destino. Chromium/Vivaldi lo traduce a
-- "Se produjo un error en el procesador de audio. Reinicia tu computadora."
--
-- SOLUCION: parchear esa unica funcion para esta tarjeta. Se puede porque
-- 'require' cachea el modulo: todos los scripts leen la tabla compartida y
-- resuelven el campo en el momento de llamarlo.
--
-- Esto NO miente sobre nada importante: el jack funciona de verdad, lo unico
-- averiado es la deteccion de presencia. El arreglo de fondo (nivel kernel)
-- es forzar el bit de "jack detect override" en el pin 0x21; mientras tanto,
-- esto deja el sistema utilizable sin tocar nada de root.

local lutils = require ("linking-utils")
local original = lutils.haveAvailableRoutes

-- La tarjeta analogica del mini-PC AMDHX. Si cambias de equipo, mira
-- 'pactl list sinks short' y ajusta este patron.
local MIA = "pci%-0000_c4_00%.6"

lutils.haveAvailableRoutes = function (si_props, devices_om)
  local nombre = si_props and si_props ["node.name"] or nil
  if nombre and nombre:find (MIA) then
    return true
  end
  return original (si_props, devices_om)
end

Log.info ("parche-rutas-alc245: haveAvailableRoutes parcheado para " .. MIA)
