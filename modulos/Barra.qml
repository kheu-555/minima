import QtQuick
import Quickshell
import Quickshell.WindowManager
import qs.servicios
import qs.componentes

PanelWindow {
    id: barra
    required property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true }
    implicitWidth: Tema.barra
    color: Tema.papel

    readonly property var proyeccion: WindowManager.screenProjection(modelData)
    readonly property var espacios: proyeccion ? proyeccion.windowsets.filter(w => w.shouldDisplay).sort((a, b) => {
        const x = a.coordinates, y = b.coordinates
        for (let i = 0; i < Math.max(x.length, y.length); i++)
            if ((x[i] || 0) !== (y[i] || 0)) return (x[i] || 0) - (y[i] || 0)
        return a.name.localeCompare(b.name, undefined, { numeric: true })
    }) : []

    SystemClock { id: reloj; precision: SystemClock.Minutes }

    Bloque {
        id: inicio
        width: parent.width; height: width
        color: Tema.lila
        relleno: Tema.naranja
        activo: Estado.panel === "lanzador"
        onPulsado: Estado.alternar("lanzador", barra.modelData)
        Item {
            anchors.centerIn: parent
            width: 32; height: 32
            rotation: inicio.encima ? 90 : 0
            Behavior on rotation { NumberAnimation { duration: Tema.cortina; easing.type: Easing.InOutQuart } }
            Rectangle { width: 15; height: 15; topLeftRadius: 15; color: Tema.noche }
            Rectangle { x: 17; width: 15; height: 15; radius: 8; color: Tema.noche }
            Rectangle { y: 17; width: 15; height: 15; color: Tema.noche }
            Rectangle { x: 17; y: 17; width: 15; height: 15; bottomRightRadius: 15; color: Tema.noche }
        }
    }

    Column {
        anchors { top: inicio.bottom; topMargin: 22; horizontalCenter: parent.horizontalCenter }
        spacing: 8
        Repeater {
            model: ScriptModel { values: barra.espacios }
            Rectangle {
                id: punto
                required property var modelData
                readonly property bool activo: modelData?.active ?? false
                width: 20
                height: activo ? 48 : 20
                radius: 10
                color: modelData?.urgent || activo ? Tema.naranja : zona.containsMouse ? Tema.lila : Tema.texto
                Behavior on height { NumberAnimation { duration: Tema.gesto; easing.type: Easing.InOutCubic } }
                Behavior on color { ColorAnimation { duration: Tema.gesto } }
                MouseArea {
                    id: zona
                    anchors.fill: parent; anchors.margins: -4
                    hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: if (punto.modelData.canActivate) punto.modelData.activate()
                }
            }
        }
    }

    Column {
        anchors.bottom: parent.bottom
        width: parent.width

        Texto {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 20; height: implicitWidth
            id: fecha
            elide: Text.ElideNone
            text: Qt.locale("en_US").toString(reloj.date, "dddd MMM d").toUpperCase()
            font.pixelSize: 13; font.weight: Font.Bold; font.letterSpacing: 2
            transform: [ Rotation { angle: -90 }, Translate { y: fecha.implicitWidth } ]
        }
        Item { width: 1; height: 18 }
        Rectangle {
            width: parent.width; height: 96
            color: Tema.oscuro ? Tema.lila : Tema.noche
            Behavior on color { ColorAnimation { duration: Tema.gesto } }
            Column {
                anchors.centerIn: parent
                Repeater {
                    model: ["HH", "mm"]
                    Texto {
                        required property string modelData
                        required property int index
                        text: Qt.formatDateTime(reloj.date, modelData)
                        color: Tema.oscuro ? Tema.noche : index ? Tema.lila : Tema.crema
                        font.pixelSize: 32; font.weight: Font.Bold; lineHeight: 0.9
                    }
                }
            }
        }
        Bloque {
            id: rec
            width: parent.width
            height: Grabador.grabando ? width : 0
            visible: height > 0
            color: Tema.naranja
            relleno: Tema.noche
            onPulsado: Grabador.alternar(barra.modelData)
            Behavior on height { NumberAnimation { duration: Tema.gesto; easing.type: Easing.InOutCubic } }
            Column {
                anchors.centerIn: parent
                spacing: 6
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 22; height: 22; radius: 4
                    color: rec.encima ? Tema.naranja : Tema.noche
                }
                Texto {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Grabador.tiempo
                    color: rec.encima ? Tema.crema : Tema.noche
                    font.pixelSize: 13; font.weight: Font.Bold
                }
            }
        }
        Bloque {
            id: cuadro
            width: parent.width; height: width
            color: Tema.papel
            relleno: Tema.texto
            activo: Estado.panel === "fondos"
            onPulsado: Estado.alternar("fondos", barra.modelData)
            Row {
                anchors.centerIn: parent
                height: 32
                spacing: 3
                Repeater {
                    model: [{ a: 16, b: 30, c: Tema.naranja }, { a: 30, b: 18, c: Tema.lila }, { a: 22, b: 32, c: Tema.naranja }]
                    Rectangle {
                        required property var modelData
                        anchors.bottom: parent.bottom
                        width: 9; radius: 4.5
                        height: cuadro.encima ? modelData.b : modelData.a
                        color: modelData.c
                        Behavior on height { NumberAnimation { duration: Tema.gesto; easing.type: Easing.InOutCubic } }
                    }
                }
            }
        }
        Bloque {
            id: campana
            width: parent.width; height: width
            color: Tema.lila
            activo: Estado.panel === "avisos"
            onPulsado: Estado.alternar("avisos", barra.modelData)
            Rectangle {
                anchors.centerIn: parent
                width: 34; height: 34; radius: 17
                color: campana.encima ? Tema.papel : Tema.noche
                Texto {
                    anchors.centerIn: parent
                    text: Avisos.noMolestar ? "z" : Math.min(99, Avisos.historial.length)
                    color: campana.encima ? Tema.texto : Tema.crema
                    font.weight: Font.Bold
                }
            }
        }
        Bloque {
            id: tuerca
            width: parent.width; height: width
            color: Tema.naranja
            activo: Estado.panel === "ajustes"
            onPulsado: Estado.alternar("ajustes", barra.modelData)
            Column {
                anchors.centerIn: parent
                spacing: 8
                Repeater {
                    model: [0.2, 0.75]
                    Rectangle {
                        required property real modelData
                        width: 34; height: 6; radius: 3
                        color: tuerca.encima ? Tema.papel : Tema.noche
                        Rectangle {
                            width: 12; height: 12; radius: 6; y: -3
                            color: parent.color
                            x: (parent.width - width) * (tuerca.encima ? 1 - parent.modelData : parent.modelData)
                            Behavior on x { NumberAnimation { duration: Tema.gesto; easing.type: Easing.InOutCubic } }
                        }
                    }
                }
            }
        }
    }
}
