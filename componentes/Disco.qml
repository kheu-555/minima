
import QtQuick
import QtQuick.Shapes

Shape {
    id: raiz
    property real cx
    property real cy
    property real r
    property color color
    x: cx - r
    y: cy - r
    width: 2 * r
    height: 2 * r
    visible: r > 0.5
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
        strokeWidth: -1
        strokeColor: "transparent"
        fillColor: raiz.color
        PathAngleArc { centerX: raiz.r; centerY: raiz.r; radiusX: raiz.r; radiusY: raiz.r; startAngle: 0; sweepAngle: 360 }
    }
}
