import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.servicios
import qs.componentes

Ventana {
    id: ventana
    nombre: "lanzador"
    cortina: telon

    function sinAcentos(s) { return (s || "").toLowerCase().normalize("NFD").replace(/[̀-ͯ]/g, "") }
    readonly property var apps: {
        const q = sinAcentos(buscar.text.trim())
        return DesktopEntries.applications.values
            .filter(a => !a.noDisplay)
            .filter(a => !q || sinAcentos([a.name, a.genericName, (a.keywords || []).join(" ")].join(" ")).includes(q))
            .sort((a, b) => (sinAcentos(b.name).startsWith(q) - sinAcentos(a.name).startsWith(q)) || a.name.localeCompare(b.name))
    }
    property bool portapapeles: false
    readonly property var copiados: {
        const q = sinAcentos(buscar.text.trim())
        return Portapapeles.historial.filter(e => !q || sinAcentos(e.texto).includes(q))
    }
    function pegar(e) {
        if (!e) return
        Portapapeles.copiar(e)
        Estado.cerrar()
    }
    function abrir(a) {
        if (!a) return
        if (a.runInTerminal) Quickshell.execDetached({ command: [Tema.terminal, "-e", ...a.command], workingDirectory: a.workingDirectory })
        else a.execute()
        Estado.cerrar()
    }
    onAbiertaChanged: if (abierta) {
        buscar.text = ""
        portapapeles = false
        lista.currentIndex = 0
        rejilla.currentIndex = 0
        rejilla.positionViewAtBeginning()
        buscar.forceActiveFocus()
    }

    Cortina {
        id: telon
        abierta: ventana.abierta
        origenY: 0
        width: Math.min(660, ventana.width)
        height: ventana.height

        Sube {
            id: titulo
            x: 32; y: 30; width: parent.width - 64
            avance: telon.tramo(0.5, 0.92)
            desdeArriba: true
            Texto { text: ventana.portapapeles ? "CLIPBOARD" : "WHAT TO OPEN?"; font.pixelSize: 44; font.weight: Font.Bold }
        }
        Bloque {
            id: cambio
            anchors { right: titulo.right; verticalCenter: titulo.verticalCenter }
            width: 150; height: 40
            border.color: Tema.texto; border.width: 2
            activo: ventana.portapapeles
            relleno: Tema.texto
            realce: Tema.lila
            opacity: telon.tramo(0.55, 0.95)
            onPulsado: { ventana.portapapeles = !ventana.portapapeles; buscar.forceActiveFocus() }
            Texto {
                anchors.centerIn: parent
                text: ventana.portapapeles ? "Apps" : "Clipboard"
                color: cambio.tinta
                font.pixelSize: 15; font.weight: Font.Bold
            }
        }

        TextInput {
            id: buscar
            anchors { top: titulo.bottom; topMargin: 18; left: titulo.left; right: titulo.right }
            focus: true
            color: Tema.texto
            selectionColor: Tema.lila
            selectedTextColor: Tema.noche
            font.family: Tema.fuente; font.pixelSize: 24
            clip: true
            onTextChanged: { rejilla.currentIndex = 0; lista.currentIndex = 0 }
            onAccepted: ventana.portapapeles ? ventana.pegar(ventana.copiados[lista.currentIndex]) : ventana.abrir(ventana.apps[rejilla.currentIndex])
            Keys.onPressed: e => {
                if (e.key === Qt.Key_V && (e.modifiers & Qt.ControlModifier)) { ventana.portapapeles = !ventana.portapapeles; e.accepted = true }
            }
            Keys.onLeftPressed: if (!ventana.portapapeles) rejilla.moveCurrentIndexLeft(); else event.accepted = false
            Keys.onRightPressed: if (!ventana.portapapeles) rejilla.moveCurrentIndexRight(); else event.accepted = false
            Keys.onUpPressed: ventana.portapapeles ? lista.decrementCurrentIndex() : rejilla.moveCurrentIndexUp()
            Keys.onDownPressed: ventana.portapapeles ? lista.incrementCurrentIndex() : rejilla.moveCurrentIndexDown()
            Keys.onTabPressed: if (ventana.portapapeles) lista.currentIndex = (lista.currentIndex + 1) % Math.max(1, lista.count)
                               else rejilla.currentIndex = (rejilla.currentIndex + 1) % Math.max(1, rejilla.count)
            Texto { visible: !buscar.text; text: "type to search"; font: buscar.font; x: 6 }
        }
        Rectangle {
            id: linea
            anchors { top: buscar.bottom; topMargin: 10; left: titulo.left }
            width: titulo.width * telon.tramo(0.55, 1); height: 6
            color: Tema.texto
        }

        ListView {
            id: lista
            anchors { top: linea.bottom; topMargin: 20; left: titulo.left; right: titulo.right; bottom: borrar.top; bottomMargin: 12 }
            visible: ventana.portapapeles
            clip: true; spacing: 8
            boundsBehavior: Flickable.StopAtBounds
            model: ventana.copiados
            currentIndex: 0
            highlightFollowsCurrentItem: true
            delegate: Item {
                id: fila
                required property var modelData
                required property int index
                readonly property int tono: index % 3
                width: lista.width; height: 78
                readonly property real entrada: telon.tramo(0.42 + Math.min(index, 8) * 0.03, 0.74 + Math.min(index, 8) * 0.03)
                Item {
                    width: parent.width; height: parent.height - 8
                    clip: true
                    Bloque {
                        id: tira
                        width: parent.width; height: parent.height
                        y: (fila.entrada - 1) * height
                        color: [Tema.lila, Tema.naranja, Tema.papel][fila.tono]
                        border.color: Tema.texto
                        border.width: fila.tono === 2 ? 2 : 0
                        resaltado: ListView.isCurrentItem
                        activeFocusOnTab: false
                        onPulsado: ventana.pegar(fila.modelData)
                        Texto {
                            x: 16; width: parent.width - 76
                            anchors.verticalCenter: parent.verticalCenter
                            text: fila.modelData.vista
                            color: tira.encima ? Tema.papel : fila.tono === 2 ? Tema.texto : Tema.noche
                            font.pixelSize: 15; font.weight: Font.Bold
                            wrapMode: Text.Wrap; maximumLineCount: 3
                            Behavior on color { ColorAnimation { duration: Tema.gesto } }
                        }
                    }
                    Bloque {
                        anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                        width: 30; height: 30; radius: 15
                        relleno: Tema.noche
                        color: Tema.papel
                        onPulsado: Portapapeles.quitar(fila.modelData)
                        Texto { anchors.centerIn: parent; text: "×"; font.pixelSize: 20; color: parent.encima ? Tema.papel : Tema.texto }
                    }
                }
            }
        }
        Bloque {
            id: borrar
            visible: ventana.portapapeles
            anchors { bottom: parent.bottom; bottomMargin: 24; left: titulo.left; right: titulo.right }
            height: 52
            color: Tema.naranja
            onPulsado: Portapapeles.borrar()
            Texto {
                anchors.centerIn: parent
                text: "CLEAR CLIPBOARD"
                color: borrar.encima ? Tema.papel : Tema.noche
                font.weight: Font.Bold; font.letterSpacing: 2
            }
        }
        GridView {
            id: rejilla
            anchors { top: linea.bottom; topMargin: 20; left: titulo.left; right: titulo.right; bottom: parent.bottom; bottomMargin: 24; rightMargin: -8 }
            visible: !ventana.portapapeles
            clip: true
            readonly property int columnas: width < 450 ? 2 : 3
            cellWidth: Math.floor(width / columnas)
            cellHeight: 142
            model: ventana.apps
            boundsBehavior: Flickable.StopAtBounds

            delegate: Item {
                id: celda
                required property var modelData
                required property int index
                readonly property int tono: index % 3
                width: rejilla.cellWidth; height: rejilla.cellHeight
                readonly property real entrada: telon.tramo(0.42 + Math.min(index, 11) * 0.025, 0.74 + Math.min(index, 11) * 0.023)

                Item {
                    width: parent.width - 8; height: parent.height - 8
                    clip: true
                    Bloque {
                        id: ficha
                        width: parent.width; height: parent.height
                        y: (celda.entrada - 1) * height
                        color: [Tema.lila, Tema.naranja, Tema.papel][celda.tono]
                        border.color: Tema.texto
                        border.width: celda.tono === 2 ? 2 : 0
                        resaltado: celda.GridView.isCurrentItem
                        activeFocusOnTab: false
                        onPulsado: ventana.abrir(celda.modelData)

                        Rectangle {
                            x: 14; y: 14; width: 48; height: 48; radius: 24

                            color: celda.tono === 2 && !ficha.encima ? Tema.lila : Tema.papel
                            Behavior on color { ColorAnimation { duration: Tema.gesto } }
                            IconImage {
                                id: icono
                                anchors.centerIn: parent
                                implicitSize: 32
                                source: Quickshell.iconPath(celda.modelData.icon, true)
                                visible: source.toString() !== ""
                            }
                            Texto {
                                anchors.centerIn: parent
                                visible: !icono.visible
                                text: celda.modelData.name.charAt(0).toUpperCase()
                                color: celda.tono === 2 && !ficha.encima ? Tema.noche : Tema.texto
                                font.pixelSize: 24; font.weight: Font.Bold
                            }
                        }
                        Texto {
                            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 14 }
                            text: celda.modelData.name
                            color: ficha.encima ? Tema.papel : celda.tono === 2 ? Tema.texto : Tema.noche
                            font.pixelSize: 16; font.weight: Font.Bold
                            wrapMode: Text.Wrap; maximumLineCount: 2
                            Behavior on color { ColorAnimation { duration: Tema.gesto } }
                        }
                    }
                }
            }
        }
        Texto {
            anchors.centerIn: rejilla
            visible: !ventana.portapapeles && rejilla.count === 0
            text: "Nothing here. Try another word."
        }
        Texto {
            anchors { centerIn: lista; verticalCenterOffset: -30 }
            width: lista.width - 40
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            visible: ventana.portapapeles && ventana.copiados.length === 0
            text: !Portapapeles.revisado ? "" : !Portapapeles.instalado ? "This needs wl-clipboard." : "You haven't copied anything yet."
        }
    }
}
