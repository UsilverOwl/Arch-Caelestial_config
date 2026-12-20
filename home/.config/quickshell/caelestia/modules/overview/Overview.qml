pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Caelestia.Config
import qs.components
import qs.components.containers
import qs.components.effects
import qs.services

// Vista general: miniaturas en vivo de todas las ventanas, de todos los escritorios.
// Se controla con `caelestia shell overview toggle|open|close|next|prev|commit`.
// next/prev/commit dan el comportamiento de Alt+Tab de Windows: mantener la tecla, pulsar Tab
// para recorrer las ventanas y soltar para saltar a la elegida.
Scope {
    id: root

    property bool shown
    property int selected

    readonly property var windows: Hypr.toplevels.values.filter(t => t.lastIpcObject?.mapped !== false && t.lastIpcObject?.class).sort((a, b) => (a.lastIpcObject.focusHistoryID ?? 999) - (b.lastIpcObject.focusHistoryID ?? 999))

    // La ventana 0 es la actual: al abrir se preselecciona la anterior (como Alt+Tab).
    function openAt(dir: int): void {
        const n = windows.length;
        selected = n > 1 ? (dir > 0 ? 1 : n - 1) : 0;
        shown = true;
    }

    function step(dir: int): void {
        if (!shown)
            return openAt(dir);
        const n = windows.length;
        if (n > 0)
            selected = (selected + dir + n) % n;
    }

    function commit(): void {
        if (!shown)
            return;
        const w = windows[selected];
        shown = false;
        if (w) {
            Hypr.dispatch(`hl.dsp.focus({ window = "address:${w.lastIpcObject.address}" })`);
            Hypr.dispatch("hl.dsp.window.bring_to_top()");
        }
    }

    IpcHandler {
        function toggle(): void {
            if (root.shown)
                root.shown = false;
            else
                root.openAt(1);
        }

        function open(): void {
            root.openAt(1);
        }

        function close(): void {
            root.shown = false;
        }

        function next(): void {
            root.step(1);
        }

        function prev(): void {
            root.step(-1);
        }

        function commit(): void {
            root.commit();
        }

        target: "overview"
    }

    Variants {
        model: Screens.screens

        StyledWindow {
            id: win

            required property ShellScreen modelData

            screen: modelData
            name: "overview"
            visible: root.shown && Hypr.monitorFor(modelData) === Hypr.focusedMonitor

            WlrLayershell.exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: win.visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            anchors.top: true
            anchors.bottom: true
            anchors.left: true
            anchors.right: true

            color: "transparent"

            Loader {
                anchors.fill: parent
                active: win.visible

                sourceComponent: FocusScope {
                    id: scope

                    readonly property int cardWidth: 380
                    readonly property int previewHeight: 214
                    readonly property int gap: Tokens.spacing.large
                    readonly property int columns: Math.max(1, Math.min(cards.count, Math.floor((width - 120 + gap) / (cardWidth + gap))))

                    focus: true
                    Keys.onEscapePressed: root.shown = false
                    // Soltar SUPER confirma la ventana elegida. Hyprland cancela su propio atajo "al soltar"
                    // cuando se pulsó otra tecla (Tab) mientras SUPER estaba presionado, por eso se detecta aquí.
                    onActiveFocusChanged: console.log("OVDBG activeFocus =", activeFocus)
                    Keys.onReleased: event => {
                        console.log("OVDBG release key=0x" + event.key.toString(16), "text=[" + event.text + "]");
                        if (event.key === Qt.Key_Super_L || event.key === Qt.Key_Super_R || event.key === Qt.Key_Meta) {
                            root.commit();
                            event.accepted = true;
                        }
                    }
                    Keys.onPressed: event => {
                        const k = event.key;
                        console.log("OVDBG press key=0x" + k.toString(16));
                        if (k === Qt.Key_Return || k === Qt.Key_Enter || k === Qt.Key_Space)
                            root.commit();
                        else if (k === Qt.Key_Right || (k === Qt.Key_Tab))
                            root.step(1);
                        else if (k === Qt.Key_Left || k === Qt.Key_Backtab)
                            root.step(-1);
                        else if (k === Qt.Key_Down)
                            root.selected = Math.min(root.windows.length - 1, root.selected + columns);
                        else if (k === Qt.Key_Up)
                            root.selected = Math.max(0, root.selected - columns);
                        else
                            return;
                        event.accepted = true;
                    }

                    Rectangle {
                        anchors.fill: parent
                        // Casi transparente: el desenfoque lo pone Hyprland (regla de capa "caelestia-overview-glass")
                        color: Qt.alpha(Colours.palette.m3surface, 0.1)

                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.shown = false
                        }
                    }

                    StyledText {
                        anchors.top: parent.top
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.topMargin: Tokens.padding.large * 2
                        visible: cards.count === 0
                        text: "No hay ventanas abiertas"
                        color: Colours.palette.m3outline
                        font: Tokens.font.body.large
                    }

                    Flickable {
                        anchors.fill: parent
                        anchors.margins: 60
                        contentHeight: Math.max(height, flow.height)
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        MouseArea {
                            width: parent.width
                            height: parent.contentHeight
                            onClicked: root.shown = false
                        }

                        Flow {
                            id: flow

                            width: scope.columns * (scope.cardWidth + scope.gap) - scope.gap
                            x: Math.round((parent.width - width) / 2)
                            y: Math.max(0, Math.round((parent.height - height) / 2))
                            spacing: scope.gap

                            Repeater {
                                id: cards

                                model: ScriptModel {
                                    values: root.windows
                                }

                                StyledRect {
                                    id: card

                                    required property HyprlandToplevel modelData
                                    required property int index
                                    readonly property var info: modelData.lastIpcObject
                                    readonly property bool isSelected: root.selected === index

                                    width: scope.cardWidth
                                    implicitHeight: scope.previewHeight + header.implicitHeight + Tokens.padding.medium * 3
                                    radius: Tokens.rounding.large
                                    color: Qt.alpha(Colours.palette.m3surface, isSelected ? 0.42 : 0.2)
                                    border.width: isSelected ? 2 : 1
                                    border.color: isSelected ? Colours.palette.m3primary : Qt.alpha("white", 0.6)

                                    // Brillo de cristal: más claro arriba, se desvanece hacia abajo
                                    Rectangle {
                                        anchors.fill: parent
                                        radius: card.radius
                                        gradient: Gradient {
                                            GradientStop {
                                                position: 0
                                                color: Qt.alpha("white", 0.3)
                                            }
                                            GradientStop {
                                                position: 0.45
                                                color: Qt.alpha("white", 0.07)
                                            }
                                            GradientStop {
                                                position: 1
                                                color: Qt.alpha("white", 0)
                                            }
                                        }
                                    }

                                    StateLayer {
                                        color: Colours.palette.m3onSurface
                                        onClicked: {
                                            root.selected = card.index;
                                            root.commit();
                                        }
                                    }

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: Tokens.padding.medium
                                        spacing: Tokens.spacing.medium

                                        RowLayout {
                                            id: header

                                            Layout.fillWidth: true
                                            spacing: Tokens.spacing.medium

                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                spacing: 0

                                                StyledText {
                                                    Layout.fillWidth: true
                                                    text: card.info.title || card.info.class
                                                    color: Colours.palette.m3onSurface
                                                    font: Tokens.font.body.medium
                                                    elide: Text.ElideRight
                                                }

                                                StyledText {
                                                    Layout.fillWidth: true
                                                    text: card.info.class
                                                    color: Colours.palette.m3onSurface
                                                    opacity: 0.75
                                                    font: Tokens.font.body.small
                                                    elide: Text.ElideRight
                                                }
                                            }

                                            StyledRect {
                                                implicitWidth: wsLabel.implicitWidth + Tokens.padding.large
                                                implicitHeight: wsLabel.implicitHeight + Tokens.padding.extraSmall
                                                radius: Tokens.rounding.full
                                                color: Colours.palette.m3secondaryContainer

                                                StyledText {
                                                    id: wsLabel

                                                    anchors.centerIn: parent
                                                    text: card.info.workspace.name.replace("special:", "★ ")
                                                    color: Colours.palette.m3onSecondaryContainer
                                                    font: Tokens.font.body.small
                                                }
                                            }
                                        }

                                        StyledClippingRect {
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: scope.previewHeight
                                            radius: Tokens.rounding.medium
                                            color: Qt.alpha(Colours.palette.m3surface, 0.2)

                                            ScreencopyView {
                                                anchors.centerIn: parent
                                                captureSource: card.modelData.wayland ?? null // qmllint disable unresolved-type
                                                live: true
                                                constraintSize.width: parent.width
                                                constraintSize.height: parent.height
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
