pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets // owl-nest: IconImage del mezclador
import Caelestia
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services
import qs.utils

Item {
    id: root

    required property Brightness.Monitor monitor
    required property ScreenState screenState

    required property real volume
    required property bool muted
    required property real sourceVolume
    required property bool sourceMuted
    required property real brightness

    implicitWidth: fila.implicitWidth + Tokens.padding.large + fila.anchors.horizontalCenterOffset * 2
    implicitHeight: fila.implicitHeight + Tokens.padding.large * 2

    // owl-nest (2026-12-20): mezclador por aplicación, estilo EarTrumpet. A la IZQUIERDA del volumen
    // general va un deslizador vertical por cada app que está sonando, con su icono en el tirador
    // (mientras lo arrastras enseña el %). Rueda = ±5 %; clic derecho o central = silenciar esa app.
    RowLayout {
        id: fila

        anchors.centerIn: parent
        anchors.horizontalCenterOffset: CUtils.clamp(Tokens.padding.large - Config.border.thickness, 0, Tokens.padding.large) / 2
        spacing: Tokens.spacing.medium

        Repeater {
            model: Audio.appKeys

            CustomMouseArea {
                id: mezcla

                required property string modelData // clave de la app (ver Audio.appKeys)

                readonly property string icono: Audio.appIcon(modelData)
                readonly property bool silenciada: Audio.appMuted(modelData)
                readonly property real volumen: Audio.appVolume(modelData)

                function onWheel(event: WheelEvent) {
                    if (event.angleDelta.y > 0)
                        Audio.setAppVolume(modelData, volumen + 0.05);
                    else if (event.angleDelta.y < 0)
                        Audio.setAppVolume(modelData, volumen - 0.05);
                }

                Layout.alignment: Qt.AlignTop
                implicitWidth: Tokens.sizes.osd.sliderWidth
                implicitHeight: Tokens.sizes.osd.sliderHeight

                FilledSlider {
                    id: deslizador

                    anchors.fill: parent
                    opacity: mezcla.silenciada ? 0.45 : 1

                    icon: mezcla.icono !== "" ? "" : (mezcla.silenciada ? "volume_off" : "music_note")
                    value: mezcla.volumen
                    to: GlobalConfig.services.maxVolume
                    onMoved: Audio.setAppVolume(mezcla.modelData, value)

                    IconImage {
                        visible: mezcla.icono !== "" && !(deslizador.handle?.moving ?? false)
                        source: mezcla.icono
                        asynchronous: true
                        implicitSize: Math.round(deslizador.width * 0.6)
                        x: (deslizador.width - width) / 2
                        y: (deslizador.handle?.y ?? 0) + ((deslizador.handle?.height ?? 0) - height) / 2
                    }

                    Behavior on opacity {
                        Anim {}
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton | Qt.MiddleButton
                    onClicked: Audio.setAppMuted(mezcla.modelData, !mezcla.silenciada)
                }
            }
        }

    ColumnLayout {
        id: layout

        Layout.alignment: Qt.AlignTop
        spacing: Tokens.spacing.medium

        // Speaker volume
        CustomMouseArea {
            function onWheel(event: WheelEvent) {
                if (event.angleDelta.y > 0)
                    Audio.incrementVolume();
                else if (event.angleDelta.y < 0)
                    Audio.decrementVolume();
            }

            implicitWidth: Tokens.sizes.osd.sliderWidth
            implicitHeight: Tokens.sizes.osd.sliderHeight

            FilledSlider {
                anchors.fill: parent

                icon: Icons.getVolumeIcon(value, root.muted)
                value: root.volume
                to: GlobalConfig.services.maxVolume
                onMoved: Audio.setVolume(value)
            }
        }

        // Microphone volume
        WrappedLoader {
            shouldBeActive: Config.osd.enableMicrophone && (!Config.osd.enableBrightness || !root.screenState.session)

            sourceComponent: CustomMouseArea {
                function onWheel(event: WheelEvent) {
                    if (event.angleDelta.y > 0)
                        Audio.incrementSourceVolume();
                    else if (event.angleDelta.y < 0)
                        Audio.decrementSourceVolume();
                }

                implicitWidth: Tokens.sizes.osd.sliderWidth
                implicitHeight: Tokens.sizes.osd.sliderHeight

                FilledSlider {
                    anchors.fill: parent

                    icon: Icons.getMicVolumeIcon(value, root.sourceMuted)
                    value: root.sourceVolume
                    to: GlobalConfig.services.maxVolume
                    onMoved: Audio.setSourceVolume(value)
                }
            }
        }

        // Brightness
        WrappedLoader {
            shouldBeActive: Config.osd.enableBrightness

            sourceComponent: CustomMouseArea {
                function onWheel(event: WheelEvent) {
                    const monitor = root.monitor;
                    if (!monitor)
                        return;
                    if (event.angleDelta.y > 0)
                        monitor.setBrightness(monitor.brightness + GlobalConfig.services.brightnessIncrement);
                    else if (event.angleDelta.y < 0)
                        monitor.setBrightness(monitor.brightness - GlobalConfig.services.brightnessIncrement);
                }

                implicitWidth: Tokens.sizes.osd.sliderWidth
                implicitHeight: Tokens.sizes.osd.sliderHeight

                FilledSlider {
                    anchors.fill: parent

                    icon: `brightness_${(Math.round(value * 6) + 1)}`
                    value: root.brightness
                    onMoved: root.monitor?.setBrightness(value)
                }
            }
        }
    }
    } // fin del RowLayout «fila» (owl-nest)

    component WrappedLoader: Loader {
        required property bool shouldBeActive

        asynchronous: true
        Layout.preferredHeight: shouldBeActive ? Tokens.sizes.osd.sliderHeight : 0
        opacity: shouldBeActive ? 1 : 0
        active: opacity > 0
        visible: active

        Behavior on Layout.preferredHeight {
            Anim {
                type: Anim.Emphasized
            }
        }

        Behavior on opacity {
            Anim {
                type: Anim.DefaultEffects
            }
        }
    }
}
