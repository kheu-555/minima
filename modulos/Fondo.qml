import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import qs.servicios
import qs.componentes

PanelWindow {
    id: ventana
    required property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "minima-fondo"
    color: Fondos.franjas ? Fondos.franjaActual.fondo : Fondos.paletas[Fondos.paleta].fondo

    property string puesta: ""
    property var frente: null
    property var entrante: null
    property var saliente: null

    function sincronizar() {
        const quiero = Fondos.imagen
        if (revelar.running) return
        if (entrante) {
            if (entrante.ruta === quiero) return
            entrante.ruta = ""; entrante = null
        }
        if (quiero === puesta) return
        if (quiero === "") {
            saliente = frente
            frente = null
            animar(saliente, 1, 0)
            return
        }
        const libre = frente === uno ? dos : uno
        libre.avance = 0
        libre.z = 2
        if (frente) frente.z = 1
        entrante = libre
        libre.ruta = quiero
        revisar(libre)
    }
    function revisar(capa) {
        if (capa !== entrante || revelar.running) return
        if (capa.estado === Image.Ready) animar(capa, 0, 1)
        else if (capa.estado === Image.Error) {
            capa.ruta = ""; entrante = null
            Fondos.usar(puesta)
        }
    }
    function animar(capa, desde, hasta) {
        revelar.target = capa
        revelar.from = desde
        revelar.to = hasta
        revelar.start()
    }
    NumberAnimation {
        id: revelar
        property: "avance"
        duration: 1400 * Tema.ritmo
        onFinished: Qt.callLater(ventana.terminar)
    }
    function terminar() {
        if (entrante) {
            if (frente) frente.ruta = ""
            frente = entrante
            puesta = entrante.ruta
            entrante = null
        } else if (saliente) {
            saliente.ruta = ""
            saliente = null
            puesta = ""
        }
        sincronizar()
    }
    Connections { target: Fondos; function onImagenChanged() { ventana.sincronizar() } }
    Connections {
        target: Estado
        function onBloqueadoChanged() { if (!Estado.bloqueado) composicion.crecer() }
    }
    Component.onCompleted: sincronizar()

    Composicion {
        id: composicion
        anchors.fill: parent
        margen: Tema.barra
        destino: Fondos.actual
        oscuro: Fondos.oscuro
        musica: Audio.sonando && ventana.puesta === ""
        bandas: Audio.bandas
        franjas: Fondos.franjas
        circulos: Fondos.circulos
        franjaDestino: Fondos.franjaActual
    }
    MouseArea {
        anchors.fill: parent
        enabled: ventana.puesta === ""
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        hoverEnabled: true
        onPositionChanged: mouse => { composicion.apuntar(mouse.x); composicion.sobreCirculo = composicion.circuloEn(mouse.x, mouse.y) }
        cursorShape: composicion.sobreCirculo >= 0 ? Qt.PointingHandCursor : Qt.ArrowCursor
        onExited: { composicion.sobreFranja = -1; composicion.sobreCirculo = -1 }

        onClicked: mouse => {
            const punto = Qt.point(mouse.x, mouse.y)
            const derecho = mouse.button === Qt.RightButton
            if (mouse.button === Qt.MiddleButton) {
                composicion.origenFranjas = punto
                Fondos.siguienteDiseno()
            } else if (Fondos.circulos) {
                const i = composicion.circuloEn(mouse.x, mouse.y)
                if (derecho) Fondos.irAColumnas()
                else if (i >= 0) Energia.ejecutar(i, composicion.cxCirculo(i) / composicion.width, composicion.cyCirculo(i) / composicion.height)
                else { composicion.origen = punto; Fondos.siguientePaleta() }
            } else if (Fondos.franjas) {
                composicion.origenFranjas = punto
                if (derecho) Fondos.siguienteFranjas()
                else Fondos.alternarDiseno()
            } else if (derecho) {
                composicion.origenFranjas = punto
                Fondos.alternarDiseno()
            } else {
                composicion.origen = punto
                Fondos.siguientePaleta()
            }
        }
    }

    component Capa: Item {
        id: capa
        property string ruta: ""
        property real avance: 0
        readonly property int estado: foto.status
        readonly property bool completa: avance >= 1
        function curva(x) { x = Math.max(0, Math.min(1, x)); return x < 0.5 ? 4 * x * x * x : 1 - Math.pow(-2 * x + 2, 3) / 2 }
        readonly property real alcance: Math.sqrt(width * width + height * height) / 2 + 2
        anchors.fill: parent
        visible: ruta !== "" && avance > 0
        onEstadoChanged: Qt.callLater(ventana.revisar, capa)

        Disco {
            visible: !capa.completa && r > 0.5
            cx: capa.width / 2; cy: capa.height / 2
            r: capa.alcance * capa.curva(capa.avance * 1.18)
            color: Fondos.paletas[Fondos.paleta].columnas[1]
        }

        ClippingRectangle {
            id: ojo
            readonly property real r: capa.alcance * capa.curva((capa.avance - 0.12) / 0.8)
            x: capa.completa ? 0 : capa.width / 2 - r
            y: capa.completa ? 0 : capa.height / 2 - r
            width: capa.completa ? capa.width : 2 * r
            height: capa.completa ? capa.height : 2 * r
            radius: capa.completa ? 0 : r
            color: "transparent"
            visible: capa.completa || r > 0.5
            Image {
                id: foto
                x: -ojo.x
                y: -ojo.y
                width: capa.width
                height: capa.height

                scale: 1 + 0.14 * Math.pow(1 - Math.min(1, capa.avance), 3)
                source: Fondos.url(capa.ruta)
                sourceSize: Qt.size(ventana.width * ventana.devicePixelRatio, ventana.height * ventana.devicePixelRatio)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                autoTransform: true
            }
        }
    }
    Capa { id: uno }
    Capa { id: dos }
}
