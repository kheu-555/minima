
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

Singleton {
    id: raiz
    property real cpu: -1
    property real memoria: -1
    property real memoriaTotal: 0
    property real disco: -1
    property string discoLibre: ""
    property int bateria: -1
    property string cargando: ""
    property string encendido: "—"
    property string equipo: ""
    property string sistema: ""
    property string interfaz: ""
    property string wifi: ""
    property string ip: ""
    property real bajada: -1
    property real subida: -1
    property var antesCpu: null
    property var antesRed: null

    readonly property var reproductor: {
        const l = Mpris.players.values
        return l.find(p => p.isPlaying) || l[0] || null
    }

    function leer() { if (!lectura.running) lectura.running = true }
    function velocidad(b) {
        if (b < 0) return "—"
        if (b < 1000) return Math.round(b) + " B/s"
        if (b < 1000000) return Math.round(b / 1000) + " kB/s"
        return (b / 1000000).toFixed(1) + " MB/s"
    }
    function procesar(texto) {
        const d = {}
        for (const l of texto.split("\n")) {
            const i = l.indexOf("=")
            if (i > 0) d[l.slice(0, i)] = l.slice(i + 1).trim()
        }
        const ahora = Date.now()
        const n = (d.cpu || "").split(/\s+/).slice(1, 9).map(Number)
        if (n.length === 8) {
            const c = { t: n.reduce((a, b) => a + b, 0), q: n[3] + n[4] }
            if (antesCpu && c.t > antesCpu.t) cpu = Math.max(0, Math.min(1, 1 - (c.q - antesCpu.q) / (c.t - antesCpu.t)))
            antesCpu = c
        }
        const total = Number(d.total), libre = Number(d.disponible)
        if (total) { memoria = 1 - libre / total; memoriaTotal = total / 1048576 }
        const df = (d.disco || "").split(/\s+/)
        if (df.length >= 6) { disco = parseInt(df[4]) / 100; discoLibre = Math.round(Number(df[3]) / 1048576) + " GB free" }
        bateria = d.bateria ? Number(d.bateria) : -1
        cargando = d.estado === "Charging" ? "charging" : ""
        const s = parseFloat(d.arriba)
        if (!isNaN(s)) {
            const dias = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60)
            encendido = dias ? dias + " d " + h + " h" : h ? h + " h " + m + " min" : m + " min"
        }
        equipo = d.equipo || ""
        sistema = d.sistema || ""
        wifi = d.wifi || ""
        ip = d.ip || ""
        const rx = Number(d.rx), tx = Number(d.tx)
        if (d.interfaz && antesRed && antesRed.i === d.interfaz && ahora > antesRed.h) {
            const t = (ahora - antesRed.h) / 1000
            bajada = Math.max(0, rx - antesRed.rx) / t
            subida = Math.max(0, tx - antesRed.tx) / t
        } else { bajada = -1; subida = -1 }
        interfaz = d.interfaz || ""
        antesRed = { i: interfaz, rx: rx, tx: tx, h: ahora }
    }

    Process {
        id: lectura
        command: ["sh", "-c", `
echo "cpu=$(head -n1 /proc/stat)"
awk '/^MemTotal:/{print "total="$2} /^MemAvailable:/{print "disponible="$2}' /proc/meminfo
echo "disco=$(df -P / | tail -n1)"
echo "arriba=$(cat /proc/uptime)"
echo "equipo=$(uname -n)"
echo "sistema=$(. /etc/os-release 2>/dev/null; echo "$NAME")"
for b in /sys/class/power_supply/BAT*; do
  [ -r "$b/capacity" ] && { echo "bateria=$(cat "$b/capacity")"; echo "estado=$(cat "$b/status")"; break; }
done
i=$(awk '$2=="00000000"{print $1; exit}' /proc/net/route)
if [ -n "$i" ]; then
  echo "interfaz=$i"
  echo "rx=$(cat /sys/class/net/$i/statistics/rx_bytes)"
  echo "tx=$(cat /sys/class/net/$i/statistics/tx_bytes)"
  echo "ip=$(ip -4 -o addr show dev "$i" 2>/dev/null | awk '{split($4,a,"/"); print a[1]; exit}')"
  if [ -d /sys/class/net/$i/wireless ]; then
    w=$(iwgetid -r 2>/dev/null)
    [ -n "$w" ] || w=$(nmcli -t -f active,ssid dev wifi list --rescan no 2>/dev/null | sed -n 's/^yes://p;s/^sí://p' | head -n1)
    echo "wifi=\${w:-wifi}"
  fi
fi
`]
        stdout: StdioCollector { onStreamFinished: raiz.procesar(text) }
    }
}
