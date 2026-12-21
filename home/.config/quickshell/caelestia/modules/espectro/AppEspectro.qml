pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.components.containers
import qs.services

// Ventana de la app «Espectro» (owl-nest, 2026-12-20). Se abre en la pantalla que tiene el foco,
// arriba y centrada, para que quede libre la parte de abajo de la pantalla. Se abre con
// `caelestia shell espectro abrir` (o toggle), desde el lanzador («Espectro») y se cierra con
// Esc, «Listo» o la ✕. Los ajustes viven en services/Espectro.qml.
Scope {
    Variants {
        model: Screens.screens

        StyledWindow {
            id: ventana

            required property ShellScreen modelData
            readonly property bool enFoco: Hypr.focusedMonitor === Hypr.monitorFor(modelData)

            screen: modelData
            name: "espectro"
            visible: Espectro.abierto && enFoco

            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.exclusionMode: ExclusionMode.Ignore
            WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

            anchors.top: true
            margins.top: 36
            implicitWidth: medida.implicitWidth + 40
            implicitHeight: medida.implicitHeight + 40

            Loader {
                id: cargador

                anchors.fill: parent
                active: ventana.visible

                sourceComponent: Item {
                    Panel {
                        anchors.centerIn: parent
                    }
                }
            }

            // Tamaño fijo (el del panel), aunque el Loader aún no haya cargado
            Item {
                id: medida

                visible: false
                implicitWidth: 920
                implicitHeight: 600
            }
        }
    }
}
