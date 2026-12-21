-- animaciones-macos.lua — animaciones de ventanas y escritorios al estilo macOS (owl-nest, 2026-12-20)
--
-- Se carga DESPUÉS de las animaciones por defecto de hyprland.lua y las sustituye, solo cuando
-- ~/.config/hypr/estilo-animaciones dice «macos». Para cambiar: `estilo-animaciones macos|original`.
--
-- Qué imita de macOS:
--   · Curvas que arrancan rápido y frenan suave, casi sin rebote (Material «expresivo» rebota más).
--   · Abrir una ventana: crece desde un poco más pequeña con un muelle amortiguado (como al abrir
--     una app en macOS); cerrar: se encoge un poco y desaparece casi del todo en los primeros 50 ms,
--     para no solaparse con las ventanas vecinas que ocupan su hueco (ajuste 2026-12-21).
--     Abrir: la nueva aparece tenue al principio y las vecinas se apartan con un muelle más firme,
--     así no se dibuja encima de ellas mientras le hacen sitio (ajuste 2026-12-21).
--   · Cambiar de escritorio: deslizamiento horizontal, como los Espacios de macOS.
--   · Menús y paneles (capas): aparecen con un leve zoom y fundido, como los menús de macOS.
-- «speed» está en décimas de segundo (4 = 0,4 s).

-- Curvas
hl.curve("macos",       { type = "bezier", points = { {0.25, 1},   {0.5, 1}   } }) -- arranca rápido, frena suave
hl.curve("macosSuave",  { type = "bezier", points = { {0.32, 0.72}, {0, 1}    } }) -- la «estándar» de Apple
hl.curve("macosSalida", { type = "bezier", points = { {0.4, 0},    {1, 1}     } }) -- para cerrar: acelera al irse
hl.curve("macosCierre", { type = "bezier", points = { {0.1, 0.7},  {0.3, 1}   } }) -- cerrar ventana: se va casi entera al principio
-- Muelle casi crítico (amortiguamiento crítico = 2·√(rigidez·masa) ≈ 33,5): un asomo de rebote
hl.curve("muelleMac",   { type = "spring", mass = 1, stiffness = 280, dampening = 30 })
-- Muelle más firme para las ventanas que se apartan o rellenan el hueco (amortiguamiento ≈ 0,94 del crítico)
hl.curve("muelleMacRapido", { type = "spring", mass = 1, stiffness = 600, dampening = 46 })
-- Aparición de una ventana nueva: empieza tenue y se hace visible cuando las vecinas ya le dejaron sitio
hl.curve("macosEntrada", { type = "bezier", points = { {0.55, 0}, {0.25, 1} } })

-- Ventanas
hl.animation({ leaf = "windows",       enabled = true, speed = 4,   spring = "muelleMac" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 3.5, spring = "muelleMac",   style = "popin 88%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.6, bezier = "macosCierre", style = "popin 92%" })
hl.animation({ leaf = "windowsMove",   enabled = true, speed = 4,   spring = "muelleMacRapido" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 2.2, bezier = "macosEntrada" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.4, bezier = "macosCierre" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3,   bezier = "macosSuave" })

-- Menús, paneles, lanzador (capas)
hl.animation({ leaf = "layers",        enabled = true, speed = 3,   bezier = "macos" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 2.8, bezier = "macos",       style = "popin 94%" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.8, bezier = "macosSalida", style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 2.5, bezier = "macos" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.8, bezier = "macosSalida" })

-- Escritorios: deslizamiento horizontal, como los Espacios de macOS
hl.animation({ leaf = "workspaces",    enabled = true, speed = 4.5, bezier = "macosSuave", style = "slide" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 4.5, bezier = "macosSuave", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 4.5, bezier = "macosSuave", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4, bezier = "macos", style = "slidefadevert 20%" })
