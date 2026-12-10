

import QtQuick
import qs.servicios

Item {
    id: raiz
    property color tinta
    property real avance: 0
    property real escala: 1
    property string titulo
    property string grande
    property string detalle
    property var filas: []

    readonly property real margen: 24 * escala
    readonly property real ancho: width - 2 * margen
    readonly property real inicioFilas: height * 0.43
    readonly property real altoFila: (height - inicioFilas - margen) / Math.max(1, filas.length)

    component Linea: Text {
        property int orden: 0
        readonly property real k: Math.max(0, Math.min(1, raiz.avance * 1.8 - orden * 0.11))
        x: raiz.margen
        width: raiz.ancho
        color: raiz.tinta
        opacity: k
        transform: Translate { y: (1 - k) * 36 * raiz.escala }
        font.family: Tema.fuente; font.weight: Font.Bold
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }

    Linea {
        id: cabecera
        orden: 0; y: 34 * raiz.escala
        text: raiz.titulo.toUpperCase()
        font.pixelSize: 24 * raiz.escala; font.letterSpacing: 5
        fontSizeMode: Text.HorizontalFit; minimumPixelSize: 12
    }
    Linea {
        orden: 1
        anchors { top: cabecera.bottom; topMargin: 14 * raiz.escala }
        height: raiz.height * 0.22
        text: raiz.grande
        font.pixelSize: 132 * raiz.escala; lineHeight: 0.9
        fontSizeMode: Text.Fit; minimumPixelSize: 26 * raiz.escala
        wrapMode: Text.WordWrap; maximumLineCount: 8
        verticalAlignment: Text.AlignVCenter
    }
    Linea {
        orden: 2
        y: raiz.height * 0.34
        height: raiz.inicioFilas - y - 8 * raiz.escala
        text: raiz.detalle
        font.pixelSize: 32 * raiz.escala; lineHeight: 0.95
        fontSizeMode: Text.Fit; minimumPixelSize: 13 * raiz.escala
        wrapMode: Text.WordWrap; maximumLineCount: 8
    }
    Repeater {
        model: raiz.filas.length
        Item {
            id: fila
            required property int index
            readonly property var dato: raiz.filas[index] || ({ n: "", v: "" })
            y: raiz.inicioFilas + index * raiz.altoFila
            width: raiz.width
            height: raiz.altoFila
            Rectangle {
                x: raiz.margen
                width: raiz.ancho * nombre.k
                height: Math.max(2, 3 * raiz.escala)
                color: raiz.tinta
                opacity: 0.3
            }
            Linea {
                id: nombre
                orden: 3 + fila.index; y: 14 * raiz.escala
                text: fila.dato.n
                font.pixelSize: 24 * raiz.escala; font.weight: Font.Medium
                fontSizeMode: Text.HorizontalFit; minimumPixelSize: 11
            }
            Linea {
                orden: 3 + fila.index
                anchors { top: nombre.bottom; bottom: parent.bottom; bottomMargin: 8 * raiz.escala }
                text: fila.dato.v
                font.pixelSize: 72 * raiz.escala; lineHeight: 0.92
                fontSizeMode: Text.Fit; minimumPixelSize: 18 * raiz.escala
                wrapMode: Text.WordWrap; maximumLineCount: 8
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
