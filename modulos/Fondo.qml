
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
        libre.circular = Fondos.circular && frente !== null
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
        duration: (target && target.circular ? 2600 : 1900) * Tema.ritmo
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

    readonly property real graves: Fondos.widgetMovimiento && Audio.sonando && Audio.bandas.length ? (Audio.bandas[0] + Audio.bandas[1] + Audio.bandas[2] + Audio.bandas[3]) / 4 : 0
    property real pulso: graves * 0.03
    Behavior on pulso { NumberAnimation { duration: 90 } }

    component Capa: Item {
        id: capa
        property string ruta: ""
        property real avance: 0
        property bool circular: false
        readonly property int estado: foto.status
        readonly property bool completa: avance >= 1
        function paso(v, ini, fin) {
            const x = Math.max(0, Math.min(1, (v - ini) / (fin - ini)))
            return x < 0.5 ? 4 * x * x * x : 1 - Math.pow(-2 * x + 2, 3) / 2
        }
        function mezcla(a, b, k) { return a + (b - a) * k }

        readonly property real hueco: Math.round(width * 0.012)
        readonly property real inicio: Tema.barra + (width - Tema.barra) * 0.34
        readonly property real anchoP: (width - inicio - hueco * 5) / 5

        property real zoomLento: 1
        SequentialAnimation on zoomLento {
            running: capa.visible && Fondos.widgetMovimiento; loops: Animation.Infinite
            NumberAnimation { to: 1.05; duration: 24000; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1.0; duration: 24000; easing.type: Easing.InOutSine }
        }
        property real mov: Fondos.widgetMovimiento ? 1 : 0
        Behavior on mov { NumberAnimation { duration: 800 } }
        readonly property real escala: (1 + 0.1 * Math.pow(1 - Math.min(1, avance), 3)) * (1 + (zoomLento - 1) * mov) * (1 + ventana.pulso)
        anchors.fill: parent
        visible: ruta !== "" && avance > 0
        onEstadoChanged: Qt.callLater(ventana.revisar, capa)

        Repeater {
            model: 5
            ClippingRectangle {
                id: pilar
                required property int index
                readonly property real crece: capa.paso(capa.avance, index * 0.05, 0.5 + index * 0.05)
                readonly property real abre: capa.paso(capa.avance, 0.5 + index * 0.04, 0.97)
                readonly property real altoPilar: capa.height * Fondos.actual.alturas[index]
                x: capa.mezcla(capa.inicio + index * (capa.anchoP + capa.hueco), index * capa.width / 5, abre)
                width: capa.mezcla(capa.anchoP, capa.width / 5 + 1, abre)
                height: capa.mezcla(altoPilar * crece, capa.height, abre)
                y: capa.height - height
                topLeftRadius: Math.min(width / 2, height) * (1 - abre)
                topRightRadius: topLeftRadius
                color: Fondos.actual.columnas[index]
                visible: !capa.circular && !capa.completa && height > 0.5
                Item {
                    x: -pilar.x; y: -pilar.y
                    width: capa.width; height: capa.height
                    opacity: capa.paso(capa.avance, index * 0.05 + 0.18, 0.55 + index * 0.05)
                    transform: Scale { origin.x: capa.width / 2; origin.y: capa.height / 2; xScale: capa.escala; yScale: capa.escala }
                    Image {
                        anchors.fill: parent
                        source: foto.source
                        sourceSize: foto.sourceSize
                        fillMode: Image.PreserveAspectCrop
                        autoTransform: true
                    }
                }
            }
        }
        ClippingRectangle {
            id: disco
            readonly property real d: Math.hypot(capa.width, capa.height) * capa.paso(capa.avance, 0, 1)
            width: d; height: d
            x: (capa.width - d) / 2; y: (capa.height - d) / 2
            radius: d / 2
            color: "transparent"
            visible: capa.circular && !capa.completa && d > 1
            Item {
                x: -disco.x; y: -disco.y
                width: capa.width; height: capa.height
                transform: Scale { origin.x: capa.width / 2; origin.y: capa.height / 2; xScale: capa.escala; yScale: capa.escala }
                Image {
                    anchors.fill: parent
                    source: foto.source
                    sourceSize: foto.sourceSize
                    fillMode: Image.PreserveAspectCrop
                    autoTransform: true
                }
            }
        }
        Image {
            id: foto
            anchors.fill: parent
            visible: capa.completa
            scale: capa.escala
            source: Fondos.url(capa.ruta)
            sourceSize: Qt.size(ventana.width * ventana.devicePixelRatio, ventana.height * ventana.devicePixelRatio)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            autoTransform: true
        }
    }
    Capa { id: uno }
    Capa { id: dos }

    SobreImagen {
        z: 5
        anchors.fill: parent
        margen: Tema.barra
        ruta: ventana.puesta
        activo: Audio.sonando && ventana.puesta !== ""
        conEsfera: Fondos.widgetEsfera
        conBarras: Fondos.widgetBarras
        bandas: Audio.bandas
        visible: ventana.puesta !== ""
    }

    Canvas {
        id: lienzo
        readonly property string imagen: Fondos.url(Fondos.imagen)
        readonly property bool mio: ventana.screen === Quickshell.screens[0]
        width: 64; height: 36
        opacity: 0.01
        renderTarget: Canvas.Image
        property string cargada: ""
        onImagenChanged: {
            if (!mio) return
            if (cargada !== "") unloadImage(cargada)
            cargada = ""
            if (imagen !== "") { loadImage(imagen); cargada = imagen }
            else Fondos.extraidos = null
        }
        Component.onCompleted: if (mio && imagen !== "") { loadImage(imagen); cargada = imagen }
        onImageLoaded: requestPaint()
        onPaint: {
            if (!mio || cargada === "" || !isImageLoaded(cargada)) return
            const c = getContext("2d")
            c.clearRect(0, 0, width, height)
            c.drawImage(cargada, 0, 0, width, height)
            const d = c.getImageData(0, 0, width, height).data
            const cubos = {}
            for (let i = 0; i < d.length; i += 4) {
                if (d[i + 3] < 200) continue
                const k = ((d[i] >> 4) << 8) | ((d[i + 1] >> 4) << 4) | (d[i + 2] >> 4)
                const b = cubos[k] || (cubos[k] = { n: 0, r: 0, g: 0, b: 0 })
                b.n++; b.r += d[i]; b.g += d[i + 1]; b.b += d[i + 2]
            }
            const lista = Object.values(cubos).map(b => {
                const r = b.r / b.n, g = b.g / b.n, bl = b.b / b.n
                const mx = Math.max(r, g, bl), mn = Math.min(r, g, bl)
                const sat = mx === 0 ? 0 : (mx - mn) / mx, val = mx / 255

                return { r: r, g: g, b: bl, peso: b.n * (0.2 + sat) * (val > 0.2 && val < 0.97 ? 1 : 0.25) }
            }).sort((x, y) => y.peso - x.peso)
            const elegidos = []
            for (const e of lista) {
                if (elegidos.every(o => Math.hypot(o.r - e.r, o.g - e.g, o.b - e.b) > 80)) elegidos.push(e)
                if (elegidos.length === 2) break
            }
            if (elegidos.length === 0) return
            const col = e => Qt.rgba(e.r / 255, e.g / 255, e.b / 255, 1)
            const sat = (o, minimo) => o.hslSaturation < 0.08 ? o.hslSaturation : Math.max(minimo, Math.min(0.9, o.hslSaturation * 1.15))

            const acento = c1 => Qt.hsla(c1.hslHue, sat(c1, 0.55), Math.max(0.58, Math.min(0.74, c1.hslLightness)), 1)
            const a1 = col(elegidos[0])
            const a2 = elegidos.length > 1 ? col(elegidos[1]) : Qt.hsla((a1.hslHue + 0.12) % 1, a1.hslSaturation, a1.hslLightness, 1)
            const tono = a1.hslHue < 0 ? 0 : a1.hslHue
            const sb = a1.hslSaturation < 0.08 ? a1.hslSaturation : 0.4
            Fondos.extraidos = {
                acento: acento(a1),
                acento2: acento(a2),
                noche: Qt.hsla(tono, sb, 0.13, 1),
                crema: Qt.hsla(tono, sb * 0.8, 0.95, 1)
            }
        }
    }
}
