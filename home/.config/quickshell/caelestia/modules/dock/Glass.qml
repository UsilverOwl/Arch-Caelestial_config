import QtQuick

// Superficie de "cristal líquido" (owl-nest).
// El desenfoque NO se dibuja aquí: lo pone Hyprland detrás de la capa
// "caelestia-dock" (ver Dock.qml, applyHyprRules). Aquí solo van las capas
// que imitan cómo el cristal tiñe y refleja la luz:
//   1. el tinte (casi transparente),
//   2. un brillo especular arriba que se desvanece hacia abajo,
//   3. un resplandor suave en el borde de abajo (la luz que "atraviesa"),
//   4. un canto fino y brillante, más intenso arriba que abajo, y un segundo
//      canto interior muy tenue que da grosor.
Item {
    id: root

    property real radius
    property color tint: Qt.alpha("white", 0.12)
    // Multiplicadores para que cada tono ajuste brillo y canto sin tocar el dibujo.
    property real highlight: 1
    property real rim: 1

    // 1. tinte
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.tint
    }

    // 2. brillo especular
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Qt.alpha("white", Math.min(1, 0.26 * root.highlight))
            }
            GradientStop {
                position: 0.42
                color: Qt.alpha("white", Math.min(1, 0.05 * root.highlight))
            }
            GradientStop {
                position: 1
                color: Qt.alpha("white", 0)
            }
        }
    }

    // 3. resplandor inferior
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        gradient: Gradient {
            GradientStop {
                position: 0.62
                color: Qt.alpha("white", 0)
            }
            GradientStop {
                position: 1
                color: Qt.alpha("white", Math.min(1, 0.09 * root.highlight))
            }
        }
    }

    // 4a. canto completo, tenue
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: "transparent"
        border.width: 1
        border.color: Qt.alpha("white", Math.min(1, 0.22 * root.rim))
    }

    // 4b. la mitad de arriba del canto, más brillante (la luz viene de arriba)
    Item {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: parent.height * 0.5
        clip: true

        Rectangle {
            width: root.width
            height: root.height
            radius: root.radius
            color: "transparent"
            border.width: 1
            border.color: Qt.alpha("white", Math.min(1, 0.38 * root.rim))
        }
    }

    // 4c. canto interior: da sensación de grosor
    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: Math.max(0, root.radius - 1)
        color: "transparent"
        border.width: 1
        border.color: Qt.alpha("white", Math.min(1, 0.08 * root.rim))
    }
}
