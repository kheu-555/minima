
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: raiz
    property bool instalado: false

    readonly property string porDefecto: 'gpu-screen-recorder -w "$MONITOR" -f 60 -a default_output -bm qp -ffmpeg-video-opts qp=16 -o "$ARCHIVO"'

    readonly property string saturacion: "eq=saturation=1.3"
    function preajuste(resolucion) {
        return 'gpu-screen-recorder -w "$MONITOR" -s ' + resolucion + ' -f 60 -a default_output -bm qp -ffmpeg-video-opts qp=16 -o "$ARCHIVO"'
    }
    readonly property string comando: datos.comando || porDefecto
    readonly property bool disponible: instalado || datos.comando !== ""
    readonly property bool grabando: proceso.running
    property bool preparando: false
    property int segundos: 0
    property string archivo: ""
    property string ultimoError: ""
    property string monitor: "screen"
    readonly property string tiempo: Math.floor(segundos / 60) + ":" + String(segundos % 60).padStart(2, "0")

    function revisar() { buscar.running = true }
    function guardar(texto, filtro) {
        const limpio = texto.replace(/\s*\\?\n\s*/g, " ").trim()
        datos.comando = limpio === porDefecto ? "" : limpio
        datos.filtro = filtro || ""
    }
    property string filtroActual: ""
    function alternar(pantalla) {
        if (grabando) { proceso.signal(2); return }
        if (preparando) { preparando = false; espera.stop(); return }
        if (!disponible) return
        monitor = pantalla?.name || "screen"
        preparando = true
        espera.restart()
    }
    function avisar(titulo, cuerpo) {
        console.log("recording:", titulo, cuerpo)
        Quickshell.execDetached(["notify-send", "-a", "Recording", titulo, cuerpo])
    }

    Timer {
        id: espera
        interval: 900
        onTriggered: {
            raiz.preparando = false
            raiz.segundos = 0
            raiz.ultimoError = ""
            raiz.filtroActual = datos.filtro

            raiz.archivo = ""
            proceso.command = ["sh", "-c",
                "d=$(xdg-user-dir VIDEOS 2>/dev/null); if [ -z \"$d\" ] || [ \"$d\" = \"$HOME\" ]; then d=\"$HOME/Videos\"; fi; mkdir -p \"$d\"; " +
                "export MONITOR=\"$1\" ARCHIVO=\"$d/recording-$(date +%Y-%m-%d_%H-%M-%S).mp4\"; " +
                "case $2 in *ARCHIVO*) echo \"$ARCHIVO\";; esac; eval \"exec $2\"",
                "sh", raiz.monitor, raiz.comando]
            proceso.running = true
        }
    }
    Timer { running: raiz.grabando; interval: 1000; repeat: true; onTriggered: raiz.segundos++ }

    FileView {
        path: Quickshell.statePath("grabador.json")
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()
        JsonAdapter {
            id: datos
            property string comando: ""
            property string filtro: ""
        }
    }
    Process {
        id: proceso
        stdout: SplitParser { onRead: linea => { if (linea.startsWith("/")) raiz.archivo = linea } }
        stderr: SplitParser {
            onRead: linea => {
                if (/error|failed|not found/i.test(linea)) { raiz.ultimoError = linea; console.warn("recording:", linea) }
            }
        }
        onExited: codigo => {
            if (codigo === 0 && raiz.filtroActual !== "" && raiz.archivo !== "") {
                raiz.avisar("Recording saved", "Applying saturation…")
                retoque.command = ["sh", "-c",
                    "f=\"$1\"; t=\"${f%.mp4}-sat.mp4\"; ffmpeg -y -loglevel error -i \"$f\" -vf \"$2\" -c:v libx264 -crf 12 -preset fast -c:a copy \"$t\" && mv \"$t\" \"$f\"",
                    "sh", raiz.archivo, raiz.filtroActual]
                retoque.running = true
            }
            else if (codigo === 0) raiz.avisar("Recording saved", raiz.archivo)
            else raiz.avisar("Recording failed", raiz.ultimoError || ("the command exited with code " + codigo))
        }
    }
    Process {
        id: retoque
        stderr: SplitParser { onRead: linea => console.warn("recording:", linea) }
        onExited: codigo => raiz.avisar(codigo === 0 ? "Recording ready" : "Could not apply saturation", raiz.archivo)
    }
    Process {
        id: buscar
        running: true
        command: ["sh", "-c", "command -v gpu-screen-recorder"]
        onExited: codigo => raiz.instalado = codigo === 0
    }
}
