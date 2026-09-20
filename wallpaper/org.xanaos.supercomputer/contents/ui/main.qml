import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.ksysguard.sensors 1.0 as Sensors

WallpaperItem {
    id: root
    clip: true
    accentColor: "#35dcff"

    // Police embarquée dans le plugin. Un fichier QML ne peut avoir qu'un
    // seul objet racine : FontLoader doit donc être enfant de WallpaperItem.
    FontLoader {
        id: gunshipFont
        source: Qt.resolvedUrl("../fonts/gunship.ttf")
    }


    // ---------------------------------------------------------------------
    // XANA Supercalculateur - V5
    // Template 1672 x 941 sans texte pré-imprimé.
    // Toute la typographie et les vraies données sont rendues en QML.
    // Le contenu QML n'est pas mis à l'échelle comme une texture :
    // les coordonnées sont converties vers la résolution réelle afin de
    // conserver un texte aussi net que possible.
    // ---------------------------------------------------------------------

    readonly property real designWidth: 1672
    readonly property real designHeight: 941
    readonly property real uiScale: Math.min(width / designWidth, height / designHeight)
    readonly property real contentWidth: designWidth * uiScale
    readonly property real contentHeight: designHeight * uiScale
    readonly property real offsetX: (width - contentWidth) / 2
    readonly property real offsetY: (height - contentHeight) / 2

    property date now: new Date()
    property var cpuHistory: []
    property var memoryHistory: []
    property var gpuHistory: []
    property var pressureHistory: []
    property int historyLength: 56
    property string localIpv4: "--"
    property string networkGateway: "--"
    property string networkDns: "--"
    property string networkInterface: "--"
    readonly property string networkInfoCommand: {
        var scriptUrl = String(Qt.resolvedUrl("../scripts/network-info"))
        var scriptPath = decodeURIComponent(scriptUrl.replace(/^file:\/\//, ""))
        return "'" + scriptPath.replace(/'/g, "'\\''") + "'"
    }

    readonly property color cyan: "#58e6ff"
    readonly property color cyanSoft: "#38bdd8"
    readonly property color cyanDim: "#207f96"
    readonly property color green: "#42e6b2"
    readonly property color orange: "#ffb34d"
    readonly property color red: "#ff655f"
    // Données techniques : monospace pour rester parfaitement lisibles.
    readonly property string hudFont: "monospace"

    // La locale Qt suit celle de la session Plasma. Le français est utilisé
    // pour fr, fr_FR, fr_CA, etc. ; l'anglais sert de langue de secours pour
    // toutes les autres locales jusqu'à l'ajout d'un catalogue dédié.
    readonly property string systemLanguage: {
        var localeName = String(Qt.locale().name).toLowerCase().replace("-", "_")
        return localeName === "fr" || localeName.indexOf("fr_") === 0 ? "fr" : "en"
    }
    readonly property var translations: ({
        "fr": {
            "systemStatus": "STATUT SYSTÈME",
            "virtualCore": "CŒUR VIRTUEL",
            "networkLink": "LIAISON RÉSEAU",
            "analysisCenter": "CENTRE D'ANALYSE",
            "terminal": "TERMINAL",
            "scanner": "SCANNER",
            "systemLogs": "LOGS SYSTÈME",
            "virtualMap": "CARTE VIRTUELLE - SECTEUR LYOKO",
            "adminAccess": "NIVEAU D'ACCÈS\nADMINISTRATEUR",
            "systemIntegrity": "INTÉGRITÉ SYSTÈME",
            "alert": "ALERTE",
            "monitoring": "SURVEILLANCE",
            "optimal": "OPTIMALE",
            "warningShort": "ATTN",
            "high": "HAUT",
            "disk": "DISQUE",
            "control": "CONTRÔLE",
            "diagnostic": "DIAGNOSTIC",
            "simulation": "SIMULATION",
            "security": "SÉCURITÉ",
            "reports": "RAPPORTS",
            "interfaces": "INTERFACES",
            "signal": "SIGNAL",
            "frequency": "FRÉQUENCE",
            "phase": "PHASE",
            "coherence": "COHÉRENCE",
            "entropy": "ENTROPIE",
            "settings": "PARAMÈTRES",
            "prediction": "PRÉDICTION",
            "components": "COMPOSANTS",
            "modeExploration": "MODE          EXPLORATION",
            "targetUnknown": "CIBLE         INCONNUE",
            "depth": "PROFONDEUR    -3200 m",
            "resolutionUltra": "RÉSOLUTION    ULTRA",
            "filterActive": "FILTRE        ACTIF",
            "memory": "MÉMOIRE",
            "storage": "STOCKAGE",
            "sensors": "CAPTEURS",
            "analysisRunning": "ANALYSE EN COURS",
            "ksysguardConnected": "LIAISON KSystemStats ÉTABLIE",
            "sensorSync": "SYNCHRONISATION DES CAPTEURS : OK",
            "systemClock": "HORLOGE SYSTÈME",
            "realTimeMetrics": "MÉTRIQUES TEMPS RÉEL",
            "download": "TÉLÉCHARGEMENT",
            "upload": "ENVOI",
            "activeTower": "TOUR ACTIVE",
            "inactiveTower": "TOUR INACTIVE",
            "pointOfInterest": "POINT D'INTÉRÊT",
            "threatDetected": "MENACE DÉTECTÉE",
            "restrictedArea": "ZONE INTERDITE",
            "activeScan": "SCAN\nACTIF",
            "sensorInit": "INITIALISATION DES CAPTEURS",
            "temperature": "TEMPÉRATURE",
            "network": "RÉSEAU",
            "state": "ÉTAT",
            "processorLoad": "CHARGE CPU",
            "graphicsLoad": "CHARGE GPU",
            "memoryLoad": "CHARGE MÉMOIRE",
            "cpuFrequency": "FRÉQUENCE CPU",
            "systemPressure": "PRESSION SYSTÈME",
            "graphics": "GPU",
            "vram": "VRAM",
            "swap": "SWAP",
            "host": "HÔTE",
            "operatingSystem": "SYSTÈME",
            "kernel": "NOYAU",
            "uptime": "ACTIVITÉ",
            "localAddress": "IP LOCALE",
            "gateway": "PASSERELLE",
            "dns": "DNS",
            "interface": "INTERFACE",
            "read": "LECTURE",
            "write": "ÉCRITURE"
        },
        "en": {
            "systemStatus": "SYSTEM STATUS",
            "virtualCore": "VIRTUAL CORE",
            "networkLink": "NETWORK LINK",
            "analysisCenter": "ANALYSIS CENTER",
            "terminal": "TERMINAL",
            "scanner": "SCANNER",
            "systemLogs": "SYSTEM LOGS",
            "virtualMap": "VIRTUAL MAP - LYOKO SECTOR",
            "adminAccess": "ACCESS LEVEL\nADMINISTRATOR",
            "systemIntegrity": "SYSTEM INTEGRITY",
            "alert": "ALERT",
            "monitoring": "MONITORING",
            "optimal": "OPTIMAL",
            "warningShort": "WARN",
            "high": "HIGH",
            "disk": "DISK",
            "control": "CONTROL",
            "diagnostic": "DIAGNOSTIC",
            "simulation": "SIMULATION",
            "security": "SECURITY",
            "reports": "REPORTS",
            "interfaces": "INTERFACES",
            "signal": "SIGNAL",
            "frequency": "FREQUENCY",
            "phase": "PHASE",
            "coherence": "COHERENCE",
            "entropy": "ENTROPY",
            "settings": "SETTINGS",
            "prediction": "PREDICTION",
            "components": "COMPONENTS",
            "modeExploration": "MODE          EXPLORATION",
            "targetUnknown": "TARGET        UNKNOWN",
            "depth": "DEPTH         -3200 m",
            "resolutionUltra": "RESOLUTION    ULTRA",
            "filterActive": "FILTER        ACTIVE",
            "memory": "MEMORY",
            "storage": "STORAGE",
            "sensors": "SENSORS",
            "analysisRunning": "ANALYSIS IN PROGRESS",
            "ksysguardConnected": "KSystemStats LINK ESTABLISHED",
            "sensorSync": "SENSOR SYNCHRONIZATION: OK",
            "systemClock": "SYSTEM CLOCK",
            "realTimeMetrics": "REAL-TIME METRICS",
            "download": "DOWNLOAD",
            "upload": "UPLOAD",
            "activeTower": "ACTIVE TOWER",
            "inactiveTower": "INACTIVE TOWER",
            "pointOfInterest": "POINT OF INTEREST",
            "threatDetected": "THREAT DETECTED",
            "restrictedArea": "RESTRICTED AREA",
            "activeScan": "ACTIVE\nSCAN",
            "sensorInit": "SENSOR INITIALIZATION",
            "temperature": "TEMPERATURE",
            "network": "NETWORK",
            "state": "STATUS",
            "processorLoad": "CPU LOAD",
            "graphicsLoad": "GPU LOAD",
            "memoryLoad": "MEMORY LOAD",
            "cpuFrequency": "CPU FREQUENCY",
            "systemPressure": "SYSTEM PRESSURE",
            "graphics": "GPU",
            "vram": "VRAM",
            "swap": "SWAP",
            "host": "HOST",
            "operatingSystem": "SYSTEM",
            "kernel": "KERNEL",
            "uptime": "UPTIME",
            "localAddress": "LOCAL IP",
            "gateway": "GATEWAY",
            "dns": "DNS",
            "interface": "INTERFACE",
            "read": "READ",
            "write": "WRITE"
        }
    })

    // Titres : Gunship si chargée, sinon fallback monospace.
    readonly property string titleFont: (gunshipFont.status === FontLoader.Ready && gunshipFont.name !== "")
                                        ? gunshipFont.name
                                        : hudFont

    function t(key) {
        var catalog = translations[systemLanguage] || translations.en
        return catalog[key] !== undefined ? catalog[key] : key
    }

    function p(value) {
        return Math.round(value * uiScale)
    }

    function numeric(value, fallback) {
        var n = Number(value)
        return isFinite(n) ? n : fallback
    }

    function clamp(value, minimum, maximum) {
        return Math.max(minimum, Math.min(maximum, value))
    }

    function percent(value) {
        return Math.round(clamp(numeric(value, 0), 0, 100)) + "%"
    }

    function sensorPercentText(sensor, fallback) {
        if (!sensor || sensor.formattedValue === undefined || String(sensor.formattedValue).trim() === "") {
            return fallback
        }
        return percent(sensor.value)
    }

    // Progression journalière de l'analyse :
    // 00:00 = 0 %, 23:59 = 100 %, puis remise à 0 % à minuit.
    // La progression évolue minute par minute afin que 23:59 corresponde
    // exactement à 100 %.
    function dailyAnalysisProgress() {
        var minutesSinceMidnight = now.getHours() * 60 + now.getMinutes()
        return clamp((minutesSinceMidnight / 1439.0) * 100.0, 0, 100)
    }

    function sensorText(sensor, fallback) {
        if (sensor && sensor.formattedValue !== undefined && sensor.formattedValue !== "") {
            return String(sensor.formattedValue)
        }
        return fallback
    }

    function compactSensorText(sensor, fallback, maxLen) {
        var t = sensorText(sensor, fallback).replace(/\s+/g, " ").trim()
        if (maxLen !== undefined && t.length > maxLen) {
            t = t.slice(0, Math.max(0, maxLen - 1)) + "…"
        }
        return t
    }

    function pushHistory(array, value) {
        array.push(clamp(numeric(value, 0), 0, 100))
        while (array.length > historyLength) {
            array.shift()
        }
    }

    function vramPercent() {
        var used = numeric(gpuUsedVram.value, 0)
        var total = numeric(gpuTotalVram.value, 0)
        return total > 0 ? clamp((used / total) * 100, 0, 100) : 0
    }

    function vramPercentText() {
        return numeric(gpuTotalVram.value, 0) > 0 ? percent(vramPercent()) : "--"
    }

    function vramText(maxLen) {
        var used = compactSensorText(gpuUsedVram, "--", maxLen)
        var total = compactSensorText(gpuTotalVram, "--", maxLen)
        var result = used + " / " + total
        return result.length > maxLen ? result.slice(0, Math.max(0, maxLen - 1)) + "…" : result
    }

    function networkIsAvailable(value) {
        return value !== undefined && value !== null && String(value).trim() !== "" && String(value) !== "--"
    }

    function applyNetworkInfo(output) {
        var lines = String(output).split(/\r?\n/)
        for (var i = 0; i < lines.length; ++i) {
            var separator = lines[i].indexOf("=")
            if (separator <= 0) {
                continue
            }
            var key = lines[i].slice(0, separator)
            var value = lines[i].slice(separator + 1).trim() || "--"
            if (key === "IP") {
                localIpv4 = value
            } else if (key === "GATEWAY") {
                networkGateway = value
            } else if (key === "DNS") {
                networkDns = value
            } else if (key === "INTERFACE") {
                networkInterface = value
            }
        }
    }

    function drawGraph(canvas, values, color) {
        var ctx = canvas.getContext("2d")
        ctx.clearRect(0, 0, canvas.width, canvas.height)

        if (!values || values.length < 2) {
            return
        }

        ctx.strokeStyle = "rgba(83,222,255,0.12)"
        ctx.lineWidth = Math.max(1, uiScale)
        for (var gy = 1; gy < 4; ++gy) {
            var yy = gy * canvas.height / 4
            ctx.beginPath()
            ctx.moveTo(0, yy)
            ctx.lineTo(canvas.width, yy)
            ctx.stroke()
        }

        ctx.strokeStyle = color
        ctx.lineWidth = Math.max(1, 1.3 * uiScale)
        ctx.beginPath()

        for (var i = 0; i < values.length; ++i) {
            var x = i * (canvas.width - 1) / Math.max(1, values.length - 1)
            var y = canvas.height - (clamp(values[i], 0, 100) / 100.0) * (canvas.height - 2) - 1
            if (i === 0) {
                ctx.moveTo(x, y)
            } else {
                ctx.lineTo(x, y)
            }
        }
        ctx.stroke()
    }

    function healthLevel() {
        var cpu = numeric(cpuUsage.value, 0)
        var ram = numeric(memoryUsage.value, 0)
        var disk = numeric(diskUsage.value, 0)
        if (cpu >= 90 || ram >= 90 || disk >= 95) {
            return "alert"
        }
        if (cpu >= 75 || ram >= 80 || disk >= 85) {
            return "monitoring"
        }
        return "optimal"
    }

    function healthState() {
        return t(healthLevel())
    }

    function healthColor() {
        var level = healthLevel()
        return level === "alert" ? red : (level === "monitoring" ? orange : green)
    }

    // ---------------------------------------------------------------------
    // Capteurs KSystemStats
    // ---------------------------------------------------------------------

    Sensors.Sensor { id: cpuUsage; sensorId: "cpu/all/usage" }
    Sensors.Sensor { id: memoryUsage; sensorId: "memory/physical/usedPercent" }
    Sensors.Sensor { id: diskUsage; sensorId: "disk/all/usedPercent" }
    Sensors.Sensor { id: diskRead; sensorId: "disk/all/read" }
    Sensors.Sensor { id: diskWrite; sensorId: "disk/all/write" }
    Sensors.Sensor { id: networkDown; sensorId: "network/all/download" }
    Sensors.Sensor { id: networkUp; sensorId: "network/all/upload" }
    Sensors.Sensor { id: cpuTemperature; sensorId: "cpu/all/averageTemperature" }
    Sensors.Sensor { id: cpuAverageFrequency; sensorId: "cpu/all/averageFrequency" }
    Sensors.Sensor { id: cpuPressure; sensorId: "pressure/cpu/some10Sec" }
    Sensors.Sensor { id: gpuUsage; sensorId: "gpu/all/usage" }
    Sensors.Sensor { id: gpuUsedVram; sensorId: "gpu/all/usedVram" }
    Sensors.Sensor { id: gpuTotalVram; sensorId: "gpu/all/totalVram" }
    Sensors.Sensor { id: swapUsage; sensorId: "memory/swap/usedPercent" }
    Sensors.Sensor { id: systemHostname; sensorId: "os/system/hostname" }
    Sensors.Sensor { id: systemPrettyName; sensorId: "os/system/prettyName" }
    Sensors.Sensor { id: kernelPrettyName; sensorId: "os/kernel/prettyName" }
    Sensors.Sensor { id: plasmaVersion; sensorId: "os/plasma/plasmaVersion" }
    Sensors.Sensor { id: systemUptime; sensorId: "os/system/uptime" }

    // KSystemStats expose les adresses par nom d'interface. Comme celui-ci
    // varie entre Ethernet, Wi-Fi, VM et matériel réel, un collecteur XanaOS
    // détecte la route active et renvoie quatre valeurs locales seulement.
    Plasma5Support.DataSource {
        id: networkInfoSource
        engine: "executable"
        connectedSources: [root.networkInfoCommand]
        interval: 30000
        onNewData: function(sourceName, data) {
            if (Number(data["exit code"]) === 0) {
                root.applyNetworkInfo(String(data["stdout"] || ""))
            }
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: {
            root.now = new Date()
            root.pushHistory(root.cpuHistory, cpuUsage.value)
            root.pushHistory(root.memoryHistory, memoryUsage.value)
            root.pushHistory(root.gpuHistory, gpuUsage.value)
            root.pushHistory(root.pressureHistory, cpuPressure.value)
            signalGraph.requestPaint()
            frequencyGraph.requestPaint()
            phaseGraph.requestPaint()
            predictionGraph.requestPaint()
        }
    }

    Component.onCompleted: {
        root.pushHistory(root.cpuHistory, cpuUsage.value)
        root.pushHistory(root.memoryHistory, memoryUsage.value)
        root.pushHistory(root.gpuHistory, gpuUsage.value)
        root.pushHistory(root.pressureHistory, cpuPressure.value)
    }

    Rectangle {
        anchors.fill: parent
        color: "#00101d"
    }

    Item {
        id: scene
        x: root.offsetX
        y: root.offsetY
        width: root.contentWidth
        height: root.contentHeight
        clip: true

        Image {
            anchors.fill: parent
            source: "../images/background.png"
            fillMode: Image.Stretch
            smooth: true
            mipmap: true
        }

        // =================================================================
        // TITRES DES FENÊTRES - tous rendus en QML
        // =================================================================

        Text {
            x: root.p(48); y: root.p(83); width: root.p(150); height: root.p(20)
            text: root.t("systemStatus")
            color: root.cyan
            font.family: root.titleFont; font.pixelSize: root.p(9); font.bold: true
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: root.p(45); y: root.p(383); width: root.p(160); height: root.p(19)
            text: root.t("virtualCore")
            color: root.cyan
            font.family: root.titleFont; font.pixelSize: root.p(9); font.bold: true
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: root.p(45); y: root.p(637); width: root.p(150); height: root.p(19)
            text: root.t("networkLink")
            color: root.cyan
            font.family: root.titleFont; font.pixelSize: root.p(9); font.bold: true
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: root.p(380); y: root.p(105); width: root.p(210); height: root.p(20)
            text: root.t("analysisCenter")
            color: root.cyan
            font.family: root.titleFont; font.pixelSize: root.p(10); font.bold: true
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: root.p(1270); y: root.p(68); width: root.p(150); height: root.p(20)
            text: root.t("terminal")
            color: root.cyan
            font.family: root.titleFont; font.pixelSize: root.p(10); font.bold: true
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: root.p(1250); y: root.p(394); width: root.p(150); height: root.p(20)
            text: root.t("scanner")
            color: root.cyan
            font.family: root.titleFont; font.pixelSize: root.p(10); font.bold: true
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: root.p(1255); y: root.p(674); width: root.p(180); height: root.p(20)
            text: root.t("systemLogs")
            color: root.cyan
            font.family: root.titleFont; font.pixelSize: root.p(9); font.bold: true
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: root.p(467); y: root.p(550); width: root.p(320); height: root.p(20)
            text: root.t("virtualMap")
            color: root.cyan
            font.family: root.titleFont; font.pixelSize: root.p(9); font.bold: true
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        // =================================================================
        // STATUT SYSTÈME
        // =================================================================

        // Le logo occupe le centre de cette fenêtre. Les informations sont
        // placées dans les marges haute et basse pour ne plus le barrer.
        Text {
            x: root.p(39); y: root.p(115); width: root.p(112); height: root.p(40)
            text: root.t("adminAccess")
            color: root.cyan
            font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true
            lineHeight: 1.08; wrapMode: Text.WordWrap
            renderType: Text.NativeRendering
        }

        Text {
            x: root.p(215); y: root.p(115); width: root.p(96); height: root.p(18)
            text: root.t("systemIntegrity")
            color: root.cyan
            font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true
            horizontalAlignment: Text.AlignHCenter
            fontSizeMode: Text.Fit; minimumPixelSize: root.p(7)
            renderType: Text.NativeRendering
        }

        Text {
            x: root.p(220); y: root.p(139); width: root.p(86); height: root.p(18)
            text: root.healthState()
            color: root.healthColor()
            font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true
            horizontalAlignment: Text.AlignHCenter
            renderType: Text.NativeRendering
        }

        Item {
            x: root.p(42); y: root.p(318); width: root.p(266); height: root.p(29)

            Row {
                anchors.fill: parent; spacing: root.p(4)
                Repeater {
                    model: [
                        { "label": "CPU", "value": root.percent(cpuUsage.value) },
                        { "label": "RAM", "value": root.percent(memoryUsage.value) },
                        { "label": root.t("disk"), "value": root.percent(diskUsage.value) },
                        { "label": "TEMP", "value": root.compactSensorText(cpuTemperature, "-- °C", 8) }
                    ]
                    delegate: Text {
                        required property var modelData
                        width: root.p(63); height: parent.height
                        text: modelData.label + "\n" + modelData.value
                        color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true
                        lineHeight: 1.05; renderType: Text.NativeRendering
                        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                        fontSizeMode: Text.Fit; minimumPixelSize: root.p(7)
                    }
                }
            }
        }

        // =================================================================
        // CŒUR VIRTUEL
        // =================================================================

        Item {
            // Colonne étroite dessinée à droite de l’orbe. Elle commence sous
            // la barre supérieure afin que « Hôte » ne touche plus le cadre.
            x: root.p(258); y: root.p(409); width: root.p(68); height: root.p(174); clip: true

            Column {
                anchors.fill: parent; anchors.margins: root.p(3); spacing: root.p(3)
                Text { width: parent.width; height: root.p(11); text: root.t("host"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(7); font.bold: true; renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(17); text: root.sensorText(systemHostname, "--"); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering; elide: Text.ElideRight }
                Text { width: parent.width; height: root.p(11); text: root.t("uptime"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(7); font.bold: true; renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(17); text: root.sensorText(systemUptime, "--"); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering; elide: Text.ElideRight }
                Rectangle { width: parent.width; height: Math.max(1, root.p(1)); color: root.cyanDim; opacity: 0.7 }
                Text { width: parent.width; height: root.p(11); text: root.t("kernel"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(7); font.bold: true; renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(17); text: root.sensorText(kernelPrettyName, "--"); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering; elide: Text.ElideRight }
                Text { width: parent.width; height: root.p(11); text: "PLASMA"; color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(7); font.bold: true; renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(17); text: root.sensorText(plasmaVersion, "--"); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering; elide: Text.ElideRight }
            }
        }

        Rectangle {
            x: root.p(104); y: root.p(406); width: root.p(101); height: root.p(101)
            radius: width / 2; color: "transparent"; border.color: root.cyan; border.width: Math.max(1, root.p(1))
            opacity: 0.07 + 0.20 * root.clamp(root.numeric(cpuUsage.value, 0) / 100, 0, 1)
            SequentialAnimation on scale {
                loops: Animation.Infinite
                NumberAnimation { from: 0.97; to: 1.04; duration: 1000; easing.type: Easing.InOutSine }
                NumberAnimation { from: 1.04; to: 0.97; duration: 1000; easing.type: Easing.InOutSine }
            }
        }

        // =================================================================
        // CENTRE D'ANALYSE - textes et graphes
        // =================================================================

        Row {
            x: root.p(441); y: root.p(125); spacing: root.p(8)
            Repeater {
                model: [root.t("control"), root.t("diagnostic"), root.t("simulation"), root.t("security"), root.t("reports"), root.t("interfaces")]
                delegate: Text {
                    required property string modelData
                    width: root.p(110); height: root.p(19)
                    text: modelData; color: root.cyanSoft; font.family: root.titleFont; font.pixelSize: root.p(8); font.bold: true
                    renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                    fontSizeMode: Text.Fit; minimumPixelSize: root.p(7)
                }
            }
        }

        Text { x: root.p(426); y: root.p(169); width: root.p(100); height: root.p(14); text: root.t("processorLoad"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter; fontSizeMode: Text.Fit; minimumPixelSize: root.p(7) }
        Text { x: root.p(426); y: root.p(236); width: root.p(100); height: root.p(14); text: root.t("graphicsLoad"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter; fontSizeMode: Text.Fit; minimumPixelSize: root.p(7) }
        Text { x: root.p(426); y: root.p(303); width: root.p(100); height: root.p(14); text: root.t("memoryLoad"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter; fontSizeMode: Text.Fit; minimumPixelSize: root.p(7) }
        Text { x: root.p(426); y: root.p(370); width: root.p(100); height: root.p(14); text: root.t("cpuFrequency"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter; fontSizeMode: Text.Fit; minimumPixelSize: root.p(7) }
        Text { x: root.p(426); y: root.p(490); width: root.p(100); height: root.p(13); text: root.t("vram") + " / " + root.t("swap"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter; fontSizeMode: Text.Fit; minimumPixelSize: root.p(7) }

        Canvas { id: signalGraph; x: root.p(427); y: root.p(184); width: root.p(99); height: root.p(31); opacity: 0.95; onPaint: root.drawGraph(signalGraph, root.cpuHistory, "#42dcff") }
        Canvas { id: frequencyGraph; x: root.p(427); y: root.p(251); width: root.p(99); height: root.p(31); opacity: 0.92; onPaint: root.drawGraph(frequencyGraph, root.gpuHistory, "#49e7d1") }
        Canvas { id: phaseGraph; x: root.p(427); y: root.p(318); width: root.p(99); height: root.p(31); opacity: 0.90; onPaint: root.drawGraph(phaseGraph, root.memoryHistory, "#55aaff") }

        Text {
            x: root.p(392); y: root.p(393); width: root.p(126); height: root.p(48)
            text: root.compactSensorText(cpuAverageFrequency, "--", 10); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(9); font.bold: true
            renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: root.p(391); y: root.p(503); width: root.p(128); height: root.p(18)
            text: root.vramPercentText() + "  /  " + root.sensorPercentText(swapUsage, "--"); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); font.weight: Font.Medium
            renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }

        Text { x: root.p(998); y: root.p(161); width: root.p(160); height: root.p(16); text: root.t("settings"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering }
        Text { x: root.p(998); y: root.p(299); width: root.p(160); height: root.p(16); text: root.t("systemPressure"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering }
        Text { x: root.p(998); y: root.p(386); width: root.p(160); height: root.p(16); text: root.t("components"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering }

        Item {
            x: root.p(1000); y: root.p(181); width: root.p(158); height: root.p(90); clip: true
            Column {
                anchors.fill: parent; spacing: root.p(3)
                Text { width: parent.width; height: root.p(14); text: root.t("modeExploration"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(14); text: root.t("targetUnknown"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(14); text: root.t("depth"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(14); text: root.t("resolutionUltra"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(14); text: root.t("filterActive"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering }
            }
        }

        Canvas { id: predictionGraph; x: root.p(1001); y: root.p(316); width: root.p(160); height: root.p(45); opacity: 0.95; onPaint: root.drawGraph(predictionGraph, root.pressureHistory, "#42dcff") }

        Item {
            x: root.p(1000); y: root.p(410); width: root.p(165); height: root.p(79); clip: true
            Column {
                anchors.fill: parent; spacing: root.p(3)
                Text { width: parent.width; height: root.p(15); text: root.t("graphics") + "              " + (gpuUsage.formattedValue ? "OK" : "--"); color: gpuUsage.formattedValue ? root.green : root.orange; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(15); text: root.t("network") + "          " + (root.networkIsAvailable(root.localIpv4) ? "OK" : "--"); color: root.networkIsAvailable(root.localIpv4) ? root.green : root.orange; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(15); text: root.t("gateway") + "       " + (root.networkIsAvailable(root.networkGateway) ? "OK" : "--"); color: root.networkIsAvailable(root.networkGateway) ? root.green : root.orange; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(15); text: root.t("dns") + "              " + (root.networkIsAvailable(root.networkDns) ? "OK" : "--"); color: root.networkIsAvailable(root.networkDns) ? root.green : root.orange; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering }
            }
        }

        Text { 
            x: root.p(579); 
            y: root.p(470); 
            width: root.p(200); 
            height: root.p(16); 
            text: root.t("analysisRunning");
            color: root.cyanSoft; 
            font.family: root.hudFont; 
            font.pixelSize: root.p(8);
            font.bold: true; renderType: Text.NativeRendering 
        }


        Item {
            // Barre de progression
            x: root.p(560)
            y: root.p(513)

            width: root.p(428)
            height: root.p(15)

            Rectangle {
                id: analysisProgressBackground

                x: root.p(7)
                y: root.p(6)

                // Réserve 42 px à droite pour le pourcentage.
                width: parent.width - root.p(49)
                height: root.p(7)

                color: "#061f30"
                border.color: "#1b6a85"
                border.width: Math.max(1, root.p(1))
                opacity: 0.9

                Rectangle {
                    width: parent.width * (root.dailyAnalysisProgress() / 100.0)
                    height: parent.height
                    color: "#2bccec"
                }
            }

            Text {
                x: parent.width - root.p(43)
                y: root.p(3)
                width: root.p(35)
                height: parent.height

                text: Math.round(root.dailyAnalysisProgress()) + "%"

                color: root.cyan
                font.family: root.hudFont
                font.pixelSize: root.p(8)
                renderType: Text.NativeRendering

                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
        }



        // =================================================================
        // TERMINAL
        // =================================================================

        Item {
            // Sous la barre de titre du terminal (elle se termine vers y=124).
            x: root.p(1270); y: root.p(128); width: root.p(346); height: root.p(238); clip: true
            Text {
                anchors.fill: parent
                text:
                    "> " + root.t("ksysguardConnected") + "\n" +
                    "> " + root.t("sensorSync") + "\n" +
                    "> " + root.t("systemClock") + " : " + Qt.formatDateTime(root.now, "hh:mm:ss") + "\n" +
                    "\n" +
                    "// " + root.t("operatingSystem") + "\n" +
                    "> " + root.t("host") + "      " + root.compactSensorText(systemHostname, "--", 28) + "\n" +
                    "> OS        " + root.compactSensorText(systemPrettyName, "--", 28) + "\n" +
                    "> " + root.t("kernel") + "    " + root.compactSensorText(kernelPrettyName, "--", 28) + "\n" +
                    "> PLASMA    " + root.compactSensorText(plasmaVersion, "--", 18) + "\n" +
                    "> " + root.t("uptime") + "    " + root.compactSensorText(systemUptime, "--", 20) + "\n" +
                    "\n// " + root.t("networkLink") + "\n" +
                    "> " + root.t("interface") + " " + root.networkInterface + "\n" +
                    "> IPv4      " + root.localIpv4 + "\n" +
                    "> " + root.t("gateway") + " " + root.networkGateway + "\n" +
                    "> DNS       " + root.networkDns + "\n" +
                    "\n> _"
                color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(9); font.weight: Font.Medium; lineHeight: 1.12
                renderType: Text.NativeRendering; wrapMode: Text.NoWrap
            }
        }

        // =================================================================
        // LIAISON RÉSEAU
        // =================================================================

        Grid {
            x: root.p(46); y: root.p(700); width: root.p(278); height: root.p(112)
            columns: 2; rows: 2; columnSpacing: root.p(10); rowSpacing: root.p(10)

            Repeater {
                model: [
                    { "label": root.t("interface"), "value": root.networkInterface },
                    { "label": root.t("localAddress"), "value": root.localIpv4 },
                    { "label": root.t("gateway"), "value": root.networkGateway },
                    { "label": root.t("dns"), "value": root.networkDns }
                ]
                delegate: Text {
                    required property var modelData
                    width: root.p(134); height: root.p(51)
                    text: modelData.label + "\n" + modelData.value
                    color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true
                    lineHeight: 1.10; renderType: Text.NativeRendering
                    horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                    fontSizeMode: Text.Fit; minimumPixelSize: root.p(6)
                }
            }
        }

        // =================================================================
        // CARTE VIRTUELLE - légende en QML
        // =================================================================

        Item {
            x: root.p(1060); y: root.p(610); width: root.p(112); height: root.p(124); clip: true
            Column {
                anchors.fill: parent; spacing: root.p(6)
                Text { width: parent.width; height: root.p(17); text: "▣  " + root.t("activeTower"); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering; fontSizeMode: Text.Fit; minimumPixelSize: root.p(7) }
                Text { width: parent.width; height: root.p(17); text: "□  " + root.t("inactiveTower"); color: "#83aab3"; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering; fontSizeMode: Text.Fit; minimumPixelSize: root.p(7) }
                Text { width: parent.width; height: root.p(17); text: "▲  " + root.t("pointOfInterest"); color: "#d9e86f"; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering; fontSizeMode: Text.Fit; minimumPixelSize: root.p(7) }
                Text { width: parent.width; height: root.p(17); text: "△  " + root.t("threatDetected"); color: root.red; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering; fontSizeMode: Text.Fit; minimumPixelSize: root.p(7) }
                Text { width: parent.width; height: root.p(17); text: "▧  " + root.t("restrictedArea"); color: root.red; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering; fontSizeMode: Text.Fit; minimumPixelSize: root.p(7) }
            }
        }

        // Résumé du scanner dans la petite case de la carte virtuelle.
        Item {
            id: scanSummary
            x: root.p(1063); y: root.p(773); width: root.p(128); height: root.p(59); clip: true
            Column {
                anchors.fill: parent; spacing: root.p(3)
                Text {
                    width: parent.width; height: root.p(17)
                    text: root.t("activeScan").replace("\n", " ")
                    color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(9); font.bold: true
                    renderType: Text.NativeRendering
                    horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                    fontSizeMode: Text.Fit; minimumPixelSize: root.p(7)
                }
                Row {
                    width: parent.width; height: root.p(38); spacing: root.p(2)
                    Repeater {
                        model: [
                            { "label": "GPU", "value": root.sensorPercentText(gpuUsage, "--") },
                            { "label": "VRAM", "value": root.vramPercentText() },
                            { "label": root.t("swap"), "value": root.sensorPercentText(swapUsage, "--") }
                        ]
                        delegate: Text {
                            required property var modelData
                            width: root.p(41); height: parent.height
                            text: modelData.label + "\n" + modelData.value
                            color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true
                            renderType: Text.NativeRendering
                            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                            fontSizeMode: Text.Fit; minimumPixelSize: root.p(7)
                        }
                    }
                }
            }
        }
        // =================================================================
        // SCANNER - la carte est déjà intégrée au template
        // =================================================================
        // Balayage de la map
        Item {
            id: scannerMap
            x: root.p(1260); y: root.p(438); width: root.p(370); height: root.p(231); clip: true

            // Assombrit légèrement la carte pour que les overlays restent lisibles.
            Rectangle { anchors.fill: parent; color: "#00131f"; opacity: 0.06 }

            // Balayage mobile. Il n'y a plus aucune barre fixe dans l'image.
            Rectangle {
                id: scannerBeam
                x: 0; y: 0; width: Math.max(1, root.p(2)); height: parent.height
                color: root.cyan
                opacity: 0.22
                NumberAnimation on x {
                    from: 0
                    to: Math.max(0, scannerMap.width - scannerBeam.width)
                    duration: 4200
                    loops: Animation.Infinite
                }
            }
        }

        // Petit radar en bas à droite : le trait est uniquement dynamique QML.
        //Item {
        //    id: miniRadar
        //    x: root.p(1563); y: root.p(594); width: root.p(62); height: root.p(62)
        //    transformOrigin: Item.Center
        //    opacity: 0.36
//
        //    Rectangle {
        //        x: parent.width / 2 - Math.max(1, root.p(1)) / 2
        //        y: root.p(5)
        //        width: Math.max(1, root.p(1))
        //        height: parent.height / 2 - root.p(5)
        //        color: root.cyan
        //    }
//
        //    RotationAnimator on rotation {
        //        from: 0; to: 360; duration: 5200; loops: Animation.Infinite
        //    }
        //}

        // =================================================================
        // LOGS SYSTÈME
        // =================================================================

        Item {
            // La zone utile commence sous la barre de titre du panneau.
            x: root.p(1264); y: root.p(738); width: root.p(276); height: root.p(105); clip: true
            Text {
                anchors.fill: parent
                text:
                    "> " + root.t("sensorInit") + " .......... OK\n" +
                    "> " + root.t("systemPressure") + " ........ " + root.sensorPercentText(cpuPressure, "--") + "\n" +
                    "> " + root.t("network") + " RX ............... " + root.compactSensorText(networkDown, "0 B/s", 12) + "\n" +
                    "> " + root.t("network") + " TX ............... " + root.compactSensorText(networkUp, "0 B/s", 12) + "\n" +
                    "> DISK " + root.t("read") + " .............. " + root.compactSensorText(diskRead, "0 B/s", 12) + "\n" +
                    "> DISK " + root.t("write") + " ............. " + root.compactSensorText(diskWrite, "0 B/s", 12) + "\n" +
                    "> TEMP CPU .................... " + root.compactSensorText(cpuTemperature, "-- °C", 12)
                color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); font.weight: Font.Medium; lineHeight: 1.16
                renderType: Text.NativeRendering; wrapMode: Text.NoWrap
            }
        }

        Item {
            x: root.p(1551); y: root.p(738); width: root.p(65); height: root.p(105); clip: true
            Column {
                anchors.fill: parent; spacing: root.p(6)
                Text { width: parent.width; height: root.p(18); text: root.t("state"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter; fontSizeMode: Text.Fit; minimumPixelSize: root.p(7) }
                Text { width: parent.width; height: root.p(21); text: root.healthLevel() === "optimal" ? "OK" : root.t("warningShort"); color: root.healthColor(); font.family: root.hudFont; font.pixelSize: root.p(11); font.bold: true; renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter }
                Text { width: parent.width; height: root.p(34); text: Qt.formatDateTime(root.now, "hh:mm\nss"); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(9); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter }
            }
        }

        // =================================================================
        // Scanline globale très discrète
        // =================================================================

        Rectangle {
            id: globalScanline
            x: 0; y: 0; width: scene.width; height: Math.max(1, root.p(1))
            color: root.cyan; opacity: 0.025
            NumberAnimation on y {
                from: 0; to: scene.height; duration: 7000; loops: Animation.Infinite
            }
        }
    }
}
