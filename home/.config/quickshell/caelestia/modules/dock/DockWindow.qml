pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Caelestia.Config
import qs.components
import qs.components.containers
import qs.services

// La ventana del dock en una pantalla (owl-nest). Ocupa una franja ancha y
// transparente abajo, pero solo recibe clics en el propio dock y en su menú
// (ver `mask`), así que no estorba al resto.
StyledWindow {
    id: win

    required property var dock

    readonly property ScreenState screenState: ShellState.forScreen(screen)
    readonly property HyprlandMonitor monitor: Hypr.monitorFor(screen)
    readonly property bool isFocusedMonitor: Hypr.focusedMonitor === monitor

    readonly property int iconSize: dock.cfg.tamanoIcono
    readonly property int pad: 8 // margen a los lados
    readonly property int vpad: 6 // margen arriba + abajo
    readonly property int bottomGap: contentItem.Config.border.thickness + 6
    readonly property int bodyHeight: iconSize + 12 + vpad

    // --- ¿Qué ventanas se ven ahora en esta pantalla? ---
    readonly property string specialName: monitor?.lastIpcObject?.specialWorkspace?.name ?? ""
    readonly property var visibleWindows: {
        const wsId = monitor?.activeWorkspace?.id;
        return Hypr.toplevels.values.filter(t => {
            const o = t.lastIpcObject;
            if (!o?.mapped || o.hidden)
                return false;
            if (o.workspace?.id === wsId)
                return true;
            return specialName !== "" && o.workspace?.name === specialName;
        });
    }
    readonly property bool hasFullscreen: visibleWindows.some(t => t.lastIpcObject.fullscreen > 1)

    // Rectángulo que ocupa el dock en reposo, en coordenadas de la pantalla
    readonly property rect restRect: Qt.rect(body.x, screen.height - bottomGap - bodyHeight, body.width, bodyHeight)
    readonly property bool overlapped: {
        const mon = monitor;
        if (!mon)
            return false;
        const r = restRect;
        const m = 4; // margen: una ventana a 4 px ya cuenta como "tocar"
        return visibleWindows.some(t => {
            const o = t.lastIpcObject;
            const x = o.at[0] - mon.x;
            const y = o.at[1] - mon.y;
            return x < r.x + r.width + m && x + o.size[0] > r.x - m && y < r.y + r.height + m && y + o.size[1] > r.y - m;
        });
    }

    // Abierto encima, para no chocar con el lanzador de Caelestia (que también sale de abajo)
    readonly property bool blocked: !dock.cfg.activado || hasFullscreen || screenState.launcher || screenState.session
    readonly property bool picking: dock.picking && isFocusedMonitor
    readonly property bool shown: !blocked && (!overlapped || (dock.summoned && isFocusedMonitor) || bodyHover.hovered || menuFor !== null || picking)

    // Menú del clic derecho
    property var menuFor: null
    property Item menuAnchor: null

    function openMenu(data: var, anchorItem: Item): void {
        menuFor = data;
        menuAnchor = anchorItem;
    }

    onShownChanged: {
        if (!shown) {
            menuFor = null;
            if (isFocusedMonitor)
                dock.picking = false;
        }
    }

    onPickingChanged: {
        if (picking)
            menuFor = null;
    }

    name: "dock"
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: picking ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    anchors.bottom: true
    anchors.left: true
    anchors.right: true
    implicitHeight: bodyHeight + bottomGap + 500

    mask: !shown ? emptyRegion : (pickerLoader.item ? pickerRegion : (menuLoader.item ? menuRegion : bodyRegion))

    Region {
        id: emptyRegion
    }

    Region {
        id: bodyRegion

        item: body
    }

    Region {
        id: menuRegion

        item: body

        Region {
            item: menuLoader.item
        }
    }

    Region {
        id: pickerRegion

        item: body

        Region {
            item: pickerLoader.item
        }
    }

    HyprlandFocusGrab {
        active: win.menuFor !== null || win.picking
        windows: [win]
        onCleared: {
            win.menuFor = null;
            win.dock.picking = false;
        }
    }

    // Con ventanas flotantes, Hyprland no avisa cuando se arrastran: se pregunta cada segundo.
    Timer {
        interval: 1000
        repeat: true
        running: !win.blocked && win.visibleWindows.some(t => t.lastIpcObject.floating)
        onTriggered: Hyprland.refreshToplevels()
    }

    Binding {
        when: win.isFocusedMonitor
        target: win.dock
        property: "hovering"
        value: bodyHover.hovered
    }

    Item {
        id: body

        readonly property real restY: win.height - win.bottomGap - win.bodyHeight

        anchors.horizontalCenter: parent.horizontalCenter
        y: restY + (win.shown ? 0 : win.bodyHeight + win.bottomGap + 12)
        width: row.implicitWidth + win.pad * 2
        height: win.bodyHeight
        opacity: win.shown ? 1 : 0

        Behavior on y {
            Anim {
                type: Anim.DefaultSpatial
            }
        }
        Behavior on opacity {
            Anim {
                type: Anim.DefaultEffects
            }
        }
        Behavior on width {
            Anim {
                type: Anim.DefaultSpatial
            }
        }

        HoverHandler {
            id: bodyHover
        }

        Glass {
            anchors.fill: parent
            radius: Tokens.rounding.extraLarge
            tint: win.dock.tono.tint
            highlight: win.dock.tono.highlight
            rim: win.dock.tono.rim
        }

        Row {
            id: row

            anchors.centerIn: parent
            spacing: 2

            Repeater {
                model: ScriptModel {
                    values: win.dock.items
                    objectProp: "key"
                }

                DockItem {
                    dock: win.dock
                    win: win
                    iconSize: win.iconSize
                }
            }

            // Botón "todas las apps": abre el lanzador de Caelestia
            Item {
                implicitWidth: win.iconSize + 14
                implicitHeight: win.iconSize + 12

                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: win.iconSize * 0.7
                    color: Qt.alpha(Colours.palette.m3onSurface, 0.25)
                }

                Glass {
                    id: appsButton

                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: -2
                    width: win.iconSize - 4
                    height: win.iconSize - 4
                    radius: Tokens.rounding.full
                    tint: appsMouse.containsMouse ? Qt.alpha("white", 0.18) : Qt.alpha("white", 0.07)
                    highlight: win.dock.tono.highlight
                    rim: win.dock.tono.rim
                    scale: appsMouse.containsMouse ? 1.1 : 1

                    Behavior on scale {
                        Anim {
                            type: Anim.FastSpatial
                        }
                    }

                    MaterialIcon {
                        anchors.centerIn: parent
                        text: "apps"
                        color: Colours.palette.m3onSurface
                        fontStyle: Tokens.font.icon.medium
                    }

                    MouseArea {
                        id: appsMouse

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        // Izquierdo: lanzador de Caelestia. Derecho: elegir las apps del dock.
                        onClicked: e => {
                            win.menuFor = null;
                            if (e.button === Qt.RightButton) {
                                win.dock.picking = !win.dock.picking;
                                return;
                            }
                            win.dock.summoned = false;
                            win.dock.picking = false;
                            win.screenState.launcher = true;
                        }
                    }
                }
            }
        }
    }

    // --- Selector de apps ---
    Loader {
        id: pickerLoader

        active: win.picking
        x: Math.round((win.width - (item?.width ?? 0)) / 2)
        y: body.restY - (item?.height ?? 0) - 12

        sourceComponent: DockPicker {
            dock: win.dock
        }
    }

    // --- Menú de cristal del clic derecho ---
    Loader {
        id: menuLoader

        active: win.menuFor !== null && win.menuAnchor !== null

        sourceComponent: Item {
            id: menu

            readonly property var info: win.menuFor
            readonly property bool pinnable: info.entry !== null && !String(info.key).startsWith("class:")
            readonly property var entries: {
                const d = info;
                const out = [];
                if (d.entry)
                    out.push({
                        icon: "open_in_new",
                        text: "Abrir nueva ventana",
                        run: () => win.dock.launch(d.entry)
                    });
                if (pinnable)
                    out.push(d.pinned ? {
                        icon: "keep_off",
                        text: "Quitar del dock",
                        run: () => win.dock.unpin(d.key)
                    } : {
                        icon: "keep",
                        text: "Anclar al dock",
                        run: () => win.dock.pin(d.key)
                    });
                if (d.pinned) {
                    out.push({
                        icon: "chevron_left",
                        text: "Mover a la izquierda",
                        run: () => win.dock.movePinned(d.key, -1),
                        keep: true
                    });
                    out.push({
                        icon: "chevron_right",
                        text: "Mover a la derecha",
                        run: () => win.dock.movePinned(d.key, 1),
                        keep: true
                    });
                }
                if (d.windows.length > 0)
                    out.push({
                        icon: "close",
                        text: d.windows.length > 1 ? `Cerrar ${d.windows.length} ventanas` : "Cerrar ventana",
                        run: () => win.dock.closeAll(d)
                    });
                out.push({
                    icon: "edit",
                    text: "Elegir apps del dock…",
                    run: () => win.dock.picking = true
                });
                out.push({
                    icon: "contrast",
                    text: `Tono del cristal: ${win.dock.cfg.tono}`,
                    run: () => win.dock.siguienteTono(),
                    keep: true
                });
                return out;
            }

            readonly property point anchorPos: win.menuAnchor.mapToItem(win.contentItem, win.menuAnchor.width / 2, 0)

            width: 250
            height: column.implicitHeight + Tokens.padding.medium * 2
            x: Math.max(8, Math.min(win.width - width - 8, anchorPos.x - width / 2))
            y: body.restY - height - 10

            Glass {
                anchors.fill: parent
                radius: Tokens.rounding.large
                tint: Qt.alpha(Colours.palette.m3surface, Math.max(0.55, win.dock.tono.tint.a))
                highlight: win.dock.tono.highlight
                rim: win.dock.tono.rim
            }

            Column {
                id: column

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Tokens.padding.medium
                spacing: 2

                StyledText {
                    width: parent.width
                    leftPadding: Tokens.padding.medium
                    bottomPadding: Tokens.padding.small
                    text: menu.info.entry?.name ?? menu.info.cls
                    color: Colours.palette.m3onSurface
                    font: Tokens.font.title.small
                    elide: Text.ElideRight
                }

                Repeater {
                    model: menu.entries

                    Item {
                        id: entryItem

                        required property var modelData

                        width: column.width
                        height: entryText.implicitHeight + Tokens.padding.medium * 1.5

                        StateLayer {
                            radius: Tokens.rounding.medium
                            onClicked: {
                                entryItem.modelData.run();
                                if (!entryItem.modelData.keep)
                                    win.menuFor = null;
                            }
                        }

                        MaterialIcon {
                            id: entryIcon

                            anchors.left: parent.left
                            anchors.leftMargin: Tokens.padding.medium
                            anchors.verticalCenter: parent.verticalCenter
                            text: entryItem.modelData.icon
                            color: Colours.palette.m3onSurface
                        }

                        StyledText {
                            id: entryText

                            anchors.left: entryIcon.right
                            anchors.leftMargin: Tokens.spacing.medium
                            anchors.verticalCenter: parent.verticalCenter
                            text: entryItem.modelData.text
                            color: Colours.palette.m3onSurface
                            font: Tokens.font.body.medium
                        }
                    }
                }

                // Tamaño de los iconos: − / +, sin cerrar el menú
                Item {
                    width: column.width
                    height: sizeControl.implicitHeight + Tokens.padding.small * 2

                    MaterialIcon {
                        id: sizeIcon

                        anchors.left: parent.left
                        anchors.leftMargin: Tokens.padding.medium
                        anchors.verticalCenter: parent.verticalCenter
                        text: "photo_size_select_large"
                        color: Colours.palette.m3onSurface
                    }

                    StyledText {
                        anchors.left: sizeIcon.right
                        anchors.leftMargin: Tokens.spacing.medium
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Tamaño"
                        color: Colours.palette.m3onSurface
                        font: Tokens.font.body.medium
                    }

                    SizeControl {
                        id: sizeControl

                        anchors.right: parent.right
                        anchors.rightMargin: Tokens.padding.small
                        anchors.verticalCenter: parent.verticalCenter
                        dock: win.dock
                    }
                }
            }
        }
    }
}
