import QtQuick 2.12

Rectangle {
    id: page
    color: "#eef2f7"
    property string selectedCoordinateSystem: "ACS"
    property string uiLanguage: "tr"
    signal coordinateSystemRequested(string system)

    readonly property string backwardNode: "ns=4;s=|var|MAT LC-C07.Application.PLC_PRG.Backward"
    readonly property string forwardNode: "ns=4;s=|var|MAT LC-C07.Application.PLC_PRG.Forward"
    readonly property var parameterNodes: ({
        "acceleration": "ns=4;s=|var|MAT LC-C07.Application.PLC_PRG.Acceleration",
        "deceleration": "ns=4;s=|var|MAT LC-C07.Application.PLC_PRG.Deceleration",
        "velocity": "ns=4;s=|var|MAT LC-C07.Application.PLC_PRG.Velocity",
        "maxLinearDistance": "ns=4;s=|var|MAT LC-C07.Application.PLC_PRG.MaxLinearDistance",
        "maxAngularDistance": "ns=4;s=|var|MAT LC-C07.Application.PLC_PRG.MaxAngularDistance",
        "jerk": "ns=4;s=|var|MAT LC-C07.Application.PLC_PRG.Jerk",
        "velFactor": "ns=4;s=|var|MAT LC-C07.Application.PLC_PRG.VelFactor",
        "accFactor": "ns=4;s=|var|MAT LC-C07.Application.PLC_PRG.AccFactor",
        "jerkFactor": "ns=4;s=|var|MAT LC-C07.Application.PLC_PRG.JerkFactor",
        "haltDeceleration": "ns=4;s=|var|MAT LC-C07.Application.GroupJog2.Halt_Dec"
    })

    function axisIndex(axis) {
        return ({"X": 0, "Y": 1, "Z": 2, "A": 3, "B": 4, "C": 5})[axis]
    }

    function setJog(axis, direction, active) {
        var index = axisIndex(axis)
        if (index === undefined)
            return
        diag.plcWriteBooleanArrayElement(direction < 0 ? backwardNode : forwardNode,
                                         index, active)
    }

    function subscribeJogNodes() {
        if (diag.plcState !== "Connected")
            return
        diag.plcSubscribeNode(backwardNode)
        diag.plcSubscribeNode(forwardNode)
        for (var key in parameterNodes)
            diag.plcSubscribeNode(parameterNodes[key])
    }

    Component.onCompleted: subscribeJogNodes()

    Connections {
        target: diag
        function onPlcStateChanged() { page.subscribeJogNodes() }
        function onPlcValueChanged(nodeId, value) {
            if (nodeId === page.parameterNodes.velocity) jogPanel.velocity = Number(value)
            else if (nodeId === page.parameterNodes.acceleration) jogPanel.acceleration = Number(value)
            else if (nodeId === page.parameterNodes.deceleration) jogPanel.deceleration = Number(value)
            else if (nodeId === page.parameterNodes.maxLinearDistance) jogPanel.maxLinearDistance = Number(value)
            else if (nodeId === page.parameterNodes.maxAngularDistance) jogPanel.maxAngularDistance = Number(value)
            else if (nodeId === page.parameterNodes.jerk) jogPanel.jerk = Number(value)
            else if (nodeId === page.parameterNodes.velFactor) jogPanel.velFactor = Number(value)
            else if (nodeId === page.parameterNodes.accFactor) jogPanel.accFactor = Number(value)
            else if (nodeId === page.parameterNodes.jerkFactor) jogPanel.jerkFactor = Number(value)
            else if (nodeId === page.parameterNodes.haltDeceleration) jogPanel.haltDeceleration = Number(value)
        }
    }

    JogControlPanel {
        id: jogPanel
        anchors.left: parent.left; anchors.leftMargin: 76
        anchors.top: parent.top; anchors.topMargin: 16
        anchors.bottom: parent.bottom; anchors.bottomMargin: 16
        anchors.right: coordinateSelector.left; anchors.rightMargin: 14
        coordinateSystem: page.selectedCoordinateSystem
        uiLanguage: page.uiLanguage
        onJogPressed: page.setJog(axis, direction, true)
        onJogReleased: page.setJog(axis, direction, false)
        onParameterEdited: diag.plcWriteNode(page.parameterNodes[parameter], value)
    }

    CoordinateSystemSelector {
        id: coordinateSelector
        anchors.left: parent.left
        anchors.leftMargin: 76 + (parent.width - 108) * 0.43 + 14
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
