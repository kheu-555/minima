pragma Singleton
import QtQuick
import Quickshell

Singleton {

    readonly property color baseCrema: "#F6F2EA"
    readonly property color baseNoche: "#17203A"
    readonly property color baseNaranja: "#FF6B2C"
    readonly property color baseLila: "#A9ABFF"

    readonly property bool deImagen: Fondos.coloresImagen && Fondos.imagen !== "" && Fondos.extraidos !== null
    property color crema: deImagen ? Fondos.extraidos.crema : baseCrema
    property color noche: deImagen ? Fondos.extraidos.noche : baseNoche
    property color naranja: deImagen ? Fondos.extraidos.acento : baseNaranja
    property color lila: deImagen ? Fondos.extraidos.acento2 : baseLila
    Behavior on crema { ColorAnimation { duration: 900 } }
    Behavior on noche { ColorAnimation { duration: 900 } }
    Behavior on naranja { ColorAnimation { duration: 900 } }
    Behavior on lila { ColorAnimation { duration: 900 } }

    readonly property bool oscuro: Fondos.oscuro
    property color papel: oscuro ? noche : crema
    property color texto: oscuro ? crema : noche
    Behavior on papel { ColorAnimation { duration: 600 * ritmo } }
    Behavior on texto { ColorAnimation { duration: 600 * ritmo } }

    readonly property real ritmo: 1.0
    readonly property int cortina: 720 * ritmo
    readonly property int gesto: 380 * ritmo

    readonly property int amanecer: 7
    readonly property int anochecer: 19

    readonly property int barra: 76

    readonly property string usuario: {
        const u = Quickshell.env("USER") || Quickshell.env("LOGNAME") || (Quickshell.env("HOME") || "").split("/").pop()
        return u.charAt(0).toUpperCase() + u.slice(1)
    }
    readonly property string frase: usuario === "" ? "Alo" : "Alo " + usuario

    readonly property int cicloFondo: 5
    readonly property string terminal: Quickshell.env("TERMINAL") || "foot"

    readonly property string fuente: cargador.status === FontLoader.Ready ? cargador.name : "sans-serif"
    FontLoader { id: cargador; source: Qt.resolvedUrl("../fuentes/SpaceGrotesk-Medium.ttf") }
    FontLoader { source: Qt.resolvedUrl("../fuentes/SpaceGrotesk-Bold.ttf") }
}
