import QtQuick
import Quickshell
import qs.servicios
import qs.componentes

Ventana {
    id: ventana
    nombre: "ajustes"
    cortina: telon
    property string porConfirmar: ""
    property bool editando: false
    property bool verSalidas: false
    property bool verWidgets: false
    onAbiertaChanged: if (abierta) { porConfirmar = ""; editando = false; verSalidas = false; verWidgets = false; Sistema.refrescar(); Grabador.revisar() }
    Timer { running: ventana.porConfirmar !== ""; interval: 3500; onTriggered: ventana.porConfirmar = "" }

    function editarComando() {
        campo.text = Grabador.comando
        editando = true
        campo.forceActiveFocus()
        campo.cursorPosition = campo.length
    }
    function energia(accion) {
        if (accion.confirmar && porConfirmar !== accion.nombre) { porConfirmar = accion.nombre; return }
        Quickshell.execDetached(accion.orden)
        Estado.cerrar()
    }

    Cortina {
        id: telon
        abierta: ventana.abierta
        capa1: Tema.lila
        capa2: Tema.noche
        width: Math.min(460, ventana.width)
        height: Math.min(columna.implicitHeight + 56, ventana.height)
        y: ventana.height - height

        Column {
            id: columna
            x: 28; y: 28; width: parent.width - 56
            spacing: 12

            Sube {
                width: parent.width
                avance: telon.tramo(0.5, 0.92)
                Texto { text: "SETTINGS"; font.pixelSize: 40; font.weight: Font.Bold }
            }
            Deslizador {
                width: parent.width
                titulo: Sistema.silencio ? "Muted" : "Volume"
                disponible: Sistema.hayAudio
                valor: Sistema.silencio ? 0 : Sistema.volumen
                onMovido: v => Sistema.ponerVolumen(v)
                desplegable: true
                desplegado: ventana.verSalidas
                onPulsado: ventana.verSalidas = !ventana.verSalidas
            }
            Item {
                id: cajon
                width: parent.width
                property real avance: ventana.verSalidas ? 1 : 0
                Behavior on avance { NumberAnimation { duration: Tema.gesto; easing.type: Easing.InOutCubic } }
                readonly property real alto: Sistema.salidas.length ? Math.min(lista.contentHeight, 212) : 48
                height: (alto + columna.spacing) * avance - columna.spacing
                visible: avance > 0
                clip: true
                ListView {
                    id: lista
                    width: parent.width; height: cajon.alto
                    y: cajon.height - height
                    spacing: 4
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    model: Sistema.salidas
                    delegate: Bloque {
                        id: salida
                        required property var modelData
                        readonly property bool puesta: Sistema.salida === modelData
                        width: lista.width; height: 50
                        border.color: Tema.texto; border.width: 2
                        activo: puesta
                        relleno: Tema.texto
                        realce: Tema.lila
                        onPulsado: { Sistema.usarSalida(modelData); ventana.verSalidas = false }
                        Rectangle {
                            x: 18; anchors.verticalCenter: parent.verticalCenter
                            width: 14; height: 14; radius: 7
                            color: salida.puesta && !salida.realzado ? Tema.naranja : salida.tinta
                        }
                        Texto {
                            x: 46; width: parent.width - 60
                            anchors.verticalCenter: parent.verticalCenter
                            text: Sistema.nombreDe(salida.modelData)
                            color: salida.tinta
                            font.weight: Font.Bold
                        }
                    }
                }
                Texto {
                    anchors.centerIn: parent
                    visible: Sistema.salidas.length === 0
                    text: "No audio outputs found"
                }
            }
            Deslizador {
                width: parent.width
                titulo: "Brightness"
                relleno: Tema.naranja
                disponible: Sistema.brillo >= 0
                valor: Math.max(0, Sistema.brillo)
                onMovido: v => Sistema.ponerBrillo(v)
            }
            Row {
                spacing: 8
                Repeater {
                    model: 3
                    Bloque {
                        id: tecla
                        required property int index
                        readonly property bool on: [Sistema.wifi, Sistema.silencio, Avisos.noMolestar][index]
                        width: (columna.width - 16) / 3; height: 100
                        border.color: Tema.texto; border.width: 2
                        activo: on
                        relleno: Tema.texto
                        realce: Tema.lila
                        enabled: index === 0 ? Sistema.hayWifi : index === 1 ? Sistema.hayAudio : true
                        onPulsado: index === 0 ? Sistema.alternarWifi() : index === 1 ? Sistema.alternarSilencio() : Avisos.noMolestar = !Avisos.noMolestar
                        Texto {
                            x: 12; y: 12; width: parent.width - 24
                            text: ["Wi-Fi", "Mute", "Do not disturb"][tecla.index]
                            color: tecla.tinta
                            font.weight: Font.Bold; wrapMode: Text.Wrap
                        }
                        Texto {
                            anchors { left: parent.left; bottom: parent.bottom; margins: 12 }
                            text: !tecla.enabled ? "n/a" : tecla.on ? "yes" : "no"
                            color: tecla.tinta
                            font.pixelSize: 24; font.weight: Font.Bold
                        }
                    }
                }
            }
            Row {
                spacing: 8
                Bloque {
                    id: deImagen
                    width: (columna.width - 8) / 2; height: 80
                    border.color: Tema.texto; border.width: 2
                    activo: Fondos.coloresImagen
                    relleno: Tema.texto
                    realce: Tema.lila
                    onPulsado: Fondos.alternarColoresImagen()
                    Texto {
                        x: 12; y: 10; width: parent.width - 24
                        text: "Image colors"
                        color: deImagen.tinta
                        font.weight: Font.Bold; wrapMode: Text.Wrap
                    }
                    Texto {
                        anchors { left: parent.left; bottom: parent.bottom; margins: 12 }
                        text: Fondos.coloresImagen ? "yes" : "no"
                        color: deImagen.tinta
                        font.pixelSize: 24; font.weight: Font.Bold
                    }
                }
                Bloque {
                    id: widgetsBtn
                    width: (columna.width - 8) / 2; height: 80
                    border.color: Tema.texto; border.width: 2
                    activo: Fondos.widgetsEncendidos > 0 || ventana.verWidgets
                    relleno: Tema.texto
                    realce: Tema.lila
                    onPulsado: Fondos.alternarWidgetsImagen()
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onClicked: ventana.verWidgets = !ventana.verWidgets
                    }
                    Texto {
                        x: 12; y: 10; width: parent.width - 24
                        text: "Image widgets"
                        color: widgetsBtn.tinta
                        font.weight: Font.Bold; wrapMode: Text.Wrap
                    }
                    Texto {
                        anchors { left: parent.left; bottom: parent.bottom; margins: 12 }
                        text: Fondos.widgetsEncendidos === 3 ? "all" : Fondos.widgetsEncendidos === 0 ? "none" : Fondos.widgetsEncendidos + " of 3"
                        color: widgetsBtn.tinta
                        font.pixelSize: 24; font.weight: Font.Bold
                    }
                }
            }
            Item {
                width: parent.width
                property real avance: ventana.verWidgets ? 1 : 0
                Behavior on avance { NumberAnimation { duration: Tema.gesto; easing.type: Easing.InOutCubic } }
                height: (100 + columna.spacing) * avance - columna.spacing
                visible: avance > 0
                clip: true
                Row {
                    spacing: 8
                    Repeater {
                        model: 3
                        Bloque {
                            id: unWidget
                            required property int index
                            readonly property bool on: Fondos.widgetEstado(index)
                            width: (columna.width - 16) / 3; height: 100
                            border.color: Tema.texto; border.width: 2
                            activo: on
                            relleno: Tema.texto
                            realce: Tema.lila
                            onPulsado: Fondos.alternarWidget(index)
                            Texto {
                                x: 12; y: 10; width: parent.width - 24
                                text: ["Sphere", "Bottom bars", "Motion"][unWidget.index]
                                color: unWidget.tinta
                                font.weight: Font.Bold; wrapMode: Text.Wrap
                            }
                            Texto {
                                anchors { left: parent.left; bottom: parent.bottom; margins: 12 }
                                text: unWidget.on ? "yes" : "no"
                                color: unWidget.tinta
                                font.pixelSize: 24; font.weight: Font.Bold
                            }
                        }
                    }
                }
            }
            Row {
                spacing: 8
                Repeater {
                    model: 3
                    Bloque {
                        id: modo
                        required property int index
                        readonly property bool on: [Fondos.oscuro, Fondos.automatico, Fondos.porHora][index]
                        width: (columna.width - 16) / 3; height: 100
                        border.color: Tema.texto; border.width: 2
                        activo: on
                        relleno: Tema.texto
                        realce: Tema.lila
                        onPulsado: [Fondos.alternarOscuro, Fondos.alternarAutomatico, Fondos.alternarPorHora][index]()
                        Texto {
                            x: 12; y: 10; width: parent.width - 24
                            text: ["Dark mode", "Auto switch", "Dark at night"][modo.index]
                            color: modo.tinta
                            font.weight: Font.Bold; wrapMode: Text.Wrap
                        }
                        Texto {
                            anchors { left: parent.left; bottom: parent.bottom; margins: 12 }
                            text: modo.on ? "yes" : "no"
                            color: modo.tinta
                            font.pixelSize: 24; font.weight: Font.Bold
                        }
                    }
                }
            }
            Item {
                width: parent.width
                height: ventana.editando ? editor.implicitHeight : 72
                clip: true
                Behavior on height { NumberAnimation { duration: Tema.gesto; easing.type: Easing.InOutCubic } }
                Bloque {
                    id: grabar
                    width: parent.width; height: parent.height
                    border.color: Tema.texto; border.width: 2
                    relleno: Tema.naranja
                    realce: Tema.lila
                    activo: Grabador.grabando || Grabador.preparando
                    visible: !ventana.editando
                    onPulsado: {
                        if (!Grabador.disponible && !Grabador.grabando) return
                        const iba = Grabador.grabando
                        Grabador.alternar(Estado.pantalla)
                        if (!iba) Estado.cerrar()
                    }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onClicked: ventana.editarComando()
                    }
                    Rectangle {
                        x: 18; anchors.verticalCenter: parent.verticalCenter
                        width: 26; height: 26
                        radius: Grabador.grabando ? 4 : 13
                        color: grabar.encima ? Tema.noche : Tema.naranja
                        Behavior on radius { NumberAnimation { duration: Tema.gesto; easing.type: Easing.InOutCubic } }
                    }
                    Texto {
                        x: 60; anchors.verticalCenter: parent.verticalCenter
                        text: Grabador.grabando ? "Stop recording" : "Record screen"
                        color: grabar.encima ? Tema.noche : Tema.texto
                        font.pixelSize: 18; font.weight: Font.Bold
                    }
                    Texto {
                        anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
                        text: Grabador.grabando ? Grabador.tiempo : Grabador.disponible ? "" : "not installed"
                        color: grabar.encima ? Tema.noche : Tema.texto
                        font.pixelSize: Grabador.grabando ? 24 : 13; font.weight: Font.Bold
                    }
                }
                Rectangle {
                    id: editor
                    width: parent.width
                    implicitHeight: campo.y + campo.height + 104
                    height: parent.height
                    visible: ventana.editando
                    color: Tema.papel
                    border.color: Tema.texto; border.width: 2
                    Texto {
                        x: 14; y: 10
                        text: "RECORDING COMMAND"
                        font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 1.5
                    }
                    TextEdit {
                        id: campo
                        x: 14; y: 34; width: parent.width - 28
                        color: Tema.texto
                        selectionColor: Tema.lila
                        selectedTextColor: Tema.noche
                        font.family: "monospace"; font.pixelSize: 14
                        wrapMode: TextEdit.Wrap
                        textFormat: TextEdit.PlainText
                        selectByMouse: true
                        cursorDelegate: Rectangle { width: 2; color: Tema.naranja; visible: campo.cursorVisible }
                        function aceptar() { Grabador.guardar(text); ventana.editando = false; campo.focus = false }
                        Keys.onReturnPressed: aceptar()
                        Keys.onEnterPressed: aceptar()
                        Keys.onEscapePressed: { ventana.editando = false; campo.focus = false }
                    }
                    Row {
                        x: 14; y: campo.y + campo.height + 12
                        spacing: 8
                        Repeater {
                            model: [{ t: "1080p 60", r: "1920x1080" }, { t: "1440p 60", r: "2560x1440" }, { t: "4K 60", r: "3840x2160" }]
                            Bloque {
                                required property var modelData
                                width: (editor.width - 28 - 16) / 3; height: 40
                                border.color: Tema.texto; border.width: 2
                                relleno: Tema.naranja
                                onPulsado: { Grabador.guardar(Grabador.preajuste(modelData.r), Grabador.saturacion); ventana.editando = false; campo.focus = false }
                                Texto {
                                    anchors.centerIn: parent
                                    text: modelData.t
                                    color: parent.encima ? Tema.noche : Tema.texto
                                    font.pixelSize: 14; font.weight: Font.Bold
                                }
                            }
                        }
                    }
                    Texto {
                        x: 14; anchors { bottom: parent.bottom; bottomMargin: 10 }
                        width: parent.width - 28
                        text: "Enter saves · Esc cancels · empty restores · buttons: very high quality + saturation"
                        font.pixelSize: 12
                    }
                }
            }
        }
    }
}
