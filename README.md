# Arch Linux + Hyprland + Caelestia Shell

Mi escritorio completo: **Arch Linux** con **Hyprland** (configurado en Lua) y una
versión modificada de **[Caelestia Shell](https://github.com/caelestia-dots/shell)**,
con un dock de cristal propio. Corre en un mini-PC con AMD Ryzen AI y gráfica
integrada Radeon 890M, con un monitor de 2560x1440. A casi todos los scripts los
acompaña un comentario que explica **por qué** existen, no solo qué hacen.

![Escritorio: barra de Caelestia a la izquierda y el dock de cristal abajo](capturas/escritorio.jpg)

## Capturas

| | |
|---|---|
| ![Panel principal](capturas/panel.jpg) | ![Lanzador de aplicaciones](capturas/lanzador.jpg) |
| **Panel principal** de Caelestia: clima, reloj, calendario, rendimiento, música y hábitos. Abajo, el menú del dock con su tono y su tamaño. | **Lanzador** (`SUPER + Space`): busca apps; con `>` pasa a modo comandos. |
| ![Elegir las apps del dock](capturas/dock-apps.jpg) | |
| **Apps del dock** (clic derecho en el botón de cuadrícula): buscador, anclar o quitar con un clic, y tamaño de los iconos. | |

En las capturas se difuminaron los datos personales (avatar, lo que sonaba y los hábitos).

## Qué tiene esta configuración

### Caelestia Shell modificado (`home/.config/quickshell/caelestia/`)

- **Dock de cristal líquido.** Se ve cuando ninguna ventana lo tapa y se aparta
  en cuanto una lo toca. `SUPER + Z` lo llama aunque haya ventanas encima.
  Puntos por ventana abierta, saltito al abrir, menú de clic derecho con cinco
  tonos de cristal (auto, claro, oscuro, color, transparente) y tamaño ajustable
  con − / +. El desenfoque lo pone Hyprland con una regla de capa.
- **Vista general estilo Alt+Tab.** Mantén `SUPER` y pulsa `Tab`: miniaturas en
  vivo de las ventanas; al soltar, salta a la elegida.
- **Panel de hábitos** (Daily Tasks, con Notion) dentro del panel principal. Ese
  módulo vive en un repositorio privado y **no está incluido**; ver más abajo.

La lista completa de cambios sobre el Caelestia original está en
[docs/caelestia-shell-cambios.md](docs/caelestia-shell-cambios.md).

### Hyprland (`home/.config/hypr/`)

- Configuración en **Lua**: atajos, monitores, reglas de ventanas y de capas.
- **Cristal** con blur y grano en los paneles y en la vista general.
- **Luz nocturna** con `hyprsunset`, por perfiles según la hora (`SUPER + B`).
- **Inactividad** con `hypridle`: bloqueo y apagado de pantalla.

### Scripts propios (`home/.local/bin/`)

| tema | scripts |
|---|---|
| Pantalla | `pantalla-modo` (elegir el cable de vídeo en caliente), `refresco-auto` (sube o baja los Hz según haya pantalla completa), `resolucion`, `pantalla-vigia` (rescata la sesión si el monitor se va y no vuelve) |
| Audio y proyector | `audio`, `cambiar-audio`, `microfono`, `proyectar` (menús gráficos con iconos) |
| Bloqueo y salvapantallas | `candado`, `salvapantallas`, `salvapantallas-video`, `frase-gromacs` (frases al estilo «GROMACS reminds you» en la pantalla de bloqueo) |
| Juegos | `modo-juego` (apaga lo que roba CPU y GPU mientras juegas), `comprobar-eac` (¿cumple el equipo lo que pide Easy Anti-Cheat?) |
| Fondos | `fondo` (selector de fondos animados o imágenes, con miniaturas) |
| Sistema | `actualizar-sistema` (actualiza Arch en el orden correcto y comprueba después), `respaldo-privado` (secretos y fondos en un archivo cifrado; ver «Equipo nuevo»), `reiniciar-shell`, `reparar-escritorio`, `metricas`, `exportar-escritorio` |
| Ventanas | `ventanas` (buscador de ventanas, `SUPER + W`), `lanzador`, `vigilar-ventanas` |
| Ciencia | `vmd`, `pymol-docking` (PyMOL con el plugin DockingPie) |

### Lo demás

| carpeta | qué es |
|---|---|
| `home/.config/caelestia/` | ajustes de Caelestia (`shell.json`, `cli.json`) y del dock (`dock.json`) |
| `home/.config/wireplumber/`, `home/.local/share/wireplumber/` | parche del jack de audio del Realtek ALC245 |
| `home/.config/systemd/user/` | temporizadores de usuario |
| `home/.config/…` | kitty, fuzzel, GTK, MangoHud, mpv, swaylock, xscreensaver |
| `docs/caelestia-hyprland-guia.md` | **la guía**: atajos, comandos y la bitácora de cada problema resuelto |
| `paquetes/` | paquetes instalados a propósito: `repos.txt` y `aur.txt` |

`home/` es un espejo de `~`: `home/.config/hypr/hyprland.lua` va a
`~/.config/hypr/hyprland.lua`. Qué entra en el repositorio lo decide
[`lista.txt`](lista.txt), que es una lista de permitidos.

## Atajos principales

| atajo | acción |
|---|---|
| `SUPER + Q` / `SUPER + E` | terminal (kitty) / archivos (Dolphin) |
| `SUPER + Space` | lanzador de Caelestia |
| `SUPER + Z` | llamar al dock |
| mantener `SUPER` + `Tab` | vista general con miniaturas |
| `SUPER + W` | buscar una ventana por texto |
| `SUPER + L` | bloquear |
| `SUPER + Shift + R` | reiniciar la barra si algo se queda raro |
| `SUPER + 1…0` | ir al escritorio 1…10 |

La lista completa está en la guía.

## Equipo nuevo: dejarlo todo funcionando

**1. Instala Arch con Hyprland.** Con `archinstall`, perfil *Desktop → Hyprland*.
Después instala [paru](https://github.com/Morganamilo/paru) para el AUR.

**2. Clona y prueba:**

```bash
git clone https://github.com/UsilverOwl/Arch-Caelestial_config.git ~/dotfiles
cd ~/dotfiles

# Paquetes de los repositorios (solo los que existen en tus repos)
comm -12 <(sort paquetes/repos.txt) <(pacman -Slq | sort -u) | sudo pacman -S --needed -
# Paquetes del AUR
paru -S --needed - < paquetes/aur.txt

./restore.sh --prueba   # enseña qué archivos cambiaría, sin tocar nada
./restore.sh            # los copia; antes guarda lo que había en ~/dotfiles-respaldo-FECHA.tar.gz
```

En el repositorio, las rutas personales aparecen como `/home/USUARIO`.
`restore.sh` las cambia por tu carpeta personal al copiar, así que funciona con
cualquier nombre de usuario.

**3. Activa y reinicia:** cierra sesión y vuelve a entrar en Hyprland. Después:

```bash
systemctl --user daemon-reload
systemctl --user enable --now pantalla-vigia.timer
```

**4. Lo que el repositorio NO trae** (a propósito) viaja en un **respaldo
privado cifrado**: llaves SSH, tokens, la configuración y la identidad de Resilio
Sync, el módulo privado del panel de hábitos, el historial de git de Caelestia y
los fondos de pantalla. En el equipo viejo:

```bash
respaldo-privado                # crea ~/respaldo-privado-FECHA.tar.gz.gpg (pide una contraseña)
respaldo-privado --con-sistema  # además, las redes WiFi guardadas y copias de /etc (pide sudo)
respaldo-privado --ver ARCHIVO  # comprobar que se abre y qué lleva
```

Cópialo a una memoria USB. En el equipo nuevo, **después** del paso 2:

```bash
respaldo-privado --restaurar /ruta/al/respaldo-privado-FECHA.tar.gz.gpg
```

No pisa nada sin guardar antes una copia (`ARCHIVO.antes-FECHA`). Sin el script,
también se abre con `gpg -d ARCHIVO | tar -xz`. Si se olvida la contraseña, no
hay forma de recuperarlo.

Y lo que tampoco va en ninguno de los dos:

| qué | cómo |
|---|---|
| Panel de hábitos sin el respaldo | es un módulo privado. Sin él, quita las líneas marcadas con `// owl-nest` en `modules/dashboard/`. |
| Cambios de sistema (`/etc`, kernel, arranque) | no son de usuario: la guía explica cada uno y por qué se hizo. |
| Ajustes de este hardware | el parche de audio del ALC245, los modos del monitor y la gráfica AMD: revísalos si tu equipo es otro. |

## Mantenerlo al día

```bash
./sync.sh                  # copia la configuración actual y revisa la privacidad
git diff                   # mira qué cambió
./sync.sh "qué cambié"     # lo mismo + commit, solo si la revisión salió limpia
git push
```

Antes de cada commit, `revisar-privacidad.sh` busca tokens, contraseñas
escritas, correos y direcciones MAC, y pasa
[gitleaks](https://github.com/gitleaks/gitleaks) si está instalado. Los datos
personales que no son secretos (nombre, rutas) se cambian por textos genéricos
solo en la copia del repositorio. Esas reglas y los patrones personales viven en
`.privado/`, que nunca se sube.

## Licencia

- **Mis archivos** (scripts, configuración, guía y capturas): [MIT](LICENSE).
- **`home/.config/quickshell/caelestia/`** es software de
  [caelestia-dots/shell](https://github.com/caelestia-dots/shell) bajo
  **GPL-3.0** (ver su `LICENSE`). Mis modificaciones están listadas en
  [docs/caelestia-shell-cambios.md](docs/caelestia-shell-cambios.md) y se
  distribuyen bajo esa misma licencia.
- El fondo de pantalla de las capturas es de su autor y no está incluido.
