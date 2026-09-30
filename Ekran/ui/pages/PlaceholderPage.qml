import QtQuick 2.12

Rectangle {
    property string title: "Sayfa"
    property string icon: ""
    property string uiLanguage: "tr"
    color: "#f3f4f6"

    Column {
        anchors.centerIn: parent
        spacing: 18

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 92; height: 92; radius: 22
            color: "#2563eb"
            Text {
                anchors.centerIn: parent
                text: icon
                font.pixelSize: title === "I/O" ? 24 : 46
                font.bold: true; color: "#ffffff"
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: title
            font.pixelSize: 34; font.bold: true; color: "#111827"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: uiLanguage === "en"
                  ? "This page will be prepared in the next step."
                  : "Bu sayfanın içeriği sonraki adımda hazırlanacak."
            font.pixelSize: 16; color: "#64748b"
        }
    }
}
