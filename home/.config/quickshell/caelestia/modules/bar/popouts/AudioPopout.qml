pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell // owl-nest: iconos de las apps
import Quickshell.Widgets // owl-nest: IconImage
import Quickshell.Services.Pipewire
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services

Item {
    id: root

    required property PopoutState popouts

    implicitWidth: Tokens.sizes.bar.audioWidth
    implicitHeight: layout.implicitHeight + Tokens.padding.medium * 2

    ButtonGroup {
        id: sinks
    }

    ButtonGroup {
        id: sources
    }

    ColumnLayout {
        id: layout

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: Tokens.spacing.medium

        StyledText {
            text: Tr.trCtx("Output device", "audio output device")
            font: Tokens.font.body.builders.medium.weight(Font.Medium).build()
        }

        Repeater {
            model: Audio.sinks

            StyledRadioButton {
                id: control

                required property PwNode modelData

                Layout.fillWidth: true
                ButtonGroup.group: sinks
                checked: Audio.sink?.id === modelData.id
                onClicked: Audio.setAudioSink(modelData)
                text: modelData.description
            }
        }

        StyledText {
            Layout.topMargin: Tokens.spacing.medium
            text: Tr.trCtx("Input device", "audio input device")
            font: Tokens.font.body.builders.medium.weight(Font.Medium).build()
        }

        Repeater {
            model: Audio.sources

            StyledRadioButton {
                required property PwNode modelData

                Layout.fillWidth: true
                ButtonGroup.group: sources
                checked: Audio.source?.id === modelData.id
                onClicked: Audio.setAudioSource(modelData)
                text: modelData.description
            }
        }

        StyledText {
            Layout.topMargin: Tokens.spacing.medium
            text: Audio.muted ? Tr.tr("Volume (muted)") : Tr.tr("Volume (%1%)").arg(Math.round(Audio.volume * 100))
            font: Tokens.font.body.builders.medium.weight(Font.Medium).build()
        }

        CustomMouseArea {
            Layout.fillWidth: true
            implicitHeight: Tokens.padding.medium * 3

            onWheel: event => {
                if (event.angleDelta.y > 0)
                    Audio.incrementVolume();
                else if (event.angleDelta.y < 0)
                    Audio.decrementVolume();
            }

            StyledSlider {
                anchors.left: parent.left
                anchors.right: parent.right
                implicitHeight: parent.implicitHeight

                value: Audio.volume
                onInteraction: value => Audio.setVolume(value)
            }
        }

        // owl-nest (2026-12-20): el volumen de CADA aplicación que está sonando, como EarTrumpet en
        // Windows. La lógica ya existía en el servicio Audio (streams, setStreamVolume/Muted, la usa la
        // página de ajustes): aquí solo se trae al menú de la barra. Clic en el altavoz = silenciar
        // solo esa app; rueda del ratón sobre su barra = ±5 %.
        StyledText {
            Layout.topMargin: Tokens.spacing.medium
            visible: Audio.appKeys.length > 0
            text: Tr.tr("App volumes")
            font: Tokens.font.body.builders.medium.weight(Font.Medium).build()
        }

        Repeater {
            model: Audio.appKeys

            ColumnLayout {
                id: app

                required property string modelData // clave de la app (ver Audio.appKeys)

                readonly property bool silenciada: Audio.appMuted(modelData)
                readonly property real volumen: Audio.appVolume(modelData)
                readonly property string icono: Audio.appIcon(modelData)

                Layout.fillWidth: true
                spacing: 0

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.small

                    Item {
                        implicitWidth: 22
                        implicitHeight: 22

                        IconImage {
                            anchors.fill: parent
                            visible: app.icono !== ""
                            source: app.icono
                            asynchronous: true
                            opacity: app.silenciada ? 0.4 : 1
                        }

                        MaterialIcon {
                            anchors.centerIn: parent
                            visible: app.icono === ""
                            text: "music_note"
                            color: Colours.palette.m3onSurfaceVariant
                        }
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: Audio.appName(app.modelData)
                        elide: Text.ElideRight
                        color: app.silenciada ? Colours.palette.m3outline : Colours.palette.m3onSurface
                    }

                    StyledText {
                        text: app.silenciada ? "—" : `${Math.round(app.volumen * 100)}%`
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.body.small
                    }

                    IconButton {
                        type: IconButton.Text
                        icon: app.silenciada ? "volume_off" : "volume_up"
                        onClicked: Audio.setAppMuted(app.modelData, !app.silenciada)
                    }
                }

                CustomMouseArea {
                    Layout.fillWidth: true
                    implicitHeight: Tokens.padding.medium * 2.5

                    onWheel: event => {
                        if (event.angleDelta.y > 0)
                            Audio.setAppVolume(app.modelData, app.volumen + 0.05);
                        else if (event.angleDelta.y < 0)
                            Audio.setAppVolume(app.modelData, app.volumen - 0.05);
                    }

                    StyledSlider {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        implicitHeight: parent.implicitHeight
                        opacity: app.silenciada ? 0.5 : 1

                        value: app.volumen
                        onInteraction: value => Audio.setAppVolume(app.modelData, value)
                    }
                }
            }
        }

        IconTextButton {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.medium
            inactiveColour: Colours.palette.m3primaryContainer
            inactiveOnColour: Colours.palette.m3onPrimaryContainer
            verticalPadding: Tokens.padding.extraSmall
            text: Tr.tr("Open settings")
            icon: "settings"

            onClicked: root.popouts.detachRequested("audio")
        }
    }
}
