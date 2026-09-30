import QtQuick 2.12

Rectangle {
    id: selector
    property string uiLanguage: "tr"
    property var programs: []
    property int selectedIndex: -1
    property bool running: false
    signal programSelected(int index)
    signal runRequested()

    color: "#ffffff"
    radius: 12
    border.color: "#d8dee8"

    Rectangle {
        id: header
        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
        height: 52; radius: parent.radius; color: "#172033"
        Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; height: parent.radius; color: parent.color }
        Text {
            anchors.left: parent.left; anchors.leftMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            text: selector.uiLanguage === "en" ? "ACTIVE PROGRAMS" : "AKTİF PROGRAMLAR"
            font.pixelSize: 14; font.bold: true; font.letterSpacing: 0.8
            color: "#ffffff"
        }
        Rectangle {
            anchors.right: parent.right; anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            width: 92; height: 34; radius: 8
            color: selector.selectedIndex < 0 ? "#475569"
                   : (selector.running ? "#b91c1c" : "#16a34a")
            Text {
                anchors.centerIn: parent
                text: selector.running
                      ? (selector.uiLanguage === "en" ? "STOP" : "DURDUR")
                      : (selector.uiLanguage === "en" ? "RUN" : "ÇALIŞTIR")
                font.pixelSize: 11; font.bold: true; color: "#ffffff"
            }
            MouseArea {
                anchors.fill: parent
                enabled: selector.selectedIndex >= 0
                onClicked: selector.runRequested()
            }
        }
    }

    ListView {
        id: selectorList
        anchors.left: parent.left; anchors.right: parent.right
        anchors.top: header.bottom; anchors.topMargin: 8
        anchors.bottom: parent.bottom; anchors.bottomMargin: 10
        anchors.leftMargin: 10; anchors.rightMargin: 10
        spacing: 6; clip: true
        model: selector.programs
        boundsBehavior: Flickable.StopAtBounds

        delegate: Rectangle {
            width: ListView.view.width; height: 48; radius: 8
            color: selector.selectedIndex === index ? "#dbeafe" : "#f8fafc"
            border.color: selector.selectedIndex === index ? "#2563eb" : "#e2e8f0"
            Text {
                anchors.left: parent.left; anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                text: modelData.name
                font.pixelSize: 16; font.bold: selector.selectedIndex === index
                color: "#1e293b"
            }
            Text {
                anchors.right: parent.right; anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                text: (modelData.lines ? modelData.lines.length : 0)
                      + (selector.uiLanguage === "en" ? " lines" : " satır")
                font.pixelSize: 11; color: "#64748b"
            }
            MouseArea {
                anchors.fill: parent
                onClicked: selector.programSelected(index)
            }
        }

        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 1
            width: 8; radius: 4; z: 10
            color: "#1d4ed8"
            visible: selectorList.contentHeight > selectorList.height
            height: Math.max(34, selectorList.height * selectorList.visibleArea.heightRatio)
            y: selectorList.visibleArea.yPosition * selectorList.height
        }
    }
}
