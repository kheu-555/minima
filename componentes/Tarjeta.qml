
import QtQuick
import Quickshell.Services.Notifications
import qs.servicios

Item {
    id: raiz
    required property var aviso
    readonly property bool critico: aviso?.urgency === NotificationUrgency.Critical
    implicitHeight: columna.implicitHeight + 32

    Rectangle { width: 12; height: parent.height; color: raiz.critico ? Tema.naranja : Tema.lila }

    Column {
        id: columna
        x: 28; y: 16; width: parent.width - 80
        spacing: 4
        Texto {
            width: parent.width
            text: ((raiz.critico ? "URGENT · " : "") + (raiz.aviso?.appName || "Notice")).toUpperCase()
            font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 1.5
        }
        Texto {
            width: parent.width
            text: raiz.aviso?.summary ?? ""
            font.pixelSize: 18; font.weight: Font.Bold
            wrapMode: Text.Wrap; maximumLineCount: 2
        }
        Texto {
            width: parent.width
            visible: text !== ""
            text: (raiz.aviso?.body ?? "").replace(/<[^>]*>/g, "")
            wrapMode: Text.Wrap; maximumLineCount: 4
        }
        Flow {
            width: parent.width; spacing: 6; topPadding: 6
            visible: (raiz.aviso?.actions.length ?? 0) > 0
            Repeater {
                model: raiz.aviso?.actions ?? []
                Bloque {
                    id: accion
                    required property var modelData
                    width: etiqueta.width + 24; height: 32
                    border.color: Tema.texto; border.width: 2
                    onPulsado: modelData.invoke()
                    Texto {
                        id: etiqueta
                        anchors.centerIn: parent
                        width: Math.min(implicitWidth, 160)
                        text: accion.modelData?.text ?? ""
                        color: accion.encima ? Tema.papel : Tema.texto
                        font.pixelSize: 13; font.weight: Font.Bold
                    }
                }
            }
        }
    }
    Bloque {
        id: equis
        anchors { right: parent.right; top: parent.top; margins: 10 }
        width: 30; height: 30; radius: 15
        relleno: Tema.naranja
        onPulsado: raiz.aviso.dismiss()
        Texto { anchors.centerIn: parent; text: "×"; font.pixelSize: 20; color: equis.encima ? Tema.noche : Tema.texto }
    }
}
