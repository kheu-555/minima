

pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: raiz
    property bool instalado: false
    property bool revisado: false
    property var historial: []
    readonly property int maximo: 40

    function iniciar() { }

    function decodificar(b64) {
        let bin = ""
        try { bin = Qt.atob(b64) } catch (e) { return "" }
        try {
            let pct = ""
            for (let i = 0; i < bin.length; i++) pct += "%" + ("0" + bin.charCodeAt(i).toString(16)).slice(-2)
            return decodeURIComponent(pct)
        } catch (e) { return bin }
    }
    function anotar(b64) {
        b64 = b64.trim()
        if (b64 === "" || b64.length > 200000) return
        const texto = decodificar(b64)
        if (texto.trim() === "") return
        const vista = texto.trim().replace(/\s*\n\s*/g, " ↵ ").slice(0, 280)
        historial = [{ b64: b64, texto: texto, vista: vista }, ...historial.filter(e => e.b64 !== b64)].slice(0, maximo)
    }
    function copiar(entrada) {
        Quickshell.execDetached(["sh", "-c", "printf %s \"$1\" | base64 -d | wl-copy", "sh", entrada.b64])
    }
    function quitar(entrada) { historial = historial.filter(e => e !== entrada) }
    function borrar() { historial = [] }

    Process {
        running: true
        command: ["sh", "-c", "command -v wl-paste"]
        onExited: codigo => { raiz.instalado = codigo === 0; raiz.revisado = true }
    }
    Process {
        id: vigilante
        running: raiz.instalado
        command: ["wl-paste", "--type", "text", "--watch", "sh", "-c",
            "wl-paste --list-types 2>/dev/null | grep -qi passwordManagerHint && exit 0; base64 -w0; echo"]
        stdout: SplitParser { onRead: linea => raiz.anotar(linea) }
        onExited: if (raiz.instalado) reinicio.start()
    }
    Timer { id: reinicio; interval: 3000; onTriggered: vigilante.running = true }
}
