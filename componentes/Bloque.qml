
import QtQuick
import qs.servicios

Rectangle {
    id: raiz
    property color relleno: Tema.texto
    property bool activo: false
    property bool resaltado: false
    readonly property bool encima: raton.containsMouse || activo || resaltado || activeFocus

    property color realce: "transparent"
    readonly property bool realzado: realce.a > 0 && activo && raton.containsMouse
    property color tinta: realzado ? Tema.noche : encima ? Tema.papel : Tema.texto
    Behavior on tinta { ColorAnimation { duration: Tema.gesto / 2 } }
    default property alias contenido: caja.data
    signal pulsado()

    clip: true
    color: Tema.papel
    activeFocusOnTab: true
    Keys.onReturnPressed: pulsado()
    Keys.onSpacePressed: pulsado()

    Rectangle {
        readonly property real maximo: 2.1 * Math.sqrt(raiz.width * raiz.width + raiz.height * raiz.height)
        width: raiz.encima ? maximo : 0
        height: width
        radius: width / 2
        x: -width / 2
        y: raiz.height - height / 2
        color: raiz.relleno
        Behavior on width { NumberAnimation { duration: Tema.gesto; easing.type: Easing.InOutCubic } }
    }
    Rectangle {
        readonly property real maximo: 2.1 * Math.sqrt(raiz.width * raiz.width + raiz.height * raiz.height)
        visible: width > 0
        width: raiz.realzado ? maximo : 0
        height: width
        radius: width / 2
        x: -width / 2
        y: raiz.height - height / 2
        color: raiz.realce
        Behavior on width { NumberAnimation { duration: Tema.gesto; easing.type: Easing.InOutCubic } }
    }
    Item {
        id: caja
        anchors.fill: parent
        scale: raton.pressed ? 0.95 : 1
        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
    }
    MouseArea {
        id: raton
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: raiz.pulsado()
    }
}
