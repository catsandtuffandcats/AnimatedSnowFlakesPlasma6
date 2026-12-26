/*
 * Falling Snow – Plasma 6 wallpaper
 * Beautiful falling snow over a user-chosen image or solid color.
 * Runs snow_fall.sh once when the wallpaper is applied.
 */
import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support

WallpaperItem {
    id: root

    property string statusText: "starting…"
    property string scriptPath: Qt.resolvedUrl("../code/snow_fall.sh").toString().replace(/^file:\/\//, "")

    // Config helpers
    function cfgBool(key, fallback) {
        var v = null
        if (root.configuration && root.configuration[key] !== undefined)
            v = root.configuration[key]
        else if (typeof wallpaper !== "undefined" && wallpaper && wallpaper.configuration
                 && wallpaper.configuration[key] !== undefined)
            v = wallpaper.configuration[key]
        if (v === null || v === undefined)
            return fallback
        if (typeof v === "string") {
            var s = v.toLowerCase()
            if (s === "false" || s === "0" || s === "no" || s === "off")
                return false
            if (s === "true" || s === "1" || s === "yes" || s === "on")
                return true
        }
        return Boolean(v)
    }
    function cfgReal(key, fallback) {
        var v = null
        if (root.configuration && root.configuration[key] !== undefined)
            v = root.configuration[key]
        else if (typeof wallpaper !== "undefined" && wallpaper && wallpaper.configuration
                 && wallpaper.configuration[key] !== undefined)
            v = wallpaper.configuration[key]
        var n = parseFloat(v)
        return isNaN(n) ? fallback : n
    }
    function cfgInt(key, fallback) {
        var v = null
        if (root.configuration && root.configuration[key] !== undefined)
            v = root.configuration[key]
        else if (typeof wallpaper !== "undefined" && wallpaper && wallpaper.configuration
                 && wallpaper.configuration[key] !== undefined)
            v = wallpaper.configuration[key]
        var n = parseInt(v)
        return isNaN(n) ? fallback : n
    }
    function cfgString(key, fallback) {
        var v = null
        if (root.configuration && root.configuration[key] !== undefined)
            v = root.configuration[key]
        else if (typeof wallpaper !== "undefined" && wallpaper && wallpaper.configuration
                 && wallpaper.configuration[key] !== undefined)
            v = wallpaper.configuration[key]
        if (v === null || v === undefined || v === "")
            return fallback
        return String(v)
    }

    property bool showSnow: cfgBool("ShowSnow", true)
    property real animSpeed: Math.max(0.2, Math.min(3.0, cfgReal("AnimationSpeed", 1.0)))
    property real snowSize: Math.max(0.4, Math.min(2.5, cfgReal("SnowSize", 1.0)))
    property real windStrength: Math.max(0.0, Math.min(2.0, cfgReal("WindStrength", 0.4)))
    property real snowOpacity: Math.max(0.2, Math.min(1.0, cfgReal("SnowOpacity", 0.85)))
    property int snowAmount: Math.max(10, Math.min(250, cfgInt("SnowAmount", 80)))
    property int backgroundMode: cfgInt("BackgroundMode", 0)
    property string backgroundColor: cfgString("BackgroundColor", "#0a1628")
    property string imagePath: cfgString("ImagePath", "")
    property int fillMode: cfgInt("FillMode", 2)
    property bool softGlow: cfgBool("SoftGlow", true)

    Timer {
        interval: 600
        running: true
        repeat: true
        onTriggered: {
            root.showSnow = cfgBool("ShowSnow", true)
            root.animSpeed = Math.max(0.2, Math.min(3.0, cfgReal("AnimationSpeed", 1.0)))
            root.snowSize = Math.max(0.4, Math.min(2.5, cfgReal("SnowSize", 1.0)))
            root.windStrength = Math.max(0.0, Math.min(2.0, cfgReal("WindStrength", 0.4)))
            root.snowOpacity = Math.max(0.2, Math.min(1.0, cfgReal("SnowOpacity", 0.85)))
            root.snowAmount = Math.max(10, Math.min(250, cfgInt("SnowAmount", 80)))
            root.backgroundMode = cfgInt("BackgroundMode", 0)
            root.backgroundColor = cfgString("BackgroundColor", "#0a1628")
            root.imagePath = cfgString("ImagePath", "")
            root.fillMode = cfgInt("FillMode", 2)
            root.softGlow = cfgBool("SoftGlow", true)
        }
    }

    // Shared phase for gentle sway / breathing
    property real lightPhase: 0
    NumberAnimation on lightPhase {
        from: 0
        to: Math.PI * 2
        duration: 4800 / Math.max(0.3, root.animSpeed)
        loops: Animation.Infinite
        running: true
    }

    P5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []

        onNewData: function(sourceName, data) {
            var stdout = (data["stdout"] || "").trim()
            var stderr = (data["stderr"] || "").trim()
            var code = data["exit code"]
            root.statusText = "exit " + code + "\n" + (stdout || stderr || "(no output)")
            console.log("snow_fall exit:", code)
            console.log("snow_fall stdout:", stdout)
            console.log("snow_fall stderr:", stderr)
            disconnectSource(sourceName)
        }

        function exec(cmd) {
            console.log("snow_fall connectSource:", cmd)
            connectSource(cmd)
        }
    }

    Timer {
        id: runOnceTimer
        interval: 500          // slightly later so package paths are ready
        repeat: false
        running: true
        onTriggered: root.FallingSnow()
    }

    function FallingSnow() {
        // Normalize file:// URL → absolute path
        var path = scriptPath
        if (path.indexOf("file://") === 0)
            path = path.substring(7)
            // rare: file://localhost/...
            if (path.indexOf("localhost/") === 0)
                path = path.substring(9)

                console.log("snow_fall scriptPath raw:", scriptPath)
                console.log("snow_fall scriptPath resolved:", path)

                if (!path || path.length < 2) {
                    console.log("snow_fall: empty path, abort")
                    return
                }

                // Run via sh so +x is not strictly required
                var cmd = "/bin/sh \"" + path + "\""
                statusText = "running: " + cmd
                executable.exec(cmd)
    }

    // ── Full-bleed stage ────────────────────────────────────────────
    Rectangle {
        id: stage
        anchors.fill: parent
        color: root.backgroundMode === 0 ? root.backgroundColor : "#000000"
        clip: true

        // Background image (when selected)
        Image {
            id: bgImage
            anchors.fill: parent
            visible: root.backgroundMode === 1 && root.imagePath.length > 0
            source: root.imagePath.length > 0 ? "file://" + root.imagePath : ""
            fillMode: {
                switch (root.fillMode) {
                case 0: return Image.Stretch
                case 1: return Image.PreserveAspectFit
                case 2: return Image.PreserveAspectCrop
                case 3: return Image.Tile
                case 4: return Image.TileVertically
                case 5: return Image.TileHorizontally
                case 6: return Image.Pad
                default: return Image.PreserveAspectCrop
                }
            }
            asynchronous: true
            cache: true
            smooth: true
            mipmap: true
        }

        // Fallback / pad color behind image
        Rectangle {
            anchors.fill: parent
            color: root.backgroundColor
            z: -1
            visible: root.backgroundMode === 1
        }

        // Snow layer
        Item {
            id: snowLayer
            anchors.fill: parent
            visible: root.showSnow
            opacity: root.snowOpacity

            // Continuous time for falling motion
            property real t: 0
            NumberAnimation on t {
                from: 0
                to: 100000
                duration: 100000000 / Math.max(0.2, root.animSpeed)
                loops: Animation.Infinite
                running: root.showSnow
            }

            // Gentle global wind oscillation
            property real windPhase: 0
            NumberAnimation on windPhase {
                from: 0
                to: Math.PI * 2
                duration: 9000 / Math.max(0.3, root.animSpeed)
                loops: Animation.Infinite
                running: root.showSnow
            }

            Repeater {
                id: flakeRepeater
                model: root.snowAmount

                Item {
                    id: flake
                    required property int index

                    // Deterministic pseudo-random from index
                    property real seed: index * 12.9898 + 78.233
                    property real rnd1: Math.abs(Math.sin(seed) * 43758.5453) % 1
                    property real rnd2: Math.abs(Math.sin(seed * 1.17 + 3.1) * 43758.5453) % 1
                    property real rnd3: Math.abs(Math.sin(seed * 2.31 + 7.7) * 43758.5453) % 1
                    property real rnd4: Math.abs(Math.sin(seed * 0.73 + 11.3) * 43758.5453) % 1
                    property real rnd5: Math.abs(Math.sin(seed * 3.91 + 5.5) * 43758.5453) % 1

                    // Base size (varied)
                    property real baseSize: (3.5 + rnd1 * 9.0) * root.snowSize
                    width: baseSize
                    height: baseSize

                    // Fall speed variation
                    property real fallSpeed: 0.35 + rnd2 * 1.15
                    // Horizontal drift amplitude
                    property real driftAmp: (0.4 + rnd3 * 1.6) * root.windStrength
                    // Phase offset so flakes don't move in lockstep
                    property real phaseOffset: rnd4 * Math.PI * 2
                    // Starting horizontal position fraction
                    property real startXFrac: rnd5

                    // Vertical position: continuous fall with wrap
                    property real fallDistance: snowLayer.t * fallSpeed * 28
                    y: ((fallDistance + rnd1 * snowLayer.height) % (snowLayer.height + baseSize * 2)) - baseSize

                    // Horizontal: base + wind sway + gentle sine
                    x: startXFrac * snowLayer.width
                       + Math.sin(snowLayer.windPhase + phaseOffset) * driftAmp * 40
                       + Math.sin(snowLayer.t * 0.015 + phaseOffset) * (8 + rnd2 * 18)

                    // Slight size pulse + slow spin for living feel
                    scale: 0.92 + 0.12 * Math.sin(snowLayer.t * 0.04 + phaseOffset)
                    rotation: (snowLayer.t * (0.8 + rnd2 * 1.4) + phaseOffset * 40) % 360

                    // Soft glow behind the flake
                    Rectangle {
                        visible: root.softGlow
                        anchors.centerIn: parent
                        width: parent.baseSize * 2.6
                        height: width
                        radius: width / 2
                        color: "#e8f4ff"
                        opacity: 0.11 + rnd4 * 0.09
                        z: -1
                    }

                    // Classic 6-pointed geometric snowflake
                    Item {
                        id: snowflakeShape
                        anchors.centerIn: parent
                        width: parent.baseSize
                        height: parent.baseSize
                        opacity: 0.75 + rnd3 * 0.24

                        // Central hub
                        Rectangle {
                            anchors.centerIn: parent
                            width: Math.max(2.2, parent.width * 0.22)
                            height: width
                            radius: width / 2
                            color: "#ffffff"
                        }

                        // Six radial arms
                        Repeater {
                            model: 6
                            Item {
                                required property int index
                                anchors.centerIn: parent
                                width: snowflakeShape.width
                                height: snowflakeShape.height
                                rotation: index * 60

                                // Main arm – from near center upward
                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.verticalCenter
                                    anchors.bottomMargin: -Math.max(1, snowflakeShape.width * 0.06)
                                    width: Math.max(1.4, snowflakeShape.width * 0.105)
                                    height: snowflakeShape.height * 0.46
                                    radius: width * 0.4
                                    color: "#ffffff"
                                }

                                // Outer tip diamond
                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.verticalCenter
                                    anchors.bottomMargin: snowflakeShape.height * 0.42
                                    width: Math.max(2.0, snowflakeShape.width * 0.16)
                                    height: width
                                    rotation: 45
                                    radius: 1.5
                                    color: "#ffffff"
                                }

                                // Side branches (mid-arm)
                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.horizontalCenterOffset: -snowflakeShape.width * 0.145
                                    anchors.bottom: parent.verticalCenter
                                    anchors.bottomMargin: snowflakeShape.height * 0.18
                                    width: Math.max(1.1, snowflakeShape.width * 0.07)
                                    height: snowflakeShape.height * 0.16
                                    rotation: -36
                                    radius: width / 2
                                    color: "#ffffff"
                                }
                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.horizontalCenterOffset: snowflakeShape.width * 0.145
                                    anchors.bottom: parent.verticalCenter
                                    anchors.bottomMargin: snowflakeShape.height * 0.18
                                    width: Math.max(1.1, snowflakeShape.width * 0.07)
                                    height: snowflakeShape.height * 0.16
                                    rotation: 36
                                    radius: width / 2
                                    color: "#ffffff"
                                }

                                // Smaller outer side branches
                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.horizontalCenterOffset: -snowflakeShape.width * 0.11
                                    anchors.bottom: parent.verticalCenter
                                    anchors.bottomMargin: snowflakeShape.height * 0.30
                                    width: Math.max(1.0, snowflakeShape.width * 0.055)
                                    height: snowflakeShape.height * 0.11
                                    rotation: -40
                                    radius: width / 2
                                    color: "#ffffff"
                                    opacity: 0.9
                                }
                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.horizontalCenterOffset: snowflakeShape.width * 0.11
                                    anchors.bottom: parent.verticalCenter
                                    anchors.bottomMargin: snowflakeShape.height * 0.30
                                    width: Math.max(1.0, snowflakeShape.width * 0.055)
                                    height: snowflakeShape.height * 0.11
                                    rotation: 40
                                    radius: width / 2
                                    color: "#ffffff"
                                    opacity: 0.9
                                }
                            }
                        }
                    }
                }
            }
        }

        // Subtle vignette for depth (very light)
        Rectangle {
            anchors.fill: parent
            z: 10
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#00000000" }
                GradientStop { position: 0.75; color: "#00000000" }
                GradientStop { position: 1.0; color: "#18000000" }
            }
        }
    }
}
