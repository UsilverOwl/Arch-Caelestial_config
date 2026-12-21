# Cambios sobre caelestia-shell

La carpeta `home/.config/quickshell/caelestia/` es **caelestia-shell
2.5.0** (licencia GPL-3.0, ver su `LICENSE`), del proyecto
[caelestia-dots/shell](https://github.com/caelestia-dots/shell),
con las modificaciones propias que se listan aquí (GPL-3.0, sección 5a).

## Historial de cambios

- 2026-11-01 — Notificaciones: icono de apps en sandbox (Vivaldi) sin cuadro rosa; descartar grupos y 'Borrar todo' en la pantalla de bloqueo
- 2026-11-01 — Notificaciones: validar imagen grande e icono (rutas temporales de Flatpak/Chromium) y quitar depuración
- 2026-11-01 — Vista general de ventanas (overview) con miniaturas en vivo, IPC: caelestia shell overview toggle
- 2026-11-01 — Overview: modo Alt+Tab (next/prev/commit), selección resaltada y teclado
- 2026-11-01 — Overview: fondo de cristal esmerilado y confirmar al soltar SUPER desde la propia vista
- 2026-11-01 — Overview: cristal más traslúcido con brillo y mejor contraste de etiquetas
- 2026-12-08 — Dashboard: integrar el widget Daily Tasks (owl-nest)
- 2026-12-08 — Overview: trazas OVDBG del modo Alt+Tab
- 2026-12-08 — Dashboard: pasar screenState al panel de Hábitos (owl-nest)
- 2026-12-19 — Dock de cristal líquido (owl-nest)
- 2026-12-19 — Dock: selector de apps con buscador (owl-nest)
- 2026-12-20 — Dock: más delgado y tamaño ajustable con − / + (owl-nest)
- 2026-12-20 — Barra: iconos reales, mezclador por app, app Espectro y sonidos (owl-nest)
- 2026-12-20 — Espectro: el número de barras se reparte en el dibujo, sin reiniciar cava (owl-nest)
- 2026-12-20 — Espectro: los deslizadores traducen la posición al rango de cada ajuste (owl-nest)
- 2026-12-21 — Animaciones estilo macOS: curvas suaves y lupa en los iconos de la barra (owl-nest)

## Archivos modificados o añadidos

     components/Anim.qml                              |  10 +
     components/EspectroDibujo.qml                    | 301 ++++++++++++++++++
     components/EspectroResplandor.qml                |  15 +
     components/LupaIcono.qml                         |  44 +++
     modules/ServiceLoader.qml                        |   1 +
     modules/background/Visualiser.qml                |  32 +-
     modules/bar/Bar.qml                              |  20 ++
     modules/bar/components/OsIcon.qml                |   2 +
     modules/bar/components/Power.qml                 |   2 +
     modules/bar/components/StatusIcons.qml           |   7 +
     modules/bar/components/TrayItem.qml              |   3 +
     modules/bar/components/workspaces/Workspace.qml  |  81 ++++-
     modules/bar/components/workspaces/Workspaces.qml |  32 ++
     modules/bar/popouts/AudioPopout.qml              |  96 ++++++
     modules/dashboard/Content.qml                    |  25 ++
     modules/dashboard/Dash.qml                       |  20 ++
     modules/dock/Dock.qml                            | 321 +++++++++++++++++++
     modules/dock/DockItem.qml                        | 206 ++++++++++++
     modules/dock/DockPicker.qml                      | 246 +++++++++++++++
     modules/dock/DockWindow.qml                      | 467 +++++++++++++++++++++++++++
     modules/dock/Glass.qml                           | 100 ++++++
     modules/dock/SizeControl.qml                     |  69 ++++
     modules/espectro/AppEspectro.qml                 |  60 ++++
     modules/espectro/Panel.qml                       | 732 +++++++++++++++++++++++++++++++++++++++++++
     modules/lock/NotifDock.qml                       |  41 ++-
     modules/lock/NotifGroup.qml                      |  34 +-
     modules/notifications/Notification.qml           |  10 +-
     modules/osd/Content.qml                          |  75 ++++-
     modules/overview/Overview.qml                    | 314 +++++++++++++++++++
     modules/sidebar/NotifGroup.qml                   |   9 +-
     services/Audio.qml                               |  85 ++++-
     services/Espectro.qml                            | 188 +++++++++++
     services/EstiloAnim.qml                          |  32 ++
     services/Notifs.qml                              |   1 +
     services/Sonidos.qml                             | 209 ++++++++++++
     shell.qml                                        |   6 +
     utils/Icons.qml                                  |  26 ++
     37 files changed, 3874 insertions(+), 48 deletions(-)
