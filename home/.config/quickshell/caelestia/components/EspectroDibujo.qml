pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import qs.services

// Dibuja el espectro de sonido con los ajustes de Espectro.cfg (owl-nest, 2026-12-20).
// Lo usan el fondo del escritorio (modules/background/Visualiser.qml) y la vista previa de la app
// de ajustes: así lo que se ve en la app es EXACTAMENTE lo que sale en el escritorio.
//
//   valores   niveles 0–1 de cada banda (Audio.cava.values)
//   demo      true = niveles inventados, para ver la forma aunque no suene nada
//   activo    false = deja de animar (ahorra energía cuando no se ve)
Item {
    id: root

    property var valores: []
    property bool demo: false
    property bool activo: true

    readonly property var c: Espectro.cfg

    // El número de barras lo decide el ajuste, NO cava: cava trabaja con su resolución fija y aquí se
    // reparte en c.barras (cambiar el número de cava lo reiniciaba en cada paso del deslizador).
    readonly property int n: Math.max(8, c.barras)
    property var suaves: []
    property real tiempo: 0
    property bool quieto: false

    // La franja de pantalla donde vive el espectro
    readonly property real bandaAlto: height * Math.max(0.05, Math.min(1, c.altura))
    readonly property real bandaY: c.posicion === "arriba" ? 0 : c.posicion === "centro" ? (height - bandaAlto) / 2 : height - bandaAlto
    readonly property real centroY: bandaY + bandaAlto / 2
    // Dos lados (crece hacia arriba Y hacia abajo): la forma «espejo», o cualquier forma en el centro
    readonly property bool dosLados: c.forma === "espejo" || c.posicion === "centro"
    readonly property real alcance: dosLados ? bandaAlto / 2 : bandaAlto
    readonly property real paso: width / n
    readonly property real anchoBarra: Math.max(1, paso * (1 - Math.max(0, Math.min(0.8, c.separacion))))
    readonly property bool esOnda: c.forma === "onda" || c.forma === "ondaRellena"

    readonly property color col1: c.color1
    readonly property color col2: c.color2

    function mezcla(a: color, b: color, f: real): color {
        return Qt.rgba(a.r + (b.r - a.r) * f, a.g + (b.g - a.g) * f, a.b + (b.b - a.b) * f, 1);
    }

    // Color en la posición f (0 = izquierda, 1 = derecha)
    function colorEn(f: real): color {
        switch (c.colores) {
        case "degradado":
            return mezcla(col1, col2, f);
        case "arcoiris":
            return Qt.hsla((f * 0.83) % 1, 0.72, 0.58, 1);
        case "fijo":
            return col1;
        default:
            return mezcla(Colours.palette.m3primary, Colours.palette.m3tertiary, f);
        }
    }

    function valoresDemo(): var {
        const out = new Array(n);
        const t = tiempo;
        for (let i = 0; i < n; i++) {
            const f = i / n;
            const graves = Math.exp(-f * 3.2);
            const golpe = 0.55 + 0.45 * Math.sin(t * 2.2 + Math.sin(t * 0.7) * 2);
            const onda = 0.5 + 0.5 * Math.sin(t * 3.1 + i * 0.45) * Math.cos(t * 1.3 - i * 0.12);
            out[i] = Math.max(0, Math.min(1, (0.25 + 0.75 * graves) * (0.35 + 0.65 * golpe) * (0.4 + 0.6 * onda)));
        }
        return out;
    }

    // Reparte m niveles de cava en n barras: con menos barras, cada una toma el MÁXIMO de su tramo
    // (así no se apagan los picos); con más, interpola entre vecinos.
    function remuestrear(v: var, cuantas: int): var {
        const m = v.length;
        if (m === 0 || m === cuantas)
            return v;
        const out = new Array(cuantas);
        for (let i = 0; i < cuantas; i++) {
            if (cuantas < m) {
                const a = Math.floor(i * m / cuantas);
                const b = Math.max(a + 1, Math.floor((i + 1) * m / cuantas));
                let mx = 0;
                for (let j = a; j < b; j++)
                    mx = Math.max(mx, v[j] ?? 0);
                out[i] = mx;
            } else {
                const x = cuantas > 1 ? i * (m - 1) / (cuantas - 1) : 0;
                const j = Math.floor(x);
                const f = x - j;
                out[i] = (v[j] ?? 0) * (1 - f) + (v[Math.min(m - 1, j + 1)] ?? 0) * f;
            }
        }
        return out;
    }

    // Suavizado exponencial: con más «suavidad», más tarda cada barra en alcanzar su nivel
    function avanzar(dt: real): void {
        tiempo += dt;
        const src = demo ? valoresDemo() : remuestrear(valores ?? [], n);
        const tau = 0.015 + Math.pow(c.suavidad, 1.5) * 0.45;
        const k = 1 - Math.exp(-dt / tau);
        const out = new Array(n);
        let maximo = 0;
        let cambio = 0;
        for (let i = 0; i < n; i++) {
            const objetivo = Math.max(0, Math.min(1, src[i] ?? 0));
            const antes = suaves[i] ?? 0;
            const v = antes + (objetivo - antes) * k;
            out[i] = v;
            maximo = Math.max(maximo, v, objetivo);
            cambio = Math.max(cambio, Math.abs(v - antes));
        }
        suaves = out;
        quieto = !demo && maximo < 0.002 && cambio < 0.0005;
    }

    onValoresChanged: {
        if (quieto && (valores ?? []).some(v => v > 0.002))
            quieto = false;
    }
    onDemoChanged: quieto = false

    // Curva suave (Catmull-Rom) por los niveles; lado = -1 arriba de la base, +1 abajo
    function curva(lado: real): var {
        const s = suaves;
        const pts = [];
        if (n < 2)
            return pts;
        const g = i => Math.max(0, Math.min(1, s[Math.max(0, Math.min(n - 1, i))] ?? 0));
        const base = dosLados ? centroY : (c.posicion === "arriba" ? bandaY : bandaY + bandaAlto);
        const dir = dosLados ? lado : (c.posicion === "arriba" ? 1 : -1);
        const sub = 3;
        pts.push(Qt.point(0, base + dir * g(0) * alcance));
        for (let i = 0; i < n - 1; i++) {
            for (let k = 0; k < sub; k++) {
                const t = k / sub;
                const p0 = g(i - 1), p1 = g(i), p2 = g(i + 1), p3 = g(i + 2);
                const t2 = t * t, t3 = t2 * t;
                let v = 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3);
                v = Math.max(0, Math.min(1, v));
                pts.push(Qt.point((i + t + 0.5) * paso, base + dir * v * alcance));
            }
        }
        pts.push(Qt.point((n - 0.5) * paso, base + dir * g(n - 1) * alcance));
        pts.push(Qt.point(width, base + dir * g(n - 1) * alcance));
        return pts;
    }

    // Polígono que se rellena: una cinta (forma «onda») o el área hasta la base («ondaRellena»)
    function poligono(lado: real): var {
        const arriba = curva(lado);
        if (arriba.length === 0)
            return [];
        if (c.forma === "onda") {
            const g = c.grosorLinea / 2;
            const ida = arriba.map(p => Qt.point(p.x, p.y - g));
            const vuelta = arriba.slice().reverse().map(p => Qt.point(p.x, p.y + g));
            return ida.concat(vuelta);
        }
        if (dosLados) {
            const espejo = curva(-lado).reverse();
            return arriba.concat(espejo);
        }
        const base = c.posicion === "arriba" ? bandaY : bandaY + bandaAlto;
        return arriba.concat([Qt.point(width, base), Qt.point(0, base)]);
    }

    FrameAnimation {
        running: root.visible && root.activo && root.width > 0 && !root.quieto
        onTriggered: root.avanzar(frameTime)
    }

    // El halo («resplandor») NO va aquí: lo dibuja quien usa este componente (EspectroResplandor),
    // FUERA de la capa que sirve de máscara al «cristal»; si no, el halo también se volvía vidrio y
    // desenfocaba todo el fondo alrededor.

    Item {
        id: contenido

        anchors.fill: parent
        opacity: root.c.opacidad

        // Barras, espejo y puntos
        Repeater {
            model: root.esOnda ? 0 : root.n

            Item {
                id: barra

                required property int index

                readonly property real v: root.suaves[index] ?? 0
                readonly property bool esPunto: root.c.forma === "puntos"
                readonly property real d: Math.max(2, root.anchoBarra)
                readonly property real largo: esPunto ? v * Math.max(0, root.alcance - d / 2) : Math.max(1, v * root.alcance)
                readonly property color tinte: root.colorEn(root.n > 1 ? index / (root.n - 1) : 0)

                x: index * root.paso + (root.paso - root.anchoBarra) / 2
                width: root.anchoBarra
                height: root.height

                Rectangle {
                    width: parent.width
                    height: barra.esPunto ? barra.d : (root.dosLados ? barra.largo * 2 : barra.largo)
                    y: {
                        if (barra.esPunto) {
                            if (root.dosLados)
                                return root.centroY - barra.largo - barra.d / 2;
                            return root.c.posicion === "arriba" ? root.bandaY + barra.largo : root.bandaY + root.bandaAlto - barra.largo - barra.d;
                        }
                        if (root.dosLados)
                            return root.centroY - barra.largo;
                        return root.c.posicion === "arriba" ? root.bandaY : root.bandaY + root.bandaAlto - barra.largo;
                    }
                    radius: Math.min(width, height) / 2 * root.c.redondeo
                    color: barra.tinte
                }

                // Segundo punto, en espejo (puntos con dos lados)
                Rectangle {
                    visible: barra.esPunto && root.dosLados
                    width: parent.width
                    height: barra.d
                    y: root.centroY + barra.largo - barra.d / 2
                    radius: Math.min(width, height) / 2 * root.c.redondeo
                    color: barra.tinte
                }
            }
        }

        // Onda (línea) y onda rellena
        Shape {
            anchors.fill: parent
            visible: root.esOnda
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeWidth: -1
                strokeColor: "transparent"
                fillGradient: gradiente

                PathPolyline {
                    path: root.esOnda ? root.poligono(-1) : []
                }
            }

            // En «onda» con dos lados, la línea de abajo va aparte (en «ondaRellena» ya está dentro)
            ShapePath {
                strokeWidth: -1
                strokeColor: "transparent"
                fillGradient: gradiente

                PathPolyline {
                    path: root.esOnda && root.dosLados && root.c.forma === "onda" ? root.poligono(1) : []
                }
            }
        }

        LinearGradient {
            id: gradiente

            x1: 0
            y1: 0
            x2: root.width
            y2: 0

            GradientStop {
                position: 0
                color: root.colorEn(0)
            }
            GradientStop {
                position: 1 / 6
                color: root.colorEn(1 / 6)
            }
            GradientStop {
                position: 2 / 6
                color: root.colorEn(2 / 6)
            }
            GradientStop {
                position: 3 / 6
                color: root.colorEn(3 / 6)
            }
            GradientStop {
                position: 4 / 6
                color: root.colorEn(4 / 6)
            }
            GradientStop {
                position: 5 / 6
                color: root.colorEn(5 / 6)
            }
            GradientStop {
                position: 1
                color: root.colorEn(1)
            }
        }
    }
}
