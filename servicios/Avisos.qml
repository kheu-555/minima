pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: raiz
    property bool noMolestar: false
    property var emergentes: []
    readonly property var historial: servidor.trackedNotifications.values.slice().reverse()

    function nombreDe(n) { return n.appName || "Notice" }
    readonly property var apps: {
        const v = []
        for (const n of historial) { const a = n.appName || "Notice"; if (!v.includes(a)) v.push(a) }
        return v
    }
    function deApp(app) { return historial.filter(n => (n.appName || "Notice") === app) }
    property var abiertos: ({})
    function alternarGrupo(app) { const c = Object.assign({}, abiertos); c[app] = !c[app]; abiertos = c }
    function limpiarApp(app) { deApp(app).forEach(n => n.dismiss()) }

    function ocultar(n) { emergentes = emergentes.filter(x => x !== n) }
    function limpiar() { servidor.trackedNotifications.values.slice().forEach(n => n.dismiss()) }

    NotificationServer {
        id: servidor
        actionsSupported: true
        bodySupported: true
        imageSupported: true
        keepOnReload: false

        onNotification: n => {
            n.tracked = true
            n.closed.connect(() => raiz.ocultar(n))
            const critica = n.urgency === NotificationUrgency.Critical
            if (!raiz.noMolestar || critica)
                raiz.emergentes = [n, ...raiz.emergentes].slice(0, 4)
        }
    }
}
