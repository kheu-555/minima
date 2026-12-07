import QtQuick
import Quickshell
import qs.servicios
import qs.componentes

Ventana {
    id: ventana
    nombre: "avisos"
    cortina: telon
    onAbiertaChanged: if (abierta) Avisos.emergentes = []

    Cortina {
        id: telon
        abierta: ventana.abierta
        capa1: Tema.lila
        capa2: Tema.naranja
        origenX: 1; origenY: 0
        barrido: "derecha"
        width: Math.min(440, ventana.width)
        height: ventana.height
        x: ventana.width - width

        Sube {
            id: titulo
            x: 28; y: 30; width: parent.width - 56
            avance: telon.tramo(0.5, 0.92)
            Texto { text: "NOTIFICATIONS"; font.pixelSize: 44; font.weight: Font.Bold }
        }
        Rectangle {
            id: linea
            anchors { top: titulo.bottom; topMargin: 14; left: titulo.left }
            width: titulo.width * telon.tramo(0.55, 1); height: 6
            color: Tema.texto
        }
        ListView {
            id: lista
            anchors { top: linea.bottom; topMargin: 16; bottom: limpiar.top; bottomMargin: 12; left: titulo.left; right: titulo.right }
            clip: true; spacing: 16
            boundsBehavior: Flickable.StopAtBounds
            model: ScriptModel { values: Avisos.apps }
            add: Transition { NumberAnimation { property: "x"; from: 440; to: 0; duration: Tema.gesto; easing.type: Easing.OutCubic } }
            remove: Transition { NumberAnimation { property: "opacity"; to: 0; duration: Tema.gesto / 2 } }
            displaced: Transition { NumberAnimation { properties: "x,y"; to: undefined; duration: Tema.gesto; easing.type: Easing.InOutCubic } }
            delegate: Item {
                id: grupo
                required property string modelData
                readonly property var avisos: Avisos.deApp(modelData)
                readonly property bool varios: avisos.length > 1
                readonly property bool abierto: !varios || !!Avisos.abiertos[modelData]
                width: lista.width
                height: cabecera.height + 8 + cuerpo.height

                Item {
                    id: cabecera
                    width: parent.width; height: 30
                    MouseArea {
                        anchors.fill: parent
                        enabled: grupo.varios
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Avisos.alternarGrupo(grupo.modelData)
                    }
                    Texto {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 120
                        text: grupo.modelData.toUpperCase()
                        font.pixelSize: 13; font.weight: Font.Bold; font.letterSpacing: 2
                    }
                    Rectangle {
                        visible: grupo.varios
                        anchors { right: quitar.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        height: 24; width: cuenta.implicitWidth + 24; radius: 12
                        color: grupo.abierto ? Tema.noche : Tema.lila
                        Behavior on color { ColorAnimation { duration: Tema.gesto } }
                        Texto {
                            id: cuenta
                            anchors.centerIn: parent
                            text: grupo.avisos.length + (grupo.abierto ? "  ▴" : "  ▾")
                            color: grupo.abierto ? Tema.crema : Tema.noche
                            font.pixelSize: 12; font.weight: Font.Bold
                        }
                    }
                    Bloque {
                        id: quitar
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        width: 24; height: 24; radius: 12
                        relleno: Tema.naranja
                        onPulsado: Avisos.limpiarApp(grupo.modelData)
                        Texto { anchors.centerIn: parent; text: "×"; font.pixelSize: 16; color: quitar.encima ? Tema.noche : Tema.texto }
                    }
                }
                Item {
                    id: cuerpo
                    y: cabecera.height + 8
                    width: parent.width
                    height: pila.implicitHeight
                    clip: true
                    Behavior on height { NumberAnimation { duration: Tema.gesto; easing.type: Easing.InOutCubic } }
                    Column {
                        id: pila
                        width: parent.width
                        spacing: 8
                        Repeater {
                            model: grupo.avisos
                            Item {
                                id: pista
                                required property var modelData
                                required property int index
                                width: pila.width
                                height: grupo.abierto || index === 0 ? fila.height : 0
                                visible: height > 0.5
                                Behavior on height { NumberAnimation { duration: Tema.gesto; easing.type: Easing.InOutCubic } }
                                Rectangle {
                                    id: fila
                                    width: parent.width; height: t.implicitHeight
                                    color: Tema.papel
                                    border.color: Tema.texto; border.width: 2
                                    opacity: 1 - Math.min(1, Math.abs(x) / width) * 0.85
                                    Tarjeta { id: t; width: parent.width; aviso: pista.modelData }
                                    DragHandler {
                                        id: arrastre
                                        yAxis.enabled: false
                                        onActiveChanged: {
                                            if (active) { vuelta.stop(); return }
                                            if (Math.abs(fila.x) > fila.width * 0.33) {
                                                salida.to = fila.x > 0 ? fila.width * 1.15 : -fila.width * 1.15
                                                salida.start()
                                            } else vuelta.start()
                                        }
                                    }
                                    NumberAnimation { id: vuelta; target: fila; property: "x"; to: 0; duration: Tema.gesto; easing.type: Easing.OutCubic }
                                    SequentialAnimation {
                                        id: salida
                                        property real to: 0
                                        NumberAnimation { target: fila; property: "x"; to: salida.to; duration: Tema.gesto * 0.7; easing.type: Easing.InCubic }
                                        ScriptAction { script: pista.modelData.dismiss() }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        Column {
            anchors.centerIn: lista
            visible: lista.count === 0
            spacing: 14
            Rectangle { width: 110; height: 110; radius: 55; color: Tema.lila; anchors.horizontalCenter: parent.horizontalCenter }
            Texto { text: "All quiet."; font.pixelSize: 20; font.weight: Font.Bold }
        }
        Bloque {
            id: limpiar
            anchors { bottom: parent.bottom; left: parent.left; right: parent.right }
            height: 68
            color: Tema.naranja
            onPulsado: Avisos.limpiar()
            Texto {
                anchors.centerIn: parent
                text: "CLEAR ALL"
                color: limpiar.encima ? Tema.papel : Tema.noche
                font.weight: Font.Bold; font.letterSpacing: 2
            }
        }
    }
}
