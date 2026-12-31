import QtQuick 2.0
Rectangle {
    id: panel
    width: 748; height: 840; color: "#0b1624"
    property var vehicleSafetyService: null
    property bool hostForeground: false
    // Fail closed. The integration does not provide a verified parking-state service.
    readonly property bool allowed: hostForeground === true && vehicleSafetyService !== null && vehicleSafetyService !== undefined && vehicleSafetyService.valid === true && vehicleSafetyService.fresh === true && vehicleSafetyService.parked === true && vehicleSafetyService.gamePermitted === true
    property bool canRequestFullScreen: false
    signal fullScreenAsked()
    GameButton {
        id: fullscreenButton
        objectName: "fullscreenButton"
        anchors.top: parent.top; anchors.right: parent.right; anchors.margins: 6
        width: Math.min(220, Math.max(0,parent.width-12)); height: Math.min(64,parent.height*.24)
        label: "Pełny ekran"; visible: panel.canRequestFullScreen
        enabled: visible && panel.hostForeground
        onClicked: panel.fullScreenAsked()
    }
    Item {
        id: content
        anchors.fill: parent; anchors.topMargin: fullscreenButton.visible ? fullscreenButton.height + 12 : 0
        clip: true
        GameView {
            anchors.fill: parent; visible: panel.allowed && panel.visible
            enabled: visible
        }
        Column {
            anchors.centerIn: parent; width: parent.width*.82; spacing: 12
            visible: !panel.allowed
            Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; color: "#edf3f7"; font.bold: true; font.pixelSize: Math.min(32,Math.max(1,content.height*.13)); text: "Pasjans" }
            Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; color: "#a9bfce"; font.pixelSize: Math.max(1,Math.min(23,content.height*.10)); text: "Gra dostępna wyłącznie na postoju. Brak zweryfikowanego stanu pojazdu." }
        }
    }
}
