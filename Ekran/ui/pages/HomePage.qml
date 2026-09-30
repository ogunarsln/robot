import QtQuick 2.12

Rectangle {
    id: page
    color: "#eef2f7"
    signal pageRequested(string pageKey)
    property string uiLanguage: "tr"

    // These properties are the UI contract for the future teaching engine.
    // The program runner will update them without changing this page layout.
    property string activeProgramName: "Program seçilmedi"
    property string activeProgramState: "BEKLEMEDE"
    property int activeProgramLine: -1
    property var activeProgramLines: []
    property var availablePrograms: [
        { name: "Program 01", lines: ["HOME", "MOVE P1", "WAIT 0.5", "MOVE P2", "END"] },
        { name: "Program 02", lines: ["HOME", "MOVE PICK", "GRIP ON", "MOVE PLACE", "GRIP OFF", "END"] },
        { name: "Bakım Programı", lines: ["SERVICE POS", "SERVO OFF", "END"] }
    ]

    function selectProgram(index) {
        if (index < 0 || index >= availablePrograms.length) return
        activeProgramName = availablePrograms[index].name
        activeProgramLines = availablePrograms[index].lines
        activeProgramLine = -1
    }

    readonly property string currentPositionNode: "ns=4;s=|var|MAT LC-C07.Application.PLC_PRG.CurrentPosition.v"

    // Six live joint angles in degrees, sourced from CurrentPosition.v[0..5].
    property var robotJointAngles: [0, 0, 0, 0, 0, 0]
    property bool robotDataLive: false
    property bool simulationRunning: false
    property int simulationStep: -1
    property var alarmEvents: []
    property string selectedCoordinateSystem: "ACS"
    signal coordinateSystemRequested(string system)

    function subscribeCurrentPosition() {
        if (diag.plcState === "Connected")
            diag.plcSubscribeNode(currentPositionNode)
    }

    Component.onCompleted: subscribeCurrentPosition()

    Connections {
        target: diag
        function onPlcStateChanged() {
            page.robotDataLive = diag.plcState === "Connected"
                                     && diag.plcValues[page.currentPositionNode] !== undefined
            page.subscribeCurrentPosition()
        }
        function onPlcValueChanged(nodeId, value) {
            if (nodeId !== page.currentPositionNode || !value || value.length < 6)
                return
            page.robotJointAngles = [Number(value[0]), Number(value[1]),
                                     Number(value[2]), Number(value[3]),
                                     Number(value[4]), Number(value[5])]
            page.robotDataLive = true
        }
    }

    function addAlarm(priority, code, message) {
        var rank = { critical: 0, high: 1, warning: 2, info: 3 }
        var next = alarmEvents.slice(0)
        for (var i = 0; i < next.length; ++i) {
            if (next[i].code === code) return
        }
        next.push({ priority: priority, code: code, message: message })
        next.sort(function(a, b) { return rank[a.priority] - rank[b.priority] })
        alarmEvents = next
    }

    function toggleSimulation() {
        if (programSelector.selectedIndex < 0) return
        if (!simulationRunning && !diag.enableS1 && !diag.enableS2) {
            addAlarm("high", "SAFE-001", "Deadman basılı değil · hareket isteği engellendi")
            return
        }
        simulationRunning = !simulationRunning
        if (simulationRunning) {
            simulationStep = -1
            activeProgramState = "ÇALIŞIYOR"
            simulationTimer.start()
        } else {
            simulationTimer.stop()
            activeProgramState = "BEKLEMEDE"
        }
    }

    Timer {
        id: simulationTimer
        interval: 750; repeat: true
        onTriggered: {
            simulationStep++
            if (simulationStep >= activeProgramLines.length) {
                simulationTimer.stop()
                simulationRunning = false
                activeProgramState = "TAMAMLANDI"
                activeProgramLine = -1
                robotJointAngles = [0, 0, 0, 0, 0, 0]
                return
            }
            activeProgramLine = simulationStep
            var p = simulationStep
            robotJointAngles = [
                -32 + p * 14,
                18 * Math.sin(p * 0.9),
                -24 * Math.sin(p * 0.65),
                12 * Math.cos(p * 0.8),
                16 * Math.sin(p * 0.55),
                p * 18
            ]
        }
    }

    ProgramSelector {
        id: programSelector
        anchors.left: parent.left; anchors.leftMargin: 76
        anchors.top: parent.top; anchors.topMargin: 16
        width: (parent.width - 108) * 0.43
        height: 170
        programs: page.availablePrograms
        running: page.simulationRunning
        uiLanguage: page.uiLanguage
        onProgramSelected: {
            if (page.simulationRunning) page.toggleSimulation()
            selectedIndex = index
            page.selectProgram(index)
        }
        onRunRequested: page.toggleSimulation()
    }

    ProgramMonitor {
        anchors.left: parent.left; anchors.leftMargin: 76
        anchors.top: programSelector.bottom; anchors.topMargin: 12
        anchors.bottom: parent.bottom; anchors.bottomMargin: 16
        width: (parent.width - 108) * 0.43
        programName: page.activeProgramName
        programState: page.activeProgramState
        activeLine: page.activeProgramLine
        programLines: page.activeProgramLines
        uiLanguage: page.uiLanguage
    }

    CoordinateSystemSelector {
        id: coordinateSelector
        anchors.left: parent.left; anchors.leftMargin: 76 + (parent.width - 108) * 0.43 + 14
        anchors.right: parent.right; anchors.rightMargin: 18
        anchors.bottom: parent.bottom; anchors.bottomMargin: 16
        height: 54
        selectedSystem: page.selectedCoordinateSystem
        uiLanguage: page.uiLanguage
        onSystemSelected: {
            page.selectedCoordinateSystem = system
            page.coordinateSystemRequested(system)
        }
    }

}
