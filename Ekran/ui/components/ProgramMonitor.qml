import QtQuick 2.12

Rectangle {
    id: monitor
    property string uiLanguage: "tr"

    property string programName: "Program seçilmedi"
    property string programState: "BEKLEMEDE"
    property int activeLine: -1
    property var programLines: []

    color: "#ffffff"
    radius: 12
    border.color: "#d8dee8"
    border.width: 1

    Rectangle {
        id: header
        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
        height: 84; radius: parent.radius
        color: "#172033"

        Rectangle {
            anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
            height: parent.radius; color: parent.color
        }
        Column {
            anchors.left: parent.left; anchors.leftMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5
            Text {
                text: monitor.uiLanguage === "en"
                      ? "ACTIVE TEACHING PROGRAM"
                      : "AKTİF ÖĞRETME PROGRAMI"
                font.pixelSize: 12; font.bold: true; font.letterSpacing: 1
                color: "#94a3b8"
            }
            Text {
                text: monitor.uiLanguage === "en" && monitor.programName === "Program seçilmedi"
                      ? "No program selected" : monitor.programName
                font.pixelSize: 20; font.bold: true; color: "#ffffff"
                elide: Text.ElideRight; width: monitor.width - 36
            }
        }
    }

    ListView {
        id: programList
        anchors.left: parent.left; anchors.right: parent.right
        anchors.top: header.bottom; anchors.bottom: footer.top
        clip: true
        model: monitor.programLines
        currentIndex: monitor.activeLine
        boundsBehavior: Flickable.StopAtBounds

        delegate: Rectangle {
            width: programList.width; height: 48
            color: index === monitor.activeLine ? "#dbeafe" : (index % 2 ? "#f8fafc" : "#ffffff")

            Rectangle {
                width: 4; height: parent.height
                color: index === monitor.activeLine ? "#2563eb" : "transparent"
            }
            Text {
                x: 14; width: 42; anchors.verticalCenter: parent.verticalCenter
                text: index + 1 < 10 ? "00" + (index + 1)
                      : (index + 1 < 100 ? "0" + (index + 1) : (index + 1).toString())
                font.pixelSize: 12; font.family: "monospace"
                font.bold: index === monitor.activeLine
                color: index === monitor.activeLine ? "#1d4ed8" : "#94a3b8"
            }
            Text {
                x: 70; anchors.right: parent.right; anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                text: typeof modelData === "string" ? modelData : modelData.command
                font.pixelSize: 14; font.family: "monospace"
                font.bold: index === monitor.activeLine
                color: "#1e293b"; elide: Text.ElideRight
            }
            Rectangle {
                anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                height: 1; color: "#e5e7eb"
            }
        }


        Rectangle {
            anchors.right: parent.right
            width: 4; radius: 2; z: 10
            color: "#2563eb"
            visible: programList.contentHeight > programList.height
            height: Math.max(28, programList.height * programList.visibleArea.heightRatio)
            y: programList.visibleArea.yPosition * programList.height
        }

        onCurrentIndexChanged: if (currentIndex >= 0) positionViewAtIndex(currentIndex, ListView.Center)
    }

    Column {
        anchors.centerIn: programList
        spacing: 10
        visible: monitor.programLines.length === 0
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "▤"; font.pixelSize: 46; color: "#cbd5e1"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: monitor.uiLanguage === "en"
                  ? "No active teaching program"
                  : "Aktif öğretme programı yok"
            font.pixelSize: 16; font.bold: true; color: "#475569"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: monitor.uiLanguage === "en"
                  ? "The executing line will be shown here after selecting a program."
                  : "Program seçildiğinde yürütülen satır burada izlenecek."
            font.pixelSize: 12; color: "#94a3b8"
        }
    }

    Rectangle {
        id: footer
        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
        height: 42; color: "#f8fafc"
        Text {
            anchors.left: parent.left; anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            text: monitor.activeLine >= 0
                  ? (monitor.uiLanguage === "en" ? "Active line: " : "Aktif satır: ") + (monitor.activeLine + 1)
                  : (monitor.uiLanguage === "en" ? "Active line: —" : "Aktif satır: —")
            font.pixelSize: 11; color: "#64748b"
        }
        Text {
            anchors.right: parent.right; anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            text: monitor.programLines.length
                  + (monitor.uiLanguage === "en" ? " lines" : " satır")
            font.pixelSize: 11; color: "#64748b"
        }
    }
}
