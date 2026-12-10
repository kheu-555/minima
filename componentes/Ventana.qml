
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.servicios

PanelWindow {
    id: ventana
    required property string nombre
    required property Item cortina
    readonly property bool abierta: Estado.panel === nombre
    default property alias contenido: foco.data

    screen: Estado.pantalla
    visible: abierta || cortina.t > 0
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "minima-" + nombre
    WlrLayershell.keyboardFocus: abierta ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region { item: ventana.abierta ? foco : null }

    FocusScope {
        id: foco
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Estado.cerrar()
        MouseArea { anchors.fill: parent; z: -1; onClicked: Estado.cerrar() }
    }
}
