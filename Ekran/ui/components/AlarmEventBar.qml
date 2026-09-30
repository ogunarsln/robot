import QtQuick 2.12

Rectangle {
    id: bar
    property var events: []
    property int currentIndex: 0
    property var currentEvent: events.length > 0
                               ? events[Math.min(currentIndex, events.length - 1)] : null

    function priorityColor(priority) {
        if (priority === "critical") return "#dc2626"
        if (priority === "high") return "#ea580c"
        if (priority === "warning") return "#ca8a04"
        return "#2563eb"
    }

    color: currentEvent ? "#fff7ed" : "#f0fdf4"
    border.color: currentEvent ? priorityColor(currentEvent.priority) : "#86efac"
    border.width: 1
    radius: 8
    clip: true

    onEventsChanged: currentIndex = 0

    Timer {
        interval: 3200; repeat: true; running: bar.events.length > 1
        onTriggered: bar.currentIndex = (bar.currentIndex + 1) % bar.events.length
    }

    Rectangle {
        id: priorityMark
        anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom
        width: 8
        color: bar.currentEvent ? bar.priorityColor(bar.currentEvent.priority) : "#16a34a"
    }
    Text {
        id: alarmIcon
        anchors.left: priorityMark.right; anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: bar.currentEvent ? "!" : "✓"
        font.pixelSize: 18; font.bold: true
        color: bar.currentEvent ? bar.priorityColor(bar.currentEvent.priority) : "#15803d"
    }
    Text {
        anchors.left: alarmIcon.right; anchors.leftMargin: 10
        anchors.right: counter.left; anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: bar.currentEvent
              ? ((bar.currentEvent.code ? bar.currentEvent.code + " · " : "") + bar.currentEvent.message)
              : "Aktif alarm yok"
        font.pixelSize: 13; font.bold: bar.currentEvent !== null
        color: bar.currentEvent ? "#7c2d12" : "#166534"
        elide: Text.ElideRight
    }
    Text {
        id: counter
        anchors.right: parent.right; anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        text: bar.events.length > 0 ? (bar.currentIndex + 1) + "/" + bar.events.length : ""
        font.pixelSize: 11; font.bold: true; color: "#64748b"
    }
}
