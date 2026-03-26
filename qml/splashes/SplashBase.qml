import QtQuick 2.14
import QtQuick.Controls 2.14
import QtQuick.Layouts 1.14

Item {
    id: splashRoot

    // Dark background
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#0d1117" }
            GradientStop { position: 0.6; color: "#0a0e14" }
            GradientStop { position: 1.0; color: "#06080c" }
        }
    }

    // Title
    Text {
        id: splashTitleText
        objectName: "splashTitleText"
        text: globalSettings.splashTitle
        color: "#e6edf3"
        font.pixelSize: 36
        font.bold: true
        font.letterSpacing: 3
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 90
        z: 100
        opacity: 0

        NumberAnimation on opacity {
            from: 0; to: 1; duration: 800; easing.type: Easing.OutQuart
        }
    }

    // Status message
    Text {
        id: statusMessageText
        text: ""
        color: "#58a6ff"
        font.pixelSize: 14
        font.family: "Consolas"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 55
        z: 100
        opacity: 0
    }

    // Progress bar
    Rectangle {
        id: progressBarBg
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 40
        anchors.horizontalCenter: parent.horizontalCenter
        width: 300
        height: 3
        radius: 2
        color: "#21262d"
        z: 100

        Rectangle {
            id: progressFill
            height: parent.height
            radius: 2
            color: "#58a6ff"
            width: 0

            Behavior on width {
                NumberAnimation { duration: 400; easing.type: Easing.OutQuad }
            }
        }
    }

    // Back button
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 16
        width: backRow.width + 20
        height: 32
        radius: 6
        color: backMa.containsMouse ? "#30363d" : "transparent"
        border.color: backMa.containsMouse ? "#484f58" : "transparent"
        z: 200

        Behavior on color { ColorAnimation { duration: 150 } }

        Row {
            id: backRow
            anchors.centerIn: parent
            spacing: 6
            Text { text: "←"; color: "#8b949e"; font.pixelSize: 16 }
            Text { text: "Back"; color: "#8b949e"; font.pixelSize: 13; font.bold: true }
        }

        MouseArea {
            id: backMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: stackView.pop()
        }
    }

    // Status ticker
    property int currentStatusIndex: 0
    property var statusList: globalSettings.statusMessages

    Timer {
        id: statusTimer
        interval: 1500
        repeat: true
        running: true
        onTriggered: {
            if (currentStatusIndex < statusList.length) {
                statusMessageText.text = statusList[currentStatusIndex];
                statusMessageText.opacity = 1;
                progressFill.width = progressBarBg.width * ((currentStatusIndex + 1) / statusList.length);
                currentStatusIndex++;
            } else {
                statusMessageText.text = "✓ Complete";
                statusMessageText.color = "#3fb950";
                stop();
            }
        }
    }

    Component.onCompleted: {
        // Kick off the first status immediately
        if (statusList.length > 0) {
            statusMessageText.text = statusList[0];
            statusMessageText.opacity = 1;
            progressFill.width = progressBarBg.width / statusList.length;
            currentStatusIndex = 1;
        }
    }
}
