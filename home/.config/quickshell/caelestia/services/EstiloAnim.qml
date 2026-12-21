pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Estilo de animaciones (owl-nest, 2026-12-20). Una sola fuente de verdad para Hyprland y Caelestia:
// ~/.config/hypr/estilo-animaciones, con una palabra: «macos» u «original». La escribe el script
// `estilo-animaciones`. Si el archivo no existe, «original» (lo de siempre).
//
//   macos     ¿está activo el estilo macOS? (curvas suaves en Anim.qml, efecto lupa en la barra)
//   lupaY / lupaActiva / lupaVentana   posición del ratón sobre la barra (la escribe Bar.qml);
//             la usan los LupaIcono para crecer según la distancia, como el dock de macOS.
Singleton {
    id: root

    property string estilo: "original"
    readonly property bool macos: estilo === "macos"

    property real lupaY: -1
    property bool lupaActiva: false
    property var lupaVentana: null

    FileView {
        path: `${Quickshell.env("HOME")}/.config/hypr/estilo-animaciones`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.estilo = text().trim() || "original"
        onLoadFailed: root.estilo = "original"
    }
}
