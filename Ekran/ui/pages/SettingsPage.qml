import QtQuick 2.12

Rectangle {
    id: page
    color: "#eef2f7"
    property string uiLanguage: "tr"
    signal languageRequested(string language)

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 92
        anchors.right: parent.right; anchors.rightMargin: 26
        anchors.top: parent.top; anchors.topMargin: 28
        height: 92; radius: 12
        color: "#ffffff"; border.color: "#d8dee8"

        Column {
            anchors.left: parent.left; anchors.leftMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5
            Text {
                text: page.uiLanguage === "en" ? "Language" : "Dil"
                font.pixelSize: 19; font.bold: true; color: "#172033"
            }
            Text {
                text: page.uiLanguage === "en"
                      ? "Display language"
                      : "Ekran dili"
                font.pixelSize: 13; color: "#64748b"
            }
        }

        Row {
            anchors.right: parent.right; anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Repeater {
                model: [
                    { code: "tr", title: "Türkçe", flag: "qrc:/qml/flags/tr.svg" },
                    { code: "en", title: "English", flag: "qrc:/qml/flags/gb.svg" }
                ]

                Rectangle {
                    property bool selected: page.uiLanguage === modelData.code
                    width: 154; height: 48; radius: 8
                    color: selected ? "#dbeafe" : "#f8fafc"
                    border.color: selected ? "#2563eb" : "#cbd5e1"
                    border.width: selected ? 2 : 1

                    Row {
                        anchors.centerIn: parent; spacing: 9
                        Image {
                            width: 32; height: 21
                            source: modelData.flag
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.title
                            font.pixelSize: 15; font.bold: true
                            color: "#172033"
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: parent.parent.selected ? "✓" : ""
                            font.pixelSize: 15; font.bold: true
                            color: "#2563eb"
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: page.languageRequested(modelData.code)
                    }
                }
            }
        }
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 92
        anchors.right: parent.right; anchors.rightMargin: 26
        anchors.top: parent.top; anchors.topMargin: 136
        height: 72; radius: 12
        color: "#ffffff"; border.color: "#d8dee8"
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            text: page.uiLanguage === "en"
                  ? "Additional settings can be added here."
                  : "Diğer ayarlar buraya eklenebilir."
            font.pixelSize: 15; color: "#64748b"
        }
    }
}
