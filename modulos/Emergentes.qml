import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.servicios
import qs.componentes

PanelWindow {
    id: ventana
    visible: Avisos.emergentes.length > 0 && Estado.panel !== "avisos"
    anchors { top: true; bottom: true; right: true }
    implicitWidth: 400
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "minima-emergentes"
    mask: Region { width: ventana.width; height: lista.height + 24 }

    Column {
        id: lista
        x: 14; y: 14; width: parent.width - 28
        spacing: 10
        move: Transition { NumberAnimation { property: "y"; duration: Tema.gesto; easing.type: Easing.InOutCubic } }

        Repeater {
            model: ScriptModel { values: Avisos.emergentes }

            Item {
                id: hueco
                required property var modelData
                width: lista.width
                height: tarjeta.implicitHeight

                Cortina {
                    id: telon
                    anchors.fill: parent
                    origenX: 1; origenY: 0
                    barrido: "derecha"
                    onTChanged: if (t === 0 && !abierta) Avisos.ocultar(hueco.modelData)
                    Component.onCompleted: abierta = true
                    Tarjeta { id: tarjeta; width: parent.width; aviso: hueco.modelData }
                    Rectangle { width: tarjeta.width; height: tarjeta.implicitHeight; color: "transparent"; border { width: 2; color: Tema.texto } }
                }
                HoverHandler { id: cursor }
                Timer {
                    readonly property real pedido: hueco.modelData?.expireTimeout ?? -1

                    running: telon.abierta && !cursor.hovered && !tarjeta.critico
                    interval: pedido > 100 ? pedido : pedido > 0 ? pedido * 1000 : 5500
                    onTriggered: telon.abierta = false
                }
            }
        }
    }
}
