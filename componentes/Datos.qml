import QtQuick
import Quickshell
import qs.servicios

Ficha {
    id: raiz
    required property int cual

    readonly property var dias: ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    readonly property var meses: ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    SystemClock { id: reloj; precision: SystemClock.Minutes }
    function pct(v) { return v < 0 ? "—" : Math.round(v * 100) + " %" }
    function diaDelAnio(f) { return Math.round((Date.UTC(f.getFullYear(), f.getMonth(), f.getDate()) - Date.UTC(f.getFullYear(), 0, 1)) / 86400000) + 1 }
    function semana(f) {
        const d = new Date(Date.UTC(f.getFullYear(), f.getMonth(), f.getDate()))
        d.setUTCDate(d.getUTCDate() + 4 - (d.getUTCDay() || 7))
        return Math.ceil(((d - Date.UTC(d.getUTCFullYear(), 0, 1)) / 86400000 + 1) / 7)
    }

    readonly property var ficha: {
        const f = reloj.date
        if (cual === 1) {
            const l = [{ n: "memory" + (Info.memoriaTotal ? " of " + Math.round(Info.memoriaTotal) + " GB" : ""), v: pct(Info.memoria) },
                       { n: "disk", v: pct(Info.disco) },
                       { n: "uptime", v: Info.encendido }]
            if (Info.bateria >= 0) l.push({ n: "battery " + Info.cargando, v: Info.bateria + " %" })
            return { t: "system", g: pct(Info.cpu), d: "of processor", f: l }
        }
        if (cual === 2) return {
            t: "today", g: Qt.formatTime(f, "HH:mm"), d: dias[f.getDay()] + ", " + meses[f.getMonth()] + " " + f.getDate(),
            f: [{ n: "week", v: String(semana(f)) },
                { n: "day of year", v: String(diaDelAnio(f)) },
                { n: "left", v: (diaDelAnio(new Date(f.getFullYear(), 11, 31)) - diaDelAnio(f)) + " days" }]
        }
        if (cual === 3) {
            if (!Info.interfaz) return { t: "network", g: "offline", d: "", f: [] }
            return {
                t: "network", g: Info.wifi || "wired", d: Info.interfaz,
                f: [{ n: "download", v: Info.velocidad(Info.bajada) },
                    { n: "upload", v: Info.velocidad(Info.subida) },
                    { n: "local address", v: Info.ip || "—" }]
            }
        }
        const p = Info.reproductor
        const salida = Sistema.salida ? Sistema.nombreDe(Sistema.salida) : "—"
        const l = [{ n: "volume", v: !Sistema.hayAudio ? "—" : Sistema.silencio ? "muted" : pct(Sistema.volumen) },
                   { n: "output", v: salida }]
        if (!p || !p.trackTitle) return { t: "sound", g: Audio.sonando ? "playing" : "quiet", d: "", f: l }
        return { t: p.isPlaying ? "playing" : "paused", g: p.trackTitle, d: p.trackArtist || p.identity, f: l }
    }
    titulo: ficha.t
    grande: ficha.g
    detalle: ficha.d
    filas: ficha.f
}
