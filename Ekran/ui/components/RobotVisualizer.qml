import QtQuick 2.12
import SMB.Robot 1.0

Rectangle {
    id: robot

    property var positionValues: [0, 0, 0, 0, 0, 0]
    property string coordinateSystem: "ACS"
    property var lastAcsJointAngles: [0, 0, 0, 0, 0, 0]
    property bool hasAcsJointAngles: false
    readonly property var jointAngles: coordinateSystem === "ACS" && live
                                       ? positionValues : lastAcsJointAngles
    property bool live: false
    property real cameraYaw: -28
    property real cameraPitch: 14
    property real imagePanX: 0
    property real imagePanY: 0
    property real imageZoom: 1
    property real sceneX: 0
    property real sceneY: 0
    property bool toolAxesVisible: false

    function resetImageView() {
        imagePanX = 0
        imagePanY = 0
        imageZoom = 1
        cameraYaw = -28
        cameraPitch = 14
        sceneX = 0
        sceneY = 0
    }

    color: "#ffffff"
    radius: 12
    border.color: "#d8dee8"
    border.width: 1

    function positionLabel(index) {
        return coordinateSystem === "ACS" ? "J" + (index + 1)
                                          : ["X", "Y", "Z", "A", "B", "C"][index]
    }

    function positionText(index) {
        if (!live || !positionValues || positionValues.length <= index)
            return "---"
        var value = Number(positionValues[index])
        if (!isFinite(value)) return "---"
        var unit = coordinateSystem === "ACS" || index >= 3 ? "°" : " mm"
        return value.toFixed(1) + unit
    }

    function angle(index) {
        return jointAngles && jointAngles.length > index
                ? Number(jointAngles[index]) : 0
    }

    Item {
        id: imageViewport
        visible: false
        anchors.left: parent.left; anchors.right: parent.right
        anchors.top: parent.top; anchors.bottom: jointStrip.top
        anchors.margins: 1
        clip: true

        Image {
            id: realisticRobot
            anchors.centerIn: parent
            width: parent.width * robot.imageZoom
            height: parent.height * robot.imageZoom
            source: ""
            fillMode: Image.PreserveAspectCrop
            smooth: true
            mipmap: true
            asynchronous: true
            transform: Translate { x: robot.imagePanX; y: robot.imagePanY }
        }

        MouseArea {
            anchors.fill: parent
            property real startMouseX: 0
            property real startMouseY: 0
            property real startPanX: 0
            property real startPanY: 0
            onPressed: {
                startMouseX = mouseX
                startMouseY = mouseY
                startPanX = robot.imagePanX
                startPanY = robot.imagePanY
            }
            onPositionChanged: if (pressed) {
                robot.imagePanX = startPanX + mouseX - startMouseX
                robot.imagePanY = startPanY + mouseY - startMouseY
            }
            onWheel: {
                var factor = wheel.angleDelta.y > 0 ? 1.12 : 0.89
                robot.imageZoom = Math.max(0.75, Math.min(2.5, robot.imageZoom * factor))
                wheel.accepted = true
            }
        }

        Row {
            anchors.right: parent.right; anchors.rightMargin: 12
            anchors.bottom: parent.bottom; anchors.bottomMargin: 12
            spacing: 6
            Repeater {
                model: [
                    { label: "−", factor: 0.85 },
                    { label: "+", factor: 1.18 }
                ]
                Rectangle {
                    width: 40; height: 40; radius: 8
                    color: zoomArea.pressed ? "#1e40af" : "#2563eb"
                    border.color: "#93c5fd"
                    Text { anchors.centerIn: parent; text: modelData.label; font.pixelSize: 24; font.bold: true; color: "#ffffff" }
                    MouseArea {
                        id: zoomArea
                        anchors.fill: parent
                        onClicked: robot.imageZoom = Math.max(0.75, Math.min(2.5,
                                   robot.imageZoom * modelData.factor))
                    }
                }
            }
        }
    }

    Robot3DView {
        id: meshRobot
        anchors.left: parent.left; anchors.right: parent.right
        anchors.top: parent.top; anchors.bottom: jointStrip.top
        anchors.margins: 1
        jointAngles: robot.jointAngles
        cameraYaw: robot.cameraYaw
        cameraPitch: robot.cameraPitch
        cameraZoom: robot.imageZoom
        sceneX: robot.sceneX
        sceneY: robot.sceneY
        toolAxesVisible: robot.toolAxesVisible

        MouseArea {
            anchors.fill: parent
            property real pressX: 0
            property real pressY: 0
            property real pressYaw: 0
            property real pressPitch: 0
            onPressed: {
                pressX = mouseX
                pressY = mouseY
                pressYaw = robot.cameraYaw
                pressPitch = robot.cameraPitch
                robot.pendingCameraYaw = pressYaw
                robot.pendingCameraPitch = pressPitch
            }
            onPositionChanged: if (pressed) {
                robot.pendingCameraYaw = pressYaw + (mouseX - pressX) * 0.35
                robot.pendingCameraPitch = Math.max(-55, Math.min(55,
                                           pressPitch - (mouseY - pressY) * 0.25))
                if (!cameraPreviewTimer.running)
                    cameraPreviewTimer.start()
            }
            onReleased: {
                cameraPreviewTimer.stop()
                robot.cameraYaw = robot.pendingCameraYaw
                robot.cameraPitch = robot.pendingCameraPitch
            }
            onWheel: {
                var factor = wheel.angleDelta.y > 0 ? 1.12 : 0.89
                robot.imageZoom = Math.max(0.55, Math.min(2.2, robot.imageZoom * factor))
                wheel.accepted = true
            }
        }
    }

    Text {
        anchors.left: meshRobot.left; anchors.leftMargin: 12
        anchors.top: meshRobot.top; anchors.topMargin: 12
        visible: robot.coordinateSystem !== "ACS" || !robot.live
        text: robot.hasAcsJointAngles ? "3D: son ACS duruşu (canlı değil)"
                                      : "3D: şematik duruş (canlı değil)"
        font.pixelSize: 12
        font.bold: true
        color: "#475569"
        z: 2
    }

    Item {
        id: scenePad
        anchors.right: parent.right; anchors.rightMargin: 14
        anchors.top: parent.top; anchors.topMargin: 14
        width: 132; height: 132
        z: 5

        Repeater {
            model: [
                { text: "▲", x: 46, y: 0, dx: 0, dy: 0.12 },
                { text: "▼", x: 46, y: 92, dx: 0, dy: -0.12 },
                { text: "◀", x: 0, y: 46, dx: -0.12, dy: 0 },
                { text: "▶", x: 92, y: 46, dx: 0.12, dy: 0 }
            ]
            Rectangle {
                x: modelData.x; y: modelData.y
                width: 40; height: 40; radius: 9
                color: moveArea.pressed ? "#1d4ed8" : "#ffffff"
                border.color: "#2563eb"; border.width: 2
                opacity: 0.92
                Text {
                    anchors.centerIn: parent; text: modelData.text
                    font.pixelSize: 18; font.bold: true
                    color: moveArea.pressed ? "#ffffff" : "#2563eb"
                }
                MouseArea {
                    id: moveArea; anchors.fill: parent
                    onClicked: {
                        robot.sceneX += modelData.dx
                        robot.sceneY += modelData.dy
                    }
                }
            }
        }
    }

    Canvas {
        id: scene
        visible: false
        anchors.left: parent.left; anchors.right: parent.right
        anchors.top: parent.top; anchors.bottom: jointStrip.top
        anchors.margins: 1

        property real dragX: 0
        property real dragY: 0
        property real dragYaw: 0
        property real dragPitch: 0

        function rad(deg) { return deg * Math.PI / 180 }

        function project(p) {
            var yaw = rad(robot.cameraYaw)
            var pitch = rad(robot.cameraPitch)
            var x1 = p.x * Math.cos(yaw) - p.z * Math.sin(yaw)
            var z1 = p.x * Math.sin(yaw) + p.z * Math.cos(yaw)
            var y1 = p.y * Math.cos(pitch) - z1 * Math.sin(pitch)
            var z2 = p.y * Math.sin(pitch) + z1 * Math.cos(pitch)
            var perspective = 1 + z2 / 900
            return { x: width * 0.50 + x1 / perspective,
                     y: height * 0.78 - y1 / perspective,
                     depth: z2 }
        }

        function pointFrom(base, length, elevation, yaw) {
            return {
                x: base.x + length * Math.cos(rad(elevation)) * Math.sin(rad(yaw)),
                y: base.y + length * Math.sin(rad(elevation)),
                z: base.z + length * Math.cos(rad(elevation)) * Math.cos(rad(yaw))
            }
        }

        function line3d(ctx, a, b, widthValue, colorValue) {
            var pa = project(a); var pb = project(b)
            ctx.beginPath(); ctx.moveTo(pa.x, pa.y); ctx.lineTo(pb.x, pb.y)
            ctx.lineWidth = widthValue + 7; ctx.lineCap = "round"; ctx.strokeStyle = "#3f3f46"; ctx.stroke()
            ctx.beginPath(); ctx.moveTo(pa.x, pa.y); ctx.lineTo(pb.x, pb.y)
            ctx.lineWidth = widthValue; ctx.strokeStyle = colorValue; ctx.stroke()
            ctx.beginPath(); ctx.moveTo(pa.x - 2, pa.y - 2); ctx.lineTo(pb.x - 2, pb.y - 2)
            ctx.lineWidth = Math.max(2, widthValue * 0.22); ctx.strokeStyle = "#f8fafc"; ctx.globalAlpha = 0.72; ctx.stroke(); ctx.globalAlpha = 1
        }

        function joint(ctx, p, radiusValue, label) {
            var q = project(p)
            var grad = ctx.createRadialGradient(q.x - 5, q.y - 6, 2, q.x, q.y, radiusValue)
            grad.addColorStop(0, "#f8fafc"); grad.addColorStop(0.28, "#a3a3a3"); grad.addColorStop(0.58, "#52525b"); grad.addColorStop(1, "#18181b")
            ctx.beginPath(); ctx.arc(q.x, q.y, radiusValue, 0, Math.PI * 2)
            ctx.fillStyle = grad; ctx.fill(); ctx.lineWidth = 2; ctx.strokeStyle = "#dbeafe"; ctx.stroke()
            ctx.fillStyle = "#ffffff"; ctx.font = "bold 10px sans-serif"; ctx.textAlign = "center"; ctx.textBaseline = "middle"; ctx.fillText(label, q.x, q.y)
        }

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset(); ctx.clearRect(0, 0, width, height)

            // Perspective floor grid.
            ctx.lineWidth = 1; ctx.strokeStyle = "#dce5ef"
            for (var g = -4; g <= 4; ++g) {
                var a = project({x: g * 55, y: 0, z: -220})
                var b = project({x: g * 55, y: 0, z: 260})
                ctx.beginPath(); ctx.moveTo(a.x, a.y); ctx.lineTo(b.x, b.y); ctx.stroke()
                a = project({x: -240, y: 0, z: g * 55})
                b = project({x: 240, y: 0, z: g * 55})
                ctx.beginPath(); ctx.moveTo(a.x, a.y); ctx.lineTo(b.x, b.y); ctx.stroke()
            }

            var yaw = robot.angle(0)
            var shoulderElevation = 90 + robot.angle(1)
            var elbowElevation = shoulderElevation + robot.angle(2)
            var wristElevation = elbowElevation + robot.angle(4)
            var p0 = {x: 0, y: 0, z: 0}
            var p1 = {x: 0, y: 52, z: 0}
            var p2 = pointFrom(p1, 132, shoulderElevation, yaw)
            var p3 = pointFrom(p2, 118, elbowElevation, yaw)
            var p4 = pointFrom(p3, 66, wristElevation, yaw + robot.angle(3) * 0.15)
            var tool = pointFrom(p4, 45, wristElevation + robot.angle(5) * 0.08, yaw)

            // Base and articulated links.
            var bp = project(p0)
            ctx.fillStyle = "#27272a"
            ctx.save(); ctx.translate(bp.x, bp.y); ctx.scale(1, 0.31)
            ctx.beginPath(); ctx.arc(0, 0, 58, 0, Math.PI * 2); ctx.fill(); ctx.restore()
            ctx.fillStyle = "#737373"; ctx.fillRect(bp.x - 38, bp.y - 38, 76, 38)
            ctx.fillStyle = "#e30613"; ctx.fillRect(bp.x - 38, bp.y - 38, 76, 9)
            line3d(ctx, p0, p1, 38, "#b91c1c")
            line3d(ctx, p1, p2, 34, "#e30613")
            line3d(ctx, p2, p3, 30, "#c9c9c9")
            line3d(ctx, p3, p4, 24, "#e30613")
            line3d(ctx, p4, tool, 14, "#52525b")
            joint(ctx, p1, 22, "J1")
            joint(ctx, p2, 19, "J2")
            joint(ctx, p3, 17, "J3")
            joint(ctx, p4, 14, "J5")

            // SMB Technics identity plate on the moving arm.
            var badge = project({ x: (p2.x + p3.x) / 2,
                                  y: (p2.y + p3.y) / 2,
                                  z: (p2.z + p3.z) / 2 })
            ctx.beginPath(); ctx.arc(badge.x, badge.y, 13, 0, Math.PI * 2)
            ctx.fillStyle = "#e30613"; ctx.fill(); ctx.lineWidth = 2; ctx.strokeStyle = "#ffffff"; ctx.stroke()
            ctx.fillStyle = "#ffffff"; ctx.font = "bold 9px sans-serif"; ctx.textAlign = "center"; ctx.fillText("smb", badge.x, badge.y + 1)

            var tp = project(tool)
            ctx.strokeStyle = "#ef4444"; ctx.lineWidth = 3
            ctx.beginPath(); ctx.moveTo(tp.x - 12, tp.y); ctx.lineTo(tp.x + 12, tp.y); ctx.moveTo(tp.x, tp.y - 12); ctx.lineTo(tp.x, tp.y + 12); ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            onPressed: {
                scene.dragX = mouseX
                scene.dragY = mouseY
                scene.dragYaw = robot.cameraYaw
                scene.dragPitch = robot.cameraPitch
            }
            onPositionChanged: if (pressed) {
                robot.cameraYaw = scene.dragYaw + (mouseX - scene.dragX) * 0.35
                robot.cameraPitch = Math.max(-25, Math.min(35,
                                    scene.dragPitch - (mouseY - scene.dragY) * 0.22))
                scene.requestPaint()
            }
        }

        Connections {
            target: robot
            function onJointAnglesChanged() { scene.requestPaint() }
            function onCameraYawChanged() { scene.requestPaint() }
            function onCameraPitchChanged() { scene.requestPaint() }
        }
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }

    Rectangle {
        id: jointStrip
        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
        height: 78; color: "#f8fafc"

        Row {
            anchors.centerIn: parent; spacing: 8
            Repeater {
                model: 6
                Rectangle {
                    width: (jointStrip.width - 64) / 6; height: 54; radius: 7
                    color: "#ffffff"; border.color: "#d8dee8"
                    Column {
                        anchors.centerIn: parent; spacing: 3
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: robot.positionLabel(index); font.pixelSize: 10; font.bold: true; color: "#64748b" }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: robot.positionText(index); font.pixelSize: 13; font.bold: true; color: "#1e293b" }
                    }
                }
            }
        }
    }

    property real pendingCameraYaw: cameraYaw
    property real pendingCameraPitch: cameraPitch

    Timer {
        id: cameraPreviewTimer
        interval: 125
        repeat: false
        onTriggered: {
            robot.cameraYaw = robot.pendingCameraYaw
            robot.cameraPitch = robot.pendingCameraPitch
        }
    }

}
