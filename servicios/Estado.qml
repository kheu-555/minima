pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property string panel: ""
    property bool bloqueado: false
    property var pantalla: null

    function alternar(nombre, enPantalla) {
        if (panel === nombre) { panel = ""; return }
        if (enPantalla) pantalla = enPantalla
        panel = nombre
    }
    function cerrar() { panel = "" }
}
