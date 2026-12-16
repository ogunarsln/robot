import QtQuick 2.12

Rectangle {
    id: panel
    property string coordinateSystem: "ACS"
    property string uiLanguage: "tr"
    property real velocity: 50
    property real acceleration: 500
    property real deceleration: 500
    property real maxLinearDistance: 10
    property real maxAngularDistance: 5
    property real jerk: 10000
    property real velFactor: 0.2
    property real accFactor: 0.2
    property real jerkFactor: 0.2
    property real haltDeceleration: 2000
    signal jogPressed(string axis, int direction)
    signal jogReleased(string axis, int direction)
    signal parameterEdited(string parameter, real value)

    function axisLabel(axis) {
        if (coordinateSystem !== "ACS") return axis
        return ({ "X": "J1", "Y": "J2", "Z": "J3",
                  "A": "J4", "B": "J5", "C": "J6" })[axis]
    }

    color: "#ffffff"
    radius: 12
    border.color: "#d8dee8"
    border.width: 1

    Row {
        anchors.left: parent.left; anchors.right: parent.right
        anchors.top: parent.top; anchors.bottom: parameterCard.top
        anchors.bottomMargin: 12
        anchors.margins: 16
        spacing: 14

        Repeater {
            model: [
                { title: panel.uiLanguage === "en" ? "LINEAR" : "DOĞRUSAL", axes: ["X", "Y", "Z"] },
                { title: panel.uiLanguage === "en" ? "ORIENTATION" : "YÖNELİM", axes: ["A", "B", "C"] }
            ]

            Rectangle {
                width: (parent.width - 14) / 2
                height: parent.height
                radius: 10
                color: "#f8fafc"
                border.color: "#dbe3ee"

                Text {
                    id: groupTitle
                    anchors.top: parent.top; anchors.topMargin: 14
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: modelData.title
                    font.pixelSize: 13; font.bold: true
                    font.letterSpacing: 1.1
                    color: "#64748b"
                }

                Column {
                    anchors.left: parent.left; anchors.right: parent.right
                    anchors.top: groupTitle.bottom; anchors.topMargin: 14
                    anchors.leftMargin: 10; anchors.rightMargin: 10
                    spacing: 12

                    Repeater {
                        model: modelData.axes
                        Row {
                            property string rowAxis: modelData
                            width: parent.width; height: 66
                            spacing: 8

                            Repeater {
                                model: [-1, 1]
                                Rectangle {
                                    id: jogButton
                                    property string axisName: parent.rowAxis
                                    property int jogDirection: modelData
                                    width: (parent.width - 8) / 2
                                    height: parent.height
                                    radius: 11
                                    color: jogArea.pressed ? "#1d4ed8" : "#edf3fb"
                                    border.color: jogArea.pressed ? "#1e40af" : "#94a3b8"
                                    border.width: 2

                                    Rectangle {
                                        anchors.left: parent.left; anchors.right: parent.right
                                        anchors.bottom: parent.bottom; height: 5
                                        radius: 2
                                        color: jogArea.pressed ? "#1e3a8a" : "#cbd5e1"
                                    }
                                    Text {
                                        anchors.centerIn: parent
                                        text: panel.axisLabel(axisName) + (jogDirection < 0 ? "−" : "+")
                                        font.pixelSize: 24; font.bold: true
                                        color: jogArea.pressed ? "#ffffff" : "#172033"
                                    }
                                    MouseArea {
                                        id: jogArea
                                        anchors.fill: parent
                                        onPressed: panel.jogPressed(jogButton.axisName,
                                                                    jogButton.jogDirection)
                                        onReleased: panel.jogReleased(jogButton.axisName,
                                                                      jogButton.jogDirection)
                                        onCanceled: panel.jogReleased(jogButton.axisName,
                                                                      jogButton.jogDirection)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        id: parameterCard
        property bool advanced: false
        anchors.left: parent.left; anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 16
        height: 260; radius: 10
        color: "#f8fafc"
        border.color: "#dbe3ee"

        Text {
            id: parameterTitle
            anchors.left: parent.left; anchors.leftMargin: 14
            anchors.top: parent.top; anchors.topMargin: 10
            text: panel.uiLanguage === "en" ? "MOTION PARAMETERS" : "HAREKET PARAMETRELERİ"
            font.pixelSize: 12; font.bold: true; font.letterSpacing: 1
            color: "#64748b"
        }

        Row {
            anchors.left: parent.left; anchors.right: parent.right
            anchors.top: parameterTitle.bottom; anchors.topMargin: 6
            anchors.bottom: parent.bottom; anchors.bottomMargin: 8
            anchors.leftMargin: 14; anchors.rightMargin: 14
            spacing: 12

            Column {
                width: (parent.width - 12) / 2
                height: parent.height

            JogParameterSlider {
                width: parent.width; height: parent.height / 5
                labelWidth: 94; valueBoxWidth: 74
                label: "Hız"; value: panel.velocity
                minimumValue: 1; maximumValue: 50; stepSize: 1; unit: "mm/s"
                onUserValueChanged: panel.parameterEdited("velocity", value)
            }
            JogParameterSlider {
                width: parent.width; height: parent.height / 5
                labelWidth: 94; valueBoxWidth: 74
                label: "İvme"; value: panel.acceleration
                minimumValue: 10; maximumValue: 1000; stepSize: 10; unit: "mm/s²"
                onUserValueChanged: panel.parameterEdited("acceleration", value)
            }
            JogParameterSlider {
                width: parent.width; height: parent.height / 5
                labelWidth: 94; valueBoxWidth: 74
                label: "Yavaşlama"; value: panel.deceleration
                minimumValue: 10; maximumValue: 1000; stepSize: 10; unit: "mm/s²"
                onUserValueChanged: panel.parameterEdited("deceleration", value)
            }
            JogParameterSlider {
                width: parent.width; height: parent.height / 5
                labelWidth: 94; valueBoxWidth: 74
                label: "Maks. Doğrusal Mesafe"; value: panel.maxLinearDistance
                minimumValue: 0.1; maximumValue: 500; stepSize: 0.1
                decimals: 1; unit: "mm"
                onUserValueChanged: panel.parameterEdited("maxLinearDistance", value)
            }
            JogParameterSlider {
                width: parent.width; height: parent.height / 5
                labelWidth: 94; valueBoxWidth: 74
                label: "Maks. Açısal Mesafe"; value: panel.maxAngularDistance
                minimumValue: 0.1; maximumValue: 360; stepSize: 0.1
                decimals: 1; unit: "°"
                onUserValueChanged: panel.parameterEdited("maxAngularDistance", value)
            }
            }

            Column {
                width: (parent.width - 12) / 2
                height: parent.height

                JogParameterSlider {
                    width: parent.width; height: parent.height / 4
                    labelWidth: 78; valueBoxWidth: 74
                    label: "Jerk"; value: panel.jerk
                    minimumValue: 0; maximumValue: 50000; stepSize: 100; unit: ""
                    onUserValueChanged: panel.parameterEdited("jerk", value)
                }
                JogParameterSlider {
                    width: parent.width; height: parent.height / 4
                    labelWidth: 78; valueBoxWidth: 74
                    label: "Hız Faktörü"; value: panel.velFactor
                    minimumValue: 0.01; maximumValue: 1; stepSize: 0.01; decimals: 2
                    onUserValueChanged: panel.parameterEdited("velFactor", value)
                }
                JogParameterSlider {
                    width: parent.width; height: parent.height / 4
                    labelWidth: 78; valueBoxWidth: 74
                    label: "İvme Faktörü"; value: panel.accFactor
                    minimumValue: 0.01; maximumValue: 1; stepSize: 0.01; decimals: 2
                    onUserValueChanged: panel.parameterEdited("accFactor", value)
                }
                JogParameterSlider {
                    width: parent.width; height: parent.height / 4
                    labelWidth: 78; valueBoxWidth: 74
                    label: "Jerk Faktörü"; value: panel.jerkFactor
                    minimumValue: 0.01; maximumValue: 1; stepSize: 0.01; decimals: 2
                    onUserValueChanged: panel.parameterEdited("jerkFactor", value)
                }
            }
        }

        Rectangle {
            z: 10
            anchors.left: parent.left; anchors.right: parent.right
            anchors.top: parameterTitle.bottom; anchors.topMargin: 5
            anchors.bottom: parent.bottom; anchors.bottomMargin: 6
            anchors.leftMargin: 10; anchors.rightMargin: 10
            color: parameterCard.color

            Row {
                id: readableTabs
                anchors.top: parent.top
                anchors.left: parent.left
                spacing: 6

                Repeater {
                    model: [
                        { label: panel.uiLanguage === "en" ? "BASIC" : "TEMEL", advanced: false },
                        { label: panel.uiLanguage === "en" ? "ADVANCED" : "GELİŞMİŞ", advanced: true }
                    ]
                    Rectangle {
                        property bool selected: parameterCard.advanced === modelData.advanced
                        width: 112; height: 30; radius: 6
                        color: selected ? "#2563eb" : "#e2e8f0"
                        border.color: selected ? "#1d4ed8" : "#cbd5e1"
                        Text {
                            anchors.centerIn: parent
                            text: modelData.label
                            font.pixelSize: 12; font.bold: true
                            color: parent.selected ? "#ffffff" : "#475569"
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: parameterCard.advanced = modelData.advanced
                        }
                    }
                }
            }

            Column {
                visible: !parameterCard.advanced
                anchors.left: parent.left; anchors.right: parent.right
                anchors.top: readableTabs.bottom; anchors.topMargin: 3
                anchors.bottom: parent.bottom

                JogParameterSlider {
                    visible: panel.coordinateSystem === "ACS"
                    width: parent.width; height: parent.height / 4
                    label: panel.uiLanguage === "en" ? "Axis speed factor" : "Eksen hız faktörü"
                    value: panel.velFactor
                    minimumValue: 0.01; maximumValue: 1; stepSize: 0.01; decimals: 2
                    onUserValueChanged: panel.parameterEdited("velFactor", value)
                }
                JogParameterSlider {
                    visible: panel.coordinateSystem === "ACS"
                    width: parent.width; height: parent.height / 4
                    label: panel.uiLanguage === "en" ? "Axis accel. factor" : "Eksen ivme faktörü"
                    value: panel.accFactor
                    minimumValue: 0.01; maximumValue: 1; stepSize: 0.01; decimals: 2
                    onUserValueChanged: panel.parameterEdited("accFactor", value)
                }
                JogParameterSlider {
                    visible: panel.coordinateSystem === "ACS"
                    width: parent.width; height: parent.height / 4
                    label: panel.uiLanguage === "en" ? "Axis jerk factor" : "Eksen jerk faktörü"
                    value: panel.jerkFactor
                    minimumValue: 0.01; maximumValue: 1; stepSize: 0.01; decimals: 2
                    onUserValueChanged: panel.parameterEdited("jerkFactor", value)
                }
                JogParameterSlider {
                    visible: panel.coordinateSystem === "ACS"
                    width: parent.width; height: parent.height / 4
                    label: panel.uiLanguage === "en" ? "Max. joint travel" : "Maks. eklem hareketi"
                    value: panel.maxAngularDistance
                    minimumValue: 0.1; maximumValue: 360; stepSize: 0.1
                    decimals: 1; unit: "°"
                    onUserValueChanged: panel.parameterEdited("maxAngularDistance", value)
                }
                JogParameterSlider {
                    visible: panel.coordinateSystem !== "ACS"
                    width: parent.width; height: parent.height / 5
                    label: panel.uiLanguage === "en" ? "Velocity" : "Hız"; value: panel.velocity
                    minimumValue: 1; maximumValue: 50; stepSize: 1; unit: "mm/s"
                    onUserValueChanged: panel.parameterEdited("velocity", value)
                }
                JogParameterSlider {
                    visible: panel.coordinateSystem !== "ACS"
                    width: parent.width; height: parent.height / 5
                    label: panel.uiLanguage === "en" ? "Acceleration" : "İvme"; value: panel.acceleration
                    minimumValue: 10; maximumValue: 1000; stepSize: 10; unit: "mm/s²"
                    onUserValueChanged: panel.parameterEdited("acceleration", value)
                }
                JogParameterSlider {
                    visible: panel.coordinateSystem !== "ACS"
                    width: parent.width; height: parent.height / 5
                    label: panel.uiLanguage === "en" ? "Deceleration" : "Yavaşlama"; value: panel.deceleration
                    minimumValue: 10; maximumValue: 1000; stepSize: 10; unit: "mm/s²"
                    onUserValueChanged: panel.parameterEdited("deceleration", value)
                }
                JogParameterSlider {
                    visible: panel.coordinateSystem !== "ACS"
                    width: parent.width; height: parent.height / 5
                    label: panel.uiLanguage === "en" ? "Max. Linear Distance" : "Maks. Doğrusal Mesafe"; value: panel.maxLinearDistance
                    minimumValue: 0.1; maximumValue: 500; stepSize: 0.1
                    decimals: 1; unit: "mm"
                    onUserValueChanged: panel.parameterEdited("maxLinearDistance", value)
                }
                JogParameterSlider {
                    visible: panel.coordinateSystem !== "ACS"
                    width: parent.width; height: parent.height / 5
                    label: panel.uiLanguage === "en" ? "Max. Angular Distance" : "Maks. Açısal Mesafe"; value: panel.maxAngularDistance
                    minimumValue: 0.1; maximumValue: 360; stepSize: 0.1
                    decimals: 1; unit: "°"
                    onUserValueChanged: panel.parameterEdited("maxAngularDistance", value)
                }
            }

            Column {
                visible: parameterCard.advanced
                anchors.left: parent.left; anchors.right: parent.right
                anchors.top: readableTabs.bottom; anchors.topMargin: 3
                anchors.bottom: parent.bottom

                JogParameterSlider {
                    visible: panel.coordinateSystem === "ACS"
                    width: parent.width; height: parent.height / 5
                    label: panel.uiLanguage === "en" ? "Path velocity" : "Yol hızı"
                    value: panel.velocity
                    minimumValue: 1; maximumValue: 50; stepSize: 1; unit: "u/s"
                    onUserValueChanged: panel.parameterEdited("velocity", value)
                }
                JogParameterSlider {
                    visible: panel.coordinateSystem === "ACS"
                    width: parent.width; height: parent.height / 5
                    label: panel.uiLanguage === "en" ? "Path acceleration" : "Yol ivmesi"
                    value: panel.acceleration
                    minimumValue: 10; maximumValue: 1000; stepSize: 10; unit: "u/s²"
                    onUserValueChanged: panel.parameterEdited("acceleration", value)
                }
                JogParameterSlider {
                    visible: panel.coordinateSystem === "ACS"
                    width: parent.width; height: parent.height / 5
                    label: panel.uiLanguage === "en" ? "Path deceleration" : "Yol yavaşlaması"
                    value: panel.deceleration
                    minimumValue: 10; maximumValue: 1000; stepSize: 10; unit: "u/s²"
                    onUserValueChanged: panel.parameterEdited("deceleration", value)
                }
                JogParameterSlider {
                    width: parent.width; height: parent.height / 5
                    label: panel.coordinateSystem === "ACS" ? "Yol jerk" : "Jerk"
                    value: panel.jerk
                    minimumValue: 100; maximumValue: 50000; stepSize: 100
                    unit: panel.coordinateSystem === "ACS" ? "u/s³" : ""
                    onUserValueChanged: panel.parameterEdited("jerk", value)
                }
                JogParameterSlider {
                    visible: panel.coordinateSystem !== "ACS"
                    width: parent.width; height: parent.height / 5
                    label: panel.uiLanguage === "en" ? "Velocity Factor" : "Hız Faktörü"; value: panel.velFactor
                    minimumValue: 0.01; maximumValue: 1; stepSize: 0.01; decimals: 2
                    onUserValueChanged: panel.parameterEdited("velFactor", value)
                }
                JogParameterSlider {
                    visible: panel.coordinateSystem !== "ACS"
                    width: parent.width; height: parent.height / 5
                    label: panel.uiLanguage === "en" ? "Acceleration Factor" : "İvme Faktörü"; value: panel.accFactor
                    minimumValue: 0.01; maximumValue: 1; stepSize: 0.01; decimals: 2
                    onUserValueChanged: panel.parameterEdited("accFactor", value)
                }
                JogParameterSlider {
                    visible: panel.coordinateSystem !== "ACS"
                    width: parent.width; height: parent.height / 5
                    label: panel.uiLanguage === "en" ? "Jerk Factor" : "Jerk Faktörü"; value: panel.jerkFactor
                    minimumValue: 0.01; maximumValue: 1; stepSize: 0.01; decimals: 2
                    onUserValueChanged: panel.parameterEdited("jerkFactor", value)
                }
                JogParameterSlider {
                    width: parent.width; height: parent.height / 5
                    label: panel.uiLanguage === "en" ? "Halt Deceleration" : "Halt Yavaşlama"; value: panel.haltDeceleration
                    minimumValue: 10; maximumValue: 50000; stepSize: 10
                    unit: panel.coordinateSystem === "ACS" ? "u/s²" : "mm/s²"
                    onUserValueChanged: panel.parameterEdited("haltDeceleration", value)
                }
            }
        }
    }
}
