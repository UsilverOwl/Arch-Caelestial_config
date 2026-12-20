pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import Caelestia.Config
import qs.components
import qs.services

// Selector de apps del dock (owl-nest): todas las apps instaladas, con buscador.
// Un clic ancla o quita; las ancladas salen arriba, en el orden del dock.
// Se abre con clic derecho en el botón de cuadrícula, desde el menú de
// cualquier icono («Elegir apps del dock…») o con `caelestia shell dock elegir`.
Item {
    id: root

    required property var dock

    property string query

    readonly property var results: {
        void DesktopEntries.applications.values.length;
        // Buscar sin importar tildes ni mayúsculas: "musica" encuentra "Música".
        const norm = s => (s ?? "").normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
        const q = norm(query.trim());
        const pinned = dock.cfg.pinned;
        const all = DesktopEntries.applications.values.filter(e => !q || norm(e.name).includes(q) || norm(e.genericName).includes(q) || norm(e.id).includes(q));
        const fijas = all.filter(e => pinned.includes(e.id)).sort((a, b) => pinned.indexOf(a.id) - pinned.indexOf(b.id));
        const resto = all.filter(e => !pinned.includes(e.id)).sort((a, b) => a.name.localeCompare(b.name));
        return [...fijas, ...resto];
    }

    function toggle(entry: DesktopEntry): void {
        if (dock.isPinned(entry.id))
            dock.unpin(entry.id);
        else
            dock.pin(entry.id);
    }

    width: 380
    height: 470

    Glass {
        anchors.fill: parent
        radius: Tokens.rounding.large
        tint: Qt.alpha(Colours.palette.m3surface, Math.max(0.62, root.dock.tono.tint.a))
        highlight: root.dock.tono.highlight
        rim: root.dock.tono.rim
    }

    Column {
        id: header

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.small

        StyledText {
            text: "Apps del dock"
            color: Colours.palette.m3onSurface
            font: Tokens.font.title.medium
        }

        StyledText {
            width: parent.width
            text: `Clic para anclar o quitar · ${root.dock.cfg.pinned.length} ancladas`
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.body.small
            elide: Text.ElideRight
        }

        // Buscador
        Item {
            width: parent.width
            height: 40

            Glass {
                anchors.fill: parent
                radius: Tokens.rounding.full
                tint: Qt.alpha(Colours.palette.m3onSurface, 0.06)
                highlight: 0.6
                rim: 0.9
            }

            MaterialIcon {
                id: searchIcon

                anchors.left: parent.left
                anchors.leftMargin: Tokens.padding.large
                anchors.verticalCenter: parent.verticalCenter
                text: "search"
                color: Colours.palette.m3onSurfaceVariant
            }

            TextInput {
                id: input

                anchors.left: searchIcon.right
                anchors.right: parent.right
                anchors.leftMargin: Tokens.spacing.medium
                anchors.rightMargin: Tokens.padding.large
                anchors.verticalCenter: parent.verticalCenter
                focus: true
                clip: true
                selectByMouse: true
                color: Colours.palette.m3onSurface
                selectionColor: Colours.palette.m3primary
                font: Tokens.font.body.medium
                onTextChanged: root.query = text
                Keys.onEscapePressed: root.dock.picking = false
                Keys.onReturnPressed: {
                    if (root.results.length > 0)
                        root.toggle(root.results[0]);
                }
                Component.onCompleted: forceActiveFocus()

                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !input.text
                    text: "Buscar app…"
                    color: Colours.palette.m3outline
                    font: Tokens.font.body.medium
                }
            }
        }
    }

    ListView {
        id: list

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: header.bottom
        anchors.bottom: footer.top
        anchors.margins: Tokens.padding.medium
        clip: true
        spacing: 2
        boundsBehavior: Flickable.StopAtBounds

        model: ScriptModel {
            values: root.results
        }

        delegate: Item {
            id: row

            required property DesktopEntry modelData
            readonly property bool pinned: root.dock.isPinned(modelData.id)

            width: list.width
            height: 44

            StateLayer {
                radius: Tokens.rounding.medium
                onClicked: root.toggle(row.modelData)
            }

            IconImage {
                id: rowIcon

                anchors.left: parent.left
                anchors.leftMargin: Tokens.padding.medium
                anchors.verticalCenter: parent.verticalCenter
                implicitSize: 30
                asynchronous: true
                source: Quickshell.iconPath(row.modelData.icon, "application-x-executable")
            }

            StyledText {
                anchors.left: rowIcon.right
                anchors.right: check.left
                anchors.leftMargin: Tokens.spacing.medium
                anchors.rightMargin: Tokens.spacing.medium
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.name
                color: Colours.palette.m3onSurface
                font: Tokens.font.body.medium
                elide: Text.ElideRight
            }

            MaterialIcon {
                id: check

                anchors.right: parent.right
                anchors.rightMargin: Tokens.padding.medium
                anchors.verticalCenter: parent.verticalCenter
                text: row.pinned ? "check_circle" : "add_circle"
                fill: row.pinned ? 1 : 0
                color: row.pinned ? Colours.palette.m3primary : Colours.palette.m3outline
            }
        }
    }

    // Tamaño de los iconos, a la izquierda del botón "Listo"
    Row {
        anchors.left: parent.left
        anchors.leftMargin: Tokens.padding.large
        anchors.verticalCenter: footer.verticalCenter
        spacing: Tokens.spacing.medium

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: "Tamaño"
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.body.medium
        }

        SizeControl {
            anchors.verticalCenter: parent.verticalCenter
            dock: root.dock
        }
    }

    // Botón "Listo"
    Item {
        id: footer

        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Tokens.padding.medium
        width: doneText.implicitWidth + Tokens.padding.large * 2
        height: doneText.implicitHeight + Tokens.padding.medium * 2

        StyledRect {
            anchors.fill: parent
            radius: Tokens.rounding.full
            color: Colours.palette.m3primary

            StateLayer {
                color: Colours.palette.m3onPrimary
                onClicked: root.dock.picking = false
            }
        }

        StyledText {
            id: doneText

            anchors.centerIn: parent
            text: "Listo"
            color: Colours.palette.m3onPrimary
            font: Tokens.font.label.medium
        }
    }
}
