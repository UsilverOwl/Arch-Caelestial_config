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

## Archivos modificados o añadidos

     modules/dashboard/Content.qml          |  25 +++
     modules/dashboard/Dash.qml             |  20 +++
     modules/dock/Dock.qml                  | 321 ++++++++++++++++++++++++++++++++++++
     modules/dock/DockItem.qml              | 206 +++++++++++++++++++++++
     modules/dock/DockPicker.qml            | 246 ++++++++++++++++++++++++++++
     modules/dock/DockWindow.qml            | 467 +++++++++++++++++++++++++++++++++++++++++++++++++++++
     modules/dock/Glass.qml                 | 100 ++++++++++++
     modules/dock/SizeControl.qml           |  69 ++++++++
     modules/lock/NotifDock.qml             |  41 ++++-
     modules/lock/NotifGroup.qml            |  34 +++-
     modules/notifications/Notification.qml |  10 +-
     modules/overview/Overview.qml          | 314 +++++++++++++++++++++++++++++++++++
     modules/sidebar/NotifGroup.qml         |   9 +-
     shell.qml                              |   4 +
     utils/Icons.qml                        |  26 +++
     15 files changed, 1874 insertions(+), 18 deletions(-)
