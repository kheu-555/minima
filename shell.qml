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
            String(Tema.crema), String(Tema.noche), String(Tema.naranja), String(Tema.lila)]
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
        running: Fondos.automatico && Tema.cicloFondo > 0 && Fondos.imagen === ""
        repeat: true
        onTriggered: Fondos.siguienteColor()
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
        function lanzador(): void { Estado.alternar("lanzador") }
        function ajustes(): void { Estado.alternar("ajustes") }
        function avisos(): void { Estado.alternar("avisos") }
        function energia(): void { Estado.cerrar(); Fondos.irACirculos() }
        function bloquear(): void { Estado.cerrar(); Estado.bloqueado = true }
        function fondos(): void { Estado.alternar("fondos") }
        function colores(): void { Fondos.siguienteColor() }
        function diseno(): void { Fondos.siguienteDiseno() }
        function oscuro(): void { Fondos.alternarOscuro() }
        function grabar(): void { Grabador.alternar(Estado.pantalla ?? Quickshell.screens[0]) }
        function cerrar(): void { Estado.cerrar() }
    }
}
