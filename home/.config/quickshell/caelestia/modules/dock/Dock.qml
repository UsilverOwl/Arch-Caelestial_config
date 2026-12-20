pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs.services
import qs.utils
import qs.modules.launcher.services

// Dock de cristal líquido (owl-nest).
//
// Comportamiento "inteligente": se ve mientras ninguna ventana del escritorio
// visible lo toque, y se aparta en cuanto una lo tapa. Con un atajo
// (`caelestia shell dock toggle`) se llama aunque haya ventanas encima.
//
// Ajustes en ~/.config/caelestia/dock.json (se crea solo la primera vez):
//   pinned          apps ancladas, por id del .desktop, en orden
//   tono            auto | claro | oscuro | color | transparente
//   tamanoIcono     tamaño de los iconos, en píxeles lógicos (28–60; por defecto 40).
//                   También con − / + en el clic derecho o en "Apps del dock".
//   mostrarAbiertas mostrar también las apps abiertas que no están ancladas
//   activado        false apaga el dock sin quitarlo del código
//
// IPC (`caelestia shell dock <función>`): toggle, mostrar, ocultar, elegir, tono <n>,
// siguienteTono, tamano <px>, masGrande, masPequeno, anclar <id>, desanclar <id>, estado.
//
// El desenfoque del cristal lo pone Hyprland con la regla de capa
// "caelestia-dock-glass" de hyprland.lua (blur + ignore_alpha en UNA sola
// regla: separadas, el desenfoque cubre toda la franja transparente).
Scope {
    id: root

    readonly property alias cfg: cfg
    readonly property var ordenTonos: ["auto", "claro", "oscuro", "color", "transparente"]
    readonly property var tonos: ({
            auto: {
                tint: Qt.alpha(Colours.palette.m3surface, 0.24),
                highlight: 1,
                rim: 1
            },
            claro: {
                tint: Qt.alpha("white", 0.16),
                highlight: 1.25,
                rim: 1.3
            },
            oscuro: {
                tint: Qt.alpha("black", 0.3),
                highlight: 0.7,
                rim: 0.8
            },
            color: {
                tint: Qt.alpha(Colours.palette.m3primary, 0.2),
                highlight: 1,
                rim: 1.1
            },
            transparente: {
                tint: Qt.alpha("white", 0.04),
                highlight: 0.9,
                rim: 1.5
            }
        })
    readonly property var tono: tonos[cfg.tono] ?? tonos.auto

    // Tamaño de los iconos: de 28 a 60 px, de 4 en 4
    readonly property int tamanoMin: 28
    readonly property int tamanoMax: 60
    readonly property int tamanoPaso: 4

    // Llamado con el atajo: se ve aunque haya ventanas encima. Se retira solo
    // tras unos segundos sin pasar el ratón, al usar una app, o con el atajo.
    property bool summoned
    property bool hovering
    // Selector de apps abierto (en la pantalla con el foco)
    property bool picking

    // Todas las ventanas abiertas, agrupadas por app y en el orden del dock:
    // primero las ancladas (abiertas o no), después las abiertas sin anclar.
    readonly property var items: {
        void DesktopEntries.applications.values.length; // recalcular cuando carguen los .desktop

        const groups = new Map();
        for (const t of Hypr.toplevels.values) {
            const o = t.lastIpcObject;
            if (!o?.mapped || !o.class)
                continue;
            const e = DesktopEntries.heuristicLookup(o.class);
            const key = e ? e.id : `class:${o.class}`;
            if (!groups.has(key))
                groups.set(key, {
                    entry: e,
                    cls: o.class,
                    windows: []
                });
            groups.get(key).windows.push(t);
        }

        const byFocus = ws => ws.sort((a, b) => (a.lastIpcObject.focusHistoryID ?? 999) - (b.lastIpcObject.focusHistoryID ?? 999));
        const out = [];
        for (const id of cfg.pinned) {
            const e = DesktopEntries.byId(id);
            const g = groups.get(id);
            groups.delete(id);
            if (!e && !g)
                continue;
            out.push({
                key: id,
                entry: e ?? g?.entry ?? null,
                cls: g?.cls ?? "",
                windows: byFocus(g?.windows ?? []),
                pinned: true,
                firstUnpinned: false
            });
        }
        if (cfg.mostrarAbiertas) {
            let first = out.length > 0;
            for (const [key, g] of groups) {
                out.push({
                    key: key,
                    entry: g.entry,
                    cls: g.cls,
                    windows: byFocus(g.windows),
                    pinned: false,
                    firstUnpinned: first
                });
                first = false;
            }
        }
        return out;
    }

    function setTono(nombre: string): void {
        if (ordenTonos.includes(nombre))
            cfg.tono = nombre;
    }

    function siguienteTono(): void {
        const i = ordenTonos.indexOf(cfg.tono);
        cfg.tono = ordenTonos[(i + 1) % ordenTonos.length];
    }

    function setTamano(px: int): void {
        cfg.tamanoIcono = Math.max(tamanoMin, Math.min(tamanoMax, Math.round(px)));
    }

    function cambiarTamano(delta: int): void {
        setTamano(cfg.tamanoIcono + delta);
    }

    function isPinned(id: string): bool {
        return cfg.pinned.includes(id);
    }

    function pin(id: string): void {
        if (id && !isPinned(id))
            cfg.pinned = [...cfg.pinned, id];
    }

    function unpin(id: string): void {
        cfg.pinned = cfg.pinned.filter(p => p !== id);
    }

    function movePinned(id: string, dir: int): void {
        const list = [...cfg.pinned];
        const i = list.indexOf(id);
        const j = i + dir;
        if (i < 0 || j < 0 || j >= list.length)
            return;
        [list[i], list[j]] = [list[j], list[i]];
        cfg.pinned = list;
    }

    function launch(entry: DesktopEntry): void {
        if (!entry)
            return;
        Apps.launch(entry);
        summoned = false;
    }

    function focusWindow(t: HyprlandToplevel): void {
        const addr = t.lastIpcObject.address;
        if (Hypr.usingLua) {
            Hypr.dispatch(`hl.dsp.focus({ window = "address:${addr}" })`);
            Hypr.dispatch("hl.dsp.window.bring_to_top()");
        } else {
            Hypr.dispatch(`focuswindow address:${addr}`);
            Hypr.dispatch("bringactivetotop");
        }
        summoned = false;
    }

    // Clic en una app abierta: si ya está delante, pasa a su siguiente ventana.
    function activate(item: var): void {
        const ws = item.windows;
        if (ws.length === 0) {
            launch(item.entry);
            return;
        }
        const front = ws[0].lastIpcObject.focusHistoryID === 0;
        focusWindow(front && ws.length > 1 ? ws[ws.length - 1] : ws[0]);
    }

    function closeAll(item: var): void {
        for (const t of item.windows) {
            if (t.wayland) {
                t.wayland.close();
            } else {
                // Sin el objeto de Wayland: enfocar y cerrar la activa (Hyprland lo hace en orden).
                focusWindow(t);
                Hypr.dispatch(Hypr.usingLua ? "hl.dsp.window.close()" : "killactive");
            }
        }
    }

    Timer {
        id: summonTimer

        interval: 5000
        running: root.summoned && !root.hovering && !root.picking
        onTriggered: root.summoned = false
    }

    FileView {
        path: `${Paths.config}/dock.json`
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: err => {
            if (err === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: cfg

            property bool activado: true
            property list<string> pinned: ["com.vivaldi.Vivaldi", "org.kde.dolphin", "kitty", "org.zotero.Zotero", "org.onlyoffice.desktopeditors", "md.obsidian.Obsidian", "com.spotify.Client"]
            property string tono: "auto"
            property int tamanoIcono: 40
            property bool mostrarAbiertas: true
        }
    }

    IpcHandler {
        function toggle(): void {
            root.summoned = !root.summoned;
        }

        function mostrar(): void {
            root.summoned = true;
        }

        function ocultar(): void {
            root.summoned = false;
        }

        function elegir(): void {
            root.picking = !root.picking;
        }

        function tono(nombre: string): void {
            root.setTono(nombre);
        }

        function siguienteTono(): string {
            root.siguienteTono();
            return root.cfg.tono;
        }

        function tamano(px: int): string {
            root.setTamano(px);
            return root.cfg.tamanoIcono;
        }

        function masGrande(): string {
            root.cambiarTamano(root.tamanoPaso);
            return root.cfg.tamanoIcono;
        }

        function masPequeno(): string {
            root.cambiarTamano(-root.tamanoPaso);
            return root.cfg.tamanoIcono;
        }

        function anclar(id: string): void {
            root.pin(id);
        }

        function desanclar(id: string): void {
            root.unpin(id);
        }

        function estado(): string {
            return JSON.stringify({
                activado: root.cfg.activado,
                tono: root.cfg.tono,
                tamano: root.cfg.tamanoIcono,
                llamado: root.summoned,
                apps: root.items.map(i => ({
                            id: i.key,
                            nombre: i.entry?.name ?? i.cls,
                            ventanas: i.windows.length,
                            anclada: i.pinned
                        }))
            });
        }

        target: "dock"
    }

    Variants {
        model: Screens.screens

        DockWindow {
            required property ShellScreen modelData

            screen: modelData
            dock: root
        }
    }
}
