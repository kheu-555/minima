
import QtQuick

Item {
    id: raiz
    property real avance: 1
    property bool desdeArriba: false
    default property alias contenido: dentro.data
    implicitHeight: dentro.childrenRect.height
    clip: true
    Item {
        id: dentro
        width: raiz.width
        height: raiz.implicitHeight
        y: (raiz.desdeArriba ? -1 : 1) * (1 - raiz.avance) * raiz.implicitHeight
    }
}
