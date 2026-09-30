import QtQuick 2.12
import QtQuick.Controls 2.5

Item {
    id: control
    property string label: "Parametre"
    property real value: 0
    property real minimumValue: 0
    property real maximumValue: 100
    property real stepSize: 1
    property int decimals: 0
    property string unit: ""
    property int labelWidth: 170
    property int valueBoxWidth: 102
    signal userValueChanged(real value)

    function normalizedValue(rawValue) {
        var boundedValue = Math.max(minimumValue, Math.min(maximumValue, rawValue))
        return Math.max(minimumValue, Math.min(maximumValue,
                Math.round(boundedValue / stepSize) * stepSize))
    }

    function formattedValue() {
        return Number(control.value).toFixed(control.decimals)
    }

    function updateValueInput() {
        if (!valueInput.activeFocus)
            valueInput.text = formattedValue()
    }

    function commitManualValue() {
        var enteredValue = Number(valueInput.text.replace(",", "."))
        if (isNaN(enteredValue)) {
            valueInput.text = formattedValue()
            return
        }

        value = normalizedValue(enteredValue)
        valueInput.text = formattedValue()
        userValueChanged(value)
    }

    function openKeypad() {
        keypadPopup.entry = formattedValue()
        keypadPopup.open()
    }

    function setFromPosition(position) {
        var bounded = Math.max(0, Math.min(1, position))
        var raw = minimumValue + bounded * (maximumValue - minimumValue)
        value = normalizedValue(raw)
        userValueChanged(value)
    }

    onValueChanged: updateValueInput()
    onDecimalsChanged: updateValueInput()
    Component.onCompleted: updateValueInput()

    Text {
        id: parameterLabel
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: control.labelWidth
        text: control.label
        font.pixelSize: 12; font.bold: true
        color: "#334155"
        elide: Text.ElideRight
    }

    Rectangle {
        id: track
        anchors.left: parameterLabel.right; anchors.leftMargin: 8
        anchors.right: valueBox.left; anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        height: 8; radius: 4
        color: "#dbe3ee"

        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top; anchors.bottom: parent.bottom
            width: knob.x + knob.width / 2
            radius: parent.radius
            color: "#2563eb"
        }
        Rectangle {
            id: knob
            width: 22; height: 22; radius: 11
            anchors.verticalCenter: parent.verticalCenter
            x: (track.width - width) * (control.value - control.minimumValue) /
               Math.max(0.0001, control.maximumValue - control.minimumValue)
            color: sliderArea.pressed ? "#1d4ed8" : "#ffffff"
            border.color: "#2563eb"; border.width: 3
        }
        MouseArea {
            id: sliderArea
            anchors.left: parent.left; anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            height: 34
            onPressed: control.setFromPosition(mouseX / width)
            onPositionChanged: if (pressed) control.setFromPosition(mouseX / width)
        }
    }

    Rectangle {
        id: valueBox
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: control.valueBoxWidth; height: 32; radius: 6
        color: "#ffffff"
        border.color: "#94a3b8"
        TextInput {
            id: valueInput
            anchors.left: parent.left
            anchors.leftMargin: 5
            anchors.right: unitText.visible ? unitText.left : parent.right
            anchors.rightMargin: unitText.visible ? 2 : 5
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: TextInput.AlignHCenter
            font.pixelSize: 12; font.bold: true
            color: "#172033"
            readOnly: true
            validator: DoubleValidator {
                bottom: control.minimumValue
                top: control.maximumValue
                decimals: control.decimals
                notation: DoubleValidator.StandardNotation
            }
        }
        Text {
            id: unitText
            anchors.right: parent.right
            anchors.rightMargin: 5
            anchors.verticalCenter: parent.verticalCenter
            text: control.unit
            visible: control.unit.length > 0
            font.pixelSize: 9
            color: "#64748b"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: control.openKeypad()
        }
    }

    Popup {
        id: keypadPopup
        parent: Overlay.overlay
        anchors.centerIn: parent
        width: 330
        height: 480
        modal: true
        focus: true
        closePolicy: Popup.NoAutoClose
        property string entry: ""

        background: Rectangle {
            radius: 12
            color: "#f8fafc"
            border.color: "#64748b"
            border.width: 2
        }

        contentItem: Column {
            spacing: 8

            Text {
                width: parent.width
                text: control.label
                color: "#172033"
                font.pixelSize: 18
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
            }

            Text {
                width: parent.width
                text: control.minimumValue + " – " + control.maximumValue +
                      (control.unit.length ? " " + control.unit : "")
                color: "#64748b"
                font.pixelSize: 12
                horizontalAlignment: Text.AlignHCenter
            }

            Rectangle {
                width: parent.width
                height: 48
                radius: 7
                color: "#ffffff"
                border.color: "#2563eb"
                border.width: 2
                Text {
                    anchors.fill: parent
                    anchors.margins: 8
                    text: keypadPopup.entry.length ? keypadPopup.entry : "0"
                    color: "#172033"
                    font.pixelSize: 24
                    font.bold: true
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Grid {
                width: parent.width
                columns: 3
                spacing: 7

                Repeater {
                    model: ["7", "8", "9", "4", "5", "6",
                            "1", "2", "3", "C", "0", "⌫"]
                    delegate: Button {
                        width: (keypadPopup.availableWidth - 14) / 3
                        height: 46
                        text: modelData
                        font.pixelSize: 20
                        font.bold: true
                        onClicked: {
                            if (modelData === "C")
                                keypadPopup.entry = ""
                            else if (modelData === "⌫")
                                keypadPopup.entry = keypadPopup.entry.slice(0, -1)
                            else if (keypadPopup.entry.length < 8)
                                keypadPopup.entry += modelData
                        }
                    }
                }
            }

            Row {
                width: parent.width
                spacing: 8
                Button {
                    width: (parent.width - 8) / 2
                    height: 44
                    text: control.decimals > 0 ? "." : "-"
                    enabled: control.decimals > 0
                    onClicked: {
                        if (keypadPopup.entry.indexOf(".") < 0)
                            keypadPopup.entry += "."
                    }
                }
                Button {
                    width: (parent.width - 8) / 2
                    height: 44
                    text: "İPTAL"
                    onClicked: keypadPopup.close()
                }
            }

            Button {
                width: parent.width
                height: 46
                text: "TAMAM"
                font.pixelSize: 17
                font.bold: true
                onClicked: {
                    valueInput.text = keypadPopup.entry
                    control.commitManualValue()
                    keypadPopup.close()
                }
            }
        }
    }
}
