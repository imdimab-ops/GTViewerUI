/* VLV_V.qml - VLV unit  см. библиотеку PsTechEE/VLV/Задвижка Regul */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "./paramLogicVLV.js" as Logic

Rectangle {
    id: root
    width: 85
    height: 140
    color: "#e8e8e8"
    radius: 5
    border.color: _defaultBorderColor
    opacity: 0.9

    // ==== Public свойства ====
    property string type: "VLV"
    property string name: "Кран"
    property string symbol: "КР1"
    property bool fault: false
    property int mode: 25   //enum фактический режим управления см.PsTechEE
    property int state: 0   //enum состояние см.PsTechEE
    property int rqst: 25   //byte (rqst - у VLV)сигналы управления на ВУ см.PsTechEE
    property int diagnw: 25 //word диагностика неисправностей см.PsTechEE
    property real blockw: 25 //dword признаки запретов см.PsTechEE (int в qml это 64х битные числа)
    property string diagns: "diagns"
    property string blocks: "blocks"
    property real pi: 0.0 //пололжение
    property real nominalPi: 100.0
    property real timeout: 25   //для VLV_C2 (дискретный)
    property string timestamp: ""
    property string unit: "%"
    property string description: "Кран вертикальный"
    property string tagname: "vlv1"
    property bool exist_freq: true    // Наличие позионера
    property bool addTag: false       // True - тег добавлен на график, false - нет


    signal emitAddToChart(var data)
    signal clicked()

    // ==== Private ====
    property color _defaultBorderColor: "#cccccc"
    property color _hoverBorderColor: "#2196F3"
    property bool _blinkState: false // для таймера моргания треугольников

    Behavior on border.color {
        ColorAnimation { duration: 50; easing.type: Easing.InOutQuad }
    }
    Behavior on border.width {
        NumberAnimation { duration: 50; easing.type: Easing.InOutQuad }
    }

    // ----- Цвета -----
    readonly property color _bodyColor: "#8a8f96"
    readonly property color _pipeColor: "#9aa0a6"
    readonly property color _UnknownColor: "#ff0000"
    readonly property color _CloseColor: "#000000"
    readonly property color _OpenColor: "#55aa00"
    readonly property color _MovingColor: "#ff0000"
    readonly property color _NopowerColor: "#ffffff"
    readonly property color _idleColor: "#ffA000"
    readonly property color _faultColor: "#ff0000"
    readonly property color _blockColor: "#9e9e9e"

    function _statusColor() {
        if (fault) return _faultColor
        return _idleColor
    }

    function _statusText() {
        if (fault) return "ОШИБКА"
        switch (root.state) {
            // ENUM состояния затворной арматуры (см.PsTechEE VLV)
        case 0: return "НЕОПР."
        case 1: return "ПРОМЕЖ."
        case 2: return "ЗАКРЫТ"
        case 3: return "ОТКРЫТ"
        case 4: return "ТР.ЗАКР."
        case 5: return "ТР.ОТКР."
        case 6: return "ЗАКРЫТИЕ"
        case 7: return "ОТКРЫТИЕ"
        case 8: return "ДВИЖЕНИЕ"
        case 9: return "ЗАТЯГ"
        case 10: return "ОБЕСТОЧЕН"
        default: return "state: " // неизвестный режим
        }
    }
    function _colorLeftCanvas() {
        //if (fault) return  _faultColor
        switch (root.state) {
            // ENUM состояния затворной арматуры (см.PsTechEE VLV)
        case 0: return _UnknownColor//НЕОПР.
        case 1: return _OpenColor//ПРОМЕЖ.
        case 2: return _CloseColor//ЗАКРЫТ
        case 3: return _OpenColor//ОТКРЫТ
        case 4: return root._blinkState ? _OpenColor : _CloseColor//"ТР.ЗАКР." Моргает Открыт/Закрыт
        case 5: return _CloseColor//"ТР.ОТКР."
        case 6: return root._blinkState ? _CloseColor : _OpenColor//"ЗАКРЫТИЕ" Моргает Открыт/Закрыт
        case 7: return _OpenColor//"ОТКРЫТИЕ"
        case 8: return root._blinkState ? _CloseColor : _OpenColor//"ДВИЖЕНИЕ" Моргает Открыт/Закрыт
        case 9: return root._blinkState ? _CloseColor : _OpenColor//"ЗАТЯГ" Моргает Открыт/Закрыт
        case 10: return _NopowerColor//"ОБЕСТОЧЕН"
        default: return _UnknownColor // неизвестный режим
        }
    }
    function _colorRightCanvas() {
        //if (fault) return _faultColor
        switch (root.state) {
            // ENUM состояния затворной арматуры (см.PsTechEE VLV)
        case 0: return _UnknownColor//НЕОПР.
        case 1: return _CloseColor//ПРОМЕЖ.
        case 2: return _CloseColor//ЗАКРЫТ
        case 3: return _OpenColor//ОТКРЫТ
        case 4: return _OpenColor//"ТР.ЗАКР."
        case 5: return root._blinkState ? _CloseColor : _OpenColor//"ТР.ОТКР." Моргает Открыт/Закрыт
        case 6: return _CloseColor//"ЗАКРЫТИЕ"
        case 7: return root._blinkState ? _OpenColor : _CloseColor//"ОТКРЫТИЕ" Моргает Открыт/Закрыт
        case 8: return root._blinkState ? _OpenColor : _CloseColor//"ДВИЖЕНИЕ" Моргает Закрыт/Открыт
        case 9: return _CloseColor//"ЗАТЯГ"
        case 10: return _NopowerColor//"ОБЕСТОЧЕН"
        default: return _UnknownColor // неизвестный режим
        }
    }
    function _colorText() {
        //if (fault) return  _faultColor
        switch (root.state) {
            // ENUM состояния затворной арматуры (см.PsTechEE VLV)
        case 0: return _UnknownColor//НЕОПР.
        case 1: return _OpenColor//ПРОМЕЖ.
        case 2: return _CloseColor//ЗАКРЫТ
        case 3: return _OpenColor//ОТКРЫТ
        case 4: return root._blinkState ? _OpenColor : _CloseColor//"ТР.ЗАКР." Моргает Открыт/Закрыт
        case 5: return _CloseColor//"ТР.ОТКР."
        case 6: return root._blinkState ? _CloseColor : _OpenColor//"ЗАКРЫТИЕ" Моргает Открыт/Закрыт
        case 7: return _OpenColor//"ОТКРЫТИЕ"
        case 8: return root._blinkState ? _CloseColor : _OpenColor//"ДВИЖЕНИЕ" Моргает Открыт/Закрыт
        case 9: return root._blinkState ? _CloseColor : _OpenColor//"ЗАТЯГ" Моргает Открыт/Закрыт
        case 10: return _NopowerColor//"ОБЕСТОЧЕН"
        default: return _UnknownColor // неизвестный режим
        }
    }
    // ----- Мышь -----
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        acceptedButtons: Qt.RightButton | Qt.LeftButton
        hoverEnabled: true
        onEntered: {
            root.border.color = root._hoverBorderColor
            root.border.width = 1
        }
        onExited: {
            root.border.color = _defaultBorderColor
            root.border.width = 0
        }
        onClicked: function(mouse) {
            if (mouse.button === Qt.RightButton) {
                Logic.showContextMenu(root)
                mouse.accepted = true
            } else if (mouse.button === Qt.LeftButton) {
                root.clicked()
                mouse.accepted = true
            }
        }
    }

    ColumnLayout {
        anchors { fill: parent; margins: 2 }
        spacing: 0

        // ============================================================
        //  ВЕРХНЯЯ СТРОКА: symbol + name + режим
        // ============================================================
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 16
            Layout.minimumHeight: 16
            Layout.maximumHeight: 16
            Layout.topMargin: 0
            Layout.bottomMargin: 0
            spacing: 4

            Text {
                text: root.symbol
                font.pixelSize: 12
                color: "#777777"
                Layout.alignment: Qt.AlignVCenter
                Layout.preferredHeight: font.pixelSize + 2
            }

            Text {
                text: root.name
                font.bold: true
                font.pixelSize: 12
                color: "#555555"
                Layout.alignment: Qt.AlignVCenter
                Layout.fillWidth: true
                Layout.preferredHeight: font.pixelSize + 2
                elide: Text.ElideRight
                maximumLineCount: 1
                wrapMode: Text.NoWrap
            }

            // Индикатор местный/дистанционный
            Rectangle {
                width: 13; height: 13
                radius: 2
                color: Logic.getModeColor(root)
                Layout.alignment: Qt.AlignVCenter
                Text {
                    anchors.centerIn: parent
                    text: Logic.getMode(root)
                    font.pixelSize: 9
                    font.bold: true
                    color: "white"
                }
            }
        }

        // ============================================================
        //  ЦЕНТРАЛЬНАЯ ОБЛАСТЬ — ДВА ГОРИЗОНТАЛЬНЫХ ТРЕУГОЛЬНИКА + ДВЕ РАМКИ АВАРИИ
        // ============================================================
        Item { // упаковали в Item, т.к. при скрытии прогрессбар, надо основную часть центрировать по середине
            Layout.fillWidth: true
            Layout.fillHeight: true

            RowLayout {
                id: centerRow
                anchors.centerIn: parent
                width: implicitWidth
                height: parent.height
                spacing: 1

                Item {
                    id: valveArea
                    width: 52
                    opacity: 1
                    Layout.fillHeight: true
                    Layout.preferredWidth: 52
                    Layout.minimumWidth: 52
                    Layout.maximumWidth: 52
                    Layout.topMargin: 0
                    Layout.bottomMargin: 0
                    Timer {
                        interval: 500
                        repeat: true
                        running: [4,5,6,7,8,9].includes(root.state)
                        onTriggered: {
                            root._blinkState = !root._blinkState
                            leftCanvas.requestPaint()
                            rightCanvas.requestPaint()
                        }
                    }

                    // ============================================================
                    // Аварийные рамки
                    // ============================================================
                    Canvas {
                        id: topCanvasFault
                        x: 0
                        y: 0
                        rotation: 0
                        width: parent.width
                        height: parent.height/2 +2
                        visible: root.fault
                        SequentialAnimation on opacity {
                            running: root.fault
                            loops: Animation.Infinite
                            NumberAnimation { from: 0.1; to: 1.0; duration: 400 }
                            NumberAnimation { from: 1.0; to: 0.1; duration: 400 }
                        }
                        onPaint: {
                            var ctx = getContext("2d")

                            ctx.beginPath()
                            ctx.moveTo(width/2-6, height-4)   // правая верхняя вершина
                            ctx.lineTo(4,height/4-1)  // левая верхняя вершина
                            ctx.lineTo(width-4, height/4-1)   //  левая нижняя вершина
                            ctx.lineTo(width/2 + 6, height-4)   // правая нижняя вершина
                            ctx.fillStyle = root._colorLeftCanvas()
                            ctx.strokeStyle = _faultColor
                            ctx.lineWidth = 4
                            ctx.stroke()
                        }
                    }
                    Canvas {
                        id: bottomCanvasFault
                        x: 0
                        y: parent.height/2 - 6
                        rotation: 180
                        width: parent.width
                        height: parent.height/2 + 2
                        visible: root.fault
                        SequentialAnimation on opacity {
                            running: root.fault
                            loops: Animation.Infinite
                            NumberAnimation { from: 0.1; to: 1.0; duration: 400 }
                            NumberAnimation { from: 1.0; to: 0.1; duration: 400 }
                        }
                        onPaint: {
                            var ctx = getContext("2d")

                            ctx.beginPath()
                            ctx.moveTo(width/2-6, height-4)   // правая верхняя вершина
                            ctx.lineTo(4,height/4-1)  // левая верхняя вершина
                            ctx.lineTo(width-4, height/4-1)   //  левая нижняя вершина
                            ctx.lineTo(width/2 + 6, height-4)   // правая нижняя вершина
                            ctx.fillStyle = root._colorLeftCanvas()
                            ctx.strokeStyle = _faultColor
                            ctx.lineWidth = 4
                            ctx.stroke()
                        }
                    }

                    // ============================================================
                    // Основные треугольники
                    // ============================================================
                    Canvas {
                        id: topCanvas
                        x: 4
                        y: 0
                        width: parent.width - 8
                        height: parent.height/2
                        onPaint: {
                            var ctx = getContext("2d")

                            ctx.beginPath()
                            // узел — у внутреннего края (низ, к центру)
                            ctx.moveTo(width/2 - 4.5, height)   // левая нижняя
                            ctx.lineTo(width/2 + 4.5, height)   // правая нижняя
                            // основание — у внешнего края (верх)
                            ctx.lineTo(width - 4, height/4)     // правая верхняя
                            ctx.lineTo(4, height/4)             // левая верхняя
                            ctx.closePath()
                            ctx.fillStyle = root._colorLeftCanvas()
                            ctx.fill()
                            ctx.strokeStyle = root._colorLeftCanvas()
                            ctx.lineWidth = 2
                            ctx.stroke()
                        }
                    }
                    Canvas {
                        id: bottomtCanvas
                        x: 4
                        y: parent.height/2
                        rotation: 180
                        width: parent.width - 8
                        height: parent.height/2
                        onPaint: {
                            var ctx = getContext("2d")

                            ctx.beginPath()
                            // те же координаты, что у topCanvas — rotation:180 зеркалит
                            ctx.moveTo(width/2 - 4.5, height)   // левая нижняя (визуально — верх, к центру)
                            ctx.lineTo(width/2 + 4.5, height)   // правая нижняя
                            ctx.lineTo(width - 4, height/4)     // правая верхняя (визуально — низ, внешний край)
                            ctx.lineTo(4, height/4)             // левая верхняя
                            ctx.closePath()
                            ctx.fillStyle = root._colorRightCanvas()
                            ctx.fill()
                            ctx.strokeStyle = root._colorRightCanvas()
                            ctx.lineWidth = 2
                            ctx.stroke()
                        }
                    }
                }

                // ---------- ПРАВАЯ КОЛОНКА: вертикальный прогресс + [значение + единица] ----------
                ColumnLayout {
                    Layout.fillHeight: true
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredWidth: 10
                    Layout.rightMargin: 15
                    spacing: 0
                    visible: exist_freq

                    // Вертикальный прогресс-бар (заполнение снизу вверх)
                    Rectangle {
                        id: progressBg
                        Layout.fillHeight: true
                        Layout.preferredWidth: 8
                        Layout.alignment: Qt.AlignHCenter | Qt.AlignTop
                        radius: 2
                        color: "#d3d3d3"

                        Rectangle {
                            id: progressBar
                            anchors.bottom: parent.bottom
                            anchors.left: parent.left
                            anchors.right: parent.right
                            height: root.nominalPi > 0
                                    ? Math.max(0, Math.min(parent.height * (root.load / root.nominalPi), parent.height))
                                    : 0
                            radius: 2
                            color: fault ? _faultColor :_OpenColor
                            Behavior on height { NumberAnimation { duration: 60 } }
                        }
                    }

                    // Значение и единица под прогресс-баром
                    RowLayout {
                        Layout.rightMargin: 10
                        spacing: 0

                        Text {
                            text: root.pi.toFixed(1)
                            font.pixelSize: 10
                            font.bold: true
                            font.italic: false
                            color: fault ? _faultColor : "#000000"
                            Layout.alignment: Qt.AlignVCenter
                        }

                        Text {
                            text: root.unit
                            font.pixelSize: 9
                            color: fault ? _faultColor :"#777777"
                            Layout.alignment: Qt.AlignVCenter
                        }
                    }
                }
            }

        }

        // ============================================================
        //  НИЖНЯЯ СТРОКА: статус
        // ============================================================
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 16
            Layout.minimumHeight: 16
            Layout.maximumHeight: 16
            Layout.topMargin: 0
            Layout.bottomMargin: 0
            spacing: 2

            // Статус
            Text {
                text: _statusText()
                font.pixelSize: 9
                font.bold: true
                color: fault ? _faultColor : "#000000"
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }
}
