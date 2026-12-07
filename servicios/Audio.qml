pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: raiz
    readonly property bool escuchar: Fondos.imagen === ""
    property bool sonando: false
    property var bandas: Array(24).fill(0)
    property real desde: 0
    property real ultimo: 0
    property int intentos: 0

    function leer(linea) {
        const v = linea.split(";").filter(x => x !== "").map(x => Math.min(1, Number(x) / 100))
        if (v.length !== 24) return
        intentos = 0
        const ahora = Date.now()
        if (v.some(x => x > 0.01)) {
            if (!desde || ahora - ultimo > 700) desde = ahora
            ultimo = ahora

            if (!sonando && ahora - desde > 2500) sonando = true
        }
        if (sonando) bandas = v
    }
    function callar() { sonando = false; desde = 0; bandas = Array(24).fill(0) }

    onEscucharChanged: if (!escuchar) { cava.running = false; callar() } else intentos = 0

    Timer {
        interval: 500; repeat: true; running: raiz.sonando
        onTriggered: if (Date.now() - raiz.ultimo > 10000) raiz.callar()
    }
    Timer {
        interval: 4000; repeat: true; triggeredOnStart: true
        running: raiz.escuchar && !cava.running && raiz.intentos < 4
        onTriggered: {
            raiz.intentos++
            if (raiz.intentos === 4) console.warn("audio: could not start cava; is it installed?")
            cava.running = true
        }
    }
    Process {
        id: cava
        command: ["cava", "-p", Quickshell.shellPath("temas/visualizador.conf")]
        stdout: SplitParser { onRead: linea => raiz.leer(linea) }
        stderr: SplitParser { onRead: linea => console.warn("audio:", linea) }
    }
}
