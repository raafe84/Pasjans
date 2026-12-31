import QtQuick 2.0
Rectangle {
    id: button
    property string label: ""
    property bool primary: false
    signal clicked()
    property int holdDirection: 0
    property bool holding: area.pressed && holdDirection !== 0
    radius: 11
    color: primary ? (area.pressed ? "#53b6a7" : "#75ddcb") : (area.pressed ? "#395466" : "#24394a")
    border.color: primary ? "#75ddcb" : "#3c5264"
    opacity: enabled ? 1 : 0.4
    Text { anchors.centerIn: parent; text: button.label; color: button.primary ? "#102a31" : "#edf3f7"; width: parent.width-10; height: parent.height; verticalAlignment: Text.AlignVCenter; horizontalAlignment: Text.AlignHCenter; font.pixelSize: Math.min(button.height * 0.36, button.width * 0.18); fontSizeMode: Text.Fit; minimumPixelSize: 10; font.bold: true }
    MouseArea { id: area; anchors.fill: parent; enabled: button.enabled; onClicked: button.clicked() }
}
