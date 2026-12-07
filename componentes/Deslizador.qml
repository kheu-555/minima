import QtQuick
import qs.servicios

Rectangle {
    id: raiz
    property string titulo
    property real valor: 0
    property bool disponible: true
    property color relleno: Tema.lila

    property bool desplegable: false
    property bool desplegado: false
    signal movido(real v)
    signal pulsado()

    height: 92
    color: Tema.papel
    border.color: Tema.texto
    border.width: 2
    activeFocusOnTab: disponible
    Keys.onLeftPressed: movido(Math.max(0, valor - 0.05))
    Keys.onRightPressed: movido(Math.min(1, valor + 0.05))
    Keys.onReturnPressed: if (desplegable) pulsado()
    Keys.onSpacePressed: if (desplegable) pulsado()

    Rectangle {
        id: barra
        x: 2; y: 2
        height: parent.height - 4
        width: (parent.width - 4) * (raiz.disponible ? Math.max(0, Math.min(1, raiz.valor)) : 0)
        color: raiz.relleno
        Behavior on width { NumberAnimation { duration: raton.arrastrando && raton.pressed ? 90 : Tema.gesto; easing.type: Easing.OutCubic } }
        Rectangle {
            width: 28; height: parent.height; radius: 14
            x: parent.width - 14
            visible: parent.width > 14 && parent.width < raiz.width - 20
            color: parent.color
        }
    }
    component Rotulos: Item {
        property color tono
        width: raiz.width; height: raiz.height
        Texto {
            id: nombre
            x: 18; anchors.verticalCenter: parent.verticalCenter
            text: raiz.titulo; color: parent.tono
            font.pixelSize: 18; font.weight: Font.Bold
        }
        Item {
            id: flecha
            visible: raiz.desplegable
            x: nombre.x + nombre.width + 12
            anchors.verticalCenter: parent.verticalCenter
            width: 16; height: 16
            rotation: raiz.desplegado ? 180 : 0
            Behavior on rotation { NumberAnimation { duration: Tema.gesto; easing.type: Easing.InOutCubic } }
            Repeater {
                model: 2
                Rectangle {
                    required property int index
                    x: index ? 5.5 : 0.5; y: 6.5
                    width: 10; height: 3; radius: 1.5
                    rotation: index ? -42 : 42
                    color: flecha.parent.tono
                    antialiasing: true
                }
            }
        }
        Texto {
            anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
            text: raiz.disponible ? Math.round(raiz.valor * 100) : "—"; color: parent.tono
            font.pixelSize: 34; font.weight: Font.Bold
        }
    }
    Rotulos { tono: Tema.texto }
    Item {
        width: barra.x + barra.width; height: raiz.height
        clip: true
        Rotulos { tono: Tema.noche }
    }
    Rectangle {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 6; color: Tema.texto
        visible: raiz.activeFocus
    }
    MouseArea {
        id: raton
        property real inicio: 0
        property bool arrastrando: false
        anchors.fill: parent
        enabled: raiz.disponible || raiz.desplegable
        cursorShape: Qt.PointingHandCursor
        function aplicar(x) { if (raiz.disponible) raiz.movido(Math.max(0, Math.min(1, x / width))) }
        onPressed: e => {
            inicio = e.x
            arrastrando = !raiz.desplegable
            if (arrastrando) aplicar(e.x)
        }
        onPositionChanged: e => {
            if (!pressed) return
            if (!arrastrando && Math.abs(e.x - inicio) > 8) arrastrando = true
            if (arrastrando) aplicar(e.x)
        }
        onReleased: if (!arrastrando && containsMouse) raiz.pulsado()
        hoverEnabled: raiz.desplegable
        onWheel: e => { if (raiz.disponible) raiz.movido(Math.max(0, Math.min(1, raiz.valor + (e.angleDelta.y > 0 ? 0.05 : -0.05)))) }
    }
}
