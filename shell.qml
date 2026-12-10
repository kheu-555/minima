
import QtQuick
import Quickshell
import Quickshell.Io
import qs.servicios
import qs.modulos

ShellRoot {
    id: raiz

    property bool pendiente: false
    function pintarTerminal() {
        if (temas.running) { pendiente = true; return }
        temas.command = ["sh", Quickshell.shellPath("temas/aplicar.sh"), Fondos.oscuro ? "oscuro" : "claro",
            String(Tema.baseCrema), String(Tema.baseNoche), String(Tema.baseNaranja), String(Tema.baseLila)]
        temas.running = true
    }
    Process {
        id: temas
        stdout: SplitParser { onRead: linea => console.log("temas:", linea) }
        stderr: SplitParser { onRead: linea => console.warn("temas:", linea) }
        onExited: if (raiz.pendiente) { raiz.pendiente = false; Qt.callLater(raiz.pintarTerminal) }
    }
    Component.onCompleted: { pintarTerminal(); Portapapeles.iniciar() }
    Connections { target: Fondos; function onOscuroChanged() { raiz.pintarTerminal() } }

    Variants {
        model: Quickshell.screens
        Fondo {}
    }
    Variants {
        model: Quickshell.screens
        Barra {}
    }

    Timer {
        interval: Math.max(1, Tema.cicloFondo) * 60000
        running: Fondos.automatico && Tema.cicloFondo > 0
        repeat: true
        onTriggered: Fondos.siguienteFondo()
    }

    Lanzador {}
    Galeria {}
    Ajustes {}
    Bloqueo {}
    Transicion {}
    CentroAvisos {}
    Emergentes {}

    IpcHandler {
        target: "shell"
        function launcher(): void { Estado.alternar("lanzador") }
        function settings(): void { Estado.alternar("ajustes") }
        function notifications(): void { Estado.alternar("avisos") }
        function power(): void { Estado.cerrar(); Fondos.irACirculos() }
        function lock(): void { Estado.cerrar(); Estado.bloqueado = true }
        function wallpapers(): void { Estado.alternar("fondos") }
        function colors(): void { Fondos.siguienteColor() }
        function next(): void { Fondos.siguienteFondo() }
        function design(): void { Fondos.siguienteDiseno() }
        function dark(): void { Fondos.alternarOscuro() }
        function widgets(): void { Fondos.alternarWidgetsImagen() }
        function record(): void { Grabador.alternar(Estado.pantalla ?? Quickshell.screens[0]) }
        function close(): void { Estado.cerrar() }
    }
}
