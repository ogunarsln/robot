import QtQuick 2.12

Rectangle {
    id: drawer

    property bool expanded: false
    property string currentPage: "home"
    property string uiLanguage: "tr"
    signal pageSelected(string pageKey)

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
        opacity: 1
        visible: drawer.expanded
    }

    Rectangle {
        id: menuButton
        x: 8; y: 8
        width: 56; height: 52; radius: 10
        color: menuArea.pressed ? "#334155" : "#2563eb"

        Column {
            anchors.centerIn: parent
            spacing: 5
            Repeater {
                model: 3
                Rectangle { width: 26; height: 3; radius: 1.5; color: "#ffffff" }
            }
        }
        MouseArea {
            id: menuArea
            anchors.fill: parent
            onPressed: drawer.keepOpen()
            onClicked: drawer.expanded = !drawer.expanded
        }
    }

    Text {
        anchors.left: menuButton.right; anchors.leftMargin: 14
        anchors.verticalCenter: menuButton.verticalCenter
        text: "SMB-Q6R"
        font.pixelSize: 21; font.bold: true
        color: "#ffffff"
        visible: drawer.expanded
    }

    ListView {
        id: navigationList
        x: 8; y: 72
        visible: drawer.expanded
        width: parent.width - 16
        height: parent.height - y - 12
        clip: true
        spacing: 7
        boundsBehavior: Flickable.StopAtBounds
        onMovementStarted: drawer.keepOpen()
        model: drawer.uiLanguage === "en" ? [
            { key: "home",          label: "Home",          icon: "\u2302" },
            { key: "jog",           label: "JOG",           icon: "\u2195" },
            { key: "teaching",      label: "Teaching",      icon: "\u270E" },
            { key: "alarms",        label: "Alarms",        icon: "!" },
            { key: "io",            label: "I/O",           icon: "I/O" },
            { key: "calibration",   label: "Calibration",   icon: "\u2295" },
            { key: "settings",      label: "Settings",      icon: "\u2699" },
            { key: "authorization", label: "Authorization", icon: "\u26BF" },
            { key: "teach",         label: "Teach Screen",  icon: "\u25A3" }
        ] : [
            { key: "home",          label: "Ana Sayfa",     icon: "\u2302" },
            { key: "jog",           label: "JOG",           icon: "\u2195" },
            { key: "teaching",      label: "Öğretme",       icon: "\u270E" },
            { key: "alarms",        label: "Alarmlar",      icon: "!" },
            { key: "io",            label: "I/O",           icon: "I/O" },
            { key: "calibration",   label: "Kalibrasyon",   icon: "\u2295" },
            { key: "settings",      label: "Ayarlar",       icon: "\u2699" },
            { key: "authorization", label: "Yetkilendirme", icon: "\u26BF" },
            { key: "teach",         label: "Teach Ekran",   icon: "\u25A3" }
        ]

        delegate: Rectangle {
            width: navigationList.width
            height: 62
            radius: 10
            color: drawer.currentPage === modelData.key
                   ? "#2563eb"
                   : (navArea.containsMouse ? "#29364e" : "transparent")

            Text {
                x: 0
                width: 56; height: parent.height
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: modelData.icon
                font.pixelSize: modelData.key === "io" ? 16 : 29
                font.bold: true
                color: "#ffffff"
            }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 68
                anchors.right: parent.right; anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: modelData.label
                font.pixelSize: 19
                font.bold: drawer.currentPage === modelData.key
                color: drawer.currentPage === modelData.key ? "#ffffff" : "#dbe4f0"
                elide: Text.ElideRight
                visible: drawer.expanded
            }
            MouseArea {
                id: navArea
                anchors.fill: parent
                hoverEnabled: true
                onPressed: drawer.keepOpen()
                onClicked: {
                    drawer.pageSelected(modelData.key)
                    drawer.keepOpen()
                }
            }
        }

        Rectangle {
            anchors.right: parent.right
            width: 3; radius: 2
            color: "#64748b"
            visible: navigationList.contentHeight > navigationList.height
            height: Math.max(24, navigationList.height * navigationList.height /
                             navigationList.contentHeight)
            y: navigationList.visibleArea.yPosition * navigationList.height
        }
    }
}
