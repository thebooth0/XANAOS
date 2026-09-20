import QtQuick
import org.kde.plasma.plasmoid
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
    // XANA Supercalculateur - V4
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
    property var diskHistory: []
    property int historyLength: 56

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
            "state": "ÉTAT"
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
            "state": "STATUS"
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

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: {
            root.now = new Date()
            root.pushHistory(root.cpuHistory, cpuUsage.value)
            root.pushHistory(root.memoryHistory, memoryUsage.value)
            root.pushHistory(root.diskHistory, diskUsage.value)
            signalGraph.requestPaint()
            frequencyGraph.requestPaint()
            phaseGraph.requestPaint()
            predictionGraph.requestPaint()
        }
    }

    Component.onCompleted: {
        root.pushHistory(root.cpuHistory, cpuUsage.value)
        root.pushHistory(root.memoryHistory, memoryUsage.value)
        root.pushHistory(root.diskHistory, diskUsage.value)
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
            x: root.p(43); y: root.p(62); width: root.p(150); height: root.p(20)
            text: root.t("systemStatus")
            color: root.cyan
            font.family: root.titleFont; font.pixelSize: root.p(9); font.bold: true
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: root.p(47); y: root.p(355); width: root.p(160); height: root.p(19)
            text: root.t("virtualCore")
            color: root.cyan
            font.family: root.titleFont; font.pixelSize: root.p(9); font.bold: true
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: root.p(67); y: root.p(614); width: root.p(150); height: root.p(19)
            text: root.t("networkLink")
            color: root.cyan
            font.family: root.titleFont; font.pixelSize: root.p(9); font.bold: true
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: root.p(420); y: root.p(87); width: root.p(210); height: root.p(20)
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

        Text {
            x: root.p(38); y: root.p(171); width: root.p(220); height: root.p(36)
            text: root.t("adminAccess")
            color: root.cyanSoft
            font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true
            lineHeight: 1.12
            renderType: Text.NativeRendering
        }

        Text {
            x: root.p(38); y: root.p(207); width: root.p(130); height: root.p(16)
            text: root.t("systemIntegrity")
            color: root.cyanSoft
            font.family: root.hudFont; font.pixelSize: root.p(7); font.bold: true
            renderType: Text.NativeRendering
        }

        Text {
            x: root.p(168); y: root.p(207); width: root.p(92); height: root.p(16)
            text: root.healthState()
            color: root.healthColor()
            font.family: root.hudFont; font.pixelSize: root.p(7); font.bold: true
            horizontalAlignment: Text.AlignRight
            renderType: Text.NativeRendering
        }

        Item {
            x: root.p(37); y: root.p(235); width: root.p(232); height: root.p(88)

            Column {
                anchors.fill: parent
                spacing: root.p(4)

                Item {
                    width: parent.width; height: root.p(17)
                    Text {
                        x: 0; width: root.p(42); height: parent.height
                        text: "CPU"; color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true
                        renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter
                    }
                    Rectangle {
                        x: root.p(48); y: root.p(5); width: root.p(132); height: root.p(7)
                        color: "#082b3d"; border.color: "#176a83"; border.width: Math.max(1, root.p(1)); opacity: 0.9
                        Rectangle { width: parent.width * root.clamp(root.numeric(cpuUsage.value, 0) / 100, 0, 1); height: parent.height; color: root.cyan }
                    }
                    Text {
                        x: root.p(186); width: root.p(44); height: parent.height
                        text: root.percent(cpuUsage.value); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8)
                        renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
                    }
                }

                Item {
                    width: parent.width; height: root.p(17)
                    Text { x: 0; width: root.p(42); height: parent.height; text: "RAM"; color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
                    Rectangle {
                        x: root.p(48); y: root.p(5); width: root.p(132); height: root.p(7)
                        color: "#082b3d"; border.color: "#176a83"; border.width: Math.max(1, root.p(1)); opacity: 0.9
                        Rectangle { width: parent.width * root.clamp(root.numeric(memoryUsage.value, 0) / 100, 0, 1); height: parent.height; color: root.cyan }
                    }
                    Text { x: root.p(186); width: root.p(44); height: parent.height; text: root.percent(memoryUsage.value); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
                }

                Item {
                    width: parent.width; height: root.p(17)
                    Text { x: 0; width: root.p(42); height: parent.height; text: root.t("disk"); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter; fontSizeMode: Text.Fit; minimumPixelSize: root.p(6) }
                    Rectangle {
                        x: root.p(48); y: root.p(5); width: root.p(132); height: root.p(7)
                        color: "#082b3d"; border.color: "#176a83"; border.width: Math.max(1, root.p(1)); opacity: 0.9
                        Rectangle { width: parent.width * root.clamp(root.numeric(diskUsage.value, 0) / 100, 0, 1); height: parent.height; color: root.cyan }
                    }
                    Text { x: root.p(186); width: root.p(44); height: parent.height; text: root.percent(diskUsage.value); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
                }

                Item {
                    width: parent.width; height: root.p(17)
                    Text { x: 0; width: root.p(42); height: parent.height; text: "TEMP"; color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
                    Rectangle {
                        x: root.p(48); y: root.p(5); width: root.p(132); height: root.p(7)
                        color: "#082b3d"; border.color: "#176a83"; border.width: Math.max(1, root.p(1)); opacity: 0.9
                        Rectangle { width: parent.width * root.clamp(root.numeric(cpuTemperature.value, 0) / 100, 0, 1); height: parent.height; color: root.cyan }
                    }
                    Text {
                        x: root.p(186); width: root.p(44); height: parent.height
                        text: root.compactSensorText(cpuTemperature, "-- °C", 8); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8)
                        renderType: Text.NativeRendering; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
                        fontSizeMode: Text.Fit; minimumPixelSize: root.p(6)
                    }
                }
            }
        }

        // =================================================================
        // CŒUR VIRTUEL
        // =================================================================

        Item {
            x: root.p(285); y: root.p(378); width: root.p(81); height: root.p(176); clip: true

            Column {
                anchors.fill: parent; anchors.margins: root.p(6); spacing: root.p(5)
                Text { width: parent.width; height: root.p(14); text: "CPU  " + root.percent(cpuUsage.value); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(14); text: "RAM  " + root.percent(memoryUsage.value); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(14); text: "DSK  " + root.percent(diskUsage.value); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(14); text: "TMP  " + root.compactSensorText(cpuTemperature, "-- °C", 9); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering; fontSizeMode: Text.Fit; minimumPixelSize: root.p(6) }
                Rectangle { width: parent.width; height: Math.max(1, root.p(1)); color: root.cyanDim; opacity: 0.7 }
                Text { width: parent.width; height: root.p(11); text: "RX"; color: root.cyanDim; font.family: root.hudFont; font.pixelSize: root.p(7); renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(14); text: root.compactSensorText(networkDown, "0 B/s", 10); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering; fontSizeMode: Text.Fit; minimumPixelSize: root.p(6) }
                Text { width: parent.width; height: root.p(11); text: "TX"; color: root.cyanDim; font.family: root.hudFont; font.pixelSize: root.p(7); renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(14); text: root.compactSensorText(networkUp, "0 B/s", 10); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering; fontSizeMode: Text.Fit; minimumPixelSize: root.p(6) }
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
                    text: modelData; color: root.cyanSoft; font.family: root.titleFont; font.pixelSize: root.p(7); font.bold: true
                    renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                    fontSizeMode: Text.Fit; minimumPixelSize: root.p(6)
                }
            }
        }

        Text { x: root.p(426); y: root.p(163); width: root.p(100); height: root.p(15); text: root.t("signal"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering }
        Text { x: root.p(426); y: root.p(230); width: root.p(100); height: root.p(15); text: root.t("frequency"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering }
        Text { x: root.p(426); y: root.p(298); width: root.p(100); height: root.p(15); text: root.t("phase"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering }
        Text { x: root.p(426); y: root.p(362); width: root.p(100); height: root.p(15); text: root.t("coherence"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering }
        Text { x: root.p(426); y: root.p(455); width: root.p(100); height: root.p(15); text: root.t("entropy"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering }

        Canvas { id: signalGraph; x: root.p(427); y: root.p(180); width: root.p(99); height: root.p(32); opacity: 0.95; onPaint: root.drawGraph(signalGraph, root.cpuHistory, "#42dcff") }
        Canvas { id: frequencyGraph; x: root.p(427); y: root.p(244); width: root.p(99); height: root.p(32); opacity: 0.92; onPaint: root.drawGraph(frequencyGraph, root.memoryHistory, "#49e7d1") }
        Canvas { id: phaseGraph; x: root.p(427); y: root.p(308); width: root.p(99); height: root.p(32); opacity: 0.90; onPaint: root.drawGraph(phaseGraph, root.diskHistory, "#55aaff") }

        Text {
            x: root.p(427); y: root.p(377); width: root.p(52); height: root.p(46)
            text: root.percent(cpuUsage.value); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(10); font.bold: true
            renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: root.p(427); y: root.p(468); width: root.p(96); height: root.p(20)
            text: (root.numeric(memoryUsage.value, 0) / 100).toFixed(2); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8)
            renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }

        Text {
            x: root.p(587); y: root.p(197); width: root.p(68); height: root.p(17)
            text: "CPU " + root.percent(cpuUsage.value); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(7); font.bold: true
            renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }

        Text { x: root.p(998); y: root.p(161); width: root.p(160); height: root.p(16); text: root.t("settings"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering }
        Text { x: root.p(998); y: root.p(288); width: root.p(160); height: root.p(16); text: root.t("prediction"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering }
        Text { x: root.p(998); y: root.p(379); width: root.p(160); height: root.p(16); text: root.t("components"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering }

        Item {
            x: root.p(1000); y: root.p(181); width: root.p(158); height: root.p(90); clip: true
            Column {
                anchors.fill: parent; spacing: root.p(3)
                Text { width: parent.width; height: root.p(14); text: root.t("modeExploration"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(7); renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(14); text: root.t("targetUnknown"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(7); renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(14); text: root.t("depth"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(7); renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(14); text: root.t("resolutionUltra"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(7); renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(14); text: root.t("filterActive"); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(7); renderType: Text.NativeRendering }
            }
        }

        Canvas { id: predictionGraph; x: root.p(1001); y: root.p(310); width: root.p(160); height: root.p(50); opacity: 0.95; onPaint: root.drawGraph(predictionGraph, root.cpuHistory, "#42dcff") }

        Item {
            x: root.p(1000); y: root.p(405); width: root.p(165); height: root.p(79); clip: true
            Column {
                anchors.fill: parent; spacing: root.p(3)
                Text { width: parent.width; height: root.p(15); text: "CPU              " + (root.numeric(cpuUsage.value, 0) < 90 ? "OK" : root.t("high")); color: root.numeric(cpuUsage.value, 0) < 90 ? root.green : root.orange; font.family: root.hudFont; font.pixelSize: root.p(7); renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(15); text: root.t("memory") + "          " + (root.numeric(memoryUsage.value, 0) < 90 ? "OK" : root.t("high")); color: root.numeric(memoryUsage.value, 0) < 90 ? root.green : root.orange; font.family: root.hudFont; font.pixelSize: root.p(7); renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(15); text: root.t("storage") + "         " + (root.numeric(diskUsage.value, 0) < 90 ? "OK" : root.t("high")); color: root.numeric(diskUsage.value, 0) < 90 ? root.green : root.orange; font.family: root.hudFont; font.pixelSize: root.p(7); renderType: Text.NativeRendering }
                Text { width: parent.width; height: root.p(15); text: root.t("sensors") + "         OK"; color: root.green; font.family: root.hudFont; font.pixelSize: root.p(7); renderType: Text.NativeRendering }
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
            font.pixelSize: root.p(7); 
            font.bold: true; renderType: Text.NativeRendering 
        }


        Item {
            x: root.p(571)
            y: root.p(481)

            // Barre de progression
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
                x: parent.width - root.p(36)
                y: root.p(3)
                width: root.p(13)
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
            x: root.p(1260); y: root.p(100); width: root.p(356); height: root.p(262); clip: true
            Text {
                anchors.fill: parent
                text:
                    "> " + root.t("ksysguardConnected") + "\n" +
                    "> " + root.t("sensorSync") + "\n" +
                    "> " + root.t("systemClock") + " : " + Qt.formatDateTime(root.now, "hh:mm:ss") + "\n" +
                    "\n" +
                    "// " + root.t("realTimeMetrics") + "\n" +
                    "> CPU       " + root.percent(cpuUsage.value) + "\n" +
                    "> " + root.t("memory") + "   " + root.percent(memoryUsage.value) + "\n" +
                    "> " + root.t("storage") + "  " + root.percent(diskUsage.value) + "\n" +
                    "> TEMP CPU  " + root.compactSensorText(cpuTemperature, "-- °C", 15) + "\n" +
                    "> RX        " + root.compactSensorText(networkDown, "0 B/s", 18) + "\n" +
                    "> TX        " + root.compactSensorText(networkUp, "0 B/s", 18) + "\n" +
                    "> DISK R    " + root.compactSensorText(diskRead, "0 B/s", 18) + "\n" +
                    "> DISK W    " + root.compactSensorText(diskWrite, "0 B/s", 18) + "\n" +
                    "\n> _"
                color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); lineHeight: 1.20
                renderType: Text.NativeRendering; wrapMode: Text.NoWrap
            }
        }

        // =================================================================
        // LIAISON RÉSEAU
        // =================================================================

        Text {
            x: root.p(62); y: root.p(763); width: root.p(116); height: root.p(34)
            text: root.t("download") + "\n" + root.compactSensorText(networkDown, "0 B/s", 16)
            color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true
            renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            fontSizeMode: Text.Fit; minimumPixelSize: root.p(6)
        }

        Text {
            x: root.p(188); y: root.p(763); width: root.p(116); height: root.p(34)
            text: root.t("upload") + "\n" + root.compactSensorText(networkUp, "0 B/s", 16)
            color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true
            renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            fontSizeMode: Text.Fit; minimumPixelSize: root.p(6)
        }

        // =================================================================
        // CARTE VIRTUELLE - légende en QML
        // =================================================================

        Item {
            x: root.p(1060); y: root.p(573); width: root.p(110); height: root.p(145); clip: true
            Column {
                anchors.fill: parent; spacing: root.p(8)
                Text { width: parent.width; height: root.p(15); text: "▣  " + root.t("activeTower"); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(7); renderType: Text.NativeRendering; fontSizeMode: Text.Fit; minimumPixelSize: root.p(6) }
                Text { width: parent.width; height: root.p(15); text: "□  " + root.t("inactiveTower"); color: "#83aab3"; font.family: root.hudFont; font.pixelSize: root.p(7); renderType: Text.NativeRendering; fontSizeMode: Text.Fit; minimumPixelSize: root.p(6) }
                Text { width: parent.width; height: root.p(15); text: "▲  " + root.t("pointOfInterest"); color: "#d9e86f"; font.family: root.hudFont; font.pixelSize: root.p(7); renderType: Text.NativeRendering; fontSizeMode: Text.Fit; minimumPixelSize: root.p(6) }
                Text { width: parent.width; height: root.p(15); text: "△  " + root.t("threatDetected"); color: root.red; font.family: root.hudFont; font.pixelSize: root.p(7); renderType: Text.NativeRendering; fontSizeMode: Text.Fit; minimumPixelSize: root.p(6) }
                Text { width: parent.width; height: root.p(15); text: "▧  " + root.t("restrictedArea"); color: root.red; font.family: root.hudFont; font.pixelSize: root.p(7); renderType: Text.NativeRendering; fontSizeMode: Text.Fit; minimumPixelSize: root.p(6) }
            }
        }

        // =================================================================
        // SCANNER - nouvelle carte séparée du template
        // =================================================================
        // Balayage de la map
        Item {
            id: scannerMap
            // x: root.p(1221); y: root.p(416); width: root.p(307); height: root.p(219); clip: true
            x: root.p(1250); y: root.p(416); width: root.p(307); height: root.p(237); clip: true

            Image {
                anchors.fill: parent
                source: "../images/scanner_map.png"
                fillMode: Image.PreserveAspectCrop
                smooth: true
                mipmap: true
                opacity: 0.82
            }

            // Assombrit légèrement la carte pour que les overlays restent lisibles.
            Rectangle { anchors.fill: parent; color: "#00131f"; opacity: 0.12 }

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

        Item {
            x: root.p(1540); y: root.p(421); width: root.p(70); height: root.p(130); clip: true
            Column {
                anchors.fill: parent; spacing: root.p(5)
                Text { width: parent.width; height: root.p(22); text: root.t("activeScan"); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); font.bold: true; renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter }
                Text { width: parent.width; height: root.p(24); text: "CPU\n" + root.percent(cpuUsage.value); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter }
                Text { width: parent.width; height: root.p(24); text: "RAM\n" + root.percent(memoryUsage.value); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter }
                Text { width: parent.width; height: root.p(24); text: "TEMP\n" + root.compactSensorText(cpuTemperature, "-- °C", 8); color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter; fontSizeMode: Text.Fit; minimumPixelSize: root.p(6) }
            }
        }

        // Petit radar en bas à droite : le trait est uniquement dynamique QML.
        Item {
            id: miniRadar
            // x: root.p(1541); y: root.p(572); width: root.p(62); height: root.p(62)
            x: root.p(1563); y: root.p(580); width: root.p(62); height: root.p(62)
            transformOrigin: Item.Center
            opacity: 0.36

            Rectangle {
                x: parent.width / 2 - Math.max(1, root.p(1)) / 2
                y: root.p(5)
                width: Math.max(1, root.p(1))
                height: parent.height / 2 - root.p(5)
                color: root.cyan
            }

            RotationAnimator on rotation {
                from: 0; to: 360; duration: 5200; loops: Animation.Infinite
            }
        }

        // =================================================================
        // LOGS SYSTÈME
        // =================================================================

        Item {
            x: root.p(1240); y: root.p(695); width: root.p(300); height: root.p(117); clip: true
            Text {
                anchors.fill: parent
                text:
                    "> " + root.t("sensorInit") + " .......... OK\n" +
                    "> CPU ............................. " + root.percent(cpuUsage.value) + "\n" +
                    "> " + root.t("memory") + " ......................... " + root.percent(memoryUsage.value) + "\n" +
                    "> " + root.t("storage") + " ........................ " + root.percent(diskUsage.value) + "\n" +
                    "> " + root.t("temperature") + " ............. " + root.compactSensorText(cpuTemperature, "-- °C", 12) + "\n" +
                    "> " + root.t("network") + " RX ............... " + root.compactSensorText(networkDown, "0 B/s", 12) + "\n" +
                    "> " + root.t("network") + " TX ............... " + root.compactSensorText(networkUp, "0 B/s", 12)
                color: root.cyanSoft; font.family: root.hudFont; font.pixelSize: root.p(7); lineHeight: 1.18
                renderType: Text.NativeRendering; wrapMode: Text.NoWrap
            }
        }

        Item {
            x: root.p(1552); y: root.p(695); width: root.p(48); height: root.p(115); clip: true
            Column {
                anchors.fill: parent; spacing: root.p(6)
                Text { width: parent.width; height: root.p(18); text: root.t("state"); color: root.cyanDim; font.family: root.hudFont; font.pixelSize: root.p(7); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter; fontSizeMode: Text.Fit; minimumPixelSize: root.p(6) }
                Text { width: parent.width; height: root.p(21); text: root.healthLevel() === "optimal" ? "OK" : root.t("warningShort"); color: root.healthColor(); font.family: root.hudFont; font.pixelSize: root.p(10); font.bold: true; renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter }
                Text { width: parent.width; height: root.p(34); text: Qt.formatDateTime(root.now, "hh:mm\nss"); color: root.cyan; font.family: root.hudFont; font.pixelSize: root.p(8); renderType: Text.NativeRendering; horizontalAlignment: Text.AlignHCenter }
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
