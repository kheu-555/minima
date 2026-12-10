

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import qs.servicios
import qs.componentes

Scope {
    id: raiz
    property string clave: ""
    property string aviso: ""
    property bool comprobando: false
    property int fallos: 0
    property bool saliendo: false
    readonly property var dias: ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]
    readonly property var meses: ["january", "february", "march", "april", "may", "june", "july", "august", "september", "october", "november", "december"]

    function probar() {
        if (comprobando || saliendo || clave === "") return
        aviso = ""
        comprobando = true
        pam.start()
    }
    function tecla(e) {
        if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { probar(); return }
        if (comprobando || saliendo) return
        if (e.key === Qt.Key_Backspace) clave = e.modifiers & Qt.ControlModifier ? "" : clave.slice(0, -1)
        else if (e.key === Qt.Key_Escape) clave = ""
        else if (e.text.length === 1 && e.text >= " " && !(e.modifiers & Qt.ControlModifier)) clave += e.text
        if (aviso !== "" && clave !== "") aviso = ""
    }

    Timer {
        id: salida
        interval: 1250
        onTriggered: {
            Energia.revelar()
            Estado.bloqueado = false
            raiz.saliendo = false
            Energia.soltar()
        }
    }

    PamContext {
        id: pam
        configDirectory: Quickshell.shellPath("pam")
        config: "minima"
        onPamMessage: if (responseRequired) respond(raiz.clave)
        onCompleted: result => {
            raiz.comprobando = false
            raiz.clave = ""
            if (result === PamResult.Success) { raiz.fallos = 0; raiz.saliendo = true; salida.start() }
            else { raiz.fallos++; raiz.aviso = result === PamResult.MaxTries ? "Too many attempts. Wait a moment." : "Wrong password. Try again." }
        }
        onError: { raiz.comprobando = false; raiz.clave = ""; raiz.aviso = "Could not check it (PAM)." }
    }

    WlSessionLock {
        locked: Estado.bloqueado
        onLockedChanged: if (locked) { raiz.clave = ""; raiz.aviso = "" }

        WlSessionLockSurface {
            id: superficie
            readonly property var paleta: Fondos.franjas ? Fondos.franjaActual : Fondos.actual
            color: paleta.fondo

            Composicion {
                id: fondoBloqueo
                anchors.fill: parent
                margen: 0
                destino: Fondos.actual
                oscuro: Fondos.oscuro
                franjas: Fondos.franjas

                franjaDestino: Fondos.franjaActual
            }

            Connections { target: raiz; function onSaliendoChanged() { if (raiz.saliendo) fondoBloqueo.hundir() } }
            SystemClock { id: reloj; precision: SystemClock.Minutes }

            Item {
                id: contenido
                anchors.fill: parent
                focus: true
                property real entrada: 0
                SequentialAnimation on entrada {
                    running: true
                    PauseAnimation { duration: 700 }
                    NumberAnimation { to: 1; duration: 1100; easing.type: Easing.OutCubic }
                }
                opacity: raiz.saliendo ? 0 : entrada
                Behavior on opacity { enabled: raiz.saliendo; NumberAnimation { duration: 700; easing.type: Easing.InOutCubic } }
                Keys.onPressed: e => { raiz.tecla(e); e.accepted = true }

                Column {
                    x: 56; anchors.bottom: parent.bottom; anchors.bottomMargin: 64
                    spacing: 4
                    Text {
                        text: Qt.formatTime(reloj.date, "HH:mm")
                        color: superficie.paleta.texto
                        font.family: Tema.fuente; font.weight: Font.Bold
                        font.pixelSize: Math.round(Math.min(contenido.height * 0.2, contenido.width * 0.11))
                        lineHeight: 0.85
                    }
                    Text {
                        text: (raiz.dias[reloj.date.getDay()] + " " + raiz.meses[reloj.date.getMonth()] + " " + reloj.date.getDate()).toUpperCase()
                        color: superficie.paleta.texto
                        font.family: Tema.fuente; font.weight: Font.Bold
                        font.pixelSize: 20; font.letterSpacing: 4
                    }
                    Item { width: 1; height: 22 }
                    Row {
                        id: puntos
                        spacing: 10
                        height: 26
                        transform: Translate { id: temblor }
                        SequentialAnimation {
                            running: raiz.aviso !== "" && raiz.fallos > 0
                            loops: 1
                            NumberAnimation { target: temblor; property: "x"; to: -14; duration: 60 }
                            NumberAnimation { target: temblor; property: "x"; to: 14; duration: 90 }
                            NumberAnimation { target: temblor; property: "x"; to: -8; duration: 80 }
                            NumberAnimation { target: temblor; property: "x"; to: 0; duration: 70 }
                        }
                        Repeater {
                            model: Math.min(raiz.clave.length, 32)
                            Rectangle {
                                width: 22; height: 22; radius: 11
                                color: index % 2 ? Tema.lila : Tema.naranja
                                scale: 0
                                Component.onCompleted: scale = 1
                                Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
                            }
                        }
                        Text {
                            visible: raiz.clave.length === 0
                            text: raiz.comprobando ? "checking…" : raiz.aviso !== "" ? raiz.aviso : "type your password"
                            color: superficie.paleta.texto
                            opacity: raiz.aviso !== "" ? 1 : 0.6
                            font.family: Tema.fuente; font.pixelSize: 18; font.weight: Font.Medium
                        }
                    }
                }
            }
        }
    }
}
