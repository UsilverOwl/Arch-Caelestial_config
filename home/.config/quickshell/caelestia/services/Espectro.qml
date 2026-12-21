pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.utils

// Espectro de sonido del escritorio (owl-nest, 2026-12-20).
//
// El usuario quería personalizar «la barra de sonido del escritorio» con muchas más opciones que las de
// fábrica (que solo eran desenfoque, redondeo y separación) y verlo cambiar al momento. Este
// servicio guarda los ajustes; los usan el fondo (modules/background/Visualiser.qml) y la app de
// ajustes (modules/espectro), que dibujan con el MISMO componente (components/EspectroDibujo.qml).
//
// Ajustes en ~/.config/caelestia/espectro.json (se crea solo; se relee en vivo si lo editas):
//   activado              encender / apagar el espectro del escritorio
//   soloEscritorioVacio   true = solo se ve cuando ninguna ventana tapa el fondo
//   forma                 barras | espejo | onda | ondaRellena | puntos
//   posicion              abajo | arriba | centro
//   altura                fracción de la pantalla que ocupa la franja (0,1 – 1)
//   barras                número de barras (16 – 128); los niveles de cava se reparten en ellas
//   separacion            hueco entre barras, fracción de cada una (0 – 0,8)
//   redondeo              0 = esquinas rectas, 1 = totalmente redondeadas
//   grosorLinea           grosor de la línea en la forma «onda» (1 – 12 px)
//   suavidad              0 = nervioso (sigue cada golpe) … 1 = muy fluido
//   colores               tema | degradado | arcoiris | fijo
//   color1, color2        para «degradado» (de color1 a color2) y «fijo» (color1)
//   opacidad              0,1 – 1
//   cristal               las barras dejan ver el fondo desenfocado detrás (vidrio esmerilado)
//   resplandor            halo difuminado alrededor de las formas
//
// IPC (`caelestia shell espectro <función>`): abrir, cerrar, toggle, estado, restablecer,
// poner <clave> <valor>   (p. ej. `poner forma onda`, `poner altura 0.3`).
Singleton {
    id: root

    property bool abierto: false
    readonly property alias cfg: adaptador

    readonly property var formas: ["barras", "espejo", "onda", "ondaRellena", "puntos"]
    readonly property var posiciones: ["abajo", "arriba", "centro"]
    readonly property var modosColor: ["tema", "degradado", "arcoiris", "fijo"]

    readonly property var porDefecto: ({
            activado: true,
            soloEscritorioVacio: true,
            forma: "barras",
            posicion: "abajo",
            altura: 0.4,
            barras: 48,
            separacion: 0.3,
            redondeo: 1,
            grosorLinea: 3,
            suavidad: 0.5,
            colores: "tema",
            color1: "#7aa2f7",
            color2: "#c678dd",
            opacidad: 0.75,
            cristal: true,
            resplandor: false
        })

    function restablecer(): void {
        for (const k in porDefecto)
            adaptador[k] = porDefecto[k];
    }

    // Pone un ajuste comprobando el tipo y el rango (lo usan la app y el IPC)
    function poner(clave: string, valor: var): bool {
        if (!(clave in porDefecto))
            return false;
        const tipo = typeof porDefecto[clave];
        let v = valor;
        if (tipo === "boolean")
            v = (valor === true || valor === "true" || valor === "1" || valor === 1);
        else if (tipo === "number") {
            v = Number(valor);
            if (isNaN(v))
                return false;
            const rangos = {
                altura: [0.1, 1],
                barras: [16, 128],
                separacion: [0, 0.8],
                redondeo: [0, 1],
                grosorLinea: [1, 12],
                suavidad: [0, 1],
                opacidad: [0.1, 1]
            };
            const r = rangos[clave];
            if (r)
                v = Math.max(r[0], Math.min(r[1], v));
            if (clave === "barras")
                v = Math.round(v);
        } else {
            v = String(valor);
            const listas = {
                forma: formas,
                posicion: posiciones,
                colores: modosColor
            };
            if (listas[clave] && !listas[clave].includes(v))
                return false;
        }
        adaptador[clave] = v;
        return true;
    }

    FileView {
        path: `${Paths.config}/espectro.json`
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
            property bool soloEscritorioVacio: true
            property string forma: "barras"
            property string posicion: "abajo"
            property real altura: 0.4
            property int barras: 48
            property real separacion: 0.3
            property real redondeo: 1
            property real grosorLinea: 3
            property real suavidad: 0.5
            property string colores: "tema"
            property string color1: "#7aa2f7"
            property string color2: "#c678dd"
            property real opacidad: 0.75
            property bool cristal: true
            property bool resplandor: false
        }
    }

    IpcHandler {
        function abrir(): void {
            root.abierto = true;
        }

        function cerrar(): void {
            root.abierto = false;
        }

        function toggle(): void {
            root.abierto = !root.abierto;
        }

        function restablecer(): void {
            root.restablecer();
        }

        function poner(clave: string, valor: string): string {
            return root.poner(clave, valor) ? "ok" : `no válido: ${clave} = ${valor}`;
        }

        // Diagnóstico: cuántos niveles entrega cava y cuánto valen ahora
        function diag(): string {
            const v = Audio.cava.values ?? [];
            const arr = [];
            for (let i = 0; i < v.length; i++)
                arr.push(Math.round((v[i] ?? 0) * 100) / 100);
            return JSON.stringify({
                nivelesCava: v.length,
                tipo: Object.prototype.toString.call(v),
                maximo: arr.length ? Math.max(...arr) : 0,
                muestra: arr.slice(0, 12),
                barrasPedidas: adaptador.barras
            });
        }

        function estado(): string {
            const o = {
                abierto: root.abierto
            };
            for (const k in root.porDefecto)
                o[k] = adaptador[k];
            return JSON.stringify(o);
        }

        target: "espectro"
    }
}
