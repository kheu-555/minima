
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.servicios
import qs.componentes

Ventana {
    id: ventana
    nombre: "fondos"
    cortina: telon
    onAbiertaChanged: if (abierta) { Fondos.explorar(); ruta.text = Fondos.carpeta }

    Cortina {
        id: telon
        abierta: ventana.abierta
        capa1: Fondos.paletas[Fondos.paleta].columnas[1]
        capa2: Fondos.paletas[Fondos.paleta].columnas[2]
        width: Math.min(660, ventana.width)
        height: ventana.height

        Sube {
            id: titulo
            x: 32; y: 30; width: parent.width - 64
            avance: telon.tramo(0.5, 0.92)
            Texto { text: "WALLPAPERS"; font.pixelSize: 44; font.weight: Font.Bold }
        }
        TextInput {
            id: ruta
            anchors { top: titulo.bottom; topMargin: 14; left: titulo.left; right: titulo.right }
            color: Tema.texto
            selectionColor: Tema.lila
            selectedTextColor: Tema.noche
            font.family: Tema.fuente; font.pixelSize: 17
            clip: true
            activeFocusOnTab: true
            selectByMouse: true
            onAccepted: Fondos.cambiarCarpeta(text)
            Connections { target: Fondos; function onCarpetaChanged() { ruta.text = Fondos.carpeta } }
        }
        Rectangle {
            id: linea
            anchors { top: ruta.bottom; topMargin: 8; left: titulo.left }
            width: titulo.width * telon.tramo(0.55, 1); height: 6
            color: Tema.texto
        }

        GridView {
            id: rejilla
            anchors { top: linea.bottom; topMargin: 20; left: titulo.left; right: titulo.right; bottom: parent.bottom; bottomMargin: 24; rightMargin: -8 }
            clip: true
            readonly property int columnas: width < 450 ? 2 : 3
            cellWidth: Math.floor(width / columnas)
            cellHeight: Math.round(cellWidth * 0.68)
            boundsBehavior: Flickable.StopAtBounds

            model: [""].concat(Fondos.imagenes)
            keyNavigationEnabled: true
            activeFocusOnTab: true
            Keys.onReturnPressed: Fondos.usar(model[currentIndex])

            delegate: Item {
                id: celda
                required property string modelData
                required property int index
                readonly property bool puesta: Fondos.imagen === modelData
                readonly property bool marcada: zona.containsMouse || (rejilla.activeFocus && GridView.isCurrentItem)
                readonly property real entrada: telon.tramo(0.42 + Math.min(index, 11) * 0.025, 0.74 + Math.min(index, 11) * 0.023)
                width: rejilla.cellWidth; height: rejilla.cellHeight

                Item {
                    width: parent.width - 8; height: parent.height - 8
                    clip: true
                    ClippingRectangle {
                        width: parent.width; height: parent.height
                        y: (1 - celda.entrada) * height
                        radius: celda.puesta ? 28 : 0
                        color: Tema.lila
                        Behavior on radius { NumberAnimation { duration: Tema.gesto; easing.type: Easing.InOutCubic } }

                        Item {
                            anchors.fill: parent
                            scale: zona.pressed ? 0.96 : celda.marcada ? 1.08 : 1
                            Behavior on scale { NumberAnimation { duration: Tema.gesto; easing.type: Easing.OutCubic } }
                            Image {
                                anchors.fill: parent
                                visible: celda.modelData !== ""
                                source: Fondos.url(celda.modelData)
                                sourceSize.width: 400
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                autoTransform: true
                            }
                            Item {
                                id: mini
                                anchors.fill: parent
                                visible: celda.modelData === ""
                                readonly property var p: Fondos.paletas[Fondos.paleta]
                                Rectangle { anchors.fill: parent; color: mini.p.fondo }
                                Repeater {
                                    model: 5
                                    Rectangle {
                                        required property int index
                                        width: mini.width * 0.11
                                        height: mini.height * mini.p.alturas[index]
                                        x: mini.width * (0.34 + index * 0.132)
                                        y: mini.height - height
                                        topLeftRadius: width / 2; topRightRadius: width / 2
                                        color: mini.p.columnas[index]
                                    }
                                }
                            }
                        }
                        Rectangle {
                            anchors { top: parent.top; right: parent.right; margins: 10 }
                            width: 28; height: 28; radius: 14
                            color: Tema.papel
                            scale: celda.puesta ? 1 : 0
                            Behavior on scale { NumberAnimation { duration: Tema.gesto; easing.type: Easing.OutBack } }
                            Rectangle { anchors.centerIn: parent; width: 12; height: 12; radius: 6; color: Tema.texto }
                        }
                        MouseArea {
                            id: zona
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { rejilla.currentIndex = celda.index; Fondos.usar(celda.modelData) }
                        }
                    }
                }
            }
        }
        Texto {
            anchors { bottom: parent.bottom; bottomMargin: 40; left: titulo.left; right: titulo.right }
            visible: Fondos.imagenes.length === 0
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: Fondos.buscando ? "Looking for images…" : "No images found in this folder. Type another path above and press Enter."
        }
    }
}
