pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.Services
import qs.components
import qs.components.controls
import qs.components.effects
import qs.services

// App «Espectro» (owl-nest, 2026-12-20): ajustes del espectro de sonido del escritorio con vista
// previa EN VIVO. Cada control escribe en Espectro.cfg (→ ~/.config/caelestia/espectro.json), y
// tanto la vista previa como el escritorio dibujan con el mismo componente (EspectroDibujo.qml).
// Si no suena nada, la vista previa usa niveles de demostración para que se vea la forma.
FocusScope {
    id: root

    readonly property var c: Espectro.cfg
    property bool silencio: true
    readonly property bool usarDemo: forzarDemo.checked || silencio
    readonly property bool esOnda: c.forma === "onda" || c.forma === "ondaRellena"

    implicitWidth: 920
    implicitHeight: 600
    focus: true

    Keys.onEscapePressed: Espectro.abierto = false

    // Sin sonido durante 1,5 s → demostración automática; en cuanto suena algo, lo real
    Connections {
        function onValuesChanged(): void {
            if ((Audio.cava.values ?? []).some(v => v > 0.01)) {
                root.silencio = false;
                calma.restart();
            }
        }

        target: Audio.cava
    }

    Timer {
        id: calma

        interval: 1500
        running: true
        onTriggered: root.silencio = true
    }

    ServiceRef {
        service: Audio.cava
    }

    Elevation {
        anchors.fill: fondoPanel
        radius: fondoPanel.radius
        level: 3
    }

    StyledRect {
        id: fondoPanel

        anchors.fill: parent
        radius: Tokens.rounding.large
        color: Colours.palette.m3surfaceContainer
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.medium

        // --- Encabezado
        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.medium

            MaterialIcon {
                text: "graphic_eq"
                color: Colours.palette.m3primary
                font: Tokens.font.icon.large
            }

            Column {
                Layout.fillWidth: true

                StyledText {
                    text: "Espectro del escritorio"
                    font: Tokens.font.title.medium
                    color: Colours.palette.m3onSurface
                }

                StyledText {
                    text: "Cada cambio se aplica al momento, aquí y en el fondo de pantalla"
                    font: Tokens.font.body.small
                    color: Colours.palette.m3onSurfaceVariant
                }
            }

            Boton {
                icono: "close"
                onPulsado: Espectro.abierto = false
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Tokens.spacing.large

            // --- Izquierda: vista previa + interruptores
            ColumnLayout {
                // Las columnas dentro de una fila se estiran por defecto: ancho fijo a propósito
                Layout.fillWidth: false
                Layout.preferredWidth: 430
                Layout.maximumWidth: 430
                Layout.fillHeight: true
                spacing: Tokens.spacing.medium

                Rectangle {
                    id: vista

                    Layout.preferredWidth: 430
                    Layout.preferredHeight: Math.round(430 * 9 / 16)
                    radius: Tokens.rounding.medium
                    color: "black"
                    clip: true

                    Image {
                        id: imagenFondo

                        anchors.fill: parent
                        source: Wallpapers.current ? `file://${Wallpapers.current}` : ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        sourceSize: Qt.size(860, 484)
                    }

                    // «Cristal»: el fondo desenfocado asoma por las formas, igual que en el escritorio
                    MultiEffect {
                        anchors.fill: parent
                        visible: root.c.cristal
                        source: imagenFondo
                        maskSource: capa
                        maskEnabled: true
                        blurEnabled: true
                        blur: 1
                        blurMax: 32
                        autoPaddingEnabled: false
                    }

                    EspectroResplandor {
                        anchors.fill: capa
                        source: capa
                    }

                    Item {
                        id: capa

                        anchors.fill: parent
                        layer.enabled: true

                        EspectroDibujo {
                            anchors.fill: parent
                            valores: Audio.cava.values
                            demo: root.usarDemo
                            activo: Espectro.abierto
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        visible: !root.c.activado
                        color: Qt.alpha("black", 0.55)

                        StyledText {
                            anchors.centerIn: parent
                            text: "Apagado en el escritorio"
                            color: "white"
                            font: Tokens.font.body.medium
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.small

                    MaterialIcon {
                        text: root.usarDemo ? "auto_awesome" : "music_note"
                        color: Colours.palette.m3onSurfaceVariant
                    }

                    StyledText {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        font: Tokens.font.body.small
                        color: Colours.palette.m3onSurfaceVariant
                        text: {
                            if (forzarDemo.checked)
                                return "Demostración (niveles inventados)";
                            if (root.silencio)
                                return "No suena nada: demostración automática";
                            const apps = Audio.appKeys.map(k => Audio.appName(k));
                            return apps.length ? `Sonando: ${apps.join(", ")}` : "Sonando";
                        }
                    }

                    StyledText {
                        text: "Demo"
                        font: Tokens.font.label.medium
                        color: Colours.palette.m3onSurfaceVariant
                    }

                    StyledSwitch {
                        id: forzarDemo
                    }
                }

                Interruptor {
                    Layout.fillWidth: true
                    titulo: "Mostrar en el escritorio"
                    clave: "activado"
                }

                Interruptor {
                    Layout.fillWidth: true
                    titulo: "Solo con el escritorio vacío"
                    ayuda: "Se esconde cuando una ventana tapa el fondo"
                    clave: "soloEscritorioVacio"
                }

                Interruptor {
                    Layout.fillWidth: true
                    titulo: "Cristal"
                    ayuda: "Las formas dejan ver el fondo desenfocado"
                    clave: "cristal"
                }

                Interruptor {
                    Layout.fillWidth: true
                    titulo: "Resplandor"
                    ayuda: "Halo difuminado alrededor"
                    clave: "resplandor"
                }

                Item {
                    Layout.fillHeight: true
                }
            }

            // --- Derecha: forma, tamaño, movimiento y color
            Flickable {
                id: desplazable

                Layout.fillWidth: true
                Layout.fillHeight: true
                contentHeight: controles.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: controles

                    width: desplazable.width - 8
                    spacing: Tokens.spacing.medium

                    Opciones {
                        titulo: "Forma"
                        clave: "forma"
                        lista: [
                            {
                                v: "barras",
                                t: "Barras",
                                i: "bar_chart"
                            },
                            {
                                v: "espejo",
                                t: "Espejo",
                                i: "align_vertical_center"
                            },
                            {
                                v: "onda",
                                t: "Onda",
                                i: "show_chart"
                            },
                            {
                                v: "ondaRellena",
                                t: "Onda rellena",
                                i: "area_chart"
                            },
                            {
                                v: "puntos",
                                t: "Puntos",
                                i: "more_horiz"
                            }
                        ]
                    }

                    Opciones {
                        titulo: "Posición"
                        clave: "posicion"
                        lista: [
                            {
                                v: "abajo",
                                t: "Abajo",
                                i: "vertical_align_bottom"
                            },
                            {
                                v: "arriba",
                                t: "Arriba",
                                i: "vertical_align_top"
                            },
                            {
                                v: "centro",
                                t: "Centro",
                                i: "vertical_align_center"
                            }
                        ]
                    }

                    Deslizador {
                        titulo: "Altura de la franja"
                        clave: "altura"
                        desde: 0.1
                        hasta: 1
                    }

                    Deslizador {
                        titulo: "Número de barras"
                        clave: "barras"
                        desde: 16
                        hasta: 128
                        escala: 1
                        unidad: ""
                    }

                    Deslizador {
                        visible: !root.esOnda
                        titulo: "Separación entre barras"
                        clave: "separacion"
                        desde: 0
                        hasta: 0.8
                    }

                    Deslizador {
                        visible: !root.esOnda
                        titulo: "Redondeo"
                        clave: "redondeo"
                        desde: 0
                        hasta: 1
                    }

                    Deslizador {
                        visible: root.c.forma === "onda"
                        titulo: "Grosor de la línea"
                        clave: "grosorLinea"
                        desde: 1
                        hasta: 12
                        escala: 1
                        unidad: " px"
                        decimales: 1
                    }

                    Deslizador {
                        titulo: "Suavidad"
                        ayuda: "Izquierda: sigue cada golpe · derecha: muy fluido"
                        clave: "suavidad"
                        desde: 0
                        hasta: 1
                    }

                    Opciones {
                        titulo: "Colores"
                        clave: "colores"
                        lista: [
                            {
                                v: "tema",
                                t: "Del tema",
                                i: "palette"
                            },
                            {
                                v: "degradado",
                                t: "Degradado",
                                i: "gradient"
                            },
                            {
                                v: "arcoiris",
                                t: "Arcoíris",
                                i: "looks"
                            },
                            {
                                v: "fijo",
                                t: "Un color",
                                i: "circle"
                            }
                        ]
                    }

                    Muestras {
                        visible: root.c.colores === "degradado" || root.c.colores === "fijo"
                        titulo: root.c.colores === "fijo" ? "Color" : "Color de la izquierda"
                        clave: "color1"
                    }

                    Muestras {
                        visible: root.c.colores === "degradado"
                        titulo: "Color de la derecha"
                        clave: "color2"
                    }

                    Deslizador {
                        titulo: "Opacidad"
                        clave: "opacidad"
                        desde: 0.1
                        hasta: 1
                    }
                }
            }
        }

        // --- Pie
        RowLayout {
            Layout.fillWidth: true

            StyledText {
                Layout.fillWidth: true
                text: "Se guarda solo en ~/.config/caelestia/espectro.json · Esc cierra"
                font: Tokens.font.body.small
                color: Colours.palette.m3outline
            }

            BotonTexto {
                texto: "Restablecer"
                icono: "restart_alt"
                onPulsado: Espectro.restablecer()
            }

            BotonTexto {
                texto: "Listo"
                icono: "check"
                principal: true
                onPulsado: Espectro.abierto = false
            }
        }
    }

    // ===== Piezas de la interfaz =====

    component Boton: Item {
        id: boton

        required property string icono
        signal pulsado

        implicitWidth: 34
        implicitHeight: 34

        StyledRect {
            anchors.fill: parent
            radius: Tokens.rounding.full
            color: Qt.alpha(Colours.palette.m3onSurface, 0.08)

            StateLayer {
                radius: Tokens.rounding.full
                onClicked: boton.pulsado()
            }
        }

        MaterialIcon {
            anchors.centerIn: parent
            text: boton.icono
            color: Colours.palette.m3onSurface
        }
    }

    component BotonTexto: Item {
        id: bt

        required property string texto
        required property string icono
        property bool principal
        signal pulsado

        implicitWidth: filaBt.implicitWidth + 28
        implicitHeight: 36

        StyledRect {
            anchors.fill: parent
            radius: Tokens.rounding.full
            color: bt.principal ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3onSurface, 0.08)

            StateLayer {
                radius: Tokens.rounding.full
                color: bt.principal ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                onClicked: bt.pulsado()
            }
        }

        Row {
            id: filaBt

            anchors.centerIn: parent
            spacing: 6

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: bt.icono
                color: bt.principal ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: bt.texto
                font: Tokens.font.label.medium
                color: bt.principal ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
            }
        }
    }

    component Opciones: Column {
        id: opc

        required property string titulo
        required property string clave
        required property var lista

        width: parent?.width ?? 0
        spacing: 6

        StyledText {
            text: opc.titulo
            font: Tokens.font.label.medium
            color: Colours.palette.m3onSurfaceVariant
        }

        Flow {
            width: opc.width
            spacing: 6

            Repeater {
                model: opc.lista

                Item {
                    id: chip

                    required property var modelData
                    readonly property bool elegido: Espectro.cfg[opc.clave] === modelData.v

                    implicitWidth: filaChip.implicitWidth + 24
                    implicitHeight: 32

                    StyledRect {
                        anchors.fill: parent
                        radius: Tokens.rounding.full
                        color: chip.elegido ? Colours.palette.m3secondaryContainer : Qt.alpha(Colours.palette.m3onSurface, 0.06)

                        StateLayer {
                            radius: Tokens.rounding.full
                            onClicked: Espectro.poner(opc.clave, chip.modelData.v)
                        }
                    }

                    Row {
                        id: filaChip

                        anchors.centerIn: parent
                        spacing: 6

                        MaterialIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            text: chip.modelData.i
                            color: chip.elegido ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                        }

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: chip.modelData.t
                            font: Tokens.font.label.medium
                            color: chip.elegido ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                        }
                    }
                }
            }
        }
    }

    component Deslizador: Column {
        id: des

        required property string titulo
        required property string clave
        property string ayuda
        property real desde: 0
        property real hasta: 1
        property real escala: 100
        property string unidad: " %"
        property int decimales: 0

        width: parent?.width ?? 0
        spacing: 2

        Item {
            width: des.width
            implicitHeight: etiqueta.implicitHeight

            StyledText {
                id: etiqueta

                text: des.titulo
                font: Tokens.font.label.medium
                color: Colours.palette.m3onSurfaceVariant
            }

            StyledText {
                anchors.right: parent.right
                text: (Number(Espectro.cfg[des.clave]) * des.escala).toFixed(des.decimales) + des.unidad
                font: Tokens.font.label.medium
                color: Colours.palette.m3onSurface
            }
        }

        StyledSlider {
            width: des.width
            implicitHeight: 26
            from: des.desde
            to: des.hasta
            value: Number(Espectro.cfg[des.clave])
            // OJO: StyledSlider emite la POSICIÓN del tirador (0–1), no el valor entre from y to. Con
            // rangos que no son 0–1 (barras 16–128, grosor 1–12…) hay que traducirla; si no, cualquier
            // arrastre daba el mínimo (siempre 16 barras).
            onInteraction: posicion => Espectro.poner(des.clave, des.desde + posicion * (des.hasta - des.desde))
        }

        StyledText {
            visible: des.ayuda !== ""
            text: des.ayuda
            font: Tokens.font.body.small
            color: Colours.palette.m3outline
        }
    }

    component Interruptor: Item {
        id: intr

        required property string titulo
        required property string clave
        property string ayuda

        implicitHeight: Math.max(sw.implicitHeight, textos.implicitHeight) + 2

        Column {
            id: textos

            anchors.left: parent.left
            anchors.right: sw.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter

            StyledText {
                text: intr.titulo
                font: Tokens.font.body.medium
                color: Colours.palette.m3onSurface
            }

            StyledText {
                visible: intr.ayuda !== ""
                width: parent.width
                text: intr.ayuda
                wrapMode: Text.WordWrap
                font: Tokens.font.body.small
                color: Colours.palette.m3outline
            }
        }

        StyledSwitch {
            id: sw

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: !!Espectro.cfg[intr.clave]
            onToggled: Espectro.poner(intr.clave, checked)
        }
    }

    component Muestras: Column {
        id: mue

        required property string titulo
        required property string clave
        readonly property var paleta: ["#7aa2f7", "#2ac3de", "#73daca", "#9ece6a", "#e0af68", "#ff9e64", "#f7768e", "#c678dd", "#bb9af7", "#ffffff", "#a9b1d6", "#1a1b26"]

        width: parent?.width ?? 0
        spacing: 6

        StyledText {
            text: mue.titulo
            font: Tokens.font.label.medium
            color: Colours.palette.m3onSurfaceVariant
        }

        Flow {
            width: mue.width
            spacing: 8

            Repeater {
                model: mue.paleta

                Rectangle {
                    id: muestra

                    required property string modelData
                    readonly property bool elegida: String(Espectro.cfg[mue.clave]).toLowerCase() === modelData

                    width: 24
                    height: 24
                    radius: 12
                    color: modelData
                    border.width: elegida ? 3 : 1
                    border.color: elegida ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3onSurface, 0.25)

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Espectro.poner(mue.clave, muestra.modelData)
                    }
                }
            }
        }
    }
}
