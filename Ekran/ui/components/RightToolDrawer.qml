import QtQuick 2.12

Rectangle {
    id: drawer

    property bool expanded: false

    function keepOpen() {
        if (expanded)
            autoClose.restart()
    }

    onExpandedChanged: {
        if (expanded) autoClose.restart()
        else autoClose.stop()
    }

    Timer {
        id: autoClose
        interval: 5000
        repeat: false
        onTriggered: drawer.expanded = false
    }

    width: expanded ? 292 : 72
    color: expanded ? "#172033" : "transparent"
    z: 100

    Rectangle {
        anchors.fill: parent
        color: "#172033"
        visible: drawer.expanded
    }

    Rectangle {
        id: menuButton
        anchors.right: parent.right
        anchors.rightMargin: 8
        y: 8
        width: 56; height: 52; radius: 10
        color: menuArea.pressed ? "#334155" : "#2563eb"

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -5
            text: "\u2026"
            font.pixelSize: 34
            font.bold: true
            color: "#ffffff"
        }

        MouseArea {
            id: menuArea
            anchors.fill: parent
            onPressed: drawer.keepOpen()
            onClicked: drawer.expanded = !drawer.expanded
        }
    }
}
