pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import qs.components
import qs.services

// Control "−  40  +" para el tamaño de los iconos del dock (owl-nest).
// Se usa en el menú del clic derecho y en el panel "Apps del dock".
Row {
    id: root

    required property var dock

    spacing: Tokens.spacing.small

    component Boton: Item {
        id: boton

        required property string icono
        required property bool activo
        property int paso

        implicitWidth: 28
        implicitHeight: 28
        opacity: activo ? 1 : 0.35

        StyledRect {
            anchors.fill: parent
            radius: Tokens.rounding.full
            color: Qt.alpha(Colours.palette.m3onSurface, 0.1)

            StateLayer {
                radius: Tokens.rounding.full
                disabled: !boton.activo
                onClicked: root.dock.cambiarTamano(boton.paso)
            }
        }

        MaterialIcon {
            anchors.centerIn: parent
            text: boton.icono
            color: Colours.palette.m3onSurface
        }
    }

    Boton {
        anchors.verticalCenter: parent.verticalCenter
        icono: "remove"
        activo: root.dock.cfg.tamanoIcono > root.dock.tamanoMin
        paso: -root.dock.tamanoPaso
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        width: 26
        horizontalAlignment: Text.AlignHCenter
        text: root.dock.cfg.tamanoIcono
        color: Colours.palette.m3onSurface
        font: Tokens.font.label.medium
    }

    Boton {
        anchors.verticalCenter: parent.verticalCenter
        icono: "add"
        activo: root.dock.cfg.tamanoIcono < root.dock.tamanoMax
        paso: root.dock.tamanoPaso
    }
}
