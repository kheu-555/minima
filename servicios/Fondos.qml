
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: raiz

    readonly property var claras: [
        { id: "c0", fondo: "#F6F2EA", texto: "#17203A", columnas: ["#0B6FB8", "#FF6B2C", "#A9ABFF", "#17203A", "#FFD58A"], alturas: [0.34, 0.56, 0.44, 0.70, 0.50] },
        { id: "c1", fondo: "#FBE3D6", texto: "#17203A", columnas: ["#A9ABFF", "#FFAA33", "#F4503A", "#3E5C8C", "#0B6FB8"], alturas: [0.62, 0.38, 0.74, 0.48, 0.30] },
        { id: "c2", fondo: "#BFD4F2", texto: "#17203A", columnas: ["#17203A", "#F4503A", "#F6F2EA", "#3E5C8C", "#FFAA33"], alturas: [0.46, 0.70, 0.32, 0.56, 0.66] }
    ]
    readonly property var oscuras: [
        { id: "o0", fondo: "#0E1428", texto: "#F6F2EA", columnas: ["#0B4F84", "#B84A1F", "#5C5FB0", "#8C93C4", "#B8935A"], alturas: [0.34, 0.56, 0.44, 0.70, 0.50] },
        { id: "o1", fondo: "#1B1533", texto: "#F6F2EA", columnas: ["#6E70C4", "#B8742A", "#A83A33", "#7E8FB5", "#0A5585"], alturas: [0.62, 0.38, 0.74, 0.48, 0.30] },
        { id: "o2", fondo: "#0C2230", texto: "#F6F2EA", columnas: ["#2B4A7A", "#A83A33", "#7C849C", "#3E5C8C", "#B8742A"], alturas: [0.46, 0.70, 0.32, 0.56, 0.66] }
    ]

    readonly property var franjasClaras: [
        { id: "f0", fondo: "#F9F7F3", texto: "#17203A", franjas: ["#E5D2C0", "#ABABFF", "#FFE0AB", "#F6754D", "#2E5365"], barras: [1, 2, 3, 4], bordes: [0.500, 0.599, 0.698, 0.797, 0.896] },
        { id: "f1", fondo: "#FBF0E8", texto: "#17203A", franjas: ["#FFE0AB", "#F6754D", "#2E5365", "#E5D2C0", "#ABABFF"], barras: [4, 1, 2, 1], bordes: [0.470, 0.550, 0.680, 0.780, 0.890] },
        { id: "f2", fondo: "#F1F2FB", texto: "#17203A", franjas: ["#D6D7FF", "#2E5365", "#F6754D", "#FFE0AB", "#9DC3BC"], barras: [1, 2, 4, 1], bordes: [0.540, 0.630, 0.700, 0.820, 0.910] }
    ]
    readonly property var franjasOscuras: [
        { id: "g0", fondo: "#111A21", texto: "#F9F7F3", franjas: ["#8C7D70", "#6B6BB4", "#B89E70", "#B55638", "#2E5365"], barras: [1, 2, 3, 0], bordes: [0.500, 0.599, 0.698, 0.797, 0.896] },
        { id: "g1", fondo: "#1C1518", texto: "#F9F7F3", franjas: ["#B89E70", "#B55638", "#2E5365", "#8C7D70", "#6B6BB4"], barras: [0, 1, 3, 4], bordes: [0.470, 0.550, 0.680, 0.780, 0.890] },
        { id: "g2", fondo: "#12152A", texto: "#F9F7F3", franjas: ["#5C5E9E", "#2E5365", "#B55638", "#B89E70", "#5F8A84"], barras: [0, 2, 3, 4], bordes: [0.540, 0.630, 0.700, 0.820, 0.910] }
    ]

    readonly property int diseno: datos.diseno >= 0 ? datos.diseno : (datos.franjas ? 1 : 0)
    readonly property bool franjas: diseno === 1
    readonly property bool circulos: diseno === 2
    readonly property int paletaFranjas: datos.paletaFranjas % franjasClaras.length
    readonly property var franjaActual: (oscuro ? franjasOscuras : franjasClaras)[paletaFranjas]
    function alternarDiseno() { datos.diseno = franjas ? 0 : 1 }
    function siguienteDiseno() { datos.diseno = (diseno + 1) % 3 }
    function irAColumnas() { datos.diseno = 0 }
    function irACirculos() { datos.diseno = 2 }
    function siguienteFranjas() { datos.paletaFranjas = (paletaFranjas + 1) % franjasClaras.length }
    function siguienteColor() { franjas ? siguienteFranjas() : siguientePaleta() }

    readonly property bool oscuro: datos.oscuro
    readonly property bool automatico: datos.automatico
    readonly property var paletas: oscuro ? oscuras : claras
    readonly property int paleta: datos.paleta % claras.length
    readonly property var actual: paletas[paleta]
    function alternarOscuro() { datos.oscuro = !datos.oscuro }
    function alternarAutomatico() { datos.automatico = !datos.automatico }

    readonly property bool porHora: datos.porHora
    property bool eraNoche: false
    function esNoche() { const h = new Date().getHours(); return h < Tema.amanecer || h >= Tema.anochecer }
    function alternarPorHora() {
        datos.porHora = !datos.porHora
        if (datos.porHora) { eraNoche = esNoche(); datos.oscuro = eraNoche }
    }
    Timer {
        running: raiz.porHora
        interval: 30000; repeat: true
        onTriggered: { const n = raiz.esNoche(); if (n !== raiz.eraNoche) { raiz.eraNoche = n; datos.oscuro = n } }
    }
    Component.onCompleted: Qt.callLater(() => { eraNoche = esNoche(); if (datos.porHora) datos.oscuro = eraNoche })
    readonly property string imagen: datos.imagen
    readonly property string carpeta: datos.carpeta || carpetaDelSistema
    property string carpetaDelSistema: ""
    property var imagenes: []
    property bool buscando: false

    function siguientePaleta() { datos.paleta = (paleta + 1) % paletas.length }
    property bool circular: false
    property bool avanzarAlTerminar: false
    function usar(ruta) { circular = false; datos.imagen = ruta }
    function siguienteImagen() {
        if (imagenes.length < 2) {
            avanzarAlTerminar = true
            explorar()
            return
        }
        const i = imagenes.indexOf(datos.imagen)
        circular = true
        datos.imagen = imagenes[(i + 1) % imagenes.length]
    }
    function siguienteFondo() { imagen === "" ? siguienteColor() : siguienteImagen() }

    property var extraidos: null
    readonly property bool coloresImagen: datos.coloresImagen
    function alternarColoresImagen() { datos.coloresImagen = !datos.coloresImagen }

    readonly property bool widgetEsfera: datos.widgetEsfera
    readonly property bool widgetBarras: datos.widgetBarras
    readonly property bool widgetMovimiento: datos.widgetMovimiento
    readonly property int widgetsEncendidos: (widgetEsfera ? 1 : 0) + (widgetBarras ? 1 : 0) + (widgetMovimiento ? 1 : 0)
    function alternarWidget(i) {
        if (i === 0) datos.widgetEsfera = !datos.widgetEsfera
        else if (i === 1) datos.widgetBarras = !datos.widgetBarras
        else datos.widgetMovimiento = !datos.widgetMovimiento
    }
    function widgetEstado(i) { return i === 0 ? widgetEsfera : i === 1 ? widgetBarras : widgetMovimiento }

    function alternarWidgetsImagen() {
        const v = widgetsEncendidos === 0
        datos.widgetEsfera = v; datos.widgetBarras = v; datos.widgetMovimiento = v
    }
    function url(ruta) { return ruta ? "file://" + ruta.split("/").map(encodeURIComponent).join("/") : "" }
    function cambiarCarpeta(ruta) {
        let r = ruta.trim()
        if (r === "~" || r.startsWith("~/")) r = Quickshell.env("HOME") + r.slice(1)
        datos.carpeta = r.replace(/(.)\/+$/, "$1")
        explorar()
    }
    function explorar() {
        if (!carpeta || lista.running) return
        buscando = true
        lista.command = ["sh", "-c",
            "find -L \"$1\" -mindepth 1 -maxdepth 3 -name '.*' -prune -o -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.bmp' \\) -print 2>/dev/null | sort | head -n 500",
            "sh", carpeta]
        lista.running = true
    }

    FileView {
        path: Quickshell.statePath("fondo.json")
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()
        JsonAdapter {
            id: datos
            property int paleta: 0
            property string imagen: ""
            property string carpeta: ""
            property bool oscuro: false
            property bool automatico: true
            property bool franjas: false
            property int diseno: -1
            property bool porHora: true
            property bool coloresImagen: true
            property bool widgetEsfera: true
            property bool widgetBarras: true
            property bool widgetMovimiento: true
            property int paletaFranjas: 0
        }
    }
    Process {
        id: lista
        stdout: StdioCollector {
            onStreamFinished: {
                raiz.imagenes = text.split("\n").filter(l => l !== "")
                raiz.buscando = false
                if (raiz.avanzarAlTerminar) { raiz.avanzarAlTerminar = false; if (raiz.imagenes.length > 1) raiz.siguienteImagen() }
            }
        }
    }
    Process {
        running: true
        command: ["sh", "-c", "d=$(xdg-user-dir PICTURES 2>/dev/null); if [ -z \"$d\" ] || [ \"$d\" = \"$HOME\" ]; then d=\"$HOME/Pictures\"; [ -d \"$HOME/Imágenes\" ] && d=\"$HOME/Imágenes\"; fi; printf %s \"$d\""]
        stdout: StdioCollector { onStreamFinished: raiz.carpetaDelSistema = text }
    }
}
