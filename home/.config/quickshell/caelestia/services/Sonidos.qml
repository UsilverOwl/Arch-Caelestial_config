pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Services.Notifications
import qs.utils

// Sonidos del escritorio (owl-nest, 2026-12-20). Caelestia no hace ningún sonido; el usuario pidió:
//   · al llegar una notificación (callado con «No molestar»)
//   · al conectar o desconectar un dispositivo (USB y Bluetooth)
// Usa el tema de sonidos del sistema (/usr/share/sounds/<tema>/stereo) y pw-play.
//
// Ajustes en ~/.config/caelestia/sonidos.json (se crea solo; se relee en vivo):
//   activado               interruptor general
//   tema                   ocean (KDE, suave) | freedesktop (clásico)
//   volumen                0,1 – 1 (relativo al volumen general)
//   notificaciones         sonido al llegar una notificación normal
//   urgentes               sonido distinto para las urgentes (batería, errores…)
//   respetarNoMolestar     con «No molestar» activado no suena ninguna notificación
//   appsSilenciadas        apps cuyas notificaciones no suenan (las que ya hacen su propio
//                          sonido, como Discord o Slack, y Spotify, que avisa en cada canción)
//   usb                    al conectar / desconectar un dispositivo USB
//   bluetooth              al conectar / desconectar un dispositivo Bluetooth
//
// IPC (`caelestia shell sonidos <función>`): probar notificacion|urgente|conectar|desconectar,
// toggle, estado, poner <clave> <valor>.
Singleton {
    id: root

    readonly property alias cfg: adaptador
    property real ultimo: 0
    // Al arrancar, Bluetooth «conecta» los dispositivos que ya estaban: eso no debe sonar
    property bool arrancando: true

    readonly property var sonidos: ({
            notificacion: "message-new-instant",
            urgente: "dialog-warning",
            conectar: "device-added",
            desconectar: "device-removed"
        })

    function reproducir(evento: string): void {
        if (!adaptador.activado)
            return;
        const nombre = sonidos[evento];
        if (!nombre)
            return;
        const ahora = Date.now();
        if (ahora - ultimo < 300)
            return; // varios avisos seguidos → un solo sonido
        ultimo = ahora;
        // Los valores van como argumentos ($1 $2 $3), nunca dentro del texto del comando
        Quickshell.execDetached(["sh", "-c", 'f="/usr/share/sounds/$1/stereo/$2.oga"; [ -f "$f" ] || f="/usr/share/sounds/freedesktop/stereo/$2.oga"; exec pw-play --volume="$3" "$f"', "sonido", adaptador.tema, nombre, String(adaptador.volumen)]);
    }

    // La llama Notifs.qml con cada notificación nueva
    function notificacion(n: var, noMolestar: bool): void {
        if (!adaptador.notificaciones)
            return;
        if (noMolestar && adaptador.respetarNoMolestar)
            return;
        if (n?.hints?.["suppress-sound"])
            return;
        const app = String(n?.appName ?? "").toLowerCase();
        if (adaptador.appsSilenciadas.some(a => String(a).toLowerCase() === app))
            return;
        const urgente = n?.urgency === NotificationUrgency.Critical;
        reproducir(urgente && adaptador.urgentes ? "urgente" : "notificacion");
    }

    function dispositivo(conectado: bool): void {
        reproducir(conectado ? "conectar" : "desconectar");
    }

    function poner(clave: string, valor: string): string {
        if (!(clave in adaptador) || clave === "appsSilenciadas")
            return `no válido: ${clave}`;
        const actual = adaptador[clave];
        if (typeof actual === "boolean")
            adaptador[clave] = valor === "true" || valor === "1";
        else if (typeof actual === "number")
            adaptador[clave] = Math.max(0.1, Math.min(1, Number(valor) || actual));
        else if (clave === "tema" && !["ocean", "freedesktop"].includes(valor))
            return "tema: ocean | freedesktop";
        else
            adaptador[clave] = valor;
        return "ok";
    }

    Timer {
        interval: 6000
        running: true
        onTriggered: root.arrancando = false
    }

    FileView {
        path: `${Paths.config}/sonidos.json`
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: err => {
            if (err === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adaptador

            property bool activado: true
            property string tema: "ocean"
            property real volumen: 0.7
            property bool notificaciones: true
            property bool urgentes: true
            property bool respetarNoMolestar: true
            property list<string> appsSilenciadas: ["Spotify", "discord", "Slack", "Signal"]
            property bool usb: true
            property bool bluetooth: true
        }
    }

    // --- USB: udevadm avisa de cada dispositivo USB completo («usb/usb_device»), en UNA línea:
    //     «UDEV  [12345.678] add      /devices/... (usb)». Funciona sin permisos de root.
    Process {
        id: vigiaUsb

        running: adaptador.activado && adaptador.usb
        // setpriv --pdeathsig: si la barra muere (p. ej. con reiniciar-shell), el sistema cierra también
        // este udevadm; si no, quedaba huérfano (comprobado al probar en una copia).
        command: ["setpriv", "--pdeathsig", "TERM", "--", "udevadm", "monitor", "--udev", "--subsystem-match=usb/usb_device"]
        stdout: SplitParser {
            onRead: linea => {
                const m = linea.match(/^UDEV\s+\[[^\]]*\]\s+(\w+)\s/);
                if (!m)
                    return;
                if (m[1] === "add")
                    root.dispositivo(true);
                else if (m[1] === "remove")
                    root.dispositivo(false);
            }
        }
        onExited: reintento.restart()
    }

    // Si udevadm se cae, se vuelve a lanzar a los 5 s (solo si debería estar corriendo)
    Timer {
        id: reintento

        interval: 5000
        onTriggered: {
            if (adaptador.activado && adaptador.usb && !vigiaUsb.running)
                vigiaUsb.running = true;
        }
    }

    // --- Bluetooth: cada dispositivo avisa cuando cambia «connected»
    Instantiator {
        model: Bluetooth.devices

        delegate: Connections {
            required property BluetoothDevice modelData

            function onConnectedChanged(): void {
                if (!root.arrancando && adaptador.bluetooth)
                    root.dispositivo(modelData.connected);
            }

            target: modelData
        }
    }

    IpcHandler {
        function probar(evento: string): string {
            if (!root.sonidos[evento])
                return "eventos: notificacion | urgente | conectar | desconectar";
            root.ultimo = 0;
            root.reproducir(evento);
            return "ok";
        }

        function toggle(): string {
            adaptador.activado = !adaptador.activado;
            return adaptador.activado ? "activados" : "desactivados";
        }

        function poner(clave: string, valor: string): string {
            return root.poner(clave, valor);
        }

        function estado(): string {
            return JSON.stringify({
                activado: adaptador.activado,
                tema: adaptador.tema,
                volumen: adaptador.volumen,
                notificaciones: adaptador.notificaciones,
                urgentes: adaptador.urgentes,
                respetarNoMolestar: adaptador.respetarNoMolestar,
                appsSilenciadas: adaptador.appsSilenciadas,
                usb: adaptador.usb,
                bluetooth: adaptador.bluetooth,
                vigilanteUsb: vigiaUsb.running
            });
        }

        target: "sonidos"
    }
}
