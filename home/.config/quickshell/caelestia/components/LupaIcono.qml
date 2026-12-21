import QtQuick
import qs.services

// Efecto lupa de macOS (owl-nest, 2026-12-20). Se pone DENTRO de un icono de la barra: el icono crece
// cuando el ratón pasa cerca, y sus vecinos un poco menos (campana gaussiana según la distancia),
// como en el Dock de macOS. Solo con `estilo-animaciones macos`; si no, no toca nada.
// La posición del ratón la publica Bar.qml en EstiloAnim (lupaY, lupaActiva, lupaVentana).
Item {
    id: lupa

    property real maximo: 1.3   // tamaño del icono justo bajo el ratón
    property real radio: 28     // px: a esta distancia el aumento ya es un tercio

    // Normalmente el icono que la contiene; se puede indicar otro (cuando no puede ser su hija)
    property Item objetivo: parent
    readonly property bool encendida: EstiloAnim.macos && objetivo !== null

    readonly property real factor: {
        if (!encendida || !EstiloAnim.lupaActiva || !objetivo.visible)
            return 1;
        if (EstiloAnim.lupaVentana !== objetivo.Window.window)
            return 1;
        const centro = objetivo.mapToItem(null, 0, objetivo.height / 2).y;
        const d = (centro - EstiloAnim.lupaY) / radio;
        return 1 + (maximo - 1) * Math.exp(-d * d);
    }

    // Suaviza el seguimiento para que no tiemble al mover el ratón
    property real suave: factor

    Behavior on suave {
        NumberAnimation {
            duration: 160
            easing.type: Easing.OutCubic
        }
    }

    Binding {
        target: lupa.objetivo
        property: "scale"
        value: lupa.suave
        when: lupa.encendida
    }
}
