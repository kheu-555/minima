

import QtQuick
import qs.servicios

Item {
    id: raiz
    property bool abierta: false
    property color capa1: Tema.naranja
    property color capa2: Tema.lila
    property color fondo: Tema.papel
    property real origenX: 0
    property real origenY: 1
    property string barrido: "izquierda"
    property int duracion: Tema.cortina
    property bool inmediato: false
    default property alias contenido: lienzo.data

    property real t: abierta ? 1 : 0
    Behavior on t { enabled: !raiz.inmediato; NumberAnimation { duration: raiz.duracion } }

    function tramo(a, b) {
        const x = Math.max(0, Math.min(1, (t - a) / (b - a)))
        return x < 0.5 ? 8 * x * x * x * x : 1 - Math.pow(-2 * x + 2, 4) / 2
    }

    visible: t > 0
    clip: true

    component Onda: Disco {
        property real avance: 0
        r: Math.sqrt(raiz.width * raiz.width + raiz.height * raiz.height) * avance
        cx: raiz.width * raiz.origenX
        cy: raiz.height * raiz.origenY
    }
    Onda { color: raiz.capa1; avance: raiz.tramo(0.0, 0.62) }
    Onda { color: raiz.capa2; avance: raiz.tramo(0.12, 0.76) }

    Item {
        id: cara
        readonly property real p: raiz.tramo(0.28, 0.9)
        clip: true
        width: raiz.barrido === "abajo" ? raiz.width : raiz.width * p
        height: raiz.barrido === "abajo" ? raiz.height * p : raiz.height
        x: raiz.barrido === "derecha" ? raiz.width - width : 0
        y: raiz.barrido === "abajo" ? raiz.height - height : 0

        Rectangle {
            id: lienzo
            x: -cara.x
            y: -cara.y
            width: raiz.width
            height: raiz.height
            color: raiz.fondo
            MouseArea { anchors.fill: parent; z: -1 }
        }
    }
}
