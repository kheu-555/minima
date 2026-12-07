pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: raiz

    readonly property var claras: [
        { id: "c0", fondo: "#F6F2E9", texto: "#131D3A", columnas: ["#006AB8", "#FF5913", "#9FA1FF", "#131D3A", "#FFD07C"], alturas: [0.34, 0.56, 0.44, 0.70, 0.50] },
        { id: "c1", fondo: "#FBE0D2", texto: "#131D3A", columnas: ["#9FA1FF", "#FFA01B", "#F43C24", "#35568C", "#006AB8"], alturas: [0.62, 0.38, 0.74, 0.48, 0.30] },
        { id: "c2", fondo: "#B9D0F2", texto: "#131D3A", columnas: ["#131D3A", "#F43C24", "#F6F2E9", "#35568C", "#FFA01B"], alturas: [0.46, 0.70, 0.32, 0.56, 0.66] }
    ]
    readonly property var oscuras: [
        { id: "o0", fondo: "#0B1228", texto: "#F6F2E9", columnas: ["#004A84", "#B83D0D", "#5255B0", "#858DC4", "#B88F4F"], alturas: [0.34, 0.56, 0.44, 0.70, 0.50] },
        { id: "o1", fondo: "#181133", texto: "#F6F2E9", columnas: ["#6466C4", "#B86C19", "#A82D25", "#778AB5", "#005185"], alturas: [0.62, 0.38, 0.74, 0.48, 0.30] },
        { id: "o2", fondo: "#082030", texto: "#F6F2E9", columnas: ["#22447A", "#A82D25", "#78819C", "#35568C", "#B86C19"], alturas: [0.46, 0.70, 0.32, 0.56, 0.66] }
    ]

    readonly property var franjasClaras: [
        { id: "f0", fondo: "#F9F7F2", texto: "#131D3A", franjas: ["#E5D0BC", "#A1A1FF", "#FFDCA1", "#F66639", "#275165"], barras: [1, 2, 3, 4], bordes: [0.500, 0.599, 0.698, 0.797, 0.896] },
        { id: "f1", fondo: "#FBEFE6", texto: "#131D3A", franjas: ["#FFDCA1", "#F66639", "#275165", "#E5D0BC", "#A1A1FF"], barras: [4, 1, 2, 1], bordes: [0.470, 0.550, 0.680, 0.780, 0.890] },
        { id: "f2", fondo: "#F0F1FB", texto: "#131D3A", franjas: ["#D1D2FF", "#275165", "#F66639", "#FFDCA1", "#98C3BB"], barras: [1, 2, 4, 1], bordes: [0.540, 0.630, 0.700, 0.820, 0.910] }
    ]
    readonly property var franjasOscuras: [
        { id: "g0", fondo: "#0F1921", texto: "#F9F7F2", franjas: ["#8C7B6D", "#6262B4", "#B89B67", "#B54B29", "#275165"], barras: [1, 2, 3, 0], bordes: [0.500, 0.599, 0.698, 0.797, 0.896] },
        { id: "g1", fondo: "#1C1418", texto: "#F9F7F2", franjas: ["#B89B67", "#B54B29", "#275165", "#8C7B6D", "#6262B4"], barras: [0, 1, 3, 4], bordes: [0.470, 0.550, 0.680, 0.780, 0.890] },
        { id: "g2", fondo: "#0F122A", texto: "#F9F7F2", franjas: ["#54569E", "#275165", "#B54B29", "#B89B67", "#5A8A83"], barras: [0, 2, 3, 4], bordes: [0.540, 0.630, 0.700, 0.820, 0.910] }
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
    function usar(ruta) { datos.imagen = ruta }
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
            property int paletaFranjas: 0
        }
    }
    Process {
        id: lista
        stdout: StdioCollector {
            onStreamFinished: {
                raiz.imagenes = text.split("\n").filter(l => l !== "")
                raiz.buscando = false
            }
        }
    }
    Process {
        running: true
        command: ["sh", "-c", "d=$(xdg-user-dir PICTURES 2>/dev/null); if [ -z \"$d\" ] || [ \"$d\" = \"$HOME\" ]; then d=\"$HOME/Pictures\"; [ -d \"$HOME/Imágenes\" ] && d=\"$HOME/Imágenes\"; fi; printf %s \"$d\""]
        stdout: StdioCollector { onStreamFinished: raiz.carpetaDelSistema = text }
    }
}
