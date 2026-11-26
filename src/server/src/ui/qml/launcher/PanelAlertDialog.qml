pragma ComponentBehavior: Bound
import QtQuick
import Vicinae

FocusScope {
    id: root

    readonly property string title: Launcher.alertModel.title
    readonly property int split: title.indexOf(" ")
    readonly property int padding: 25

    implicitWidth: 344
    implicitHeight: buttons.y + buttons.height + padding

    Accessible.role: Accessible.AlertMessage
    Accessible.name: title
    Accessible.description: Launcher.alertModel.message

    onActiveFocusChanged: {
        if (!activeFocus && visible)
            Launcher.alertModel.cancel();
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            Launcher.alertModel.cancel();
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            if (!event.isAutoRepeat)
                Launcher.alertModel.confirm();
        } else {
            return;
        }
        event.accepted = true;
    }

    Row {
        x: root.padding
        y: 18
        height: 28
        spacing: 4

        TitleText {
            visible: text !== ""
            text: root.split < 0 ? "" : root.title.slice(0, root.split)
        }

        ViciImage {
            visible: Launcher.alertModel.iconSource !== ""
            width: 24
            height: 24
            anchors.verticalCenter: parent.verticalCenter
            source: Launcher.alertModel.iconSource
            safetyMargins: false
        }

        TitleText {
            width: Math.min(implicitWidth, root.width - root.padding * 2 - x)
            text: root.title.slice(root.split + 1)
            elide: Text.ElideRight
        }
    }

    Text {
        id: message
        x: root.padding
        y: 50
        width: root.width - root.padding * 2
        text: Launcher.alertModel.message
        color: Qt.rgba(1, 1, 1, 0.6)
        font.pixelSize: 15
        lineHeightMode: Text.FixedHeight
        lineHeight: 21
        wrapMode: Text.WordWrap
    }

    Row {
        id: buttons
        x: root.padding
        y: message.y + message.height + 25
        spacing: 8

        readonly property real buttonWidth: (root.width - root.padding * 2 - spacing) / 2

        PillButton {
            width: buttons.buttonWidth
            text: Launcher.alertModel.cancelText
            color: "#262626"
            onClicked: Launcher.alertModel.cancel()
        }

        PillButton {
            width: buttons.buttonWidth
            text: Launcher.alertModel.confirmText
            color: Theme.accent
            textColor: "#4f3d64"
            onClicked: Launcher.alertModel.confirm()
        }
    }

    component TitleText: Text {
        height: parent.height
        verticalAlignment: Text.AlignVCenter
        color: "white"
        font.family: "Pond Gramercy"
        font.styleName: "Book"
        font.pixelSize: 20
    }

    component PillButton: Rectangle {
        id: button

        required property string text
        property color textColor: "white"
        signal clicked

        height: 48
        radius: height / 2

        Accessible.role: Accessible.Button
        Accessible.name: text
        Accessible.onPressAction: clicked()

        Text {
            anchors.centerIn: parent
            text: button.text
            color: button.textColor
            font.pixelSize: 15
            font.weight: Font.Medium
        }

        HoverHandler {
            cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
            onTapped: button.clicked()
        }
    }
}
