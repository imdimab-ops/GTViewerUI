import QtQuick
import QtQuick.Controls
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Shapes
import "./components"
import "./js/connectionsLogicFuel.js" as Logic

//Перемещаем изображение после масштабирования
Item {
    id: root
    anchors.fill: parent

    //натсроили более приятный фон для глаз
    Rectangle {
        anchors.fill: parent
        color: "#f2f2f2"
        border.width: 0
        z: -10
    }

    //предпочтительный размер
    implicitWidth: 2048
    implicitHeight: 1080

    //используем implicit размеры для масштабирования
    property real _contentScale: Math.min(width / implicitWidth, height / implicitHeight)

    Component.onCompleted: {
        Logic.initializeContext(appEng)
        console.log("QML Fuel size:", width, height)
    }

    Connections {
        target: appEng
        function onFdataUpdateAI(arg) {
            Logic.handleDataUpdateAI(arg)
        }
    }
    // Моторов пока на данной мнемосхеме нет, не оновляем!
    // Connections {
    //     target: appEng
    //     function onFdataUpdateMTR(arg) {
    //         Logic.handleDataUpdateMTR(arg)
    //     }
    // }
    Connections {
        target: appEng
        function onFdataUpdateVLV(arg) {
            Logic.handleDataUpdateVLV(arg)
        }
    }

    Item {
        id: content
        width: root.implicitWidth
        height: root.implicitHeight
        scale: root._contentScale
        anchors.centerIn: parent

        //Параллельная анимация для плавного масштабирования и перемещения
        ParallelAnimation {
            id: zoomAnimation
            NumberAnimation {
                target: imageScale
                properties: "xScale,yScale"
                duration: 200
                easing.type: Easing.InOutQuad
            }
            NumberAnimation {
                target: root
                property: "imagePosition.x"
                duration: 200
                easing.type: Easing.InOutQuad
            }
            NumberAnimation {
                target: root
                property: "imagePosition.y"
                duration: 200
                easing.type: Easing.InOutQuad
            }
        }
        //Анимация возврата в исходное состояние
        ParallelAnimation {
            id: resetAnimation
            NumberAnimation {
                target: imageScale
                properties: "xScale,yScale"
                to: 1.0  //Возврат к исходному масштабу
                duration: 200
                easing.type: Easing.InOutQuad
            }
            NumberAnimation {
                target: root
                property: "imagePosition.x"
                to: 0
                duration: 200
                easing.type: Easing.InOutQuad
            }
            NumberAnimation {
                target: root
                property: "imagePosition.y"
                to: 0
                duration: 200
                easing.type: Easing.InOutQuad
            }
        }
        //Контейнер для изображения с трансформациями
        Item {
            id: imageContainer
            width: imgBlock1.implicitWidth
            height: imgBlock1.implicitHeight
            anchors.centerIn: parent

            transform: [
                Translate {
                    id: imageTranslate
                },
                Scale {
                    id: imageScale
                }
            ]

            Image {
                id: imgBlock1
                anchors.centerIn: parent
                asynchronous: true
                fillMode: Image.PreserveAspectFit
                source: "img/fuel/base.svg"
                sourceSize: Qt.size(2048, 1080) //Указываем явный размер, иначе Qt уменьшает SVG до размера экрана при загрузке

                Rectangle {
                    anchors.fill: parent
                    color: "transparent"
                    border.color: "#cccccc"
                    border.width: 0
                    radius: 1
                }
            }

            RowLayout{
                spacing : 900
                anchors {
                    top: parent.top
                    left: parent.left
                    topMargin: 25
                    leftMargin: 300
                }
                Text {
                    text: "Блок обеспечения"
                    font.pixelSize: 24
                    font.bold: true
                    color: "#777777"
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: font.pixelSize + 2
                }
                Text {
                    text: "Блок управления"
                    font.pixelSize: 24
                    font.bold: true
                    color: "#777777"
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: font.pixelSize + 2
                }
            }

            RowLayout{
                spacing : 685
                anchors {
                    top: parent.top
                    left: parent.left
                    topMargin: 640
                    leftMargin: 680
                }
                Text {
                    text: "На свечу"
                    font.pixelSize: 14
                    color: "#777777"
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: font.pixelSize + 2
                }
                Text {
                    text: "На свечу"
                    font.pixelSize: 14
                    color: "#777777"
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: font.pixelSize + 2
                }
            }

            RowLayout{
                spacing : 645
                anchors {
                    top: parent.top
                    left: parent.left
                    topMargin: 230
                    leftMargin: 1100
                }
                Text {
                    text: "Дифф.\nгаз"
                    font.pixelSize: 16
                    font.bold : true
                    horizontalAlignment: Text.AlignHCenter
                    color: "#777777"
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: font.pixelSize + 2
                }
                Text {
                    text: "Пред.\nсмеш."
                    font.pixelSize: 16
                    font.bold : true
                    horizontalAlignment: Text.AlignHCenter
                    color: "#777777"
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredHeight: font.pixelSize + 2
                }
            }

            RowLayout {
                id: combchambtext
                spacing: 475
                anchors {
                    top: parent.top
                    left: parent.left
                    topMargin: 130
                    leftMargin: 1020
                }

                readonly property var labels: [
                    { text: "КС1", dx: 90,  dy: 0   },
                    { text: "КС2", dx: 180, dy: 50  },
                    { text: "КС3", dx: 160, dy: 200 },
                    { text: "КС4", dx: 20,  dy: 200 },
                    { text: "КС5", dx: 0,   dy: 50  }
                ]

                Repeater {
                    model: 2

                    delegate: Item {
                        implicitWidth: 220
                        implicitHeight: 220

                        Repeater {
                            model: combchambtext.labels

                            delegate: Text {
                                required property var modelData

                                text: modelData.text
                                font.pixelSize: 16
                                font.bold: true
                                color: "#777777"

                                x: modelData.dx
                                y: modelData.dy
                            }
                        }
                    }
                }
            }

            ColumnLayout {
                spacing: 5
                anchors {
                    top: parent.top
                    left: parent.left
                    topMargin: 210
                    leftMargin: 500
                }
                AI {
                    name: "Pтг вх. БК"
                    symbol: "PT421"
                    Component.onCompleted: Logic.registerComponent(this)
                    scale: 0.70
                }
                AI {
                    name: "Pм БК"
                    symbol: "PT424"
                    Component.onCompleted: Logic.registerComponent(this)
                    scale: 0.70
                }
                AI {
                    name: "Тм БК"
                    symbol: "TT424"
                    Component.onCompleted: Logic.registerComponent(this)
                    scale: 0.70
                }
                AI {
                    name: "Pтг вых. БК"
                    symbol: "PT422"
                    Component.onCompleted: Logic.registerComponent(this)
                    scale: 0.70
                }
                AI {
                    name: "Ттг вых. БК"
                    symbol: "TT421"
                    Component.onCompleted: Logic.registerComponent(this)
                    scale: 0.70
                }
            }

            RowLayout {
                spacing: 200
                anchors {
                    top: parent.top
                    left: parent.left
                    topMargin: 900
                    leftMargin: 1250
                }
                VLV {
                    name: ""
                    symbol: "XY401"
                    Component.onCompleted: Logic.registerComponent(this)
                    scale: 1.00
                    load: 0.0
                    exist_freq: false
                }
                VLV {
                    name: ""
                    symbol: "XY402"
                    Component.onCompleted: Logic.registerComponent(this)
                    scale: 1.00
                    load: 0.0
                    exist_freq: false
                }
            }
            RowLayout {
                spacing: 310
                anchors {
                    top: parent.top
                    left: parent.left
                    topMargin: 690
                    leftMargin: 1405
                }
                VLV_V {
                    name: ""
                    symbol: "XY403"
                    Component.onCompleted: Logic.registerComponent(this)
                    scale: 1.00
                    load: 0.0
                    exist_freq: false
                }
                VLV_V {
                    name: "ТРК"
                    symbol: "FV401"
                    Component.onCompleted: Logic.registerComponent(this)
                    scale: 1.00
                }
            }

            AI {
                name: "Qмас"
                symbol: "FC424"
                Component.onCompleted: Logic.registerComponent(this)
                scale: 0.70
                anchors {
                    top: parent.top
                    topMargin: 700
                    left: parent.left
                    leftMargin: 315
                }
            }

            AI {
                name: "Pтг промеж."
                symbol: "PT402"
                Component.onCompleted: Logic.registerComponent(this)
                scale: 0.70
                anchors {
                    top: parent.top
                    topMargin: 855
                    left: parent.left
                    leftMargin: 1450
                }
            }

            AI {
                name: "Pтг промеж."
                symbol: "PT405"
                Component.onCompleted: Logic.registerComponent(this)
                scale: 0.70
                anchors {
                    top: parent.top
                    topMargin: 425
                    left: parent.left
                    leftMargin: 1550
                }
            }

            ColumnLayout {
                spacing: 5
                anchors {
                    top: parent.top
                    left: parent.left
                    topMargin: 855
                    leftMargin: 1830
                }
                AI {
                    name: "Pтг т.1"
                    symbol: "PT403"
                    Component.onCompleted: Logic.registerComponent(this)
                    scale: 0.70
                }
                AI {
                    name: "Pтг т.2"
                    symbol: "PT404"
                    Component.onCompleted: Logic.registerComponent(this)
                    scale: 0.70
                }
            }

            ColumnLayout {
                spacing: 5
                anchors {
                    top: parent.top
                    left: parent.left
                    topMargin: 835
                    leftMargin: 955
                }
                AI {
                    name: "Tтг на вх."
                    symbol: "TT401"
                    Component.onCompleted: Logic.registerComponent(this)
                    scale: 0.70
                }
                RowLayout {
                    spacing: 5
                    Layout.topMargin: 60
                    AI {
                        name: "Pтг на вх."
                        symbol: "PT401"
                        Component.onCompleted: Logic.registerComponent(this)
                        scale: 0.70
                    }
                    AI {
                        name: "Перепад"
                        symbol: "PDT401"
                        Component.onCompleted: Logic.registerComponent(this)
                        scale: 0.70
                    }
                }
            }

            RowLayout {
                spacing: 130
                anchors {
                    top: parent.top
                    left: parent.left
                    topMargin: 190
                    leftMargin: 1250
                }
                AI {
                    name: "Pтг дифф."
                    symbol: "PT406"
                    Component.onCompleted: Logic.registerComponent(this)
                    scale: 0.70
                }
                AI {
                    name: "Pтг пред.см."
                    symbol: "PT407"
                    Component.onCompleted: Logic.registerComponent(this)
                    scale: 0.70
                }
            }
        }
    }
}
