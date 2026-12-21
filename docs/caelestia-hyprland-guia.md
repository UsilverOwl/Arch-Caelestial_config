# Caelestia Shell + Hyprland: comandos, atajos y configuración

Equipo: Arch Linux, Hyprland (config en Lua: `~/.config/hypr/hyprland.lua`), monitor `HDMI-A-1`.
Fecha de la configuración: 2026-10-23.

## Atajos de teclado

`SUPER` = tecla Windows.

### Ventanas y sistema
| Atajo | Acción |
|---|---|
| `SUPER + Q` | Abrir terminal (kitty) |
| `SUPER + C` | Cerrar ventana |
| `SUPER + M` | Salir de Hyprland |
| `SUPER + E` | Gestor de archivos (dolphin) |
| `SUPER + V` | Alternar ventana flotante |
| `SUPER + F` | Pantalla completa (alternar) |
| `SUPER + R` | Launcher antiguo (hyprlauncher) |
| `SUPER + P` | Pseudo-tiling |
| `SUPER + J` | Cambiar división (togglesplit) |
| `SUPER + flechas` | Mover el foco |
| `SUPER + 1…0` | Ir al workspace 1…10 |
| `SUPER + Shift + 1…0` | Mover ventana al workspace 1…10 |
| `SUPER + S` | Mostrar/ocultar workspace especial "magic" |
| `SUPER + Shift + S` | Mover ventana al workspace especial |
| `SUPER + rueda del mouse` | Cambiar de workspace |
| `SUPER + clic izq. arrastrar` | Mover ventana |
| `SUPER + clic der. arrastrar` | Redimensionar ventana |

### Caelestia (añadidos)
| Atajo | Acción |
|---|---|
| `SUPER + Space` | Launcher de Caelestia (`>` para modo comandos) |
| `SUPER + L` | Bloquear pantalla |
| `SUPER + I` | Ajustes gráficos (Nexus) |
| `SUPER + N` | Alternar No molestar |
| `SUPER + Shift + V` | Historial del portapapeles |
| `SUPER + .` | Selector de emojis |
| `Print` | Captura de pantalla |
| `SUPER + Print` | Captura de una región |
| `Alt + Tab` | Pasar a la siguiente ventana del escritorio |
| Mantener `SUPER` + `Tab` (varias veces) | Vista general con miniaturas en vivo; cada `Tab` avanza la selección y al soltar `SUPER` salta a esa ventana |
| `SUPER + Shift + Tab` | Retrocede la selección en la vista general |
| `Esc` (con la vista abierta) | Cierra sin cambiar. También: flechas, `Enter` o clic para elegir |
| `SUPER + W` | Buscador de ventanas por texto (script `~/.local/bin/ventanas`) |

### Teclado e idioma
| Atajo | Acción |
|---|---|
| `Alt + Shift` | Alternar español latinoamericano ⇄ inglés (`latam,us`) |

### Teclas multimedia (ya existentes)
Volumen +/−/mute, micrófono mute, brillo +/−, siguiente/pausa/anterior (`wpctl`, `brightnessctl`, `playerctl`).

## Comandos

### Shell de Caelestia
```bash
caelestia shell -d                                   # lanzar el shell
env QS_ICON_THEME=Papirus-Light caelestia shell -d   # con iconos (como en el arranque)
pkill -x qs                                          # detener el shell
qs log -c caelestia | tail                           # ver errores
caelestia shell -s                                   # listar comandos IPC
caelestia shell nexus open                           # ajustes gráficos
caelestia shell drawers toggle dashboard             # panel de arriba (o launcher, sidebar...)
caelestia shell lock lock                            # bloquear
caelestia shell notifs toggleDnd                     # No molestar
caelestia shell idleInhibitor enable                 # evitar suspensión automática
caelestia shell idleInhibitor disable
```

### Colores y fondo
```bash
caelestia scheme list
caelestia scheme get
caelestia scheme set -n catppuccin -f latte -m light   # el actual
caelestia scheme set -n catppuccin -f mocha -m dark    # volver al oscuro
caelestia scheme set -n nord -m light
caelestia scheme set -n dynamic -v vibrant             # colores desde el fondo
caelestia wallpaper -f /ruta/imagen.jpg                # fondo fijo
```
Esquemas: dracula, darkgreen, catppuccin (mocha, macchiato, frappe, latte), everblush, caelestia, solarized, tokyonight, oldworld, nord, everforest, shadotheme, onedark, gruvbox, rosepine (moon, main, dawn), dynamic.

### Utilidades
```bash
caelestia screenshot            # captura
caelestia screenshot -r -f      # región con pantalla congelada
caelestia clipboard             # historial del portapapeles
caelestia emoji -p              # selector de emojis
```

### Fondo animado (mpvpaper)
```bash
paru -S mpvpaper
mpvpaper -o "no-audio loop hwdec=auto" HDMI-A-1 ~/.local/share/wallpapers/monochrome-daydreams-1080p.mp4
pkill mpvpaper
ffmpeg -i entrada.mp4 -vf scale=1920:1080 -c:v libx264 -crf 20 -an salida.mp4
```
Un archivo `.mlw` (MyLiveWallpapers) es cifrado y solo funciona en Windows: hay que descargar la versión `.mp4`.

### Hyprland
```bash
hyprctl reload                                   # recargar la config
hyprctl configerrors                             # ver errores
hyprctl dispatch 'hl.dsp.window.fullscreen()'    # pantalla completa por comando
hyprctl keyword input:kb_layout latam            # probar teclado sin guardar
```
En Hyprland con Lua, los dispatchers de `hyprctl dispatch` se escriben como expresiones Lua.

### Sistema
```bash
sudo pacman -Syu                        # actualizar todo (nunca solo -Sy)
sudo pacman -S papirus-icon-theme       # iconos
systemctl --user disable waybar         # waybar fuera del arranque
systemctl --user enable --now waybar    # reactivarla
kitten themes                           # tema de kitty
```

## Autostart (en `hyprland.lua`)
```lua
hl.on("hyprland.start", function ()
  hl.exec_cmd("mpvpaper -o 'no-audio loop hwdec=auto' HDMI-A-1 ~/.local/share/wallpapers/monochrome-daydreams-1080p.mp4")
  hl.exec_cmd("env QS_ICON_THEME=Papirus-Light caelestia shell -d")
end)
```

## Configuración de `~/.config/caelestia/shell.json`
```json
{
  "appearance": {
    "font":    { "scale": 0.7 },
    "padding": { "scale": 0.7 },
    "spacing": { "scale": 0.7 },
    "transparency": { "enabled": true }
  },
  "background": { "wallpaperEnabled": false },
  "bar": { "entries": [ "logo", "workspaces", "spacer", "activeWindow (desactivado)", "spacer", "tray", "clock", "statusIcons", "power" ] }
}
```
- `font`, `padding`, `spacing` con `scale` reducen el alto de los paneles. `padding`/`spacing` cambian el alto mucho y el ancho poco (~3 %). Cambian el aspecto de toda la interfaz.
- `bar.activeWindow.compact` solo acorta el título (usa lo que hay después de un guion). Para ocultar el título vertical se desactiva la entrada `activeWindow` en `bar.entries`.
- Opciones de la barra (`bar`): `persistent`, `showOnHover`, `workspaces.*`, `clock.*`, `activeWindow.*`, `tray.*`, `scrollActions.*`, `popouts.*`, `entries`, `statusIcons`.
- Los tamaños fijos (`innerWidth` de la barra, anchos del dashboard) existen en el plugin, pero **no se pueden fijar** en la versión 2.5.0: `sizes`/`tokens` en `shell.json` da `Unknown option`, y un `tokens.json` aparte no tiene efecto. El grosor de la barra izquierda es de 60 px y no cambia con `padding`/`spacing`.
- Se recarga solo al guardar el archivo.

## Visualizador de audio
`background.visualiser` en `shell.json` (`enabled: true`, `autoHide: false`). Se dibuja en el fondo, detrás de las ventanas.

## Juegos: MangoHud y GameMode
- GameMode: ya instalado; `gamemoderun` existe dentro de Steam y Heroic (Flatpak).
- MangoHud: extensión Flatpak `org.freedesktop.Platform.VulkanLayer.MangoHud//26.08`. Config en `~/.config/MangoHud/MangoHud.conf`.
- Opciones de lanzamiento en Steam: `MANGOHUD=1 gamemoderun %command%`.
- Panel: `Shift_R + F12`. Límite 60 FPS <-> sin límite: `Shift_L + F1`.

## Luz nocturna (hyprsunset)
- Instalar: `sudo pacman -S hyprsunset`. Config en `~/.config/hypr/hyprsunset.conf` (perfiles por hora, hora de Bogotá). Se lanza en el autostart.
- `SUPER + B`: noche (3500 K). `SUPER + Shift + B`: colores normales. A mano: `hyprctl hyprsunset temperature 3500` / `identity`.

## Archivos y copias de seguridad
| Archivo | Para qué |
|---|---|
| `~/.config/hypr/hyprland.lua` | Atajos, autostart, teclado |
| `~/.config/caelestia/shell.json` | Barra, escala, transparencia |
| `~/.config/kitty/kitty.conf` | Terminal (opacidad 0.92, font_size 12) |
| `~/.local/share/wallpapers/monochrome-daydreams-1080p.mp4` | Video de fondo |
| `~/.config/hypr/hyprland.lua.bak-wallpaper` | Copia anterior de Hyprland |
| `~/.config/caelestia/shell.json.bak*` | Copias del shell |
| `~/.config/kitty/kitty.conf.bak-claude` | Copia anterior de kitty |

## Problemas conocidos y soluciones
- **Iconos rotos:** falta `papirus-icon-theme`, y el shell debe lanzarse con `QS_ICON_THEME=Papirus-Light`.
- **Panel izquierdo oscuro tras cambiar de esquema:** reiniciar el shell (`pkill -x qs; caelestia shell -d`).
- **El fondo de Caelestia tapa el video:** `background.wallpaperEnabled` en `false`.
- **Texto ilegible en la terminal:** subir `background_opacity` en kitty.
- **Nexus (ajustes) con páginas vacías:** son placeholders en la versión 2.5.0.
- **Descarga de un juego y suspender:** pausa la descarga y puede corromperla; usar `idleInhibitor enable` para que no se suspenda sola.
- **`!` al inicio de un comando:** solo funciona en el prompt de Claude Code, no en una terminal normal.

### Pestañas y primer/segundo plano (añadido 2026-11-26)
Verificado contra Hyprland 0.57.2. Config al final de `hyprland.lua`; copia previa `hyprland.lua.bak-20261126-ventanas`.

| Atajo | Acción |
|---|---|
| `SUPER + G` | Crear / deshacer **grupo** (pestañas: varias ventanas en el mismo hueco) |
| `SUPER + ALT + ←↑↓→` | Meter la ventana actual en el grupo vecino de esa dirección |
| `SUPER + SHIFT + ALT + ←` | Sacar la pestaña del grupo |
| `SUPER + T` | Pestaña siguiente |
| `SUPER + SHIFT + T` | Pestaña anterior |
| `SUPER + SHIFT + P` | **Pin**: clavar la flotante encima, en todos los escritorios |
| `SUPER + O` | Traer al frente (`bring_to_top`) |
| `SUPER + SHIFT + O` | Enviar al fondo (`alter_zorder` mode=bottom) |
| `SUPER + D` | Centrar la ventana flotante |

**Cómo se comprueba que un grupo existe:** `hyprctl clients -j` → las ventanas del grupo tienen `grouped` con 2+ direcciones y **la misma `at` y `size`**. La altura baja ~27 px: es la barra de pestañas.

**API Lua real (el stub `/usr/share/hypr/stubs/hl.meta.lua` dice solo `fun(...)`, no sirve).** Se saca provocando errores:
```bash
hyprctl dispatch "function() local _ = hl.dsp.window.move({ banana = 1 }) end"
# -> Expected one of: direction, x+y(+relative), workspace, into_group, out_of_group
```
- Fusionar ventanas: `hl.dsp.window.move({ into_group = "r" })` — **no** `group.move_window`, que mueve *dentro* del grupo y da «Window not in a group».
- `hl.dsp.group.active` exige `{ index = n }`, no una dirección.
- `hl.dsp.window.alter_zorder` exige `mode` (`"top"` / `"bottom"`), no `action`.
- La validación solo comprueba claves obligatorias y rechaza claves inexistentes; **los valores no se validan** hasta ejecutar.
- Los lookups por dirección usan el escritorio **enfocado**: targetear con `{ window = 'address:0x…' }` en un workspace no visible no funciona.

**Props válidas de `hl.window_rule`:** `float`, `center`, `size`, `min_size`, `max_size`, `pin`, `stay_focused`, `no_focus`, `opacity`, `border_size`, `rounding`, `no_shadow`, `no_blur`, `group`, `tag`, `workspace`, `move`, `no_anim`, `idle_inhibit`, `immediate`, `suppress_event`. (`no_border` NO existe → usa `border_size = 0`.)

**Trampa:** las reglas creadas en caliente con `hyprctl dispatch` **persisten hasta `hyprctl reload`**. Una regla de prueba con `group='set'` hacía que cada ventana naciera como grupo de una y contaminó dos mediciones.

**Reglas añadidas:** diálogos de archivo (por título), `pavucontrol`, `nm-connection-editor` y el agente polkit emergen flotantes y centrados. Hay reglas comentadas para VMD y PyMOL: confirma la clase con `hyprctl clients | grep class` antes de descomentar.

### Proyector / videobeam (añadido 2026-12-01)
Verificado con un Epson PJ por `HDMI-A-1`. Copia previa: `hyprland.lua.bak-20261201-proyector`.

| Atajo | Acción |
|---|---|
| `SUPER + H` | Cicla **espejo → extendido → apagado → espejo** (H de HDMI) |
| `SUPER + SHIFT + H` | Fuerza **espejo** — la tecla de pánico en una presentación |

Script: `~/.local/bin/proyectar` (Python). También `proyectar espejo|extendido|off|estado`.

**Trampa 1: `hyprctl keyword monitor` NO existe con la config en Lua.** Responde
`unknown request`. Hay que despachar una función Lua:
```bash
hyprctl dispatch "function() hl.monitor({ output = 'HDMI-A-1', mode = '1920x1080@60', position = 'auto', scale = 1.2, mirror = 'DP-2' }) end"
```

**Trampa 2: `mode = "highrr"` arruina cualquier proyector.** `highrr` maximiza la
**frecuencia**, no la resolución. El Epson ofrece `1920x1080@60.00` y `800x600@60.32`;
como 60,32 > 60,00, la regla general del bloque `hl.monitor` lo dejaba en **800×600**.
Con el ARZOPA la misma regla acierta (2560×1440@180). **Cada `hyprctl reload` vuelve a
dejar el proyector en 800×600** — por eso existe el atajo.

**Campos reales de `hl.monitor`** (sondeados provocando errores de tipo):
`output` (obligatorio, string), `mode` (string), `position` (string), `scale`,
`disabled` (bool), `mirror` (string), `transform` (int). NO existen `disable` ni `enabled`.

**Trampa 3: Hyprland no borra el espejo solo.** Cambiar `position`/`scale` deja
`mirrorOf` puesto y el monitor sigue copiando. Para salir del espejo hay que pasar
explícitamente `mirror = ''`.

**Trampa 4: tampoco reactiva una salida apagada.** Tras `disabled = true`, darle modo y
espejo no la enciende; hay que pasar `disabled = false` en la misma llamada.

**Trampa 5: un monitor en espejo no aparece en `hyprctl monitors`.** Solo en
`hyprctl monitors all`. `mirrorOf` imprime el **ID** del monitor copiado (`1` = DP-2),
no su nombre.

**Escala del espejo:** 1920/1,2 = 1600 y 1080/1,2 = 900, que es el tamaño lógico del
ARZOPA (2560×1440 a escala 1,6). Igualar los tamaños lógicos evita reescalado y bandas
negras. El script lo calcula solo.

**Por qué el script busca por descripción y no por nombre:** el ARZOPA ya se reconectó
una vez como `DP-3`. Los nombres cambian entre arranques; `GWD ARZOPA` no.

**Compartir pantalla en Zoom/Meet/Discord** es otra cosa: la gestiona
`xdg-desktop-portal-hyprland` (ya instalado y activo) y `/usr/bin/hyprland-share-picker`
sale solo cuando la aplicación lo pide. No hay comando que ejecutar.

### Salida de audio: audífonos del jack (añadido 2026-12-01)
Verificado en AMDHX, codec **Realtek ALC245**, WirePlumber 0.5.19.

| Atajo | Acción |
|---|---|
| `SUPER + A` | Cicla **auriculares → altavoces → HDMI/DP → auriculares** |
| `SUPER + SHIFT + A` | Fuerza los **audífonos** del jack de 3,5 mm |

Script: `~/.local/bin/audio` (Python). También `audio auriculares|altavoces|hdmi|estado`.

**Tres fallos encadenados, y hay que entender los tres:**

1. **El codec no detecta el jack.** `analog-output-headphones` sale siempre
   `not available`, con grupo de disponibilidad «Legacy 4» — señal de que el BIOS no
   entrega los *pin defaults* correctos. PipeWire por tanto nunca conmuta solo.
2. **Los audífonos no son un *sink*, son un *puerto*** del sink analógico, compartido con
   los altavoces. **Ningún atajo que alterne sinks puede llegar a ellos**: hay que usar
   `pactl set-sink-port`, que sí acepta un puerto marcado `not available`.
3. **El efecto colateral que lo arruinaba todo.** Medido:

   | Puerto activo del sink analógico | Sink por omisión que elige WirePlumber |
   |---|---|
   | `analog-output-speaker` | analógico ✔ |
   | `analog-output-headphones` | **salta a HDMI** ✗ |

   Al marcar el puerto de audífonos, WirePlumber da el sink analógico por no utilizable y
   mueve el default al HDMI. Forzar los audífonos **costaba** el sink por omisión, y todo
   lo que se abriera después sonaba por el monitor.

   **Solución:** al elegir auriculares o altavoces, el script apaga el perfil de la
   tarjeta de audio HDMI (`pactl set-card-profile alsa_card.pci-0000_c4_00.1 off`). Sin
   un rival «disponible», WirePlumber mantiene el analógico. `audio hdmi` lo reactiva.

   **La tarjeta de audio HDMI (`pci...c4_00.1`) es independiente de la salida de vídeo:
   apagar su perfil NO afecta la imagen del videobeam.**

**Otras trampas anotadas:**
- `~/.local/state/wireplumber/default-nodes` guarda
  `default.configured.audio.sink` (lo que pediste) **separado** de
  `default.audio.sink` (lo que WirePlumber usa). Si difieren, WirePlumber está
  rechazando tu elección — es el síntoma a buscar.
- El puerto de altavoces quedó guardado con `"mute":true` en `default-routes`; sin un
  `set-sink-mute 0` el cambio parece no hacer nada.
- Usa `pactl -f json`: la salida de texto está traducida («Puerto activo») y parsearla se
  rompe al cambiar de idioma.
- El sink «HDMI» de este equipo se describe como **«HDMI / DisplayPort 3»**: es el ARZOPA
  por DisplayPort, no necesariamente el proyector.
- Nada se identifica por índice: los índices de sink cambian en cada arranque. El sink
  analógico es el que tiene un puerto de tipo `Headphones`.

**Pendiente (arreglo de fondo, necesita sudo):** `hdajackretask` del paquete `alsa-tools`
para sobreescribir la configuración de pines del ALC245 y que el jack se detecte de
verdad. Con eso sobrarían el script y los atajos.

#### Corrección del 2026-12-01 (misma tarde): la causa real era otra

La sección anterior culpaba al sink HDMI por robar el *default*. Eso pasa, pero **no
era lo que dejaba sin sonido**. Al volver a fallar se midió lo siguiente:

**Síntoma exacto:** los flujos quedan con `sink = 4294967295` (= `0xFFFFFFFF`, −1:
**huérfanos**, sin enlazar a nada). El enrutamiento se ve perfecto —puerto de audífonos
activo, sink sin mute, volumen 40 %— pero `pw-link -l` muestra **0 enlaces**.
`pactl move-sink-input` devuelve `rc=0` y no hace nada.

**El hardware NO tiene la culpa.** El driver invierte los amplificadores como debe:

| Puerto PipeWire | `0x14` altavoz interno | `0x21` jack de audífonos |
|---|---|---|
| `analog-output-speaker` | `[0x00 0x00]` activo | `[0x80 0x80]` muteado |
| `analog-output-headphones` | `[0x80 0x80]` muteado | `[0x00 0x00]` **activo** |

Y el pin tiene detección de verdad: `Pincap 0x0001001c: OUT HP EAPD Detect`,
`Unsolicited: tag=01, enabled=1`, `Pin Default 0x04214010: [Jack] HP Out at Ext Right`.

**Mecanismo real:** mientras exista **otro puerto disponible en el mismo sink**,
WirePlumber se niega a mantener flujos en un puerto `not available` y los desenlaza.
Medido con audio sonando: `RUNNING` con 8 enlaces → al pasar a audífonos, `IDLE` con 0.
No depende de `RUNNING` vs `IDLE`: ocurre siempre.

**Solución:** ocultar el puerto de altavoces con una regla de WirePlumber. Sin
alternativa, WirePlumber mantiene el enlace. Archivo
`~/.config/wireplumber/wireplumber.conf.d/50-alc245-auriculares.conf`:

```
monitor.alsa.rules = [
  { matches = [ { device.name = "alsa_card.pci-0000_c4_00.6" } ]
    actions = { update-props = { api.acp.hidden-ports = [ "analog-output-speaker" ] } } }
]
```

El script `audio` **reescribe esa regla y reinicia WirePlumber** al cruzar entre
audífonos y altavoces (≈3 s de silencio). Borrar el archivo y reiniciar el servicio
revierte todo.

**Segundo hallazgo, imprescindible:** tras reiniciar WirePlumber el puerto aparece como
activo pero el amplificador `0x21` sigue en `[0x80 0x80]` —muteado—. **`pactl
set-sink-port` es lo único que reaplica la ruta del mezclador ALSA**, y hay que
reemitirlo *aunque el puerto ya figure activo*. Por eso el script lo manda dos veces.

**Daño colateral:** un flujo ya huérfano **no se puede recuperar**. Hay que volver a la
aplicación para que recree el flujo, o reiniciarla.

**Arreglo de fondo (pendiente, necesita sudo):** `sudo pacman -S alsa-utils` y manejar
los kcontrols `Headphone Playback Switch` / `Speaker Playback Switch` con `amixer -c 1`,
dejando el puerto de PipeWire siempre en altavoces. Así no haría falta ocultar puertos
ni reiniciar WirePlumber. **`amixer` no está instalado en este equipo** (`alsa-utils` y
`alsa-tools` ausentes), que es la razón de todo este rodeo.

#### (SUPERADA por la cuarta iteración, más abajo) Tercera iteración del 2026-12-01

Las dos secciones anteriores quedan **superadas**. Ni apagar el HDMI ni ocultar puertos
con `api.acp.hidden-ports` resolvían el fondo: el sonido salía «un momento y después
nada» porque WirePlumber desenlazaba los flujos.

**Principio:** *nunca* se usa el puerto de auriculares de PipeWire.

| Capa | Qué se hace |
|---|---|
| PipeWire | El puerto se deja **siempre** en `analog-output-speaker`, que tiene disponibilidad conocida ⇒ WirePlumber nunca desenlaza. |
| Mezclador ALSA | El enrutado real, con `amixer`: `Speaker mute` + `Headphone unmute` para audífonos, y al revés para altavoces. |

```bash
amixer -c 1 sset Speaker 0% mute       # audífonos
amixer -c 1 sset Headphone 100% unmute
```

**Orden obligatorio:** primero `pactl set-sink-port`, después `amixer`. `set-sink-port`
reaplica la ruta del mezclador de ACP y pisa lo que haya hecho `amixer`.

**Verificado** con reproducción continua, sin la regla de WirePlumber y con los tres
puertos visibles: 15 s con `puerto=analog-output-speaker`, **6 enlaces constantes**,
`HP=[on] SPK=[off]` y el amplificador del pin `0x21` en `[0x00 0x00]` sin una caída.
Y la ruta que guarda WirePlumber pasó a ser `["analog-output-speaker"]`, la segura.

**Requisito:** `alsa-utils` (instalado el 2026-12-01). Sin `amixer` esto no es posible, y
es la razón de las dos iteraciones fallidas anteriores.

**Al reiniciar arrancarás en altavoces.** No existe `/var/lib/alsa/asound.state` y
`alsa-restore`/`alsa-state` están `static`+`inactive`, así que el mezclador vuelve a los
valores por omisión del driver (Headphone muteado). Una pulsación de `SUPER+SHIFT+A`
y listo. Para que persista haría falta, con sudo:
`sudo alsactl store` y habilitar el guardado al apagar.

**Diagnóstico rápido si vuelve a fallar:**
```bash
audio estado                                   # lo resume todo
pw-link -l | grep -c analog-stereo             # 0 con audio sonando = roto
amixer -c 1 sget Headphone                     # debe decir [on]
pactl -f json list sink-inputs | grep -c 4294967295   # flujos huérfanos
```
Un flujo con `sink = 4294967295` **no se recupera**: hay que reiniciar la aplicación.

#### Cuarta iteración del 2026-12-01 — ESTA es la buena

**Por qué falló la tercera** (puerto en `speaker` + enrutar con `amixer`): **ACP mutea las
dos salidas cuando el sink se suspende** (~14 s sin audio) y al reanudar reaplica la ruta
del puerto *activo*, pisando a `amixer`. Medido:

```
1. recién aplicado       HP=[on]  SPK=[off] 0x21=[0x00 0x00] RUNNING
4. tras 14 s suspendido  HP=[off] SPK=[off] 0x21=[0x80 0x80] IDLE
```

Eso **era** exactamente «suena un momento y después nada». No se puede ganar a ACP con
`amixer`: el puerto activo tiene que ser ya el correcto.

**Solución: dejar visible UN SOLO puerto**, con `api.acp.hidden-ports` en
`~/.config/wireplumber/wireplumber.conf.d/50-alc245.conf`:

| Modo | Puerto que se oculta | Puerto activo resultante |
|---|---|---|
| auriculares | `analog-output-speaker` | `analog-output-headphones` |
| altavoces | `analog-output-headphones` | `analog-output-speaker` |

Resuelve las dos cosas a la vez:
- WirePlumber **no tiene alternativa**, así que no desenlaza los flujos.
- ACP **reaplica siempre la ruta correcta** al reanudar, porque es la única que hay.

**Verificado** el ciclo completo (aplicar → reproducir → 20 s suspendido → reanudar) y
cinco cambios consecutivos auriculares⇄altavoces: puerto correcto, `HP=[on]`,
`0x21=[0x00 0x00]` y enlaces al reanudar, sin una sola caída.

**Coste:** cambiar entre audífonos y altavoces reescribe la regla y reinicia WirePlumber
(≈3 s de silencio). Dentro de un mismo modo, nada.

**Dos trampas que costaron un bug cada una:**
- `set-sink-port` hay que **reemitirlo** aunque el puerto ya figure activo: es lo único
  que reaplica la ruta del mezclador, y tras un reinicio de WirePlumber el pin `0x21`
  sigue muteado hasta entonces. El script lo manda dos veces.
- No busques el sink analógico «por tener puerto de auriculares»: en modo altavoces ese
  puerto está oculto y da «No hay salida analógica». Hay que aceptar auriculares **o**
  altavoz.

**`0 enlaces` no es avería por sí solo:** en silencio es lo normal. Solo delata problema
si hay audio sonando y sigue en 0.

## El ARZOPA a 120 Hz: por qué se apagaba la pantalla en pantalla completa (2026-12-03)

**Síntoma:** al poner un juego o un vídeo en pantalla completa, el monitor se
apaga. En el log de Hyprland aparece `drm: Connector DP-2 disconnected`.

### La hipótesis que medí y descarté

La primera sospecha razonable era el **reloj de memoria de la iGPU**: a
frecuencias de refresco altas, amdgpu no puede bajar el `mclk`, y bajo carga
eso provoca parpadeos. Se comprueba sin root:

```bash
cat /sys/class/drm/card1/device/pp_dpm_mclk   # el * marca el estado activo
```

Resultado medido a 180, 100 y 60 Hz: **2400 MHz en los tres casos**. El reloj
de memoria no depende de la frecuencia del monitor aquí, así que esta
explicación no se sostiene. La anoto porque es la que más aparece al buscar en
internet, y en este equipo es falsa.

### La que sí cuadra: el ancho de banda del enlace

El ARZOPA lleva **vídeo, datos USB y corriente por un solo USB-C**. Cuando el
puerto negocia **2 carriles** de DisplayPort (los otros dos quedan para USB 3),
el techo útil es **~12,96 Gb/s** (HBR3 con codificación 8b/10b). A 8 bits por
color, 2560×1440 necesita:

| Frecuencia | Ancho de banda | ¿Cabe en 2 carriles? |
|---|---|---|
| 180 Hz | ~17,4 Gb/s | **no** |
| 165 Hz | ~15,9 Gb/s | **no** |
| 144 Hz | ~13,9 Gb/s | **no** |
| **120 Hz** | **~11,6 Gb/s** | **sí**, con margen |
| 100 Hz | ~9,7 Gb/s | sí, más margen |

A 180 Hz el enlace solo funciona apurado (o con compresión DSC), y en pantalla
completa —cuando la GPU consume más corriente del mismo conector— deja de
entrenar y cae. **120 Hz es la frecuencia más alta que entra sin compresión.**

Lo importante: **la resolución no baja**. Siguen siendo 2560×1440. Lo que se
reduce es cuántas veces por segundo se envía esa imagen.

### Lo que quedó configurado

En `~/.config/hypr/hyprland.lua`, **después** de la regla general `output = ""`:

```lua
hl.monitor({
    output   = "desc:GWD ARZOPA",
    mode     = "2560x1440@120",
    position = "auto",
    scale    = 1.6,
})
```

**Dos detalles que importan:**

1. **`desc:` funciona en `hl.monitor`** (verificado). Hay que usarlo: el ARZOPA
   se reconecta unas veces como `DP-2` y otras como `DP-3` o `HDMI-A-1`, así
   que una regla por nombre se cae sola. Por descripción no.
2. **El orden manda.** La regla general (`output = ""`, `mode = "highrr"`) sigue
   arriba y se aplica a cualquier otra salida; la específica va después y gana
   sobre el ARZOPA. Si borras el bloque, `highrr` vuelve a poner 180 Hz.

También se bajó `fps_limit` de **180 a 120** en `~/.config/MangoHud/MangoHud.conf`:
renderizar por encima de la frecuencia del monitor solo gasta corriente del
mismo conector que se está cayendo.

Copias de seguridad: `hyprland.lua.bak-20261203-120hz` y `MangoHud.conf.bak-20261203`.

### Si aún así parpadea

Baja a **100 Hz** en esa misma línea: da ~3 Gb/s más de margen. Y si tampoco,
la causa es física y ya no la arregla la configuración — toca probar **otro
cable USB-C con DP Alt Mode** y **alimentar el monitor por su segundo USB-C con
un cargador de pared**, para que el vídeo y la corriente dejen de compartir
conector.


### Lo que NO funciona: 180 Hz con bajada automática a 120 en pantalla completa

Idea razonable y la probé: dejar 180 Hz en el escritorio y bajar a 120 solo al
entrar en pantalla completa. Es construible — el evento Lua existe:

```lua
hl.on("window.fullscreen", function () hl.dsp.exec_cmd("refresco-auto") end)
```

El evento entrega el objeto de ventana pero **no dice si entra o sale** de
pantalla completa; hay que consultarlo con `hyprctl clients -j` (el campo
`fullscreen` vale 0 = no, 1 = maximizada, 2 = pantalla completa). Eso hace
`~/.local/bin/refresco-auto`, que además lleva antirrebote y evita el modeset
si ya está en la frecuencia correcta.

**Falló en la primera prueba y tumbó el monitor** (2026-12-03): con la base en
180 Hz, la primera ventana en pantalla completa cortó el enlace antes de que el
script llegara a bajar a 120. El log: `drm: Connector DP-2 disconnected` →
`Cannot commit a disconnected output`, y **todos** los conectores de
`/sys/class/drm/card1-*/status` en `disconnected`. No se recupera por software:
hay que desconectar y volver a conectar el USB-C.

**El motivo es estructural, no un fallo del script.** Cambiar de modo *es* una
renegociación del enlace, y ahí se hace justo en el instante crítico: la
protección llega tarde por diseño. Lo que protege es no llegar nunca a 180.

Por eso quedó **120 Hz fijo** y el `hl.on` comentado. El script sigue instalado
por si algún día cambia el cable: para reactivarlo, descomentar esa línea y
poner 180 en la regla del monitor.

**De paso, esto es el primer dato duro:** es la primera vez que el corte se
reproduce a voluntad, y se reprodujo **a 180 Hz en pantalla completa**, no a
120. Apoya la explicación del ancho de banda.

## Menús gráficos para audio y proyector, con iconos (2026-12-03)

`SUPER+A` y `SUPER+H` ya no ciclan a ciegas: abren un menú de **fuzzel** con
iconos donde se elige la salida con el ratón o las flechas. La opción activa
va marcada con `●`.

| Atajo | Qué hace |
|---|---|
| `SUPER + A` | menú de salida de audio |
| `SUPER + SHIFT + A` | fuerza auriculares, sin menú |
| `SUPER + H` | menú del proyector |
| `SUPER + SHIFT + H` | fuerza espejo, sin menú (tecla de pánico) |

### Por qué se cambió el ciclo por un menú

**Esa era la causa de «no suenan los auriculares».** Con el ciclo, una
pulsación de más dejaba la salida en HDMI y el sonido se iba al monitor sin
decir nada. El estado medido cuando lo reportó:

```
puerto PipeWire : analog-output-headphones   <- correcto
amixer Headphone: [on]                       <- correcto
default actual  : ...hdmi-stereo-extra2      <- AQUI estaba el fallo
```

Todo el camino analógico estaba bien; simplemente nadie le mandaba audio.

### El protocolo de iconos de fuzzel

fuzzel en modo `--dmenu` acepta un icono por línea con este formato:

```
etiqueta\0icon\x1fnombre-del-icono
```

`\0` es un byte nulo y `\x1f` el separador de unidad. Con `--icon-theme
Papirus-Light`. Iconos usados: `audio-headphones`, `audio-speakers`,
`video-display`, `xfce4-display`, `display-brightness`.

Detalle útil: el menú de audio lee el **nombre real de la pantalla del ELD**
(`/proc/asound/cardN/eld#0.M`, campo `monitor_name`), así que dice
«Pantalla · ARZOPA» y, con el videobeam conectado, lo distinguirá por su
nombre. El perfil `output:hdmi-stereo-extraM` corresponde al `eld#0.M`.

### Por qué el jack no funciona «siempre» — la explicación completa

Son **tres** fallos encadenados, no uno. Los dos primeros ya estaban resueltos;
el tercero se encontró ahora.

1. **WirePlumber desenlaza los flujos** de un sink cuyo puerto activo está
   `not available` mientras exista otro puerto disponible.
   → Resuelto dejando **un solo puerto visible** (`api.acp.hidden-ports`).

2. **ACP mutea las dos salidas al suspenderse el sink** (~14 s en reposo) y
   reaplica la ruta del puerto activo al reanudar, pisando a `amixer`.
   → Resuelto por lo mismo: si solo hay un puerto, la ruta que reaplica es la
   correcta.

3. **WirePlumber nunca ELIGE el sink analógico como salida por omisión**
   mientras exista otro sink con un puerto disponible. Y da igual la
   prioridad: medidas, analógico **1009** frente a HDMI **616**, y aun así
   gana el HDMI. La disponibilidad pesa más que la prioridad.
   → Por eso `audio` pone el perfil de la tarjeta HDMI en `off`. **Ese paso
   no es opcional, es lo que sostiene todo lo demás.**

El origen de los tres es el mismo: el ALC245 declara
`analog-output-headphones` como `not available`. Y no es un pin mal
configurado — el BIOS lo describe bien:

```
Pincap 0x0001001c: OUT HP EAPD Detect
Pin Default 0x04214010: [Jack] HP Out at Ext Right
```

Tiene capacidad de detección y está declarado como jack. Lo que no llega es el
**aviso de presencia** del jack. Por eso un retaseo de pines (`hdajackretask`)
probablemente no arreglaría nada: no hay nada que corregir en el pin.

### Dos defectos reparados de paso

- **Carrera al apagar el HDMI.** Si el perfil HDMI acababa de activarse,
  `set-card-profile off` no surtía efecto a la primera y el sonido se quedaba
  en el monitor. `audio` ahora **verifica y reintenta hasta 8 veces** que el
  sink por omisión es realmente el analógico.
- **Volumen guardado a cero.** WirePlumber guarda el volumen **por puerto** en
  `~/.local/state/wireplumber/default-routes`. El de altavoces tenía
  `0.000546` — un 8 % que pactl muestra y que es prácticamente inaudible.
  `audio` rescata ahora cualquier salida por debajo del 10 %, la sube al 50 %
  **y lo dice por notificación** (nada de magia silenciosa).

También se limpiaron del estado de WirePlumber unas entradas
`default.configured.audio.sink.0` y `.1` que apuntaban al HDMI y mandaban
sobre la preferencia real. Copia: `default-nodes.bak-20261203`.

### Para depurar

```bash
audio estado        # puerto, amixer, enlaces, sink por omision y salida en uso
proyectar estado    # ahora funciona tambien sin proyector conectado
```

Copias: `audio.bak-20261203-menu`, `proyectar.bak-20261203-menu`.

## El audio de los audífonos tumbaba el navegador (2026-12-03, II)

Síntoma: al elegir **Auriculares** en SUPER+A, YouTube dejaba de cargar y mostraba
*«Se produjo un error en el procesador de audio. Reinicia tu computadora.»*

No era el navegador. Eran **dos cosas distintas**, y ninguna se veía desde arriba.

### 1. Cambiar de salida reiniciaba WirePlumber

El truco anterior (ocultar un puerto con `api.acp.hidden-ports`) obligaba a
reescribir la regla y reiniciar el servicio en **cada** cambio
audífonos↔altavoces. Reiniciar WirePlumber destruye todos los nodos de audio
del sistema; al navegador le desaparece el dispositivo de salida en mitad de la
reproducción y da el vídeo por perdido. En el journal del 2026-12-03 se ven los
tres reinicios, a las 12:05:09, 12:05:17 y 12:06:30, uno por pulsación.

**Arreglo:** la regla pasa a ser **estática** y dice otra cosa:

```
api.acp.auto-port = false
```

La raíz no era que el puerto estuviera `not available`, sino que **ACP cambiaba
de puerto por su cuenta** al ver otro disponible, y el flujo se iba detrás. Con
`auto-port = false` el puerto se queda donde lo ponga `pactl set-sink-port`.
De regalo, desaparece el muteo al suspender: medido, tras 20 s suspendido el
amplificador del jack (nodo `0x21`) seguía en `[0x00 0x00]`.

### 2. Con los audífonos puestos, ningún programa nuevo podía sonar

Este es el que daba el error de YouTube, y llevaba ahí desde el principio.
WirePlumber **descarta por completo** un nodo cuya ruta actual dice
`available = "no"`:

```
/usr/share/wireplumber/scripts/
  linking/find-best-target.lua:72    -> no lo acepta como destino de un flujo
  default-nodes/rescan.lua:112       -> ni lo mete en la lista de candidatos
  lib/linking-utils.lua:367          -> haveAvailableRoutes(), las dos pasan por aquí
```

Por eso tampoco servía de nada la prioridad (analógico 1009 contra HDMI 616): el
nodo descartado ni llega a la función que suma +30000 a «la que eligió el
usuario» (`find-selected-default-node.lua`). Comprobación directa: con los
audífonos activos, `pw-play` sin `--target` respondía
**`no target node available`**. Los flujos que YA estaban enlazados seguían
sonando; los nuevos, no. De ahí lo de «hace un momento funcionaba».

**Arreglo:** parchear esa única función para esta tarjeta.

```
~/.local/share/wireplumber/scripts/parche-rutas-alc245.lua
~/.config/wireplumber/wireplumber.conf.d/51-parche-rutas-alc245.conf
```

Se puede porque `require` cachea el módulo: todos los scripts leen la misma
tabla y resuelven el campo al llamarlo, así que basta sustituir la función.

> **Trampa:** el script tiene que ir en `~/.local/share/wireplumber/scripts/`.
> En `~/.config/wireplumber/scripts/` **no lo encuentra** y, como el componente
> está declarado `required`, WirePlumber entra en bucle de reinicio
> (`Could not locate script`) hasta que systemd lo marca `failed`. Para salir:
> `systemctl --user reset-failed wireplumber && systemctl --user start wireplumber`.

Con el parche puesto, medido: tarjeta HDMI **encendida**, puerto de audífonos
activo, el sink analógico retiene la salida por omisión y un flujo nuevo se
enlaza solo. Ya no hace falta apagar el perfil HDMI (el script lo conserva como
último recurso, pero no llega a usarlo) y ya no se reinicia nada.

Arreglo de fondo pendiente, a nivel de kernel: el pin `0x21` admite
*jack detect override* (misc bit 0). `0x04214010` → `0x04214110` haría que ALSA
diera el jack por presente siempre. Se probaría en caliente con
`/sys/class/sound/hwC1D0/user_pin_configs` + `reconfig`, pero **necesita sudo** y
hay que desactivar `Auto-Mute Mode` para que no silencie los altavoces.

### Orden de operaciones en `audio` (por qué importa)

```
puerto -> sink por omisión -> MOVER LOS FLUJOS -> (si hiciera falta) apagar HDMI
```

Mover un flujo con `move-sink-input` es transparente para el programa que suena.
Quitarle el dispositivo de debajo, no. Antes se apagaba el HDMI **primero**, y
eso mataba el audio del navegador aunque todo lo demás quedara perfecto.

Copias: `audio.bak-20261203-autoport`.

## La pantalla de bloqueo vuelve a ser la del shell (2026-12-03)

| Atajo | Qué hace |
|---|---|
| **SUPER+L** | candado de **Caelestia** (contraseña, reloj, notificaciones, medios) |
| **SUPER+SHIFT+L** | candado antiguo: `bloquear` (swaylock-plugin + vídeo de los robots) |

SUPER+SHIFT+L es la red de seguridad: el candado de Caelestia ya se cayó una vez
al despertar la pantalla, y fue el motivo de cambiarlo el 2026-11-08. Si vuelve
a pasar, ese atajo funciona incluso con la pantalla roja de *lockscreen app died*.

El candado de Caelestia **no admite vídeo de fondo**: `modules/lock/LockSurface.qml`
carga una imagen (`Config.lock.useWallpaper` → el fondo actual) o una copia
congelada de la pantalla. Por eso el vídeo se separa del candado y pasa a ser
salvapantallas:

```
10 min sin tocar nada  ->  salvapantallas-video   (vídeo a pantalla completa)
15 min                 ->  candado de Caelestia   (pide la contraseña)
20 min                 ->  pantalla apagada
```

Los tiempos los dispara Caelestia, en `~/.config/caelestia/shell.json`,
`general.idle.timeouts`. El primero tiene `returnAction` para quitar el vídeo en
cuanto toques algo. La acción `"lock"` (cadena, no lista) es la que entiende
`modules/IdleMonitors.qml` como «candado del shell».

### Cambiar el vídeo del salvapantallas

```bash
salvapantallas-video elegir     # menú con los vídeos de ~/.local/share/wallpapers
salvapantallas-video probar     # verlo ahora; cualquier tecla lo quita
```

Para añadir uno nuevo a partir de un salvapantallas de xscreensaver:

```bash
grabar-salvapantallas NOMBRE 180
```

Tres minutos **sin tocar nada**: si mueves el ratón o el teclado, la animación
se congela aunque ffmpeg siga grabando. Queda como
`~/.local/share/wallpapers/NOMBRE-bloqueo.mp4` y aparece solo en el menú.

Copias: `hyprland.lua.bak-20261203-candado`, `shell.json.bak-20261203`.

## La pantalla roja de «lockscreen app died»: causa encontrada (2026-12-03)

**No se caía el candado. Lo matábamos nosotros.**

El candado de Caelestia no es un programa aparte: es una superficie del propio
shell, el proceso **`qs`**. Y `reparar-escritorio`, que se dispara en cada evento
`monitor.added` —o sea, en cada parpadeo del ARZOPA—, hacía esto:

```bash
pkill -x qs      # para que Caelestia recupere sus barras
```

Con el candado antiguo (swaylock-plugin, proceso independiente) eso era
inofensivo. Con el de Caelestia, matar `qs` **mata el cliente del candado**, y
entonces Hyprland pinta la pantalla roja (`lockdead`).

La prueba, al segundo:

```
12:24:32.367   touch reparar-escritorio.sello      <- parpadeó el monitor
12:24:32       arranca el proceso qs               <- lo acababa de matar
12:24:51       qs[...]: PAM _pam_init_handlers     <- el usuario pulsa SUPER+L
```

Y el contexto: **8 desconexiones de DP-2** en 4 h 27 min de sesión. Cada una es
una oportunidad de que pase, y por eso nunca se arreglaba «solo».

### El arreglo: `~/.local/bin/candado`

Una única puerta de entrada al bloqueo, que además vigila:

| Pieza | Qué cambia |
|---|---|
| **SUPER+L** | llama a `candado`, no al IPC directo |
| **inactividad 15 min** | `shell.json` → `idleAction: ["…/candado"]` (antes `"lock"`) |
| **antes de suspender** | `hypridle.conf` → `candado --fondo` |
| `reparar-escritorio` | **no toca `qs` si hay un candado echado**; anota la reparación y la hace al desbloquear |
| `reiniciar-shell` | mismo guardia (SUPER+SHIFT+R ya no puede romper el candado) |
| `hyprland.lua` | `misc.lockdead_screen_delay = 5000` (antes 1000) |

`candado` mantiene una marca mientras la pantalla está bloqueada y **vigila
`qs`**: si desaparece, lo relanza y vuelve a echar el candado solo —lo mismo que
pulsar SUPER+L, pero sin enterarte—, hasta 5 veces seguidas antes de rendirse y
avisar. Lo permite `misc.allow_session_lock_restore = true`.

Con `lockdead_screen_delay = 5000` ni se ve el bache: Hyprland espera 5 s antes
de pintar el rojo y la recuperación tarda ~2 s. **No afecta a la seguridad:**
durante esa espera la sesión sigue bloqueada, solo cambia lo que se dibuja.

### Detalle fino: el testigo es el flock, no el fichero

`reparar-escritorio` no se fía del fichero de marca (podría quedar huérfano si
`candado` muriera). Pregunta por el **flock**:

```bash
! flock -n "$XDG_RUNTIME_DIR/candado.lock" -c true   # no se puede coger -> candado vivo
```

Verificado en las dos ramas: con el flock cogido aplaza (5 ms, sin tocar `qs`) y
sin él repara.

### Lo que esto NO arregla

El parpadeo del USB-C sigue ahí: 8 cortes en una sesión. Esto solo impide que un
corte te eche de la pantalla de bloqueo. La causa física sigue pendiente de
probar: **otro cable USB-C con DP Alt Mode** y un **cargador de pared en el
segundo USB-C del monitor**.

Copias: `reparar-escritorio.bak-20261203-candado`, `reiniciar-shell.bak-20261203`,
`hypridle.conf.bak-20261203`, `hyprland.lua.bak-20261203-candado`.

## ¿De quién es el fondo de pantalla? Hay tres capas (2026-12-03)

Pregunta del usuario: *«el fondo actual se pone como fondo del shell o como fondo
de alguna aplicación? a veces se pone el fondo de Hyprland y se quita el que
seleccioné»*. Tenía razón en lo de las capas. Son tres, y se ven con
`hyprctl layers`:

```
nivel 0 (background)  mpvpaper                 1600x900   <- TU fondo
nivel 1 (bottom)      caelestia-background     1600x900   <- TRANSPARENTE
nivel 2 (top)         caelestia-drawers, …                <- barras y paneles
        (debajo de todo)  el fondo propio de Hyprland     <- el que "aparece"
```

- **Tu fondo no es del shell ni de ninguna aplicación.** Lo dibuja `mpvpaper`,
  un cliente independiente que pide una superficie de capa *background*. Vale
  tanto para vídeo como para imagen (`mpvpaper -o "no-audio loop
  image-display-duration=inf" '*' fichero.png`).
- **Caelestia también tiene una ventana de fondo**, pero con
  `background.wallpaperEnabled: false` en `shell.json` es **transparente**: solo
  sirve de lienzo para el visualizador de audio y el reloj
  (`modules/background/Background.qml` la pone en `WlrLayer.Bottom` y con
  `color: "transparent"`). Por eso se ve mpvpaper a través de ella.
- **Hyprland pinta su propio fondo por debajo de todo.** Eso es lo que asoma
  cuando mpvpaper pierde su superficie. No es que «se cambie» el fondo: es que
  se cae el que tapaba al de Hyprland.

### Dos arreglos

**1. El fondo de reserva ya no es la chica anime.** En `hyprland.lua`:

```lua
force_default_wallpaper = 0,
disable_hyprland_logo   = true,
```

Si vuelve a asomar, será negro: mucho menos confuso. Para volver atrás, `-1` y
`false`.

**2. `reparar-escritorio` ya no pregunta por el proceso, sino por la capa.**
Antes bastaba con `pgrep -x mpvpaper` — y ahí estaba el agujero: **el proceso
puede seguir vivo y haber perdido la superficie**. Falso negativo, no se
reparaba nada y te quedabas con el fondo de Hyprland. Ahora compara los
monitores activos de `hyprctl monitors -j` con las capas `mpvpaper` de
`hyprctl layers -j` y repone si falta en alguno. Se respeta la excepción del
vigilante: si existe `mpvpaper-holder`, la ausencia es a propósito (mpvpaper se
cierra solo cuando queda tapado, para no gastar GPU) y no se toca.

Probado en las dos direcciones: con mpvpaper muerto da `1` y repone; con el
fondo puesto da `0` y no hace nada.

### Pendiente, por si lo notas

El candado de Caelestia **no usa tu fondo**: usa el suyo,
`~/.local/state/caelestia/wallpaper/current`, que sigue apuntando al de serie
(`assets/wallpaper.webp`, del 1 de noviembre). Cambiarlo con el propio
`caelestia` suele **recalcular el esquema de colores** de todo el escritorio, así
que no se tocó: dilo si quieres que el candado enseñe la misma imagen.

## El escritorio sin barras y sin arreglo posible: un bloqueo mortal que yo mismo puse (2026-12-03, IV)

Esta es la secuela directa de la sección anterior, y conviene leerla como lo que
es: **un arreglo que creó un fallo peor que el que arreglaba**. Merece la pena
entenderla porque el error de razonamiento es muy común.

### Lo que pasó

A las 14:07 el ARZOPA cortó el enlace, esta vez a lo grande: **todos los
conectores DRM pasaron a `disconnected`** (no solo DP-2). Hyprland se queda
entonces sin ninguna salida real y crea una virtual llamada `FALLBACK`,
1920×1080 a 60 Hz, a la que mueve todas las ventanas y capas. Se comprueba así:

```bash
for c in /sys/class/drm/card*-*/status; do printf '%-28s %s\n' "${c%/status}" "$(cat $c)"; done
hyprctl monitors -j | python3 -c "import json,sys; print([m['name'] for m in json.load(sys.stdin)])"
# ['FALLBACK']  <- la sesión está viva, pero no sale por ningún cable
```

La sesión sigue perfectamente viva; simplemente **no se ve nada**, porque no hay
pantalla donde pintarla. Durante ~2 minutos el usuario estuvo a ciegas.

`qs` sobrevivió al viaje de ida y vuelta a `FALLBACK`, pero **tocado**: sin
superficies de capa (ni barras, ni fondo de Caelestia) y, lo importante, **con
la IPC muerta**. No contestaba.

Y aquí entra lo mío. El usuario probó sus dos botones de emergencia, a ciegas:

| hora | qué hizo | qué pasó |
|------|----------|----------|
| 14:08:47 | `SUPER+L` → `candado` | `candado` preguntó `caelestia shell lock isLocked`... y la llamada **se quedó colgada 89 s** (y seguiría). Sin timeout no vuelve nunca. Con la llamada colgada, el bucle no avanza y **su `flock` queda cogido para siempre**. |
| 14:09 | el monitor volvió → `monitor.added` → `reparar-escritorio` | Vio el `flock` cogido, dedujo «hay candado echado», escribió `reparar-escritorio.pendiente` y se fue. Para siempre. |
| 14:10:11 | `SUPER+SHIFT+R` → `reiniciar-shell` | Lo mismo: «Hay un candado echado: no toco `qs`»... **en una notificación que no se podía ver, porque precisamente no había barras**. |

Resultado: escritorio sin paneles, los dos atajos de rescate autoinhibidos y
ninguna salida salvo reiniciar la máquina. Exactamente «no podía hacer nada».

### El error de razonamiento, que es el verdadero aprendizaje

La guarda decía, con comentario orgulloso y todo:

```bash
# El testigo fiable no es el fichero de marca: es su flock. Si no se puede
# coger, «candado» sigue vivo, y si «candado» sigue vivo es que la pantalla
# está bloqueada.
```

La última frase es falsa. **Que un proceso viva no prueba un estado del
sistema; prueba que el proceso vive.** Yo había cambiado un testigo frágil (un
fichero que puede quedar huérfano) por otro igual de frágil (un proceso que
puede quedar colgado), y encima lo había declarado «fiable».

Dos reglas generales que salen de aquí:

1. **Nunca preguntes por IPC sin timeout.** Un `$(...)` sin `timeout` es una
   espera infinita esperando a que alguien se porte bien.
2. **No uses la existencia de un proceso como prueba de un estado.** Pregunta
   por el estado. Y si quien responde puede estar enfermo, pon límite a la
   espera y ten un plan para cuando no conteste.

Hay un tercer aviso, de regalo: **un mecanismo de rescate que puede negarse a
actuar tiene que poder explicar por qué por un canal que funcione cuando todo
lo demás está roto**. Una `notify-send` no vale: la pinta el shell que está
roto.

### El arreglo

Un único sitio decide si la pantalla está bloqueada, y lo dice con código de
salida: **`~/.local/bin/estado-candado`**.

| código | significado |
|--------|-------------|
| 0 | bloqueada de verdad, y el shell contesta |
| 1 | no bloqueada |
| 2 | no hay `qs` (pantalla roja de lockdead) |
| 3 | hay `qs`, pero **no contesta** |

```bash
estado-candado [segundos]     # por omisión 3 s de paciencia
estado-candado --limpiar      # retira un «candado» colgado y sus sondas
estado-candado --matar-shell  # TERM y, si no se va, KILL
```

Con eso:

- **`candado`** ya no se cuelga: su bucle mira el código. Si es 2 (muerto)
  rescata al instante —hay que llegar antes de los 5 s de
  `lockdead_screen_delay`—; si es 3 (sordo) le da 8 s de gracia por si es un
  pico de carga y luego lo mata y lo relanza; máximo 5 intentos. Y `trap ...
  EXIT` borra la marca aunque lo maten.
- **`reparar-escritorio`** y **`reiniciar-shell`** solo aplazan con el código 0.
  Con 2 o 3 llaman a `--limpiar`, retiran el `candado` colgado y reparan. El
  botón de emergencia ya no puede autoinhibirse.
- Al matar un `qs` colgado se insiste con `KILL`: a un proceso que no atiende
  señales el `TERM` puede no llegarle nunca.

Y una duplicación menos: la comprobación del fondo por capas (no por proceso)
vive ahora en **`~/.local/bin/fondo-falta`**, que comparten
`reparar-escritorio` y `reiniciar-shell`.

### Cómo se probó sin bloquear la pantalla cinco veces

`candado` acepta dos ganchos de prueba, y están ahí a propósito:
`CANDADO_PRUEBA=1` (no bloquea ni arranca nada: solo anota) y
`ESTADO_CANDADO=/ruta/a/un/estado-falso` (devuelve la secuencia de códigos que
se quiera). Con eso se ejercita el bucle en segundos:

| prueba | escenario | resultado |
|--------|-----------|-----------|
| 1 | 0,0,0,1 — bloqueo y desbloqueo normal | sale limpio en 3 s, marca borrada |
| 2 | 0,3,3,3… — **el fallo de hoy** | 5 rescates, se rinde a los 58 s, **`flock` libre** |
| 3 | 0,2,2,2… — pantalla roja | reacciona en 1 s por intento |
| 4 | `kill -STOP` al `qs` de verdad | `estado-candado` → 3 **en 3,04 s** (antes: 89 s y contando) |
| 5 | `qs` colgado + `candado` zombi + `SUPER+SHIFT+R` | **repara**: barras, fondo e IPC de vuelta en 6 s |
| 6 | `--limpiar` contra un `candado` colgado de verdad | lo retira, `flock` libre, marca limpia |
| 7 | camino normal de `reparar-escritorio` | no aplaza, repara en 7 s |

### Una trampa con la que me tropecé (y que ya estaba avisada)

La primera versión de `--limpiar` buscaba procesos cuya línea de órdenes
*contuviera* `/.local/bin/candado`... y **mató la shell que la estaba
probando**, porque la orden de prueba mencionaba esa ruta. Es el mismo peligro
que `pkill -f` con un patrón que aparece en la propia orden, solo disfrazado de
bucle sobre `/proc`.

Lo correcto es comparar **campo por campo**: `candado` se ejecuta siempre como
`bash /home/USUARIO/.local/bin/candado`, es decir `argv[1]` *exactamente* igual a
su ruta. Se lee con `mapfile -d '' -t argv < /proc/$pid/cmdline` y se salta
`$$` y `$PPID`. Contener ≠ ser.

### Si te vuelves a quedar a ciegas

1. **No reinicies.** La sesión está viva; lo que falta es la pantalla.
2. **Replug del USB-C.** Es lo único que devuelve el enlace cuando se han caído
   todos los conectores DRM; por software no vuelve.
3. Cuando el monitor vuelve, `monitor.added` dispara `reparar-escritorio`, que
   ahora sí repara aunque haya quedado un `candado` colgado. Si no, `SUPER+SHIFT+R`.
4. Lo de hoy **no fue DPMS**: a las 14:07 el enlace se cayó en uso normal, sin
   pantalla completa y sin que la pantalla se hubiera apagado. Sigue pendiente
   lo físico (otro cable USB-C con DP Alt Mode, cargador de pared en el 2.º
   puerto del monitor), y ya va por dos veces en un día dejando el equipo a ciegas.

## El salvapantallas se suicidaba al arrancar (2026-12-03, V)

Síntoma: *«cuando dejo de usar el pc no hay screensaver como tal y se apaga la
pantalla»*. Los 20 min de `dpms off` sí llegaban; los 10 min de vídeo, no.

### La causa: mpv inhibe la inactividad

mpv, por omisión, **activa un inhibidor de inactividad de Wayland** mientras
reproduce. En su propio registro, a los 99 ms:

```
[   0.099][v][vo/gpu-next/wayland] Enabling idle inhibitor
```

Para un reproductor normal es lo correcto: no quieres que se apague la pantalla
viendo una película. Para un **salvapantallas** es un bucle que se come la cola:

1. 10 min sin tocar nada → Caelestia lanza `salvapantallas-video` → mpv.
2. mpv activa el inhibidor de inactividad.
3. Los `IdleMonitor` de Caelestia llevan `respectInhibitors: true`, así que el
   compositor les dice «ya no está inactivo».
4. Eso dispara el **`returnAction` del propio temporizador de 10 minutos**, que
   es… `salvapantallas-video parar`. **El salvapantallas se mata a sí mismo.**
5. Sin inhibidor los contadores vuelven a cero; lo único que se llega a ver es
   que a los 20 minutos se apaga la pantalla.

Lo bonito del fallo es que cada pieza hacía exactamente lo que debía: mpv
protegía la reproducción, Caelestia respetaba los inhibidores y el
`returnAction` quitaba el vídeo al detectar actividad. El error estaba en la
unión: **el único programa del sistema que no debe inhibir la inactividad es,
precisamente, el salvapantallas.**

Arreglo, una bandera:

```bash
mpv ... --stop-screensaver=no ...
```

Medido después: `Enabling idle inhibitor` aparece **0 veces** en el registro.

Y un añadido de sentido común: **`candado` ahora para el salvapantallas al
bloquear**. La superficie del candado tapa el vídeo, pero mpv seguiría
decodificando (≈26 W y 10 °C medidos en noviembre) hasta que volvieras, porque
el `returnAction` no salta hasta entonces.

### El segundo fallo: teclas que siguen pulsadas al abrirse la ventana

Aparte, `salvapantallas-video probar` parecía roto: el vídeo se cerraba al
instante. El registro de mpv, con `--msg-level=input=trace`:

```
[   0.387][t][input] key code=0x67 'g' down
[   0.387][t][input] key 'g' -> 'quit' in 'default'
[   0.387][t][input] key code=0x61 'a' down
[   0.387][t][input] key 'a' -> 'quit' in 'default'
```

Nadie pulsó nada en ese instante. **Wayland entrega, al dar el foco a una
ventana nueva, la lista de teclas que siguen pulsadas en ese momento**
(`wl_keyboard::enter` lleva un array de teclas), y mpv las toma como
pulsaciones recién hechas. Con `ANY_UNICODE quit` en el `input.conf`, las
últimas letras de la propia orden que lanzaste cierran el vídeo.

Arreglo: `probar` espera 1 s antes de arrancar, para que hayas soltado las
teclas. El `ANY_UNICODE quit` se queda, porque es la red de seguridad para
quitar el vídeo si el `returnAction` fallara.

### Cómo comprobarlo tú

```bash
# ¿pide mpv que no se apague la pantalla? (debe dar 0)
mpv --fullscreen --loop-file=inf --no-audio --stop-screensaver=no \
    --log-file=/tmp/mpv.log VIDEO & sleep 3; kill %1
grep -c 'Enabling idle inhibitor' /tmp/mpv.log

# ¿por qué se cerró el vídeo? (añade el trazado de entrada)
mpv ... --msg-level=input=trace --log-file=/tmp/mpv.log
grep -E 'key code|Run command: quit' /tmp/mpv.log
```

Aviso para la próxima: **`--really-quiet` esconde justo lo que necesitas.** No
borra el motivo, solo lo calla; `--log-file` lo escribe igual, al nivel que le
pidas, sin tocar la salida por pantalla.

Y un detector de inactividad de prueba (`hypridle -c conf propia`, dos
`listener` de 6 s, uno con `ignore_inhibit = true` y otro sin él) **no sirve si
estás usando el equipo**: no saltó ninguno de los dos porque había entrada
continua de teclado y ratón. Para medir inactividad hay que estar quieto, y eso
no se puede hacer desde un script.

## El 404 de pacman no es el espejo: es tu base de datos (2026-12-03, VI)

Al instalar el lanzador de Epic, pacman murió así:

```
error: no se pudo obtener «webkit2gtk-4.1-2.54.3-1-x86_64.pkg.tar.zst»
       desde mirrors.atlas.net.co: The requested URL returned error: 404
```

Parece un espejo roto. No lo es. **Los espejos de Arch solo guardan la versión
actual de cada paquete**: en cuanto sale una nueva, la vieja se borra. Así que un
404 sobre una versión concreta casi siempre significa que **tu base de datos
local pide algo que ya no existe**.

La prueba, en dos órdenes:

```bash
pacman -Si webkit2gtk-4.1 | grep Versión    # lo que TU base de datos cree
ls -l /var/lib/pacman/sync/*.db             # de cuándo es esa base de datos
```

En este caso: base de datos del **23-nov** (10 días), pidiendo
`webkit2gtk-4.1 2.54.3-1` y `woff2 1.0.2-7`, cuando Arch ya servía `2.54.4-1`
(2-dic) y `1.0.3-1` (1-dic).

Para saber qué versión hay de verdad, sin tocar nada:

```bash
curl -s "https://archlinux.org/packages/search/json/?name=webkit2gtk-4.1" |
  python3 -c "import json,sys; [print(r['pkgver'],r['pkgrel'],r['last_update'][:10]) for r in json.load(sys.stdin)['results'] if r['repo']=='extra']"
```

### La regla de oro, y por qué

**Nunca `pacman -Sy paquete`.** Eso actualiza el índice pero no el sistema, y te
instala un paquete nuevo contra librerías viejas: es la *actualización parcial*,
la forma más fiable de romper Arch. **Siempre `-Syu`.**

### La fragilidad de fondo

`/etc/pacman.d/mirrorlist` tenía **dos líneas `Server`, las dos del mismo
servidor** (http y https de `mirrors.atlas.net.co`). Un solo espejo incompleto y
no hay actualización posible. Remedio: el espejo oficial de Arch
(`https://geo.mirror.pkgbuild.com/$repo/os/$arch`) **en primer lugar**, como red
de seguridad.

### Qué hay que vigilar en ESTA máquina después de un -Syu

De las 96 actualizaciones pendientes, tres tocan cosas delicadas:

| paquete | de → a | por qué importa |
|---|---|---|
| `qt6-base`, `qt6-declarative`, `qt6-wayland` | 6.12.0 → 6.12.1 | **la barra no es un paquete de repos**: `quickshell-git` y `caelestia-shell` son del AUR, compilados contra la Qt6 anterior, y Quickshell usa API privada de Qt. Un salto de versión suele exigir `paru -S --rebuild quickshell-git caelestia-shell` |
| `pipewire` + `alsa-card-profiles` | 1.6.11 → 1.6.12 | es la pila de audio que arreglamos hoy. Comprobar con `audio estado` y escuchar los tonos |
| `linux` | 7.3.5 → 7.3.6 | los módulos del kernel en marcha desaparecen: **reiniciar antes de suspender** |

Y el aviso que viene del propio historial: **no bloquees la pantalla mientras
corre la actualización.** El 23-nov `mpvpaper` murió con SIGBUS en `dlopen`
desde libEGL justo después de un `-Syu`: pacman reemplaza los `.so` y un proceso
que los tiene mapeados recibe SIGBUS.

Todo eso está automatizado, en orden y con las comprobaciones de después, en
**`~/.local/bin/actualizar-sistema`**.

## El Bluetooth entra en el selector de audio (2026-12-04)

`~/.local/bin/audio` solo conocía tres salidas: jack, altavoces y HDMI. El
RS103 estaba emparejado y PipeWire ya le creaba el sink
(`bluez_output.41_42_A9_D7_18_C9.1`), pero no había forma de elegirlo desde el
menú: había que ir a `pactl` a mano.

Ahora es una salida más: aparece en el menú de `fuzzel`, entra en el `ciclo`,
sale en `audio estado` y responde a `audio bluetooth` (o `audio bt`).

### Las dos cosas que hacen al Bluetooth distinto

**1. El sink solo existe si el aparato está conectado.** Un auricular
emparejado pero apagado **no tiene nodo en PipeWire**: no se puede «elegir»
porque no hay nada que elegir. Por eso el menú ofrece además los emparejados
que están desconectados, con la etiqueta `(conectar)`: en ese caso manda
`bluetoothctl connect` y **sondea** hasta que WirePlumber crea el sink. No vale
con mirar una vez: BlueZ dice «Connection successful» antes de que el nodo
exista.

**2. El perfil decide la calidad, y hay dos incompatibles entre sí:**

| Perfil | Qué da | Qué cuesta |
|---|---|---|
| `a2dp-sink` (AAC, SBC-XQ, SBC) | estéreo de verdad | **sin micrófono** |
| `headset-head-unit` (mSBC/CVSD) | micrófono | mono, 8–16 kHz: suena a teléfono |

Es físico, no un capricho de PipeWire: el canal de audio bidireccional de
Bluetooth clásico no tiene ancho de banda para música en estéreo.

La consecuencia práctica: **si abres una videollamada, WirePlumber cambia solo
a HSP/HFP** porque alguien pidió el micrófono — y al cerrarla a veces se queda
ahí. Entonces la música «suena mal por Bluetooth» sin que hayas tocado nada.
Por eso `audio bluetooth` **fuerza el mejor perfil A2DP disponible**: lo que
estás pidiendo con esa orden es escuchar. Para hablar, deja que la videollamada
lo cambie, o hazlo a mano:

```bash
pactl set-card-profile bluez_card.41_42_A9_D7_18_C9 headset-head-unit
```

`audio estado` ahora dice en cuál de los dos está:

```
Bluetooth conectado    : RS103  ->  A2DP (estereo)
```

### Lo que se mantiene igual

El principio del resto del script: **mover los flujos, nunca quitar el
dispositivo**. Mover un flujo es transparente para el programa que está
sonando; quitarle el sink de debajo hace que el navegador dé el vídeo por
perdido. Al pasar a Bluetooth se mutean además `Headphone` y `Speaker` del
ALC245, igual que al pasar a HDMI, para no oír las dos salidas a la vez.

### `Trusted: yes`, o hay que reconectar a mano cada arranque

El RS103 estaba **emparejado pero no «de confianza»**. La diferencia:

- *Paired* = las claves están guardadas, la conexión es posible.
- *Trusted* = BlueZ **acepta por su cuenta** la conexión que inicia el aparato.

Sin `Trusted`, cada vez que enciendes los auriculares después de un reinicio
hay que conectarlos a mano. Se arregla una sola vez:

```bash
bluetoothctl trust XX:XX:XX:XX:XX:XX     # revertir: untrust
```

Copia de seguridad del script antes del cambio:
`~/.local/bin/audio.bak-20261204-sin-bluetooth`

---

## Dolphin con los colores del shell: `cli.json`, no `shell.json` (2026-12-04)

**El síntoma.** El selector de archivos que sale al elegir foto de perfil o
fondo de pantalla se ve integrado con la barra; Dolphin, abierto desde el
lanzador, se ve ajeno. Parecía que había dos gestores de archivos instalados
(¿Thunar?). **No los hay: solo está Dolphin**, y ya es el predeterminado de
`inode/directory`.

**Son cosas de categorías distintas.** El bonito no es un gestor de archivos:
es un componente **del propio shell**, 793 líneas de QML en
`~/.config/quickshell/caelestia/components/filedialog/` (`FileDialog.qml`,
`HeaderBar.qml`, `Sidebar.qml`, `FolderContents.qml`…). Por eso encaja: *es*
la barra. Y por eso no puede sustituir a Dolphin: es un **selector** (devuelve
una ruta y se cierra), sin copiar, pegar, borrar, renombrar, pestañas ni
montar discos.

De dónde venía la sospecha de Thunar: el paquete trae una plantilla
`thunar.css` y `apply_gtk()` escribe `~/.config/gtk-3.0/thunar.css`. Es solo
una plantilla de serie.

### Por qué Dolphin salía con los colores de fábrica

No había **ninguna** configuración de tema Qt: ni `~/.config/kdeglobals`, ni
`qt6ct`, ni Kvantum, ni `QT_QPA_PLATFORMTHEME`. Solo `breeze-icons`.

Y lo irónico: Caelestia **sí** generaba el tema de Qt. `apply_qt()` en
`/usr/lib/python3.14/site-packages/caelestia/utils/theme.py` está activa por
defecto y llevaba desde el 5 de noviembre escribiendo
`~/.config/qtengine/caelestia.colors` y `config.json`. Pero **QtEngine
(AUR, 3 votos) no está instalado**, así que esos colores se calculaban
correctamente y se escribían en un fichero que ningún programa abría.

### La solución: `kdeglobals` generado desde el esquema

En vez de instalar el QtEngine del AUR, se usa el fichero **estándar** que
leen Dolphin, Okular y el diálogo de archivos del portal de KDE:
`~/.config/kdeglobals`.

- **`~/.local/bin/tema-qt`** (nuevo, 755) — traduce los 110 colores Material 3
  de `~/.local/state/caelestia/scheme.json` a los roles de color de KDE:
  `[Colors:Window]`, `[Colors:View]`, `[Colors:Button]`, `[Colors:Selection]`,
  `[Colors:Tooltip]`, `[Colors:Header]`, `[WM]`, `[Icons]`, `AccentColor`.
  - `Colors:View` usa `surfaceContainerLowest` para que el panel de archivos
    "flote" sobre la ventana, como las tarjetas del shell.
  - Usa `error`/`success`/`tertiary` y **no** las claves `k*` del esquema
    (`knegative`, `kpositive`…): en las variantes tonales salen con el tono
    rotado — en catppuccin-latte **`knegative` es AZUL**, inservible para un
    error. `error` es rojo en todos los esquemas.
  - Escritura atómica (escribe al lado y renombra) y copia de seguridad
    **solo la primera vez**, en `kdeglobals.bak-antes-de-tema-qt`.
  - Si el contenido no cambia, no reescribe nada.

### LA TRAMPA: el gancho va en `cli.json`, no en `shell.json`

El motor de temas tiene un gancho oficial, `theme.postHook`, que corre tras
cada cambio de esquema o de fondo, con la paleta en la variable de entorno
`SCHEME_COLOURS` (más `SCHEME_NAME`, `SCHEME_FLAVOUR`, `SCHEME_MODE`,
`SCHEME_VARIANT`).

Pero **el CLI no lee `shell.json`**. En `paths.py`:

```python
user_config_path: Path = c_config_dir / "cli.json"
```

- `~/.config/caelestia/shell.json` → configuración del **shell** (QML).
- `~/.config/caelestia/cli.json`   → configuración del **CLI y los temas**.

Ponerlo en `shell.json` no hace nada en absoluto, y no avisa. Lo correcto:

```json
{
    "theme": {
        "postHook": "~/.local/bin/tema-qt"
    }
}
```

Comprobado reaplicando el mismo esquema (sin cambio visible):

```bash
rm -f ~/.config/kdeglobals
caelestia scheme set -n catppuccin -f latte -m light
# kdeglobals vuelve a aparecer -> el gancho corre
```

Para depurarlo: `postHook` se ejecuta con `stderr=DEVNULL`, así que **un error
del script es invisible**. Si algo falla, correr `tema-qt` a mano.

### Advertencias

- **Las aplicaciones Qt leen `kdeglobals` al arrancar.** Hay que cerrar y
  volver a abrir Dolphin; no se repinta en caliente.
- `~/.config/xdg-desktop-portal/hyprland-portals.conf` ya pedía
  `org.freedesktop.impl.portal.FileChooser=kde;gtk` desde el 9 de noviembre,
  pero **`xdg-desktop-portal-kde` no estaba instalado**, así que siempre caía
  al repuesto GTK. Son 65 paquetes nuevos y 137 MiB de descarga, e incluye
  `plasma-integration` (el *platform theme* oficial de KDE para Qt).
- Instalar siempre con `-Syu`, nunca `-S` a secas con la base de datos vieja.

### Cierre: lo que se instaló y la variable que lo activa (2026-12-04, tarde)

```
sudo pacman -Syu xdg-desktop-portal-kde     # 65 paquetes, 137 MiB
```

Trajo `plasma-integration 6.8.3-2`, que aporta
`/usr/lib/qt6/plugins/platformthemes/KDEPlasmaPlatformTheme6.so`. Para que lo
usen **todas** las aplicaciones Qt y no solo las de KDE, en `hyprland.lua`
junto a las variables del cursor (copia: `hyprland.lua.bak-20261204-temaqt`):

```lua
hl.env("QT_QPA_PLATFORMTHEME", "kde")
```

Probado antes de tocar la configuración: `QT_QPA_PLATFORMTHEME=kde dolphin`
arrancó, se mantuvo y escribió **cero** líneas en stderr.

`hl.env` solo surte efecto al arrancar Hyprland. Para la sesión en curso, sin
cerrar sesión:

```bash
systemctl --user set-environment QT_QPA_PLATFORMTHEME=kde
dbus-update-activation-environment --systemd QT_QPA_PLATFORMTHEME
systemctl --user restart xdg-desktop-portal.service   # necesario para que
                                                      # vea el motor de KDE
```

Tras eso, `busctl --user list` muestra
`org.freedesktop.impl.portal.desktop.kde` activo y los diálogos de archivo de
las aplicaciones los sirve KDE, con el tema de Caelestia.

### Visor de imágenes: de Edge a Vivaldi, y el cajón de arena

Estaban en **Microsoft Edge** sin querer. Cambiados a Vivaldi:

```bash
for m in image/jpeg image/png image/webp image/gif image/bmp image/tiff image/avif; do
  xdg-mime default com.vivaldi.Vivaldi.desktop "$m"
done
```

`image/svg+xml` se dejó en Firefox.

**TRAMPA: Vivaldi es un Flatpak** (`com.vivaldi.Vivaldi`) — no hay binario
`vivaldi` ni `.desktop` en `/usr/share/applications`. Sus permisos de origen
solo incluían `xdg-download`, `xdg-desktop` y `xdg-pictures/Vivaldi Captures`,
así que una foto de `~/Imágenes` daba "archivo no encontrado". Arreglado con:

```bash
flatpak override --user --filesystem=home:ro com.vivaldi.Vivaldi
# revertir: flatpak override --user --reset com.vivaldi.Vivaldi
```

Lectura, no escritura. Comprobado desde dentro del cajón con
`flatpak run --command=ls com.vivaldi.Vivaldi -l ~/Imágenes/<foto>.jpg`.

---

## La pantalla no despierta tras apagarse: era el `dpms off` (2026-12-04)

**Síntoma.** Tras un rato sin usar el equipo la pantalla se apaga y **no
reacciona a ninguna tecla**; hay que apagar y encender el monitor e insistir.

**No era el fallo de Mesa** que ya conocíamos (quickshell SIGSEGV al
despertar): en el arranque del incidente no hubo ninguna caída de
`quickshell` ni error de DRM en el journal.

**Era el tercer escalón de inactividad.** Caelestia los define en
`~/.config/caelestia/shell.json`, `general.idle.timeouts`:

| Tiempo | Acción |
|-------:|--------|
| 600 s  | `~/.local/bin/salvapantallas-video` (vídeo; `returnAction` lo para) |
| 900 s  | `~/.local/bin/candado` |
| 1200 s | `dpms off` / `returnAction: dpms on` |

Hyprland **sí** manda `dpms on` al volver. El que no vuelve es el monitor: el
**ARZOPA es un portátil por USB-C** y, al cortarse la señal de vídeo, duerme y
suelta el enlace DisplayPort. Al reactivarlo ya no hay enlace que encender.
Mismo defecto del monitor que con el modo pantalla completa (ver
`monitor-arzopa-cortes`).

Sospecha añadida, no confirmada: a los 1200 s el vídeo del salvapantallas
**sigue reproduciéndose** bajo el candado, así que `dpms off` llega con un mpv
dibujando a pantalla completa. En amdgpu eso es buen candidato a dejar el
enlace colgado.

**Arreglo aplicado:** desactivar ese escalón (copia:
`shell.json.bak-20261204-dpms`):

```json
{ "timeout": 1200, "enabled": false, "idleAction": "dpms off", "returnAction": "dpms on" }
```

La privacidad ya la cubren el salvapantallas a los 10 min y el candado a los
15. El coste es unos pocos vatios del panel encendido; el equipo va a la red,
no a batería.

**Si algún día se quiere recuperar el apagado de pantalla**, el camino es
forzar la redetección de la salida al volver, que necesita root:

```bash
echo detect | sudo tee /sys/class/drm/card1-DP-2/status
```

o sea una línea en `/etc/sudoers.d/` y un `returnAction` que la llame después
de `dpms on`. Sin probarlo aún.

### Las opciones de salvapantallas que hay

Grabados y listos (en `~/.local/share/wallpapers/*-bloqueo.mp4`):
**`winduprobot`** (el de las frases de GROMACS, el de por omisión) y
**`alienbeacon`**.

```bash
salvapantallas-video elegir     # menú para cambiar el que se usa
salvapantallas-video probar     # verlo ahora
salvapantallas-video parar      # quitarlo

salvapantallas                  # lista los 298 hacks de xscreensaver con descripción
salvapantallas buscar matrix    # filtrar por nombre o descripción
salvapantallas pacman           # abrir uno en una ventana para verlo
salvapantallas paseo 20         # pasarlos uno tras otro, 20 s cada uno

grabar-salvapantallas flurry 180   # grabar uno nuevo: 3 min SIN TOCAR NADA
```

Recordatorio de la trampa de grabar: si tocas ratón o teclado durante la
grabación **la animación se congela** aunque ffmpeg siga grabando.

### Recuperar el apagado de pantalla con red de seguridad (2026-12-04, tarde)

Se reactiva el escalón de 1200 s, pero las acciones ya no son las de Hyprland
sino **`~/.local/bin/pantalla`** (nuevo, 755):

```json
{ "timeout": 1200, "enabled": true,
  "idleAction":   ["/home/USUARIO/.local/bin/pantalla", "apagar"],
  "returnAction": ["/home/USUARIO/.local/bin/pantalla", "encender"] }
```

Copia: `shell.json.bak-20261204-pantalla`.

**Semántica de las acciones de inactividad** (`modules/IdleMonitors.qml:26-38`),
que hay que conocer para no equivocarse:

- `"lock"` / `"unlock"` → casos especiales del candado.
- cualquier otro **texto** → `Hypr.dispatch(...)`.
- una **lista** → se ejecuta como argumentos, **sin shell** (no hay `&&`, ni
  tuberías, ni comodines).

**TRAMPA GRANDE: con la configuración en Lua, `hyprctl dispatch dpms on` NO
funciona.** Interpreta el argumento como Lua y falla:

```
error: 3 [string "return hl.dispatch(dpms on)"]:1: ')' expected near 'on'
```

Hay que usar la forma Lua, que sí devuelve `ok`:

```bash
hyprctl dispatch 'hl.dsp.dpms({ action = "enable" })'    # o "disable"
```

Caelestia ya hacía esa traducción internamente; un script propio tiene que
hacerla a mano.

**Qué hace `pantalla`:**

- `apagar` — **primero para el vídeo** del salvapantallas y luego apaga. El
  vídeo seguía sonando bajo el candado, así que el `dpms off` llegaba con un
  mpv dibujando a pantalla completa: sospecha razonada de por qué se colgaba
  el enlace.
- `encender` — recuperación escalonada: (a) `dpms enable`; (b) `hyprctl
  reload`, que es **seguro** porque el autoarranque vive dentro de
  `hl.on("hyprland.start", …)` y no se re-ejecuta al recargar; (c)
  `sudo -n /usr/local/bin/redetectar-pantalla`. Entre pasos comprueba las
  **dos** condiciones: `dpmsStatus` en Hyprland **y** `connected` en
  `/sys/class/drm/card1-DP-2/status`. El fallo típico es `dpmsStatus=true`
  con el enlace caído.
- `estado` — diagnóstico. `probar [seg]` — apaga N s y recupera, supervisado.

Cuando el enlace vuelve, el `hl.on("monitor.added", …)` que ya existía lanza
`reparar-escritorio` y repone barras y fondo solo.

**SEGURO POR DISEÑO:** `apagar` se **niega** a apagar si la vía con root no
está instalada, y avisa con `notify-send`. Así el escalón se puede dejar
activado sin riesgo de repetir el cuelgue.

**La parte con root** (en `~/instalar-pantalla-root/`, validada con
`visudo -cf` → «parsed OK»):

```bash
sudo install -o root -g root -m 755 ~/instalar-pantalla-root/redetectar-pantalla /usr/local/bin/
sudo install -o root -g root -m 440 ~/instalar-pantalla-root/99-pantalla-redetectar /etc/sudoers.d/
```

Por qué **en `/usr/local/bin` y de root**: con una regla `NOPASSWD`, un
script dentro del home del usuario se podría editar y sería root entero. Y el
ayudante **no acepta argumentos** (solo `--comprobar`, que no hace nada), así
que lo único que se concede sin contraseña es escribir la cadena fija
`detect` en `/sys/class/drm/card*-DP-*/status`.

Detalle de sudo: los archivos de `/etc/sudoers.d/` **se ignoran si el nombre
lleva un punto**; de ahí `99-pantalla-redetectar` sin extensión.

## Salvapantallas en vivo: no hace falta grabar vídeo (2026-12-04, tarde)

Pregunta del usuario: «¿no se puede poner de una vez como screen saver sin tener
que grabar la pantalla?». Sí se puede, y grabar era una herencia que ya no
aplica. Conviene separar dos etapas que se confundían:

| Etapa | Qué es | ¿Admite un hack X11? |
|---|---|---|
| Salvapantallas (10 min) | una ventana normal a pantalla completa | **sí**, vía XWayland |
| Candado (15 min) | superficie del propio shell `qs` | no: solo imagen (`LockSurface.qml` → `Config.lock.useWallpaper`) |

Los 288 hacks de xscreensaver 6.15 son clientes **X11 puros** — `ldd` sobre
`molecule`, `glmatrix` y `winduprobot` da `libX11`, `libGLX`, `libEGL` y **cero**
coincidencias de «wayland». Pero X11 puro no es un impedimento en la primera
etapa: XWayland les da el servidor X que piden. Medido: `molecule` →
`xwayland=true`, clase `Molecule`, ~20 % de un núcleo, 1,1 % de RAM.

Grabar a vídeo era obligatorio **solo cuando el candado era swaylock-plugin**,
porque allí el fondo tenía que ser un cliente Wayland. Sigue siendo útil para
gastar menos GPU o llevarse la animación a otra máquina, nada más.

Ventaja extra del hack en vivo: siendo X11 **no puede pedir el inhibidor de
inactividad de Wayland**, que es justo lo que hacía que mpv se suicidara al
arrancar (ver la sección del `--stop-screensaver=no`).

### Las cuatro trampas de ponerlo a pantalla completa

1. **`hyprctl keyword` no existe aquí.** `hyprctl keyword windowrule
   'fullscreen, class:^(Molecule)$'` responde `unknown request`: con la
   configuración en Lua, Hyprland no acepta `keyword` por hyprctl. La vía de
   las reglas de ventana está cerrada.
2. **Los despachos clásicos tampoco.** `hyprctl dispatch fullscreen 0` se
   interpreta como Lua (misma trampa que `dpms on`). La forma es
   `hl.dsp.<grupo>.<orden>(tabla)`. Y `hl.dsp.fullscreen` es **nil**: vive en
   el grupo `window`. Los grupos de `hl.dsp` son `cursor, dpms, event,
   exec_cmd, exec_raw, exit, focus, force_idle, force_renderer_reload, global,
   group, layout, no_op, pass, release_input_capture, reload_config,
   send_key_state, send_shortcut, submap, window, workspace`.
3. **`hl.dsp.window.fullscreen` conmuta.** Llamado tres veces seguidas acaba
   encendido: inservible en un script. El bueno es
   `hl.dsp.window.fullscreen_state({ internal = 2, client = 2 })`, que **fija**
   el estado y es idempotente (comprobado llamándolo dos veces).
4. **No se puede apuntar por clase.** El hack `glmatrix` no produce la clase
   `Glmatrix` sino **`GLMatrix`**, y cada hack elige la suya sin regla. Se
   apunta por PID: `hl.dsp.focus({ window = "pid:N" })`.

Y una más: XWayland tarda en mapear la ventana. Hay que **esperar a que
Hyprland la vea** (sondeando `hyprctl -j clients`) antes de enfocarla; si no,
el foco se queda donde estaba y pondrías a pantalla completa la ventana
equivocada.

### Cómo quedó

`~/.local/bin/salvapantallas-video` (copia previa
`salvapantallas-video.bak-20261204-antes-de-hacks`) admite ahora las dos
cosas. El estado, en `~/.local/state/salvapantallas-video`, es una línea:

```
/home/USUARIO/.local/share/wallpapers/winduprobot-bloqueo.mp4   vídeo
hack:molecule                                                 en vivo
```

`salvapantallas-video elegir` muestra **296 entradas** (8 vídeos + 288 hacks,
con su descripción) en un menú de fuzzel; el punto ● marca el puesto.

El fichero de PID pasó a tener **dos campos separados por tabulador**,
`PID<TAB>guarda`, porque el proceso ya puede ser mpv o un hack. La guarda es un
texto que debe aparecer en `/proc/PID/cmdline` para mandar la señal; así un PID
reciclado no se mata por error. Probado: un fichero del formato viejo (solo el
número) **no** mata al proceso ajeno que ocupe ese PID.

Salida de emergencia de un hack en vivo: no lee el teclado, así que la salida
normal es el `returnAction` de Caelestia y la de emergencia **SUPER+C**
(cerrar ventana), que funciona porque los atajos los atiende el compositor.

## De vuelta a 180 Hz: el techo era un diagnóstico equivocado (2026-12-04)

El 3 de diciembre clavé el ARZOPA a 120 Hz con esta justificación: «con 2
carriles de DP por USB-C el techo útil es ~12,96 Gb/s y 1440p@180 pide ~17,4».
**Era falso.** Lo desmiente la propia historia de la máquina: El usuario estuvo a
180 Hz desde octubre. Con 2 carriles no habría dado imagen ni un segundo.

Números correctos (enlace crudo, 8b/10b, CVT-RB, 8 bpc):

| Modo | Pixel clock | Datos | Enlace crudo |
|---|---|---|---|
| 1440p@180 | 725 MHz | 17,4 Gb/s | **21,8 Gb/s** |
| 1440p@165 | 665 MHz | 16,0 Gb/s | 19,9 Gb/s |
| 1440p@144 | 580 MHz | 13,9 Gb/s | 17,4 Gb/s |
| 1440p@120 | 482 MHz | 11,6 Gb/s | 14,5 Gb/s |

| Enlace | Capacidad cruda |
|---|---|
| USB-C DP Alt Mode, 2 carriles (HBR3) | 16,2 Gb/s |
| **USB-C DP Alt Mode, 4 carriles** | **32,4 Gb/s** |
| HDMI 2.0 (TMDS 600 MHz) | 18,0 Gb/s |

Luego el cable **ya negocia 4 carriles**, con un 48 % de margen sobre 180 Hz.
No faltaba ancho de banda: faltaba **estabilidad del enlace**, porque un solo
USB-C llevaba vídeo y corriente. Lo prueba el hecho de que 180 Hz se estableció
al primer intento en cuanto el monitor pasó a alimentarse de un cargador de
pared por su segundo puerto. (Eso ahorra el `sudo cat
/sys/kernel/debug/dri/*/DP-2/link_settings`: si hay imagen a 180, son 4
carriles.)

**Lección de método:** una cifra calculada no gana a un hecho observado. El
«no cabe» se sostuvo un día entero contra la evidencia de que llevaba meses
funcionando.

### El HDMI es un techo MÁS BAJO, no más alto

El usuario conectó además un cable HDMI pensando en subir los Hz. Topes reales por
EDID (`hyprctl monitors all`, campo `availableModes`):

```
DP-2     (USB-C)  ->  180  165  144  120  100  60
HDMI-A-1 (HDMI)   ->            144  120  100  60
```

HDMI se queda en 144 porque **`amdgpu` no puede hacer HDMI 2.1 FRL en Linux**:
el HDMI Forum prohibió la implementación en código abierto, así que el techo es
el de HDMI 2.0, 18,0 Gb/s. Ni 165 entra.

**Y conectar los dos cables a la vez es un problema, no una ventaja.** Cada
entrada del panel publica un número de serie distinto en su EDID
(`2022110200001` por USB-C, `0000002167386` por HDMI), así que Hyprland ve
**dos monitores para el mismo panel** y le da a cada uno su `mpvpaper` y sus
capas de Caelestia: dos fondos animados, uno de ellos para una pantalla que
nadie está mirando, y espacios de trabajo que se van allí. Regla: **un solo
cable de vídeo al PC**. Hay una regla específica para la entrada HDMI a 144 Hz,
colocada *después* de la genérica (más específica, gana), por si algún día se
usa esa vía.

Dato útil: un cable **USB-C a USB-A no puede llevar vídeo jamás** — USB-A no
tiene pines de DisplayPort. Su único uso aquí es alimentar el segundo puerto
USB-C del monitor desde un cargador de pared.

### `medir-cortes`: por fin una cifra

`~/.local/bin/medir-cortes` cuenta las desconexiones para saber si un cambio
físico sirvió o solo lo pareció. Las registra Hyprland en **su propio log**, no
en el journal:

```
/run/user/1000/hypr/<instancia>/hyprland.log
drm: Connector DP-2 disconnected
```

```
medir-cortes marcar     fija el punto de partida (tras cada cambio)
medir-cortes            cortes desde la marca y a qué ritmo
medir-cortes historico  todos los de esta sesión de Hyprland
```

La marca guarda también la ruta del log: si Hyprland se reinicia, el log es
otro y el script **avisa de que la comparación no vale** en lugar de dar un
número sin sentido.

Referencias con las que comparar:

| Configuración | Ritmo |
|---|---|
| 120 Hz, un solo USB-C (4-dic) | uno cada **12,8 min** (19 en 4 h 04) |
| 120 Hz (3-dic) | uno cada 33,4 min (8 en 4 h 27) |
| 180 Hz + cargador de pared | *midiendo* |

`fps_limit` de MangoHud de vuelta a `180,60`. Copias:
`hyprland.lua.bak-20261204-hdmi`, `hyprland.lua.bak-20261204-180hz`,
`MangoHud.conf.bak-20261204-180`.

## El teclado que cambiaba solo y te dejaba fuera (2026-12-05)

Síntoma del usuario: «dejo el PC bloqueado mucho tiempo y cuando ingreso la
contraseña varias veces no la reconoce como la correcta».

No era la contraseña. Eran **dos causas sumándose**, y la segunda convierte la
primera en un bloqueo de 10 minutos.

### Causa 1: dos distribuciones y Alt+Shift

```
kb_layout  = "latam,us"
kb_options = "grp:alt_shift_toggle"
```

Alt+Shift se pulsa sin querer con facilidad — sobre todo **aporreando teclas
para despertar la pantalla**, que es lo que hay que hacer cuando el ARZOPA
suelta el enlace. Y **el candado de Caelestia no muestra la distribución
activa**: no hay nada de `xkb` ni `keymap` en `modules/lock/*.qml`. Así que
escribes la contraseña con los símbolos cambiados y no tienes forma de saberlo.

Contexto que lo empeora: su teclado **físico** es US (Dell KB216) pero escribe
en `latam` y usa `us` para los símbolos, que son los que están impresos. Y la
consola usa `es`, distinta de las dos: por eso al irse a una tty también falló.

### Causa 2: faillock con los valores por omisión

`/etc/security/faillock.conf` estaba **entero comentado**, así que regían
`deny=3` y `unlock_time=600`: tres fallos y **diez minutos** rechazando también
la contraseña correcta.

Secuencia medida en el journal del 5-dic:

```
06:35:31  pam_unix: authentication failure   (qs = el candado)
06:36:16  pam_unix: authentication failure
06:36:24  pam_faillock: account temporarily locked
06:36:31  bloqueado        06:36:49  bloqueado        06:36:59  bloqueado
06:37:22  intento por tty3 -> bloqueado también (faillock es del sistema)
06:38:44  reinicio del equipo para poder entrar
```

**El dato que nadie te dice: `unlock_time` cuenta desde el ÚLTIMO fallo.** Cada
intento extra reinicia el reloj. Insistir es lo peor que se puede hacer.

### Arreglo

`kb_options = ""` — **vacío a propósito**. Se probó `grp:menu_toggle`, pero el
KB216 **no tiene tecla Menú**, y las demás opciones `grp:...` son
combinaciones que también se pulsan por accidente (Alt+Shift, Ctrl+Shift, Caps
Lock). Con el campo vacío, ninguna combinación puede cambiar la distribución
sin querer.

El cambio se hace con **SUPER+K** → `~/.local/bin/teclado`, que además **avisa
por notificación** a cuál cambió. Eso ataca el problema real: no era cambiar de
teclado, era no saber en cuál estabas.

```
teclado          pasa al siguiente y avisa
teclado latam    fuerza latinoamericano
teclado us       fuerza US
teclado estado   solo dice en cuál estás
```

Y `echar_candado()` en `~/.local/bin/candado` ejecuta **`hyprctl
switchxkblayout all 0`** antes de bloquear, así que el candado siempre te
espera en latinoamericano pase lo que pase antes. Detalle: `switchxkblayout` es
orden **propia de hyprctl, no un dispatch**, así que no sufre la trampa del Lua
(comparar con `hl.dsp.dpms`), y `all` vale como dispositivo — útil, porque
Hyprland ve 7 «teclados», el ratón Logitech y el botón de encendido incluidos.

Pendiente del sudo del usuario: `~/instalar-faillock/faillock.conf` con
`deny = 10` y `unlock_time = 120`.

Nota honesta que se le dio: faillock aquí protege poco, porque **el disco no
está cifrado** (una sola partición ext4 sin LUKS). Quien se siente delante con
un USB no necesita adivinar nada.

Copias: `hyprland.lua.bak-20261205-teclado`, `hyprland.lua.bak-20261205-superk`,
`candado.bak-20261205-teclado`.

## `pantalla-modo`: elegir el cable de vídeo en caliente (2026-12-05)

El usuario quiere **USB-C a diario** y **HDMI solo para jugar**, con más Hz. Es
posible, y ya está montado en `~/.local/bin/pantalla-modo`.

```
pantalla-modo          dice en qué modo estás y qué hay conectado
pantalla-modo usbc     vídeo por USB-C a 120 Hz   (uso diario)
pantalla-modo hdmi     vídeo por HDMI  a 144 Hz   (juegos)
```

Apaga la entrada que no uses, así que puede dejar **los dos cables puestos**
sin el precio del monitor fantasma (dos `mpvpaper`, dos juegos de barras y
espacios de trabajo perdidos en una pantalla que nadie mira).

### Lo que hizo posible el script

| Vía | Resultado |
|---|---|
| `hyprctl keyword monitor ...` | `unknown request` — con la config en Lua no existe |
| `hyprctl eval 'hl.monitor({...})'` | **funciona**, verificado en caliente |
| `hl.monitor({ ..., disabled = true })` | **funciona** |

Trampa importante: **`hl.monitor` no valida los campos.** Un nombre mal
escrito se acepta en silencio (`pcall` devuelve `nil` de error) y no hace
nada. Al editarlo, comprobar siempre el resultado con `hyprctl monitors`.

Se apunta por `desc:` y no por nombre de conector porque el ARZOPA se reconecta
unas veces como `DP-2` y otras como `DP-3`. Cada entrada tiene su propia serie
de EDID: USB-C `2022110200001`, HDMI `0000002167386`.

**Guardia que no hay que quitar:** el script se niega a apagar una salida si la
otra no está realmente conectada (`/sys/class/drm/card*-NOMBRE/status`). Sin
eso, un fallo de dedo te deja a ciegas y hay que replugar a tientas.

### Qué son los «cortes», de una vez

Un enlace DisplayPort no es un cable que lleve señal y ya: es una conexión
**negociada**. El monitor levanta la patilla HPD, la GPU le lee el EDID por el
canal auxiliar, y luego viene el *link training*, donde los dos extremos
acuerdan cuántos carriles, a qué velocidad y con qué voltaje, probando hasta
que la tasa de error es aceptable. Solo entonces hay imagen.

Un «corte» es que **HPD se cae**. Para el sistema es indistinguible de que
arranques el cable y lo vuelvas a meter un segundo después. En el log:

```
drm: Connector DP-2 disconnected
drm: Disabled KMS output DP-2 before disconnect
drm: Cannot commit a disconnected output     ← Hyprland dibujando sobre nada
drm: Connector DP-2 connected                 ← uno o dos segundos despues
```

Y por eso desaparecen las barras y el fondo: Hyprland **destruye la salida**, y
con ella las capas. `monitor.added` dispara entonces `reparar-escritorio`.

Hipótesis descartadas **por medición**:

| Sospechoso | Veredicto |
|---|---|
| Ancho de banda / demasiados Hz | **no** — pasa igual a 120 que a 180 |
| Pantalla completa, juegos | **no** — 0 de 11 cortes tenían un `fullscreen` en las 60 líneas previas |
| El `dpms off` de la inactividad | **no** — desactivado desde el 4-dic y siguen |
| Caída de Mesa / amdgpu | **no** — sin coredumps; solo avisos informativos de DMUB |
| VRR | **no** — `vrr=False` |
| Reloj de memoria de la iGPU | **no** — `pp_dpm_mclk` fijo en 2400 MHz a 180/100/60 |

Lo que queda es **la cadena física del USB-C**, y hay tres mecanismos posibles,
todos eléctricos:

1. **Corriente.** El panel se alimenta por el mismo conector. Un pico de
   consumo hunde el raíl, el controlador USB-C se reinicia o **renegocia el
   contrato de Power Delivery — y renegociar PD tumba el enlace de vídeo**.
   Principal sospechoso: encaja con que el conector se caliente y con que
   añadir un segundo cargador lo empeorara (dos fuentes compitiendo).
2. **Contacto.** 24 patillas diminutas. Si HPD o AUX pierden contacto un
   milisegundo —dilatación térmica, un roce, desgaste— el enlace muere.
3. **Integridad de señal** del cable a 8,1 Gb/s por carril.

Los tres apuntan a lo mismo: **es hardware, no software.** El software solo
recoge los platos roto después.

**Por qué el HDMI debería arreglarlo:** no lleva corriente y no negocia Alt
Mode, así que el mecanismo 1 desaparece por completo. Y su conector es más
grande, con menos patillas y más robustas.

Ritmos medidos: 3-dic uno cada 33,4 min · 4-dic (120 Hz, solo USB-C) uno cada
12,8 min · 5-dic (120 Hz, USB-C + cargador C-a-A) **uno cada 4,7 min**.

## «¿Se puede despertar con una tecla?» y «¿el salvapantallas sobre el candado?» (2026-12-05)

Dos preguntas del usuario con la misma respuesta de fondo: **no, y por razones
estructurales distintas**. Conviene tenerlas escritas para no volver a
intentarlo.

### 1. Despertar la pantalla con una tecla: ya no aplica

El escalón de 1200 s (`pantalla apagar`) está `enabled: false` desde el 4-dic.
**Nada apaga la pantalla a propósito.** Si se pone negra ahora, es un corte del
enlace: el monitor **no está dormido, está ausente** — ha desaparecido de
`/sys/class/drm`. Pulsar teclas es como pulsarlas con el cable fuera.

Peor: si estaba bloqueado, **esas teclas entran en el campo de la contraseña**.
Es la mitad del bloqueo de `faillock` del 5-dic. **Consejo práctico: despierta
con el ratón, no con el teclado.**

Lo que sí se puede hacer es rescatar el caso malo —todos los conectores en
`disconnected`, Hyprland en su salida virtual `FALLBACK`, dos minutos a
ciegas—, y para eso está `~/.local/bin/pantalla-vigia` con
`~/.config/systemd/user/pantalla-vigia.{service,timer}` (cada 30 s).

Prudencia incorporada: **no sondea a la primera.** Un corte normal vuelve solo
en uno o dos segundos, y forzar un sondeo encima de una reconexión en curso es
pedir problemas. Pide segunda opinión tras 5 s y luego espera 60 s antes de
reintentar.

**Trampa que encontró:** `hyprctl` **no funciona sin
`HYPRLAND_INSTANCE_SIGNATURE`**, y systemd no hereda el entorno de Hyprland.
Fallaba **en silencio**: `hay_salida` (sysfs) seguía valiendo, así que el
guardia parecía entero cuando le faltaba media cara. El script la deduce ahora
del directorio más reciente de `$XDG_RUNTIME_DIR/hypr`. Comprobado con
`env -u HYPRLAND_INSTANCE_SIGNATURE`.

### 2. El salvapantallas sobre el candado: imposible con el de Caelestia

Una superficie de bloqueo de sesión está **por encima de todo** — eso *es* su
garantía de seguridad, no un detalle de implementación. Y el candado de
Caelestia solo admite imagen fija (`modules/lock/LockSurface.qml` →
`Config.lock.useWallpaper`). Además `candado` mata el salvapantallas al
bloquear a propósito: seguiría decodificando tapado, ~26 W medidos.

Por qué el usuario no lo vio: **pulsó SUPER+L**, que salta directo al candado. El
salvapantallas es el escalón de 10 min; el candado, el de 15. Si se hubiera
limitado a dejar el equipo, lo habría visto.

**Lo que sí existe:** `SUPER+SHIFT+L` → `~/.local/bin/bloquear`, el candado de
`swaylock-plugin` de noviembre, que **sí pinta fondo animado**.

Y aquí sí **grabar sigue siendo obligatorio** — lo contrario de lo que aplica
al salvapantallas. Motivo concreto: `swaylock-plugin` solo acepta clientes
**Wayland** como fondo, y los hacks son X11 puros. Es el único sitio donde la
distinción importa.

`bloquear` ya **no lleva una ruta fija**: lee
`~/.local/state/salvapantallas-video`, el mismo sitio que cambia
`salvapantallas-video elegir`, para no tener dos lugares donde elegir. Casos
probados:

| Elección | Qué usa |
|---|---|
| `hack:winduprobot` | `winduprobot-bloqueo.mp4` (hay grabación) |
| `hack:molecule` | el de siempre, **y avisa** de cómo grabarlo |
| una ruta de vídeo | ese vídeo |
| vacío | `winduprobot-bloqueo.mp4` |

Copia: `bloquear.bak-20261205-sigue-eleccion`.

## Grabar NUNCA fue obligatorio, ni para el candado (2026-12-05)

El usuario preguntó: «¿y no hay salvapantallas que se puedan poner sobre el candado
sin grabar?». Sí, **todos**. Y la solución llevaba un mes dentro de nuestro
propio guion de grabación sin que lo viéramos.

El razonamiento que nos tuvo atascados era correcto en sus premisas y falso en
su conclusión:

- `swaylock-plugin` solo acepta un cliente **Wayland** que pinte el fondo. ✓
- Los hacks de xscreensaver son **X11 puros**. ✓
- ∴ hay que grabarlos a vídeo. ✗

Lo que faltaba: **Xwayland ES un cliente Wayland.** Mira la tubería de
`grabar-salvapantallas`:

```
Xwayland :9 -fullscreen -geometry 2560x1440   <- cliente Wayland
DISPLAY=:9 molecule -root                      <- el hack, dentro
ffmpeg -f x11grab ...                          <- esto SOBRABA
```

Quítale el `ffmpeg` y tienes el hack en vivo sobre el candado. El guion de
grabación ya contenía la respuesta.

Eso es `~/.local/bin/bloquear-hack`. Verificado: `Xwayland :9` aparece en
Hyprland como `class='org.freedesktop.Xwayland'`, `xwayland=False` (es el
cliente Wayland, no una ventana X11), `size=[1600, 900]` = pantalla completa, y
`molecule -root` dibujando dentro. Al terminar no queda ningún proceso.

```
bloquear-hack [NOMBRE]                   lo normal; sin NOMBRE lee tu elección
bloquear-hack --probar [NOMBRE] [SEG]    lo muestra ahora, sin candado
```

Detalle que ya estaba documentado en el grabador y hay que respetar: hacen
falta **`-fullscreen` Y `-geometry` a la vez**. Sin `-fullscreen` Hyprland
encoge la ventana; con `-fullscreen` pero sin `-geometry` sale a 640×480.

Y la disciplina de siempre para cualquier cosa lanzada dentro de
`swaylock-plugin --command`: **el bucle tiene que poder terminar.** Dos frenos,
copiados de `bloquear-fondo`: solo continúa mientras viva `swaylock-plugin`, y
se rinde tras 10 caídas seguidas. Sin eso se repite el huérfano de 10,3 horas
del 24-nov.

`bloquear` elige solo según `~/.local/state/salvapantallas-video`:

| Elección | Fondo del candado |
|---|---|
| `hack:molecule` | `bloquear-hack 'molecule'` — **en vivo** |
| `hack:glmatrix` | `bloquear-hack 'glmatrix'` — en vivo |
| una ruta de vídeo | `bloquear-fondo` con mpvpaper |
| vacío | `bloquear-fondo winduprobot-bloqueo.mp4` |

**Dónde sigue siendo imposible:** el candado de **Caelestia** (SUPER+L). Eso no
es cuestión de X11 ni de Wayland: una superficie de bloqueo de sesión está por
encima de todo —es su garantía de seguridad— y `LockSurface.qml` solo carga
imagen. El candado animado es **SUPER+SHIFT+L**.

Copias: `bloquear.bak-20261205-sigue-eleccion`, `bloquear.bak-20261205-hack-en-vivo`.

### CORRECCIÓN (2026-12-05, mismo día): no funciona. Grabar sí es obligatorio.

Lo de arriba está **mal** y el usuario lo descubrió probándolo: SUPER+SHIFT+L mostró
«un fondo grisáceo», que es swaylock-plugin pintando su color por omisión
porque no recibió nada que dibujar.

La razón, medida con `strings`:

```
Xwayland         necesita  xdg_wm_base, xdg_toplevel
swaylock-plugin  ofrece    zwlr_layer_shell_v1   ...y NO xdg_wm_base
```

El compositor anidado de swaylock-plugin **solo acepta clientes layer-shell**.
Xwayland es un cliente Wayland, cierto, pero **del tipo equivocado**: no llega
ni a crear su ventana. Por eso `mpvpaper` (layer-shell) funciona desde
noviembre y esto no.

**Moraleja de método:** «es un cliente Wayland» no era suficiente. La pregunta
correcta era **con qué protocolo pinta**. La premisa que verifiqué (Xwayland
habla Wayland) era cierta y aun así la conclusión era falsa, porque faltaba una
condición que no se me ocurrió comprobar hasta que el usuario vio el gris.

Así que la regla del 4-dic queda **exactamente como se escribió entonces**:

| Etapa | ¿Hack en vivo? |
|---|---|
| Salvapantallas (10 min) | **sí** — ventana normal, XWayland le sirve |
| Candado de swaylock-plugin (SUPER+SHIFT+L) | **no** — solo layer-shell → vídeo grabado |
| Candado de Caelestia (SUPER+L) | **no** — solo imagen fija |

`bloquear` restaurado a la vía del vídeo (copia
`bloquear.bak-20261205-sigue-eleccion`). `bloquear-hack` se conserva **solo**
como visor (`--probar`) y como registro del callejón sin salida, con la causa
escrita en su cabecera para que nadie lo reintente.

Para tener molecule en el candado animado: `grabar-salvapantallas molecule 180`.

Alternativa sin grabar, pero **no son los hacks de xscreensaver**: un cliente
layer-shell que anime por su cuenta, como `glpaper` (shaders GLSL estilo
Shadertoy). No está instalado ni en los repos oficiales, solo en el AUR.

## El salvapantallas avisó «El hack no arrancó» (6-dic-2026)

Dos avisos de `notify-send` a las 11:04 y 11:14: *El hack «molecule» no arrancó*.

**Descartado con datos**, no por intuición:
- No fue un corte del monitor: cero eventos de pantalla en el journal del kernel
  entre las 10:55 y las 11:20.
- No fue falta de memoria: ningún OOM en ese rango.
- No es el hack ni el script: lanzado a mano acto seguido, la ventana se mapeó en
  0,2 s y el proceso siguió vivo.

**Único indicio:** Vivaldi se cayó con SIGSEGV a las 11:13:14 y
`systemd-coredump` consumió 2,5 GB de pico durante 37 s, justo contra el fallo de
las 11:14. Encaja con que `molecule` no lograra su contexto de OpenGL, pero no
explica el de las 11:04, así que queda como hipótesis, no como causa.

**La causa de no poder saberlo era el propio script:** `"$bin" >/dev/null 2>&1 &`
tiraba el stderr del hack. El hack dijo por qué moría y nadie lo escuchó.

**Arreglado** (copia previa en `salvapantallas-video.bak-20261206-sin-registro`):

1. El stderr del hack va a un temporal; si el hack muere, sus últimas 3 líneas
   entran en la notificación **y** en `~/.local/state/salvapantallas.log`.
2. Se separan dos fallos que antes se confundían en un solo mensaje:
   - **el proceso murió** → fallo del hack (sin GL, sin memoria, sin X);
   - **sigue vivo pero su ventana nunca se mapeó en 6 s** → antes el script
     seguía adelante y `hl.dsp.focus` enfocaba **otra ventana**, poniéndola a
     pantalla completa. Ahora mata el hack y avisa.
3. Cada arranque queda fechado en el registro.

Si vuelve a pasar: `cat ~/.local/state/salvapantallas.log`.

### Causa encontrada el mismo dia: el `returnAction` lo mata al nacer

Reproducido bajando el temporizador a 60 s con restauracion automatica. El
registro instrumentado lo deja sin ambiguedad:

```
14:17:12  parar: lo llama systemd --user      <- normal: arrancar() limpia primero
14:17:12  arranco molecule con PID 191131
14:17:12  parar: lo llama systemd --user      <- SEGUNDA llamada, el mismo segundo
14:17:18  FALLO: molecule murio. estado=143 (SIGTERM: ALGUIEN LO MATO)
```

El `returnAction` del temporizador de 600 s es literalmente
`salvapantallas-video parar`, y se dispara **en el mismo segundo** que el
`idleAction`. Es el mismo bucle que ya documentamos para mpv, pero por otra via:
no es el inhibidor de inactividad (se descarto: `molecule` no enlaza con la
extension ScreenSaver de X ni llama a `XSetScreenSaver`, y el puntero no se
mueve al arrancar). Queda pendiente identificar que marca la sesion como activa.

Consecuencia secundaria y ya observada: como el contador se reinicia en cada
disparo, **el candado de los 900 s no llega a saltar nunca**.

### Por que el hack en vivo NO sirve de salvapantallas (dos problemas, no uno)

1. **Carrera al arrancar.** Si el `parar` espurio llega antes de que
   `arrancar_hack` escriba el fichero de PID, el hack se salva; si llega
   despues, lo mata. Medido: a las 14:14:21 sobrevivio, a las 14:17:12 murio.
2. **Cuando sobrevive, no hay forma de quitarlo.** Un hack de xscreensaver no
   lee el teclado, y el `returnAction` ya se gasto en el disparo falso. A las
   14:14:21 `molecule` quedo a pantalla completa y siguio ahi casi tres minutos
   mientras el usuario trabajaba; solo lo limpio el `parar` del siguiente ciclo.

El segundo problema es el grave, y **no se arregla con un periodo de gracia**:
ignorar el `parar` espurio garantiza que el hack se quede pegado. Arreglarlo de
verdad exige que la ventana lea el teclado, es decir, envolver el hack en una
ventana X11 propia que salga con cualquier tecla y pasarsela con `-window-id`.

**Correccion a lo que dije el 4-dic:** afirme que los hacks en vivo funcionaban
como salvapantallas de los 10 minutos. Lo verifique con `probar`, que lanza el
hack a mano y **se salta toda la maquinaria de inactividad**. Nunca probe la
ruta real. Mismo error de metodo que con swaylock-plugin.

### La solucion: `salvapantallas-ventana` (6-dic-2026)

Fuente en `~/.local/src/salvapantallas-ventana.c`, binario en `~/.local/bin/`.
Recompilar con:

```bash
gcc -O2 -o ~/.local/bin/salvapantallas-ventana ~/.local/src/salvapantallas-ventana.c -lX11
```

Es un programa X11 de ~120 lineas que:

1. crea una ventana del tamano de la pantalla, negra y **con el puntero
   invisible** (clase `Salvapantallas`, titulo `salvapantallas-hack`);
2. lanza el hack DENTRO de ella con `--window-id`;
3. **sale con cualquier tecla, boton o movimiento real del raton**, y se lleva
   al hack con un SIGTERM.

Dos detalles que no son adorno:

- **Umbral de 12 px** para el movimiento del raton. Sin el, el temblor de un
  raton optico apoyado en la mesa cerraria el salvapantallas solo.
- **700 ms sordo** al arrancar: al mapear una ventana a pantalla completa bajo
  el puntero puede llegar un `MotionNotify` que no hizo nadie.

Tambien sale si el hack se muere por su cuenta (`SIGCHLD`), para no dejar una
ventana negra vacia.

### El periodo de gracia, y por que antes era peligroso

`GRACIA=5` en `salvapantallas-video`: un `parar` que llegue en los 5 primeros
segundos de vida del salvapantallas **se ignora**, porque nadie «vuelve» 0,3 s
despues de que arranque. El fichero de PID lleva ahora un tercer campo con el
momento del arranque:

```
192637  salvapantallas-ventana  1796586423
```

Esto **solo es seguro desde que existe el envoltorio**. Antes, ignorar el
`parar` espurio habria dejado el hack pegado en pantalla sin forma de quitarlo.
Ahora el envoltorio sale solo con la entrada del usuario, asi que el `parar` de
Caelestia deja de ser la unica salida.

Para saltarse la gracia a mano: `salvapantallas-video parar --forzar`.

Verificado: fichero de PID con los tres campos; `parar` inmediato ignorado y el
proceso sigue vivo; `parar --forzar` cierra el envoltorio y `molecule` se va con
el, sin huerfanos. **Probado por el usuario con una tecla real el 6-dic-2026: las
moleculas salen a pantalla completa y desaparecen al instante al pulsar.**
(No hay `xdotool` ni `ydotool` instalados, asi que esa parte no se puede
automatizar; si algun dia se toca el envoltorio, hay que reprobarla a mano.)

## Widget Daily Tasks: habitos de Notion en el drawer (8-dic-2026)

El drawer superior tiene una pestana propia **Habitos** y una tarjeta de resumen
en la rejilla del Dashboard. El codigo **no vive en el clon de Caelestia**: esta
en el repositorio privado `UsilverOwl/daily-tasks-app`, clonado en
`~/Proyectos/daily-tasks-app`, y se usa por enlace simbolico:

```
~/.config/quickshell/caelestia/modules/dailytasks
    -> ~/Proyectos/daily-tasks-app/desktop/caelestia/module
```

El modulo es autocontenido pero **nada lo carga solo**: Caelestia construye las
pestanas desde un array `allTabs` en `modules/dashboard/Content.qml` y la rejilla
en `modules/dashboard/Dash.qml`. Esos dos cambios estan en la **rama local
`owl-nest`** del clon, con el comentario `// owl-nest` en cada bloque anadido
(seis marcas), y copiados en `desktop/caelestia/patches/dashboard.patch`.

### Este clon de Caelestia no tiene remoto

Dato importante y facil de olvidar: `~/.config/quickshell/caelestia` **no es un
clon de GitHub**. Su commit raiz dice *"Base: caelestia-shell 2.5.0 sin modificar
(copia de /etc/xdg/quickshell/caelestia)"*. Nacio copiando lo que instala el
paquete. Por eso **`git pull` ahi no existe**. Actualizar Caelestia es:

```sh
cd ~/.config/quickshell/caelestia
git checkout main
rsync -a --delete --exclude=.git --exclude=modules/dailytasks \
      /etc/xdg/quickshell/caelestia/ .
git commit -am "Base: caelestia-shell <version> sin modificar"
git rebase main owl-nest
caelestia shell -r
```

Si el rebase da conflicto, Caelestia reorganizo esos dos archivos: resuelvelo y
regenera el parche con `git diff main owl-nest > .../patches/dashboard.patch`.

`modules/dailytasks` esta en `.git/info/exclude`, **sin barra final**: con
`modules/dailytasks/` el patron solo casa con directorios y el enlace simbolico
aparecia como `??` en `git status`.

### Actualizacion automatica y las dos claves SSH

`daily-tasks-pull.timer` lanza `~/.local/bin/daily-tasks-sync` al iniciar sesion
y cada hora. Hace `git pull --ff-only`, y si hay cambios sin confirmar o la
historia divergio no toca nada y lo deja en el journal. Tambien cuenta las
marcas `// owl-nest` y comprueba el enlace, en **todas** sus salidas (`trap
EXIT`), porque quien reimporta Caelestia no es el script. Si llega QML nuevo
**avisa pero no reinicia el shell**: con `settings.watchFiles: false` hace falta
`caelestia shell -r`, y hacerlo solo quitaria la barra en mitad del trabajo.

Hay dos deploy keys a proposito:

| Clave | Contrasena | Para que |
|---|---|---|
| `~/.ssh/id_ed25519` | si | `push` (escritura), a mano |
| `~/.ssh/owlnest_pull` | no | `fetch` del temporizador (solo lectura) |

El alias `github-owlnest-pull` en `~/.ssh/config` usa la segunda con
`IdentitiesOnly yes` e `IdentityAgent none`, y va **antes** del bloque `Host *`:
ssh prueba los `IdentityFile` en el orden del fichero, y sin `IdentityAgent none`
podria colarse la clave del agente y ocultar que el temporizador depende de que
El usuario la haya desbloqueado. En el clon, `origin` tiene URL de lectura por el
alias y `pushurl` por `github.com`.

Ver el log: `journalctl --user -u daily-tasks-pull.service -n 50`.

## Dock de cristal líquido (19-dic-2026)

Caelestia no trae dock: este es un módulo propio, `modules/dock/` del clon
(rama `owl-nest`, cargado con la línea `Dock {} // owl-nest` de `shell.qml`).

**Comportamiento «inteligente».** Se ve mientras ninguna ventana del escritorio
visible lo toque. En cuanto una lo tapa, baja y desaparece. Así, en un escritorio
con ventanas en mosaico normalmente está escondido. También se aparta cuando se
abre el lanzador o el menú de sesión, y con pantalla completa.

| acción | qué hace |
|---|---|
| **SUPER+Z** | lo llama encima de las ventanas; se retira solo a los 5 s sin ratón encima, al usar una app o pulsando SUPER+Z otra vez |
| clic izquierdo | abre la app; si ya está abierta la trae delante, y si ya estaba delante pasa a su siguiente ventana |
| clic central | abre otra ventana nueva de la app |
| clic derecho | menú: nueva ventana, anclar / quitar del dock, mover a izquierda / derecha, cerrar ventanas, **tono del cristal** |
| botón de cuadrícula (al final) | clic izquierdo: lanzador de apps de Caelestia. **Clic derecho: selector de apps del dock** |

**Elegir qué apps salen en el dock:** clic derecho en el botón de cuadrícula
(o «Elegir apps del dock…» en el menú de cualquier icono, o
`caelestia shell dock elegir`). Sale un panel con todas las apps instaladas y un
buscador (no distingue tildes ni mayúsculas). Un clic ancla o quita (✓ = anclada).
Enter ancla o quita la primera del resultado, Esc o «Listo» lo cierran. El orden
se cambia con «Mover a la izquierda/derecha» del clic derecho de cada icono.

Puntos bajo el icono: uno por ventana abierta (hasta 3). La app que está delante
lleva una píldora del color de acento.

**Tonos del cristal:** `auto` (sigue el tema claro/oscuro), `claro`, `oscuro`,
`color` (tinte del color de acento del fondo) y `transparente` (casi sin tinte).
Se cambian desde el menú del clic derecho o con
`caelestia shell dock siguienteTono` / `caelestia shell dock tono claro`.

**Tamaño (20-dic-2026):** botones **− / +** en la última fila del menú del clic
derecho («Tamaño») y abajo a la izquierda del panel «Apps del dock». Va de 28 a
60 px, de 4 en 4; por defecto 40 (con 40 el dock mide 58 px de alto). También:
`caelestia shell dock tamano 36`, `… masGrande`, `… masPequeno`.

**Ajustes:** `~/.config/caelestia/dock.json` (se aplican al guardar, sin
reiniciar nada): `pinned` (ids de los `.desktop`, en orden), `tono`,
`tamanoIcono` (40 por defecto), `mostrarAbiertas` y `activado` (false = apagado).
Para ver qué reconoce: `caelestia shell dock estado`.

**El cristal lo pone Hyprland**, no el shell: regla de capa
`caelestia-dock-glass` en `hyprland.lua`. `blur` e `ignore_alpha` van **en la
misma regla**. Con reglas separadas se desenfoca toda la franja transparente de
la capa (406 px de alto), comprobado con capturas. Una regla de capa se evalúa
al aparecer la capa: si se añade con `hyprctl eval` con el dock ya visible, no
se aplica hasta reiniciar el shell.

Revertir: quitar las dos líneas `owl-nest` del dock en `shell.qml`, la regla y
el atajo SUPER+Z de `hyprland.lua` (copia previa `hyprland.lua.bak-20261219-dock`)
y reiniciar el shell (SUPER+SHIFT+R).

## Respaldo privado cifrado y la llave de GitHub (20-dic-2026)

**`respaldo-privado`** mete en UN archivo cifrado con contraseña (gpg, AES-256)
todo lo que el repositorio público de dotfiles no lleva: `~/.ssh`, el token de
Notion, Resilio (`~/.config/rslsync` y `~/.sync`), el módulo privado del panel de
hábitos, el `.git` de Caelestia, `dotfiles/.privado`, la memoria de Claude y los
fondos. Con `--con-sistema` añade las redes WiFi guardadas y copias de `/etc`.

| orden | qué hace |
|---|---|
| `respaldo-privado` | crea `~/respaldo-privado-FECHA.tar.gz.gpg` (pausa Resilio mientras copia) |
| `respaldo-privado --sin-fondos` | lo mismo sin los ~500 MB de fondos |
| `respaldo-privado --ver ARCHIVO` | comprueba que se abre y enseña qué lleva |
| `respaldo-privado --restaurar ARCHIVO` | en el equipo nuevo, después de `./restore.sh` |

Nada se escribe sin cifrar en el disco (tar va directo a gpg; lo demás se prepara
en la RAM). Si se olvida la contraseña no hay forma de abrirlo. Restaurar nunca
pisa sin guardar antes `ARCHIVO.antes-FECHA`, y se niega si Resilio está en marcha.

**El push a GitHub fallaba con «denied to deploy key»:** `~/.ssh/id_ed25519` está
registrada como *llave de despliegue* del repositorio `daily-tasks-app` (solo abre
ese repositorio), y GitHub no deja usar la misma llave como llave de la cuenta.
Solución: una llave aparte para la cuenta, `~/.ssh/github_cuenta`, registrada en
GitHub → Settings → SSH and GPG keys. `~/dotfiles` la usa por su
`git config core.sshCommand`; lo demás sigue con la de siempre.
Si el push vuelve a quejarse, casi siempre es la frase de paso mal escrita: el
repo usa SOLO esa llave (`ssh -F /dev/null …`), así que ya no cae en la vieja ni
da el error engañoso.

## Ketcher: dibujar moléculas y sacar su SMILES (20-dic-2026)

**Ketcher** (de EPAM, gratis, código abierto) es un editor de estructuras como
ChemDraw. Dibujas la molécula y con **Guardar** (o Ctrl+S) eliges el formato:
SMILES, InChI, MOL, CDXML… También al revés: pegas un SMILES con Ctrl+V y lo dibuja.
Se abre desde el lanzador (escribe «ketcher») o desde su icono en el dock.

Ketcher es una página web. El script `~/.local/bin/ketcher` la sirve con un
servidor mínimo de Python que **solo escucha en 127.0.0.1** (tu equipo; nunca la
red NetBird) y la abre en una ventana de Vivaldi sin pestañas. Lo que dibujas no
sale del computador; solo usan internet los botones de importar estructuras 3D
desde PDB o PubChem, y solo si los usas.

| orden | qué hace |
|---|---|
| `ketcher` | abre el editor (si falta, lo descarga e instala) |
| `ketcher --actualizar` | baja la última versión de GitHub y verifica su sha256 |
| `ketcher --estado` | versión instalada y si el servidor está encendido |
| `ketcher --parar` | apaga el servidor (también se apaga solo al cerrar sesión) |

- La app vive en `~/.local/share/ketcher/app` (54 MB, NO va al repo de dotfiles:
  en un equipo nuevo `ketcher` la descarga sola). Puerto: 8771.
- Para el dock, la ventana se llama `vivaldi-127.0.0.1__index.html-Default`
  (Vivaldi la nombra según la URL): por eso `ketcher.desktop` lleva ese
  `StartupWMClass`. Si cambias el puerto o la URL, cambia también esa línea.
- **Estereoquímica:** dibuja las cuñas. Sin ellas el SMILES sale sin `@`/`@@` y
  pierdes la información de los centros quirales.
- **Si un icono nuevo no aparece** en el dock o el lanzador: reinicia la barra con
  SUPER+SHIFT+R. La barra decide al arrancar en qué carpetas busca iconos, y la
  de Ketcher (`~/.local/share/icons`) se creó después de que arrancara.

## Espectro del escritorio: app de ajustes (20-dic-2026)

El espectro de música del fondo se personaliza con su propia app, **Espectro**: a la
izquierda una vista previa en vivo (con tu fondo de pantalla; si no suena nada, una
demostración) y a la derecha los controles. Cada cambio se aplica al momento, también
en el escritorio.

- Abrir: lanzador → «Espectro», o `caelestia shell espectro abrir` (Esc o «Listo» cierra).
- Opciones: forma (barras, espejo, onda, onda rellena, puntos), posición (abajo, arriba,
  centro), altura de la franja, número de barras, separación, redondeo, grosor de la
  línea, suavidad, colores (del tema, degradado, arcoíris, un color), opacidad, cristal
  (las formas dejan ver el fondo desenfocado), resplandor, y «solo con el escritorio vacío».
- Se guarda en `~/.config/caelestia/espectro.json` (se puede editar a mano: se relee solo).
- Por comandos: `caelestia shell espectro poner forma onda`, `… poner altura 0.3`,
  `… restablecer`, `… estado`.
- Ya no se usan las opciones `background.visualiser` de `shell.json`.
- El espectro del escritorio se dibuja DETRÁS de las ventanas: para verlo, ve a un
  escritorio vacío (o desactiva «Solo con el escritorio vacío»).

## Animaciones al estilo macOS (20-dic-2026)

Un interruptor cambia TODO a la vez (ventanas, escritorios, menús y barra):

| orden | qué hace |
|---|---|
| `estilo-animaciones macos` | curvas suaves sin rebote, ventanas que «crecen» al abrir, escritorios que se deslizan en horizontal como los Espacios de macOS, y efecto lupa en los iconos de la barra |
| `estilo-animaciones original` | vuelve a las animaciones de Caelestia de siempre |
| `estilo-animaciones` | dice cuál está activo |

Guarda una palabra en `~/.config/hypr/estilo-animaciones`. Hyprland la lee al recargar
(el script recarga solo) y la barra la nota al instante. Las animaciones de ventanas
están en `~/.config/hypr/animaciones-macos.lua`.

**Punto de guardado** (todo como estaba antes de probar esto, en una terminal):
`git -C ~/.config/quickshell/caelestia checkout antes-animaciones-macos -- . && reiniciar-shell`.
Los ajustes de antes están en `~/.config/caelestia/respaldo-antes-animaciones-macos-20261220/`.
