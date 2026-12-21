import QtQuick
import QtQuick.Effects
import qs.services

// Halo difuminado del espectro (opción «resplandor», owl-nest). Se pone DETRÁS de la capa que
// contiene el Dibujo y la usa de fuente; así el «cristal» (que usa esa misma capa como máscara)
// queda solo bajo las formas.
MultiEffect {
    visible: Espectro.cfg.resplandor
    blurEnabled: true
    blur: 1
    blurMax: 48
    brightness: 0.12
    opacity: 0.85
}
