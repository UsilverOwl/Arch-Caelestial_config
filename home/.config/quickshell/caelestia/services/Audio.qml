pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Caelestia
import Caelestia.Config
import Caelestia.I18n
import Caelestia.Services

Singleton {
    id: root

    property string previousSinkName: ""
    property string previousSourceName: ""

    property list<PwNode> sinks: []
    property list<PwNode> sources: []
    property list<PwNode> streams: []

    // owl-nest (2026-12-20): solo las apps que REPRODUCEN sonido. «streams» trae también entradas y
    // cadenas de filtros (el «Micrófono limpio» de RNNoise es un Stream/Input con node.link-group).
    // Lo usan el menú de audio de la barra y el mezclador de la barra de volumen de la derecha.
    readonly property var appStreams: streams.filter(s => s?.properties?.["media.class"] === "Stream/Output/Audio" && !s?.properties?.["node.link-group"])

    // owl-nest: una app puede abrir VARIOS streams a la vez (Spotify abre dos). Como EarTrumpet, el
    // mezclador muestra una fila por APP: se agrupan por nombre de la app (en minúsculas), que es lo
    // único que traen todos sus streams; si falta, el binario o el nombre del nodo.
    function streamAppKey(stream: PwNode): string {
        const p = stream?.properties ?? {};
        return String(p["application.name"] || p["application.process.binary"] || p["node.name"] || stream?.id || "").toLowerCase();
    }

    readonly property var appKeys: {
        const claves = [];
        for (const s of appStreams) {
            const k = streamAppKey(s);
            if (!claves.includes(k))
                claves.push(k);
        }
        return claves;
    }

    function appStreamsFor(key: string): var {
        return appStreams.filter(s => streamAppKey(s) === key);
    }

    function appName(key: string): string {
        const s = appStreamsFor(key)[0];
        return s ? getStreamName(s) : key;
    }

    function appVolume(key: string): real {
        const s = appStreamsFor(key)[0];
        return s ? getStreamVolume(s) : 0;
    }

    function appMuted(key: string): bool {
        const lista = appStreamsFor(key);
        return lista.length > 0 && lista.every(s => getStreamMuted(s));
    }

    function setAppVolume(key: string, volume: real): void {
        for (const s of appStreamsFor(key))
            setStreamVolume(s, volume);
    }

    function setAppMuted(key: string, muted: bool): void {
        for (const s of appStreamsFor(key))
            setStreamMuted(s, muted);
    }

    function appIcon(key: string): string {
        for (const s of appStreamsFor(key)) {
            const i = streamIcon(s);
            if (i)
                return i;
        }
        return "";
    }

    // owl-nest: icono de la app dueña de un stream ("" si no se encuentra). Prueba, en orden: el icono
    // que declara, el id de Flatpak (com.spotify.Client), su binario, su nombre y el nombre del nodo;
    // cada uno primero en el tema de iconos y luego en su ficha .desktop.
    function streamIcon(stream: PwNode): string {
        const p = stream?.properties ?? {};
        const nombres = [p["application.icon-name"], p["pipewire.access.portal.app_id"], p["flatpak.app-id"], p["application.id"], p["application.process.binary"], p["application.name"], p["node.name"]];
        for (const n0 of nombres) {
            if (!n0)
                continue;
            for (const n of [n0, String(n0).toLowerCase()]) {
                const directo = Quickshell.iconPath(n, true);
                if (directo)
                    return directo;
                const e = DesktopEntries.heuristicLookup(n);
                const deFicha = e?.icon ? Quickshell.iconPath(e.icon, true) : "";
                if (deFicha)
                    return deFicha;
            }
        }
        return "";
    }

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    readonly property bool muted: !!sink?.audio?.muted
    readonly property real volume: sink?.audio?.volume ?? 0

    readonly property bool sourceMuted: !!source?.audio?.muted
    readonly property real sourceVolume: source?.audio?.volume ?? 0

    readonly property alias cava: cava
    readonly property alias beatTracker: beatTracker

    function setVolume(newVolume: real): void {
        if (sink?.ready && sink?.audio) {
            sink.audio.muted = false;
            sink.audio.volume = Math.max(0, Math.min(GlobalConfig.services.maxVolume, newVolume));
        }
    }

    function incrementVolume(amount: real): void {
        setVolume(volume + (amount || GlobalConfig.services.audioIncrement));
    }

    function decrementVolume(amount: real): void {
        setVolume(volume - (amount || GlobalConfig.services.audioIncrement));
    }

    function setSourceVolume(newVolume: real): void {
        if (source?.ready && source?.audio) {
            source.audio.muted = false;
            source.audio.volume = Math.max(0, Math.min(GlobalConfig.services.maxVolume, newVolume));
        }
    }

    function incrementSourceVolume(amount: real): void {
        setSourceVolume(sourceVolume + (amount || GlobalConfig.services.audioIncrement));
    }

    function decrementSourceVolume(amount: real): void {
        setSourceVolume(sourceVolume - (amount || GlobalConfig.services.audioIncrement));
    }

    function setAudioSink(newSink: PwNode): void {
        Pipewire.preferredDefaultAudioSink = newSink;
    }

    function setAudioSource(newSource: PwNode): void {
        Pipewire.preferredDefaultAudioSource = newSource;
    }

    function cycleNextAudioOutput(): void {
        if (sinks.length === 0)
            return;

        const currentIndex = sinks.findIndex(s => s === sink);
        const nextIndex = (currentIndex + 1) % sinks.length;
        setAudioSink(sinks[nextIndex]);
    }

    function setStreamVolume(stream: PwNode, newVolume: real): void {
        if (stream?.ready && stream?.audio) {
            stream.audio.muted = false;
            stream.audio.volume = Math.max(0, Math.min(GlobalConfig.services.maxVolume, newVolume));
        }
    }

    function setStreamMuted(stream: PwNode, muted: bool): void {
        if (stream?.ready && stream?.audio) {
            stream.audio.muted = muted;
        }
    }

    function getStreamVolume(stream: PwNode): real {
        return stream?.audio?.volume ?? 0;
    }

    function getStreamMuted(stream: PwNode): bool {
        return !!stream?.audio?.muted;
    }

    function getStreamName(stream: PwNode): string {
        if (!stream)
            return Tr.trCtx("Unknown", "unknown audio stream");
        // Try application name first, then description, then name
        return stream.properties["application.name"] || stream.description || stream.name || Tr.trCtx("Unknown application", "unknown application audio stream");
    }

    function refreshNodes(): void {
        const newSinks = [];
        const newSources = [];
        const newStreams = [];

        for (const node of Pipewire.nodes.values) {
            if (!node.isStream) {
                if (node.isSink)
                    newSinks.push(node);
                else if (node.audio)
                    newSources.push(node);
            } else if (node.audio) {
                newStreams.push(node);
            }
        }

        root.sinks = newSinks;
        root.sources = newSources;
        root.streams = newStreams;
    }

    onSinkChanged: {
        if (!sink?.ready)
            return;

        const newSinkName = sink.description || sink.name || Tr.trCtx("Unknown device", "unknown audio device");

        if (previousSinkName && previousSinkName !== newSinkName && GlobalConfig.utilities.toasts.audioOutputChanged)
            Toaster.toast(Tr.tr("Audio output changed"), Tr.tr("Now using: %1").arg(newSinkName), "volume_up");

        previousSinkName = newSinkName;
    }

    onSourceChanged: {
        if (!source?.ready)
            return;

        const newSourceName = source.description || source.name || Tr.trCtx("Unknown device", "unknown audio device");

        if (previousSourceName && previousSourceName !== newSourceName && GlobalConfig.utilities.toasts.audioInputChanged)
            Toaster.toast(Tr.tr("Audio input changed"), Tr.tr("Now using: %1").arg(newSourceName), "mic");

        previousSourceName = newSourceName;
    }

    // Populate immediately: Pipewire.nodes may already be filled by the time this
    // lazily-loaded singleton is created, so onValuesChanged would never fire.
    Component.onCompleted: {
        refreshNodes();
        previousSinkName = sink?.description || sink?.name || Tr.trCtx("Unknown device", "unknown audio device");
        previousSourceName = source?.description || source?.name || Tr.trCtx("Unknown device", "unknown audio device");
    }

    Connections {
        function onValuesChanged(): void {
            root.refreshNodes();
        }

        target: Pipewire.nodes
    }

    // Always track the current defaults so volume/mute bind even if the lists
    // momentarily lag behind the default node.
    PwObjectTracker {
        objects: [root.sink, root.source, ...root.sinks, ...root.sources, ...root.streams].filter(n => n)
    }

    CavaProvider {
        id: cava

        bars: GlobalConfig.services.visualiserBars // owl-nest: fijo; la app «Espectro» reparte estos niveles en sus barras
    }

    BeatTracker {
        id: beatTracker
    }

    IpcHandler {
        function cycleOutput(): void {
            root.cycleNextAudioOutput();
        }

        target: "audio"
    }
}
