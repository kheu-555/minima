pragma Singleton
import QtQuick
import Quickshell

Singleton {

    readonly property color crema: "#F6F2E9"
    readonly property color noche: "#131D3A"
    readonly property color naranja: "#FF5913"
    readonly property color lila: "#9FA1FF"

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

    readonly property string usuario: Quickshell.env("USER") || Quickshell.env("LOGNAME") || ""
    readonly property string frase: usuario !== "" ? "Alo " + usuario : "Alo"

    readonly property int cicloFondo: 5
    readonly property string terminal: Quickshell.env("TERMINAL") || "foot"

    readonly property string fuente: cargador.status === FontLoader.Ready ? cargador.name : "sans-serif"
    FontLoader { id: cargador; source: Qt.resolvedUrl("../fuentes/SpaceGrotesk-Medium.ttf") }
    FontLoader { source: Qt.resolvedUrl("../fuentes/SpaceGrotesk-Bold.ttf") }
}
