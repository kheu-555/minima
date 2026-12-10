
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.servicios
import qs.componentes

Variants {
    model: Quickshell.screens
    PanelWindow {
        id: ventana
        required property var modelData
        screen: modelData
        visible: telon.t > 0
        color: "transparent"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "minima-transicion"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        Cortina {
            id: telon
            anchors.fill: parent
            abierta: Energia.cubriendo
            inmediato: Energia.inmediato
            duracion: Energia.duracion
            capa1: Tema.naranja
            capa2: Tema.lila
            fondo: Fondos.franjas ? Fondos.franjaActual.fondo : Fondos.actual.fondo
            origenX: Energia.origenX
            origenY: Energia.origenY
            barrido: "abajo"
        }
    }
}
