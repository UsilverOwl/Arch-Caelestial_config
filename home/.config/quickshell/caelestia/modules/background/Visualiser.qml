pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Caelestia.Components
import Caelestia.Config
import Caelestia.Services
import qs.components
import qs.services

Item {
    id: root

    required property ShellScreen screen
    required property Item wallpaper

    // owl-nest (2026-12-20): los ajustes salen de la app «Espectro» (services/Espectro.qml →
    // ~/.config/caelestia/espectro.json), no de background.visualiser de shell.json.
    readonly property bool shouldBeActive: Espectro.cfg.activado && (!Espectro.cfg.soloEscritorioVacio || (Hypr.monitorFor(screen)?.activeWorkspace?.toplevels?.values.every(t => t.lastIpcObject?.floating) ?? true))
    property real offset: shouldBeActive ? 0 : screen.height * 0.2

    opacity: shouldBeActive ? 1 : 0

    Loader {
        asynchronous: true
        anchors.fill: parent
        active: root.opacity > 0 && Espectro.cfg.cristal // owl-nest

        sourceComponent: MultiEffect {
            source: root.wallpaper
            maskSource: wrapper
            maskEnabled: true
            blurEnabled: true
            blur: 1
            blurMax: 32
            autoPaddingEnabled: false
        }
    }

    // owl-nest: halo del espectro, fuera de la máscara del cristal (ver EspectroResplandor.qml)
    EspectroResplandor {
        anchors.fill: wrapper
        source: wrapper
    }

    Item {
        id: wrapper

        anchors.fill: parent
        layer.enabled: true

        Loader {
            asynchronous: true
            anchors.fill: parent
            anchors.topMargin: root.offset
            anchors.bottomMargin: -root.offset

            active: root.opacity > 0

            sourceComponent: Item {
                ServiceRef {
                    service: Audio.cava
                }

                // owl-nest: el mismo dibujo que la vista previa de la app «Espectro» (anima él solo)
                EspectroDibujo {
                    anchors.fill: parent
                    anchors.margins: Config.border.thickness
                    anchors.leftMargin: (ShellState.componentsFor(root.screen)?.bar?.exclusiveZone ?? 0) + Tokens.spacing.small

                    valores: Audio.cava.values
                    activo: root.opacity > 0

                    Behavior on anchors.leftMargin {
                        Anim {}
                    }
                }
            }
        }
    }

    Behavior on offset {
        Anim {}
    }

    Behavior on opacity {
        Anim {
            type: Anim.DefaultEffects
        }
    }
}
