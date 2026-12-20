pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import Caelestia.Config
import qs.components
import qs.services
import qs.utils

// Un icono del dock (owl-nest): clic izquierdo abre o enfoca, clic central abre
// otra ventana, clic derecho saca el menú.
Item {
    id: root

    required property var modelData
    required property var dock
    required property var win
    required property int iconSize

    readonly property var entry: modelData.entry
    readonly property int windowCount: modelData.windows.length
    readonly property bool isActive: modelData.windows.some(t => t.lastIpcObject?.focusHistoryID === 0 && t.lastIpcObject?.workspace?.id === Hypr.activeWsId)
    readonly property bool hovered: mouse.containsMouse
    readonly property string label: entry?.name ?? modelData.cls
    readonly property int sepWidth: modelData.firstUnpinned ? 14 : 0
    property real bounceOffset

    implicitWidth: sepWidth + iconSize + 8
    implicitHeight: iconSize + 12

    // Separador entre ancladas y abiertas sin anclar
    Rectangle {
        visible: root.modelData.firstUnpinned
        x: Math.round(root.sepWidth / 2) - 1
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: root.iconSize * 0.7
        color: Qt.alpha(Colours.palette.m3onSurface, 0.25)
    }

    Item {
        id: cell

        x: root.sepWidth
        width: root.iconSize + 8
        height: parent.height

        // Burbuja de cristal al pasar el ratón
        Glass {
            anchors.centerIn: icon
            width: root.iconSize + 10
            height: root.iconSize + 10
            radius: Tokens.rounding.large
            tint: Qt.alpha("white", 0.1)
            highlight: root.dock.tono.highlight
            rim: root.dock.tono.rim
            opacity: root.hovered || root.win.menuFor === root.modelData ? 1 : 0
            scale: icon.scale

            Behavior on opacity {
                Anim {
                    type: Anim.FastEffects
                }
            }
        }

        IconImage {
            id: icon

            property real lift: root.hovered ? -5 : 0

            anchors.horizontalCenter: parent.horizontalCenter
            y: 3 + lift + root.bounceOffset
            implicitSize: root.iconSize
            asynchronous: true
            source: root.entry ? Quickshell.iconPath(root.entry.icon, "application-x-executable") : Icons.getAppIcon(root.modelData.cls, "application-x-executable")
            scale: root.hovered ? 1.14 : 1
            transformOrigin: Item.Bottom

            Behavior on scale {
                Anim {
                    type: Anim.FastSpatial
                }
            }
            Behavior on lift {
                Anim {
                    type: Anim.FastSpatial
                }
            }
        }

        // Puntos: uno por ventana (hasta 3); la app de delante lleva una píldora del color de acento
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 2
            spacing: 3

            Repeater {
                model: Math.min(3, root.windowCount)

                Rectangle {
                    required property int index

                    width: root.isActive && index === 0 ? 10 : 4
                    height: 4
                    radius: 2
                    color: root.isActive ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3onSurface, 0.7)

                    Behavior on width {
                        Anim {
                            type: Anim.FastSpatial
                        }
                    }
                }
            }
        }

        MouseArea {
            id: mouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton

            onClicked: e => {
                if (e.button === Qt.RightButton) {
                    root.win.openMenu(root.modelData, root);
                    return;
                }
                root.win.menuFor = null;
                if (e.button === Qt.MiddleButton) {
                    if (root.entry) {
                        bounce.restart();
                        root.dock.launch(root.entry);
                    }
                    return;
                }
                if (root.windowCount === 0)
                    bounce.restart();
                root.dock.activate(root.modelData);
            }
        }
    }

    // Etiqueta de cristal con el nombre, encima del icono
    Item {
        id: tooltip

        anchors.horizontalCenter: cell.horizontalCenter
        anchors.bottom: parent.top
        anchors.bottomMargin: 14
        width: tipText.implicitWidth + Tokens.padding.large * 2
        height: tipText.implicitHeight + Tokens.padding.small * 2
        opacity: root.hovered && root.win.menuFor === null ? 1 : 0
        visible: opacity > 0

        Behavior on opacity {
            Anim {
                type: Anim.FastEffects
            }
        }

        Glass {
            anchors.fill: parent
            radius: Tokens.rounding.full
            tint: root.dock.tono.tint
            highlight: root.dock.tono.highlight
            rim: root.dock.tono.rim
        }

        StyledText {
            id: tipText

            anchors.centerIn: parent
            text: root.label
            color: Colours.palette.m3onSurface
            font: Tokens.font.body.medium
        }
    }

    // Saltito al abrir una app, como en macOS
    SequentialAnimation {
        id: bounce

        loops: 2
        alwaysRunToEnd: true

        NumberAnimation {
            target: root
            property: "bounceOffset"
            to: -12
            duration: 180
            easing.type: Easing.OutQuad
        }
        NumberAnimation {
            target: root
            property: "bounceOffset"
            to: 0
            duration: 220
            easing.type: Easing.OutBounce
        }
    }
}
