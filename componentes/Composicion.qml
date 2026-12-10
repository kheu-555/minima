

import QtQuick
import QtQuick.Shapes
import qs.servicios

Item {
    id: raiz
    property var destino: Fondos.claras[0]
    property bool oscuro: false
    property int margen: 0
    property point origen: Qt.point(width / 2, height / 2)
    property var a: Fondos.claras[0]
    property var n: Fondos.claras[0]
    property real t: 0
    property bool musica: false
    property var bandas: []
    property real luna: oscuro || musica || circulos ? 1 : 0
    Behavior on luna { NumberAnimation { duration: 2200 * Tema.ritmo } }
    property real onda: musica && luna > 0.85 && !franjas && !circulos && orbes < 0.05 && rayas < 0.05 ? 1 : 0
    Behavior on onda { NumberAnimation { duration: 600 * Tema.ritmo; easing.type: Easing.InOutCubic } }

    readonly property int viajera: 3

    property real arranque: 0
    SequentialAnimation {
        id: arranca
        running: true
        PauseAnimation { duration: 350 }
        NumberAnimation { target: raiz; property: "arranque"; from: 0; to: 1; duration: 1900 * Tema.ritmo }
    }
    NumberAnimation { id: hunde; target: raiz; property: "arranque"; to: 0; duration: 1000 * Tema.ritmo; easing.type: Easing.InOutCubic }
    function crecer() { hunde.stop(); arranca.stop(); arranque = 0; arranca.start() }
    function hundir() { arranca.stop(); hunde.start() }
    function crece(i) {
        const x = Math.max(0, Math.min(1, (arranque - i * 0.09) / 0.55)) - 1
        return Math.max(0, 1 + 2.4 * x * x * x + 1.4 * x * x)
    }

    property bool circulos: false
    property bool interactivo: true
    property real orbes: circulos ? 1 : 0
    Behavior on orbes { NumberAnimation { duration: 1400 * Tema.ritmo } }
    property int sobreCirculo: -1
    property int objetivo: 2
    property int sentido: 1
    property real foco: objetivo
    Behavior on foco { NumberAnimation { duration: 850 * Tema.ritmo; easing.type: Easing.InOutCubic } }
    onSobreCirculoChanged: if (sobreCirculo >= 0) objetivo = sobreCirculo
    Timer {
        interval: 1900; repeat: true
        running: raiz.circulos && raiz.orbes > 0.98 && raiz.sobreCirculo < 0 && Energia.porConfirmar === ""
        onTriggered: {
            let n = raiz.objetivo + raiz.sentido
            if (n > 4 || n < 0) { raiz.sentido = -raiz.sentido; n = raiz.objetivo + raiz.sentido }
            raiz.objetivo = n
        }
    }
    readonly property real huecoFila: width * 0.012
    readonly property real largoFila: Math.min((width - margen) * 0.82, height * 1.36)
    function pesoDe(i) { const x = i - foco; return 0.45 + 1.05 * Math.exp(-x * x / 0.5) }
    function sumaPesos() { let t = 0; for (let j = 0; j < 5; j++) t += pesoDe(j); return t }
    function diametro(i) { return (largoFila - 4 * huecoFila) * pesoDe(i) / sumaPesos() }
    function cxCirculo(i) {
        let x = margen + (width - margen - largoFila) / 2
        for (let j = 0; j < i; j++) x += diametro(j) + huecoFila
        return x + diametro(i) / 2
    }
    function cyCirculo(i) { return height * 0.5 }
    function meta(i) { return orbes > 0.98 && Energia.confirmando(i) ? 1.08 : 1 }
    property real z0: meta(0)
    property real z1: meta(1)
    property real z2: meta(2)
    property real z3: meta(3)
    property real z4: meta(4)
    Behavior on z0 { NumberAnimation { duration: 300 * Tema.ritmo; easing.type: Easing.OutCubic } }
    Behavior on z1 { NumberAnimation { duration: 300 * Tema.ritmo; easing.type: Easing.OutCubic } }
    Behavior on z2 { NumberAnimation { duration: 300 * Tema.ritmo; easing.type: Easing.OutCubic } }
    Behavior on z3 { NumberAnimation { duration: 300 * Tema.ritmo; easing.type: Easing.OutCubic } }
    Behavior on z4 { NumberAnimation { duration: 300 * Tema.ritmo; easing.type: Easing.OutCubic } }
    function zoomDe(i) { return [z0, z1, z2, z3, z4][i] }
    function circuloEn(x, y) {
        if (!circulos || orbes < 0.98) return -1
        for (let i = 0; i < 5; i++) {
            const dx = x - cxCirculo(i), dy = y - cyCirculo(i)
            if (dx * dx + dy * dy <= diametro(i) * diametro(i) / 4) return i
        }
        return -1
    }
    function pasoO(i) { return tramo(orbes, i * 0.06, 0.7 + i * 0.06) }
    function xCirculo(i) { return cxCirculo(i) - diametro(i) / 2 }
    function altoCirculo(i) { return diametro(i) }
    function yCirculo(i) { return cyCirculo(i) - diametro(i) / 2 }

    property bool franjas: false
    property real rayas: franjas ? 1 : 0
    Behavior on rayas { NumberAnimation { duration: 1400 * Tema.ritmo } }
    property point origenFranjas: Qt.point(width / 2, height / 2)
    property var franjaDestino: Fondos.franjasClaras[0]
    property var fa: Fondos.franjasClaras[0]
    property var fn: Fondos.franjasClaras[0]
    property real ft: 0
    readonly property var lugares: [1, 2, 3, 0, 4]
    function paso(i) { return tramo(rayas, lugares[i] * 0.05, 0.75 + lugares[i] * 0.05) }
    function bordeQuieto(s) {
        if (s >= 5) return width
        return width * mezcla(fa.bordes[s], fn.bordes[s], tramo(ft, 0.1 + s * 0.07, 0.66 + s * 0.07))
    }

    property int sobreFranja: -1
    property real h1: sobreFranja === 1 ? 1 : 0
    property real h2: sobreFranja === 2 ? 1 : 0
    property real h3: sobreFranja === 3 ? 1 : 0
    property real h4: sobreFranja === 4 ? 1 : 0
    Behavior on h1 { NumberAnimation { duration: 520 * Tema.ritmo; easing.type: Easing.InOutCubic } }
    Behavior on h2 { NumberAnimation { duration: 520 * Tema.ritmo; easing.type: Easing.InOutCubic } }
    Behavior on h3 { NumberAnimation { duration: 520 * Tema.ritmo; easing.type: Easing.InOutCubic } }
    Behavior on h4 { NumberAnimation { duration: 520 * Tema.ritmo; easing.type: Easing.InOutCubic } }
    readonly property real anchoAbierta: width * 0.225
    function abertura(s) { return s === 1 ? h1 : s === 2 ? h2 : s === 3 ? h3 : s === 4 ? h4 : 0 }
    function borde(s) {
        if (s <= 1 || s >= 5) return bordeQuieto(s)
        const zona = width - bordeQuieto(1)
        let x = bordeQuieto(s)
        for (let j = 1; j <= 4; j++) {
            const h = abertura(j)
            if (h === 0) continue
            const suyo = bordeQuieto(j + 1) - bordeQuieto(j)
            const grande = Math.max(suyo, anchoAbierta)
            const encoge = (zona - grande) / (zona - suyo)
            const antes = bordeQuieto(s) - bordeQuieto(1)
            const nuevo = j < s ? (antes - suyo) * encoge + grande : antes * encoge
            x += h * (nuevo - antes)
        }
        return x
    }
    function franjaEn(x) {
        if (!franjas || rayas < 0.98) return -1
        for (let s = 4; s >= 1; s--) if (x >= borde(s)) return s
        return -1
    }
    function apuntar(x) { sobreFranja = franjaEn(x) }
    onFranjasChanged: sobreFranja = -1
    Timer {
        interval: 1500; repeat: true; triggeredOnStart: true
        running: raiz.sobreFranja > 0
        onTriggered: Info.leer()
    }
    function anchoFranja(s) { return borde(s + 1) - borde(s) + (s < 4 ? 0.6 : 0) }
    function fundir(x, y, k) { return Qt.tint(x, Qt.alpha(y, k)) }
    function subida(s) { return tramo(ft, 0.08 + s * 0.07, 0.64 + s * 0.07) }
    function sincronizarFranjas() {
        if (cambioFranjas.running || franjaDestino.id === fa.id) return
        if (rayas === 0) { fa = franjaDestino; fn = franjaDestino; return }
        fn = franjaDestino
        cambioFranjas.start()
    }
    onFranjaDestinoChanged: sincronizarFranjas()
    SequentialAnimation {
        id: cambioFranjas
        NumberAnimation { target: raiz; property: "ft"; from: 0; to: 1; duration: 1100 * Tema.ritmo }
        ScriptAction { script: { raiz.fa = raiz.fn; raiz.ft = 0 } }
        onFinished: raiz.sincronizarFranjas()
    }
    readonly property real hueco: Math.round(width * 0.012)
    readonly property real inicio: margen + (width - margen) * 0.34
    readonly property real ancho: (width - inicio - hueco * 5) / 5
    readonly property real alcance: Math.sqrt(width * width + height * height)

    function tramo(v, ini, fin) {
        const x = Math.max(0, Math.min(1, (v - ini) / (fin - ini)))
        return x < 0.5 ? 4 * x * x * x : 1 - Math.pow(-2 * x + 2, 3) / 2
    }
    function mezcla(x, y, k) { return x + (y - x) * k }
    function equis(i) { return inicio + i * (ancho + hueco) }
    function alto(i) { return height * mezcla(a.alturas[i], n.alturas[i], tramo(t, 0.12 + i * 0.07, 0.68 + i * 0.07)) * crece(i) }
    function sincronizar() {
        if (cambio.running || destino.id === a.id) return
        n = destino
        cambio.start()
    }
    onDestinoChanged: sincronizar()
    Component.onCompleted: { cambio.stop(); cambioFranjas.stop(); t = 0; ft = 0; a = destino; n = destino; fa = franjaDestino; fn = franjaDestino }

    SequentialAnimation {
        id: cambio
        NumberAnimation { target: raiz; property: "t"; from: 0; to: 1; duration: 1100 * Tema.ritmo }
        ScriptAction { script: { raiz.a = raiz.n; raiz.t = 0 } }
        onFinished: raiz.sincronizar()
    }

    component Columna: Shape {
        id: col
        property color tono
        readonly property real r: Math.min(width / 2, height)
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            strokeColor: "transparent"
            fillColor: col.tono
            startX: 0; startY: col.height
            PathLine { x: 0; y: col.r }
            PathArc { x: col.width; y: col.r; radiusX: col.width / 2; radiusY: col.r }
            PathLine { x: col.width; y: col.height }
            PathLine { x: 0; y: col.height }
        }
    }

    clip: true
    Rectangle { anchors.fill: parent; color: raiz.a.fondo }
    Disco {
        cx: raiz.origen.x; cy: raiz.origen.y
        r: raiz.alcance * raiz.tramo(raiz.t, 0, 0.75)
        color: raiz.n.fondo
    }

    Disco {
        cx: raiz.origenFranjas.x; cy: raiz.origenFranjas.y
        r: raiz.alcance * raiz.tramo(raiz.rayas, 0, 0.7)
        color: raiz.fa.fondo
    }
    Disco {
        cx: raiz.origenFranjas.x; cy: raiz.origenFranjas.y
        r: raiz.rayas > 0 ? raiz.alcance * raiz.tramo(raiz.ft, 0, 0.75) : 0
        color: raiz.fn.fondo
    }

    Text {
        id: frase
        z: 2
        x: raiz.margen + 56; y: 48
        text: Tema.frase
        readonly property color enColumnas: raiz.t > 0.4 ? raiz.n.texto : raiz.a.texto
        color: raiz.fundir(enColumnas, (raiz.ft > 0.4 ? raiz.fn : raiz.fa).texto, raiz.tramo(raiz.rayas, 0.2, 0.6))
        Behavior on color { ColorAnimation { duration: Tema.gesto } }
        font.family: Tema.fuente; font.pixelSize: Math.round(raiz.height * 0.07); font.weight: Font.Bold
    }

    Repeater {
        model: 5
        Item {
            id: pieza
            required property int index
            readonly property int lugar: raiz.lugares[index]
            readonly property real k: raiz.paso(index)
            readonly property real ko: raiz.pasoO(index)
            readonly property real altoCol: raiz.alto(index)
            readonly property real altoBase: raiz.mezcla(altoCol, raiz.height, k)
            readonly property bool pleno: true
            x: raiz.mezcla(raiz.mezcla(raiz.equis(index), raiz.borde(lugar), k), raiz.xCirculo(index), ko)
            width: raiz.mezcla(raiz.mezcla(raiz.ancho, raiz.anchoFranja(lugar), k), raiz.diametro(index), ko)
            height: raiz.mezcla(altoBase, raiz.altoCirculo(index), ko)
            y: raiz.mezcla(raiz.height - altoBase, raiz.yCirculo(index), ko)
            visible: !(index === raiz.viajera && (raiz.luna > 0 || raiz.rayas > 0))
            scale: raiz.zoomDe(index)

            property color tono: (raiz.t > 0.4 ? raiz.n : raiz.a).columnas[index]
            Behavior on tono { ColorAnimation { duration: 600 * Tema.ritmo } }

            Item {
                anchors.fill: parent
                visible: pieza.k === 0 && (pieza.ko === 0 || !pieza.pleno)
                Columna { anchors.fill: parent; tono: raiz.a.columnas[pieza.index] }
                Item {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                    height: parent.height * raiz.tramo(raiz.t, 0.08 + pieza.index * 0.07, 0.64 + pieza.index * 0.07)
                    clip: true
                    Columna {
                        anchors.bottom: parent.bottom
                        width: pieza.width; height: pieza.height
                        tono: raiz.n.columnas[pieza.index]
                    }
                }
            }
            Rectangle {
                anchors.fill: parent
                visible: pieza.k > 0 || (pieza.ko > 0 && pieza.pleno)
                topLeftRadius: width / 2 * (1 - pieza.k)
                topRightRadius: topLeftRadius
                bottomLeftRadius: pieza.pleno ? width / 2 * pieza.ko : 0
                bottomRightRadius: bottomLeftRadius
                color: raiz.fundir(pieza.tono, raiz.fa.franjas[pieza.lugar], pieza.k)
                antialiasing: pieza.k < 1
                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                    height: pieza.ko > 0 ? 0 : parent.height * raiz.subida(pieza.lugar)
                    color: raiz.fn.franjas[pieza.lugar]
                }
            }
        }
    }

    Repeater {
        model: 4
        Item {
            id: hoja
            required property int index
            readonly property int s: index + 1
            readonly property real h: raiz.abertura(s)
            readonly property color suelo: (raiz.ft > 0.4 ? raiz.fn : raiz.fa).franjas[s]
            x: raiz.borde(s)
            width: raiz.anchoFranja(s)
            height: raiz.height
            z: 1
            clip: true
            visible: h > 0.01 && raiz.rayas > 0.97
            Loader {
                active: hoja.visible
                anchors.bottom: parent.bottom
                width: Math.max(raiz.anchoAbierta, raiz.bordeQuieto(hoja.s + 1) - raiz.bordeQuieto(hoja.s))
                height: parent.height
                sourceComponent: Datos {
                    cual: hoja.s
                    avance: hoja.h
                    escala: Math.max(0.7, Math.min(raiz.width / 1440, raiz.height / 800))

                    tinta: 0.299 * hoja.suelo.r + 0.587 * hoja.suelo.g + 0.114 * hoja.suelo.b > 0.52 ? Tema.noche : Tema.crema
                }
            }
        }
    }

    Item {
        id: esfera
        visible: raiz.luna > 0 || raiz.rayas > 0
        readonly property real k: raiz.paso(raiz.viajera)
        readonly property real m: raiz.tramo(raiz.luna, 0, 0.45)
        readonly property real f: raiz.tramo(raiz.luna, 0.35, 1)
        readonly property real po: raiz.pasoO(raiz.viajera)
        readonly property real d: raiz.mezcla(raiz.ancho * (0.82 + 0.3 * f), raiz.diametro(raiz.viajera), po)
        readonly property real altura: raiz.alto(raiz.viajera)
        readonly property real centroX: raiz.equis(raiz.viajera) + raiz.ancho / 2
        readonly property real cx: raiz.mezcla(raiz.mezcla(centroX, raiz.margen + (raiz.width - raiz.margen) * 0.2, f), raiz.cxCirculo(raiz.viajera), po)
        readonly property real cy: raiz.mezcla(raiz.mezcla(raiz.mezcla(raiz.height - altura / 2, raiz.height - altura, m), raiz.height * 0.48, f), raiz.cyCirculo(raiz.viajera), po)
        scale: raiz.zoomDe(raiz.viajera)
        readonly property real anchoLibre: raiz.mezcla(raiz.ancho, d, m)
        readonly property real altoLibre: raiz.mezcla(altura, d, m)
        width: raiz.mezcla(anchoLibre, raiz.anchoFranja(0), k)
        height: raiz.mezcla(altoLibre, raiz.height, k)
        x: raiz.mezcla(cx - anchoLibre / 2, raiz.borde(0), k)
        y: raiz.mezcla(cy - altoLibre / 2, 0, k)
        opacity: Math.min(1, raiz.crece(raiz.viajera) * 1.5)
        property color tono: (raiz.t > 0.4 ? raiz.n : raiz.a).columnas[raiz.viajera]
        Behavior on tono { ColorAnimation { duration: Tema.gesto } }
        readonly property real graves: raiz.onda > 0 && raiz.bandas.length ? (raiz.bandas[0] + raiz.bandas[1] + raiz.bandas[2] + raiz.bandas[3]) / 4 : 0
        readonly property real latido: 1 + raiz.onda * (0.1 * graves - 0.03)

        Shape {
            width: esfera.width * 1.7; height: width
            x: (esfera.width - width) / 2 + 14 * esfera.m
            y: (esfera.height - height) / 2 + (24 + 30 * esfera.f) * esfera.m
            visible: esfera.m > 0.6
            opacity: Math.max(0, (esfera.m - 0.6) / 0.4) * (1 - Math.min(1, esfera.k * 3)) * (1 - esfera.po)
            ShapePath {
                strokeWidth: -1
                fillGradient: RadialGradient {
                    centerX: esfera.width * 0.85; centerY: centerX; focalX: centerX; focalY: centerY
                    centerRadius: centerX
                    GradientStop { position: 0.35; color: "#40101830" }
                    GradientStop { position: 1.0; color: "#00101830" }
                }
                PathAngleArc { centerX: esfera.width * 0.85; centerY: centerX; radiusX: centerX; radiusY: centerX; sweepAngle: 360 }
            }
        }
        Repeater {
            model: 48
            Item {
                id: rayo
                required property int index
                readonly property real valor: raiz.bandas[index < 24 ? index : 47 - index] || 0
                readonly property real radio: esfera.d / 2
                x: esfera.width / 2
                y: esfera.height / 2
                rotation: 3.75 + index * 7.5
                visible: raiz.onda > 0.01
                Rectangle {
                    width: rayo.radio * 0.095
                    height: raiz.onda * (width + rayo.valor * rayo.radio * 0.6)
                    x: -width / 2
                    y: rayo.radio * (esfera.latido + 0.12)
                    radius: width / 2
                    color: esfera.tono
                    antialiasing: true
                }
            }
        }
        Rectangle {
            anchors.fill: parent
            scale: esfera.latido

            opacity: 1 - raiz.tramo(barras.abierto, 0, 0.4)
            readonly property real curva: Math.min(width / 2, height / 2 + (1 - esfera.m) * height / 2)
            topLeftRadius: curva * (1 - esfera.k)
            topRightRadius: topLeftRadius
            bottomLeftRadius: curva * esfera.m * (1 - esfera.k)
            bottomRightRadius: bottomLeftRadius
            color: raiz.fundir(esfera.tono, raiz.fa.franjas[0], esfera.k)
            antialiasing: esfera.k < 1
            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: esfera.k > 0 ? parent.height * raiz.subida(0) : 0
                color: raiz.fn.franjas[0]
            }
        }
    }

    Repeater {
        model: 5
        Item {
            id: rotulo
            required property int index
            readonly property real d: raiz.diametro(index)
            readonly property color suelo: (raiz.t > 0.4 ? raiz.n : raiz.a).columnas[index]
            readonly property color tinta: 0.299 * suelo.r + 0.587 * suelo.g + 0.114 * suelo.b > 0.52 ? Tema.noche : Tema.crema
            x: raiz.cxCirculo(index) - d / 2; y: raiz.cyCirculo(index) - d / 2
            width: d; height: d
            z: 3
            scale: raiz.zoomDe(index)
            opacity: raiz.tramo(raiz.orbes, 0.78, 1) * Math.min(1, raiz.crece(index) * 1.5) * raiz.tramo(raiz.pesoDe(index), 0.85, 1.3)
            visible: interactivo && opacity > 0.01
            Column {
                anchors.centerIn: parent
                spacing: 4
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Energia.acciones[rotulo.index].nombre
                    color: rotulo.tinta
                    font.family: Tema.fuente; font.weight: Font.Bold
                    font.pixelSize: Math.round(Math.min(rotulo.d * 0.13, 64))
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Energia.confirmando(rotulo.index) ? "click again to confirm" : Energia.acciones[rotulo.index].pista
                    color: rotulo.tinta
                    font.family: Tema.fuente; font.weight: Font.Medium
                    font.pixelSize: Math.max(12, Math.min(22, Math.round(rotulo.d * 0.045)))
                }
            }
        }
    }

    Item {
        id: barras
        property real abierto: raiz.franjas && raiz.musica && raiz.rayas > 0.97 ? 1 : 0
        Behavior on abierto { NumberAnimation { duration: (raiz.franjas ? 1000 : 520) * Tema.ritmo; easing.type: Easing.InOutCubic } }
        readonly property int cuantas: 24
        readonly property var tonos: raiz.ft > 0.4 ? raiz.fn : raiz.fa
        anchors.fill: parent
        visible: abierto > 0
        opacity: raiz.tramo(abierto, 0, 0.4)

        Repeater {
            model: barras.cuantas
            Rectangle {
                required property int index
                readonly property int banda: barras.cuantas - 1 - index
                readonly property real filaPantalla: raiz.height / barras.cuantas
                readonly property real fila: esfera.height / barras.cuantas
                readonly property real k: raiz.tramo(barras.abierto, banda * 0.012, 0.7 + banda * 0.012)
                readonly property real base: esfera.width

                readonly property bool juntoAFrase: index * filaPantalla < frase.y + frase.height + 8 && frase.text !== ""
                readonly property real tope: juntoAFrase ? frase.x + frase.width + 32 : raiz.margen + 48
                readonly property real maximo: Math.max(base, esfera.x + esfera.width - tope)
                readonly property real largo: base * 0.3 + (raiz.bandas[banda] || 0) * (maximo - base * 0.3)

                width: raiz.mezcla(base, largo, k)
                x: esfera.x + esfera.width - width
                height: fila * (1 - 0.36 * k) + 0.6 * (1 - k)
                y: esfera.y + index * fila + fila * 0.18 * k
                topLeftRadius: height / 2 * k
                bottomLeftRadius: topLeftRadius
                color: raiz.fundir(barras.tonos.franjas[0], barras.tonos.franjas[barras.tonos.barras[Math.floor(banda / 6)]], k)
                antialiasing: true
            }
        }
    }
}
