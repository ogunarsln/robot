import QtQuick 2.12

Rectangle {
    id: selector
    property string selectedSystem: "ACS"
    property string uiLanguage: "tr"
    signal systemSelected(string system)

    color: "#ffffff"
    radius: 10
    border.color: "#d8dee8"
    border.width: 1

    Row {
        anchors.fill: parent
        anchors.margins: 7
        spacing: 8

        Text {
            width: 150
            height: parent.height
            verticalAlignment: Text.AlignVCenter
            text: selector.uiLanguage === "en" ? "Coordinate System" : "Koordinat Sistemi"
            font.pixelSize: 14
            font.bold: true
            color: "#334155"
        }

        Repeater {
            model: ["ACS", "MCS", "WCS", "TCS"]
            Rectangle {
                property bool active: selector.selectedSystem === modelData
                width: (selector.width - 150 - 24 - 45) / 4
                height: parent.height
                radius: 7
                color: active ? "#2563eb" : "#f1f5f9"
                border.color: active ? "#1d4ed8" : "#cbd5e1"
                Text {
                    anchors.centerIn: parent
                    text: modelData
                    font.pixelSize: 15
                    font.bold: true
                    color: parent.active ? "#ffffff" : "#334155"
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: selector.systemSelected(modelData)
                }
            }
        }
    }
}
