import QtQuick 2.14

Item {
    id: root
    property string title: ""
    property string iconText: ""
    property string accentColor: "#58a6ff"
    signal clicked()

    Rectangle {
        id: card
        anchors.fill: parent
        radius: 10
        color: ma.containsMouse ? "#30363d" : "#21262d"
        border.color: ma.containsMouse ? accentColor : "#30363d"
        border.width: 1

        Behavior on color { ColorAnimation { duration: 150 } }
        Behavior on border.color { ColorAnimation { duration: 150 } }

        scale: ma.pressed ? 0.96 : (ma.containsMouse ? 1.03 : 1.0)
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

        Column {
            anchors.centerIn: parent
            spacing: 8

            Text {
                text: iconText
                font.pixelSize: 28
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                text: title
                color: "#e6edf3"
                font.pixelSize: 12
                font.bold: true
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }

        // Subtle glow line at bottom
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width * 0.6
            height: 2
            radius: 1
            color: accentColor
            opacity: ma.containsMouse ? 0.8 : 0
            Behavior on opacity { NumberAnimation { duration: 200 } }
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
    }
}
