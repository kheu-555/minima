

import QtQuick
import Quickshell.Widgets
import qs.servicios

Item {
    id: raiz
    property string ruta: ""
    property int margen: 0
    property bool activo: false
    property bool conEsfera: true
    property bool conBarras: true
    property var bandas: []
    property color color1: Tema.naranja
    property color color2: Tema.lila

    readonly property real d: Math.min(width - margen, height) * 0.26
    readonly property real cx: margen + (width - margen) * 0.2
    readonly property real cy: height * 0.48
    property real k: activo && conEsfera ? 1 : 0
    Behavior on k { NumberAnimation { duration: 1100; easing.type: Easing.InOutCubic } }
    property real kb: activo && conBarras ? 1 : 0
    Behavior on kb { NumberAnimation { duration: 1100; easing.type: Easing.InOutCubic } }
    readonly property real graves: activo && conEsfera && bandas.length ? (bandas[0] + bandas[1] + bandas[2] + bandas[3]) / 4 : 0

    Item {
        id: lente
        x: raiz.cx - raiz.d / 2; y: raiz.cy - raiz.d / 2
        width: raiz.d; height: raiz.d
        scale: raiz.k * (1 + raiz.graves * 0.08)
        visible: raiz.k > 0.01
        Behavior on scale { NumberAnimation { duration: 90 } }

        Repeater {
            model: 48
            Item {
                id: rayo
                required property int index
                readonly property real valor: raiz.bandas[index < 24 ? index : 47 - index] || 0
                readonly property real radio: lente.width / 2
                x: lente.width / 2; y: lente.height / 2
                rotation: 3.75 + index * 7.5
                Rectangle {
                    width: rayo.radio * 0.095
                    height: raiz.k * (width + rayo.valor * rayo.radio * 0.6)
                    x: -width / 2
                    y: rayo.radio * 1.1
                    radius: width / 2
                    color: index % 2 ? raiz.color1 : raiz.color2
                    antialiasing: true
                }
            }
        }
        ClippingRectangle {
            anchors.fill: parent
            radius: width / 2
            color: raiz.color2
            Item {
                x: -(raiz.cx - raiz.d / 2); y: -(raiz.cy - raiz.d / 2)
                width: raiz.width; height: raiz.height
                transform: Scale { origin.x: raiz.cx; origin.y: raiz.cy; xScale: 1.7; yScale: 1.7 }
                Image {
                    anchors.fill: parent
                    source: Fondos.url(raiz.ruta)
                    sourceSize: Qt.size(raiz.width, raiz.height)
                    fillMode: Image.PreserveAspectCrop
                    autoTransform: true
                    asynchronous: true
                }
            }
            Rectangle { anchors.fill: parent; radius: width / 2; color: raiz.color2; opacity: 0.14 }
        }
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: "transparent"
            border.width: Math.max(4, raiz.d * 0.03)
            border.color: raiz.color1
            antialiasing: true
        }
    }

    Row {
        id: fila
        readonly property real hueco: 6
        x: raiz.margen + 48
        width: raiz.width - raiz.margen - 96
        anchors.bottom: parent.bottom
        height: raiz.height * 0.2
        spacing: hueco
        visible: raiz.kb > 0.01
        Repeater {
            model: 24
            Rectangle {
                required property int index
                readonly property real v: raiz.bandas[index] || 0
                width: (fila.width - fila.spacing * 23) / 24
                height: raiz.kb * (width + v * fila.height * 0.95)
                anchors.bottom: parent.bottom
                radius: width / 2
                topLeftRadius: width / 2; topRightRadius: width / 2
                bottomLeftRadius: 0; bottomRightRadius: 0
                color: Qt.tint(raiz.color2, Qt.alpha(raiz.color1, index / 23))
                opacity: 0.88
                Behavior on height { NumberAnimation { duration: 70 } }
            }
        }
    }
}
