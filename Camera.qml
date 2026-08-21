import QtQuick
import QtQuick.Window 2.15
import QtQuick.Controls 6.0
import QtQuick.Effects 6.0
import Qt5Compat.GraphicalEffects

Window {
    id: root
    visible: true
    visibility: Window.Maximized

    property bool flagDistance: false
    property bool flagTemperature: false
    property bool flagVisibleDistance: false
    property bool flagVisibleTemperature: false

    Connections {
        target: backend
        function onUpdateTrigger() {
            cameraFeed.refresh()
            canvas.requestPaint()
            compass.requestPaint()
            distanceText.text = "Расстояние: " + distanceInMM + " мм"
            temperatureText.text = "Температура: " + temperature + " °C"
        }
        function onDistTrigger() {
            flagDistance = true
            flagTemperature = true
            distanceItem.fadeIn()
            temperatureItem.fadeIn()
            timer.start()
        }
    }

    Image {
        id: cameraFeed
        anchors.fill: parent
        anchors.margins: 50
        anchors.centerIn: parent
        source: "image://camera"
        fillMode: Image.PreserveAspectFit
        cache: false
        asynchronous: false

        function refresh() {
            source = ""
            source = "image://camera"
        }

        Canvas {
            id: canvas
            anchors.fill: parent
            anchors.topMargin: 20
            property real crossSize: 20
            property string color: "#0af00a"

            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()

                var width = canvas.width
                var height = canvas.height
                var x = width / 2
                var y = height / 2

                // Чёрная обводка прицела (толщина 6 пикселей)
                ctx.strokeStyle = "black"
                ctx.lineWidth = 6
                ctx.beginPath()
                ctx.moveTo(x, y - crossSize / 2 + pitch)
                ctx.lineTo(x, y + crossSize / 2 + pitch)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(x - crossSize / 2, y + pitch)
                ctx.lineTo(x + crossSize / 2, y + pitch)
                ctx.stroke()

                // Зелёная линия прицела (толщина 2 пикселя)
                ctx.strokeStyle = canvas.color
                ctx.lineWidth = 2
                ctx.beginPath()
                ctx.moveTo(x, y - crossSize / 2 + pitch)
                ctx.lineTo(x, y + crossSize / 2 + pitch)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(x - crossSize / 2, y + pitch)
                ctx.lineTo(x + crossSize / 2, y + pitch)
                ctx.stroke()

                // Дополнительные линии с горизонтом
                ctx.save()
                ctx.translate(x, y)
                ctx.rotate(roll * (Math.PI / 180))

                // Чёрная обводка (толщина 6 пикселей)
                ctx.strokeStyle = "black"
                ctx.lineWidth = 6
                ctx.beginPath()
                ctx.moveTo(-crossSize - 50, 0)
                ctx.lineTo(-crossSize - 300, 0)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(crossSize + 50, 0)
                ctx.lineTo(crossSize + 300, 0)
                ctx.stroke()

                // Зелёная линия (толщина 2 пикселя)
                ctx.strokeStyle = "#0af00a"
                ctx.lineWidth = 2
                ctx.beginPath()
                ctx.moveTo(-crossSize - 50, 0)
                ctx.lineTo(-crossSize - 300, 0)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(crossSize + 50, 0)
                ctx.lineTo(crossSize + 300, 0)
                ctx.stroke()

                ctx.restore()
            }
        }

        Canvas {
            id: compass
            anchors.fill: parent

            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)

                var x = width / 2
                var compassWidth = width * 0.95
                var compassX = x - compassWidth / 2
                var compassY = 50
                var count = 54
                var stepWidth = width / count
                var stepDegree = compassX

                // Левая часть компаса
                for (var i = degree - 25; i <= degree; i++) {
                    var xPosition = stepDegree + stepWidth
                    var lineLength = (i % 5 === 0) ? 15 : 7
                    if (i === degree) lineLength = 30

                    ctx.beginPath()
                    ctx.moveTo(xPosition, compassY)
                    ctx.lineTo(xPosition, compassY - lineLength)
                    ctx.strokeStyle = "#0af00a"
                    ctx.lineWidth = 3
                    ctx.stroke()

                    if (i === 0 || i % 90 === 0) {
                        ctx.fillStyle = "#0af00a"
                        ctx.font = "14px sans-serif"
                        var text = ["N", "E", "S", "W", "N"][Math.floor(i / 90)]
                        var textWidth = ctx.measureText(text).width
                        ctx.fillText(text, xPosition - textWidth / 2, compassY + lineLength)
                    }

                    if (i % 5 === 0 || i === degree) {
                        ctx.fillStyle = "#0af00a"
                        ctx.font = "14px sans-serif"
                        var text = ((i + 360) % 360).toString()
                        var textWidth = ctx.measureText(text).width
                        ctx.fillText(text, xPosition - textWidth / 2, compassY - lineLength - 5)
                    }

                    stepDegree += stepWidth
                }

                stepDegree += stepWidth * 25

                // Правая часть компаса
                for (var i = degree + 24; i > degree; i--) {
                    var xPosition = stepDegree - stepWidth
                    var lineLength = (i % 5 === 0) ? 15 : 7

                    ctx.beginPath()
                    ctx.moveTo(xPosition, compassY)
                    ctx.lineTo(xPosition, compassY - lineLength)
                    ctx.strokeStyle = "#0af00a"
                    ctx.lineWidth = 3
                    ctx.stroke()

                    if (i === 0 || i % 90 === 0) {
                        ctx.fillStyle = "#0af00a"
                        ctx.font = "14px sans-serif"
                        var text = ["N", "E", "S", "W", "N"][Math.floor(i / 90)]
                        var textWidth = ctx.measureText(text).width
                        ctx.fillText(text, xPosition - textWidth / 2, compassY + lineLength)
                    }

                    if (i % 5 === 0) {
                        ctx.fillStyle = "#0af00a"
                        ctx.font = "14px sans-serif"
                        var text = ((i + 360) % 360).toString()
                        var textWidth = ctx.measureText(text).width
                        ctx.fillText(text, xPosition - textWidth / 2, compassY - lineLength - 5)
                    }

                    stepDegree -= stepWidth
                }
            }
        }

        Rectangle {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: 60
            anchors.bottomMargin: 20
            width: 200
            height: 200
            color: "transparent"

            Image {
                id: map
                anchors.fill: parent
                source: map_img
                visible: false
                cache: false
            }

            Rectangle {
                id: mask
                anchors.fill: parent
                radius: 14
                visible: false
            }

            OpacityMask {
                anchors.fill: parent
                source: map
                maskSource: mask
            }
        }

        Timer {
            id: timer
            interval: 5000
            onTriggered: {
                flagDistance = false
                flagTemperature = false
                distanceItem.fadeOut()
                temperatureItem.fadeOut()
            }
        }

        Item {
            id: distanceItem
            anchors.left: canvas.horizontalCenter
            anchors.top: canvas.verticalCenter
            anchors.leftMargin: 100
            anchors.bottomMargin: -200
            height: 50
            width: 250

            Rectangle {
                id: distanceBackground
                anchors.fill: parent
                color: "white"
                opacity: 0
                radius: 14
            }

            Text {
                id: distanceText
                anchors.centerIn: parent
                font.family: "sans-serif"
                font.pointSize: 14
                color: "green"
                opacity: 0
            }

            function fadeIn() {
                if (flagDistance && !flagVisibleDistance) {
                    distanceText.text = "Расстояние: " + distanceInMM + " мм"
                    flagVisibleDistance = true
                    fadeInAnimationDistance.start()
                }
            }

            function fadeOut() {
                flagVisibleDistance = false
                fadeOutAnimationDistance.start()
            }

            ParallelAnimation {
                id: fadeInAnimationDistance
                NumberAnimation {
                    target: distanceBackground
                    property: "opacity"
                    from: 0
                    to: 0.8
                    duration: 700
                    easing.type: Easing.InOutQuad
                }
                NumberAnimation {
                    target: distanceText
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: 700
                    easing.type: Easing.InOutQuad
                }
            }

            ParallelAnimation {
                id: fadeOutAnimationDistance
                NumberAnimation {
                    target: distanceBackground
                    property: "opacity"
                    from: 0.8
                    to: 0
                    duration: 500
                    easing.type: Easing.InOutQuad
                }
                NumberAnimation {
                    target: distanceText
                    property: "opacity"
                    from: 1
                    to: 0
                    duration: 500
                    easing.type: Easing.InOutQuad
                }
            }
        }

        Item {
            id: temperatureItem
            anchors.left: canvas.horizontalCenter
            anchors.top: canvas.verticalCenter
            anchors.leftMargin: -100
            anchors.bottomMargin: 200
            height: 50
            width: 250

            Rectangle {
                id: temperatureBackground
                anchors.fill: parent
                color: "white"
                opacity: 0
                radius: 14
            }

            Text {
                id: temperatureText
                anchors.centerIn: parent
                font.family: "sans-serif"
                font.pointSize: 14
                color: "green"
                opacity: 0
            }

            function fadeIn() {
                if (flagTemperature && !flagVisibleTemperature) {
                    temperatureText.text = "Температура: " + temperature + " °C"
                    flagVisibleTemperature = true
                    fadeInAnimationTemperature.start()
                }
            }

            function fadeOut() {
                flagVisibleTemperature = false
                fadeOutAnimationTemperature.start()
            }

            ParallelAnimation {
                id: fadeInAnimationTemperature
                NumberAnimation {
                    target: temperatureBackground
                    property: "opacity"
                    from: 0
                    to: 0.8
                    duration: 700
                    easing.type: Easing.InOutQuad
                }
                NumberAnimation {
                    target: temperatureText
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: 700
                    easing.type: Easing.InOutQuad
                }
            }

            ParallelAnimation {
                id: fadeOutAnimationTemperature
                NumberAnimation {
                    target: temperatureBackground
                    property: "opacity"
                    from: 0.8
                    to: 0
                    duration: 500
                    easing.type: Easing.InOutQuad
                }
                NumberAnimation {
                    target: temperatureText
                    property: "opacity"
                    from: 1
                    to: 0
                    duration: 500
                    easing.type: Easing.InOutQuad
                }
            }
        }
    }
}
