import QtQuick 2.12
import QtQml 2.12
import "./generated"

Rectangle {
    id: shell
    width: 1280
    height: 800
    color: "#f3f4f6"

    property string currentPage: "home"
    property string selectedCoordinateSystem: "ACS"
    property string selectedOperatingMode: ""
    readonly property string coordinateSystemNode: "ns=4;s=|var|MAT LC-C07.Application.PLC_PRG.iCoordSystem"
    // iCoordSystem is the CASE selector (0..3). The PLC maps selector 3
    // internally to SMC_COORD_SYSTEM.TCS, whose enum value is 5.
    readonly property var coordinateSystemCodes: ({ "ACS": 0, "MCS": 1, "WCS": 2, "TCS": 3 })
    property var pageDefinitions: diag.uiLanguage === "en" ? ({
        "home":          { title: "Home",          icon: "\u2302" },
        "jog":           { title: "JOG",           icon: "\u2195" },
        "teaching":      { title: "Teaching",      icon: "\u270E" },
        "alarms":        { title: "Alarms",        icon: "!" },
        "io":            { title: "I/O",           icon: "I/O" },
        "calibration":   { title: "Calibration",   icon: "\u2295" },
        "settings":      { title: "Settings",      icon: "\u2699" },
        "authorization": { title: "Authorization", icon: "\u26BF" },
        "teach":         { title: "Teach Screen",  icon: "\u25A3" }
    }) : ({
        "home":          { title: "Ana Sayfa",     icon: "\u2302" },
        "jog":           { title: "JOG",           icon: "\u2195" },
        "teaching":      { title: "Öğretme",       icon: "\u270E" },
        "alarms":        { title: "Alarmlar",      icon: "!" },
        "io":            { title: "I/O",           icon: "I/O" },
        "calibration":   { title: "Kalibrasyon",   icon: "\u2295" },
        "settings":      { title: "Ayarlar",       icon: "\u2699" },
        "authorization": { title: "Yetkilendirme", icon: "\u26BF" },
        "teach":         { title: "Teach Ekran",   icon: "\u25A3" }
    })

    readonly property var currentDefinition: pageDefinitions[currentPage]
    // Actual PLCopen drive-power feedback. Do not use the enable-delay TON
    // output here: its Q can be true even when the drive failed to power up.
    readonly property string motorEnableNode: "ns=4;s=|var|MAT LC-C07.Application.PLC_PRG.pw.Status"
    readonly property bool motorEnableKnown: diag.plcState === "Connected"
                                                    && diag.plcValues[motorEnableNode] !== undefined
    readonly property bool motorEnabled: motorEnableKnown
                                         && (diag.plcValues[motorEnableNode] === true
                                             || diag.plcValues[motorEnableNode] === 1
                                             || String(diag.plcValues[motorEnableNode]).toLowerCase() === "true")

    function navigate(pageKey) {
        currentPage = pageKey
    }

    function updateLoadedPage() {
        if (!pageLoader.item || currentPage === "home" || currentPage === "teach"
                || typeof pageLoader.item.title === "undefined"
                || typeof pageLoader.item.icon === "undefined")
            return
        var definition = pageDefinitions[currentPage]
        if (!definition)
            return
        pageLoader.item.title = definition.title
        pageLoader.item.icon = definition.icon
    }

    onCurrentPageChanged: Qt.callLater(updateLoadedPage)
    onPageDefinitionsChanged: Qt.callLater(updateLoadedPage)

    function subscribeSharedStatus() {
        if (diag.plcState === "Connected") {
            diag.plcSubscribeNode(motorEnableNode)
            diag.plcSubscribeNode(coordinateSystemNode)
        }
    }

    function requestCoordinateSystem(system) {
        if (coordinateSystemCodes[system] === undefined)
            return
        selectedCoordinateSystem = system
        if (homeLoader.item)
            homeLoader.item.selectedCoordinateSystem = system
        if (pageLoader.item && typeof pageLoader.item.selectedCoordinateSystem !== "undefined")
            pageLoader.item.selectedCoordinateSystem = system
        diag.plcWriteNode(coordinateSystemNode, coordinateSystemCodes[system])
    }

    Connections {
        target: diag
        function onPlcStateChanged() { shell.subscribeSharedStatus() }
        function onSwitchChanged() { shell.rememberOperatingMode() }
        function onUiLanguageChanged() {
            if (homeLoader.item) homeLoader.item.uiLanguage = diag.uiLanguage
            if (pageLoader.item && typeof pageLoader.item.uiLanguage !== "undefined")
                pageLoader.item.uiLanguage = diag.uiLanguage
        }
        function onPlcValueChanged(nodeId, value) {
            if (nodeId !== shell.coordinateSystemNode)
                return
            var code = Number(value)
            var system = code === 1 ? "MCS" : (code === 2 ? "WCS" : (code === 3 ? "TCS" : "ACS"))
            shell.selectedCoordinateSystem = system
            if (homeLoader.item) homeLoader.item.selectedCoordinateSystem = system
            if (pageLoader.item && typeof pageLoader.item.selectedCoordinateSystem !== "undefined")
                pageLoader.item.selectedCoordinateSystem = system
        }
    }

    function rememberOperatingMode() {
        var mode = String(diag.mode).toUpperCase()
        if (mode === "AUTO" || mode === "STOP" || mode === "MANUAL")
            selectedOperatingMode = mode
    }

    Component.onCompleted: {
        if (diag.plcState !== "Connected" && diag.plcState !== "Connecting")
            diag.plcConnect("opc.tcp://192.168.1.2:4840")
        rememberOperatingMode()
        subscribeSharedStatus()
    }

    // Keep the expensive CAD scene alive after its first construction. Hiding
    // it releases no mesh/GPU state, so returning Home is only a visibility
    // switch instead of a full model import.
    Loader {
        id: homeLoader
        anchors.left: parent.left; anchors.right: parent.right
        anchors.top: sharedTopBar.bottom; anchors.bottom: parent.bottom
        source: "qrc:/qml/HomePage.qml"
        visible: shell.currentPage === "home"
        onLoaded: item.uiLanguage = diag.uiLanguage
    }

    Loader {
        id: pageLoader
        anchors.left: parent.left; anchors.right: parent.right
        anchors.top: sharedTopBar.bottom; anchors.bottom: parent.bottom
        visible: shell.currentPage !== "home"
        source: shell.currentPage === "teach"
                ? "qrc:/qml/TeachScreen.qml"
                : (shell.currentPage === "jog"
                   ? "qrc:/qml/JogPage.qml"
                : (shell.currentPage === "settings"
                   ? "qrc:/qml/SettingsPage.qml"
                : "qrc:/qml/PlaceholderPage.qml"
                  ))

        onLoaded: {
            shell.updateLoadedPage()
            if (item && typeof item.selectedCoordinateSystem !== "undefined")
                item.selectedCoordinateSystem = shell.selectedCoordinateSystem
            if (item && typeof item.uiLanguage !== "undefined")
                item.uiLanguage = diag.uiLanguage
        }
    }

    Connections {
        target: homeLoader.item
        ignoreUnknownSignals: true
        function onPageRequested(pageKey) { shell.navigate(pageKey) }
        function onCoordinateSystemRequested(system) {
            shell.requestCoordinateSystem(system)
        }
    }

    Connections {
        target: pageLoader.item
        ignoreUnknownSignals: true
        function onPageRequested(pageKey) { shell.navigate(pageKey) }
        function onCoordinateSystemRequested(system) {
            shell.requestCoordinateSystem(system)
        }
        function onLanguageRequested(language) {
            diag.setUiLanguage(language)
            if (pageLoader.item && typeof pageLoader.item.uiLanguage !== "undefined")
                pageLoader.item.uiLanguage = language
        }
    }

    // Home and JOG use the same persistent renderer. Route changes now only
    // swap lightweight QML controls; CAD meshes and the OpenGL context stay
    // alive, eliminating the multi-second renderer construction/destruction.
    RobotVisualizer {
        id: sharedRobotVisualizer
        anchors.left: parent.left
        anchors.leftMargin: 76 + (parent.width - 108) * 0.43 + 14
        anchors.right: parent.right; anchors.rightMargin: 18
        anchors.top: parent.top; anchors.topMargin: 80
        anchors.bottom: parent.bottom; anchors.bottomMargin: 80
        z: 10
        visible: shell.currentPage === "home" || shell.currentPage === "jog"
        positionValues: homeLoader.item ? homeLoader.item.positionValues
                                        : [0, 0, 0, 0, 0, 0]
        coordinateSystem: shell.selectedCoordinateSystem
        live: homeLoader.item ? homeLoader.item.robotDataLive : false
        lastAcsJointAngles: homeLoader.item ? homeLoader.item.lastAcsJointAngles
                                            : [0, 0, 0, 0, 0, 0]
        hasAcsJointAngles: homeLoader.item ? homeLoader.item.hasAcsJointAngles : false
        toolAxesVisible: shell.selectedCoordinateSystem === "TCS"
    }

    MouseArea {
        anchors.fill: parent
        z: 90
        visible: navigation.expanded || rightTools.expanded
        onClicked: {
            navigation.expanded = false
            rightTools.expanded = false
        }
    }

    Rectangle {
        id: sharedTopBar
        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
        height: 64; color: "#ffffff"; z: 80

        Rectangle {
            anchors.left: parent.left; anchors.right: parent.right
            anchors.bottom: parent.bottom; height: 1; color: "#d8dee8"
        }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 82
            anchors.verticalCenter: parent.verticalCenter
            text: shell.currentDefinition ? shell.currentDefinition.title : ""
            font.pixelSize: 24; font.bold: true; color: "#111827"
        }
        Row {
            anchors.right: alarmEventBar.left; anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            height: 34
            spacing: 8

            Rectangle {
                readonly property bool connected: diag.plcState === "Connected"
                readonly property bool waiting: diag.plcState === "Connecting"
                                                || diag.plcState === "Reconnecting"
                width: 118; height: 34; radius: 7
                color: connected ? "#dcfce7" : (waiting ? "#fef3c7" : "#fee2e2")
                border.color: connected ? "#16a34a" : (waiting ? "#d97706" : "#dc2626")
                border.width: 1

                Row {
                    anchors.centerIn: parent
                    spacing: 7
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 12; height: 12; radius: 6
                        color: parent.parent.connected ? "#22c55e"
                              : (parent.parent.waiting ? "#f59e0b" : "#ef4444")
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: parent.parent.connected ? "PLC CONNECT"
                              : (parent.parent.waiting ? "PLC WAIT" : "PLC OFF")
                        font.pixelSize: 11; font.bold: true
                        color: parent.parent.connected ? "#166534"
                              : (parent.parent.waiting ? "#92400e" : "#991b1b")
                    }
                }
            }

            Rectangle {
                width: 126; height: 34; radius: 7
                color: shell.motorEnabled ? "#dcfce7"
                      : (shell.motorEnableKnown ? "#fee2e2" : "#f1f5f9")
                border.color: shell.motorEnabled ? "#16a34a"
                            : (shell.motorEnableKnown ? "#dc2626" : "#94a3b8")
                border.width: 1

                Row {
                    anchors.centerIn: parent
                    spacing: 7
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 12; height: 12; radius: 6
                        color: shell.motorEnabled ? "#22c55e"
                              : (shell.motorEnableKnown ? "#ef4444" : "#94a3b8")
                        border.color: shell.motorEnabled ? "#15803d"
                                    : (shell.motorEnableKnown ? "#b91c1c" : "#64748b")
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "ENABLE " + (shell.motorEnableKnown
                                           ? (shell.motorEnabled ? "ON" : "OFF") : "---")
                        font.pixelSize: 12; font.bold: true
                        color: shell.motorEnabled ? "#166534"
                              : (shell.motorEnableKnown ? "#991b1b" : "#475569")
                    }
                }
            }

            Rectangle {
                width: 174; height: 34; radius: 7
                color: "#f1f5f9"
                border.color: "#cbd5e1"
                border.width: 1

                Row {
                    anchors.fill: parent
                    anchors.margins: 3
                    spacing: 3
                    Repeater {
                        model: [
                            { label: "AUTO", mode: "AUTO", color: "#16a34a" },
                            { label: "STOP", mode: "STOP", color: "#dc2626" },
                            { label: "MAN",  mode: "MANUAL", color: "#d97706" }
                        ]
                        Rectangle {
                            // Preserve the last valid physical switch position. The
                            // vendor driver can briefly report no frame; that must not
                            // make the active AUTO/STOP/MAN segment disappear.
                            property bool active: shell.selectedOperatingMode === modelData.mode
                            width: 54; height: 28; radius: 5
                            color: active ? modelData.color : "transparent"
                            border.color: active ? Qt.lighter(modelData.color, 1.35) : "transparent"
                            border.width: active ? 2 : 0
                            Rectangle {
                                width: 6; height: 6; radius: 3
                                anchors.left: parent.left; anchors.leftMargin: 4
                                anchors.verticalCenter: parent.verticalCenter
                                color: parent.active ? "#ffffff" : "#cbd5e1"
                            }
                            Text {
                                anchors.centerIn: parent
                                text: modelData.label
                                font.pixelSize: 10; font.bold: true
                                color: parent.active ? "#ffffff" : "#64748b"
                            }
                        }
                    }
                }
            }
        }
        AlarmEventBar {
            id: alarmEventBar
            anchors.right: parent.right; anchors.rightMargin: 82
            anchors.verticalCenter: parent.verticalCenter
            width: 480; height: 34
            events: homeLoader.item ? homeLoader.item.alarmEvents : []
        }
    }

    NavigationDrawer {
        id: navigation
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        currentPage: shell.currentPage
        uiLanguage: diag.uiLanguage
        onExpandedChanged: if (expanded) rightTools.expanded = false
        onPageSelected: shell.navigate(pageKey)
    }

    RightToolDrawer {
        id: rightTools
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        onExpandedChanged: if (expanded) navigation.expanded = false
    }

    Rectangle {
        id: performanceOverlay
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom; anchors.bottomMargin: 6
        width: 330; height: 30; radius: 8
        z: 200
        color: "#dc172033"
        border.color: "#64748b"
        border.width: 1

        Row {
            anchors.centerIn: parent
            spacing: 18
            Repeater {
                model: [
                    { label: "CPU", value: sysMetrics.cpuPercent, available: true, color: "#38bdf8" },
                    { label: "GPU", value: sysMetrics.gpuPercent, available: sysMetrics.gpuAvailable, color: "#a78bfa" },
                    { label: "RAM", value: sysMetrics.ramPercent, available: true, color: "#4ade80" }
                ]
                Row {
                    spacing: 5
                    Text {
                        text: modelData.label
                        font.pixelSize: 11; font.bold: true; color: modelData.color
                    }
                    Text {
                        text: modelData.available ? modelData.value + "%" : "N/A"
                        font.pixelSize: 11; font.bold: true; color: "#ffffff"
                    }
                }
            }
        }
    }
}
