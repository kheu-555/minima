

pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: raiz
    property string porConfirmar: ""
    readonly property var acciones: [
        { nombre: "Lock", pista: "the screen", confirmar: false, bloquear: true },
        { nombre: "Sleep", pista: "suspend", confirmar: false, orden: ["systemctl", "suspend"] },
        { nombre: "Log out", pista: "end the session", confirmar: true, orden: ["sh", "-c", "loginctl terminate-session \"$XDG_SESSION_ID\""] },
        { nombre: "Restart", pista: "the computer", confirmar: true, orden: ["systemctl", "reboot"] },
        { nombre: "Power off", pista: "the computer", confirmar: true, orden: ["systemctl", "poweroff"] }
    ]
    function confirmando(i) { return porConfirmar === acciones[i].nombre }

    property bool cubriendo: false
    property real origenX: 0.5
    property real origenY: 0.5
    property int pendiente: -1
    property bool inmediato: false
    readonly property int duracion: Math.round(Tema.cortina * 1.7)

    function revelar() { inmediato = true; cubriendo = true }
    function soltar() { inmediato = false; cubriendo = false }
    function ejecutar(i, ox, oy) {
        const a = acciones[i]
        if (cubriendo) return
        if (a.confirmar && porConfirmar !== a.nombre) { porConfirmar = a.nombre; return }
        porConfirmar = ""
        origenX = ox === undefined ? 0.5 : ox
        origenY = oy === undefined ? 0.5 : oy
        pendiente = i
        cubriendo = true
        demora.restart()
    }
    Timer {
        id: demora
        interval: raiz.duracion + 300
        onTriggered: {
            const a = raiz.acciones[raiz.pendiente]
            if (a.bloquear) { Estado.cerrar(); Estado.bloqueado = true }
            else Quickshell.execDetached(a.orden)
            retirar.interval = a.bloquear ? 1500 : 4000
            retirar.restart()
        }
    }
    Timer { id: retirar; onTriggered: raiz.cubriendo = false }
    Timer { running: raiz.porConfirmar !== ""; interval: 3500; onTriggered: raiz.porConfirmar = "" }
}
