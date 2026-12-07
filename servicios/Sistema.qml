pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Singleton {
    id: raiz

    readonly property var salida: Pipewire.defaultAudioSink
    readonly property bool hayAudio: !!(salida && salida.audio)
    readonly property real volumen: hayAudio ? salida.audio.volume : 0
    readonly property bool silencio: hayAudio ? salida.audio.muted : false
    function ponerVolumen(v) { if (hayAudio) { salida.audio.muted = false; salida.audio.volume = v } }
    function alternarSilencio() { if (hayAudio) salida.audio.muted = !salida.audio.muted }

    readonly property var salidas: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)
    function nombreDe(n) { return n.description || n.nickname || n.name }
    function usarSalida(n) { Pipewire.preferredDefaultAudioSink = n }
    PwObjectTracker { objects: raiz.salidas }

    property real brillo: -1
    function ponerBrillo(v) {
        brillo = Math.max(0.01, v)
        espera.restart()
    }
    Timer {
        id: espera
        interval: 60
        onTriggered: Quickshell.execDetached(["brightnessctl", "-q", "-c", "backlight", "set", Math.round(raiz.brillo * 100) + "%"])
    }
    Process {
        id: leerBrillo
        command: ["brightnessctl", "-m", "-c", "backlight"]
        stdout: StdioCollector {
            onStreamFinished: {
                const c = text.trim().split("\n")[0].split(",")
                raiz.brillo = c.length > 3 ? parseInt(c[3]) / 100 : -1
            }
        }
    }

    property bool hayWifi: false
    property bool wifi: false
    function alternarWifi() {
        if (!hayWifi) return
        wifi = !wifi
        Quickshell.execDetached(["nmcli", "radio", "wifi", wifi ? "on" : "off"])
    }
    Process {
        id: leerWifi
        command: ["nmcli", "radio", "wifi"]
        stdout: StdioCollector {
            onStreamFinished: {
                const s = text.trim()
                raiz.hayWifi = s !== ""
                raiz.wifi = s === "enabled"
            }
        }
    }

    function refrescar() { leerBrillo.running = true; leerWifi.running = true }
    Component.onCompleted: refrescar()
}
