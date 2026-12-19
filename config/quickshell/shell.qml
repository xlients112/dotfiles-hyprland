import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

PanelWindow {
    id: bar
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: 30
    color: "#eb0a0a0a" // Hitam pekat elegan dengan sedikit transparansi

    // Garis tipis pemisah di bagian bawah bar
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 1
        color: "#1f1f1f"
    }

    // === KIRI: 8 Workspaces Compact ===
    Row {
        anchors.left: parent.left
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4

        Repeater {
            model: 8
            Rectangle {
                property int wsId: index + 1
                property bool isActive: Hyprland.focusedWorkspace?.id === wsId
                property bool hasWindow: Hyprland.workspaces.values.some(w => w.id === wsId)

                width: isActive ? 22 : 16
                height: 18
                radius: 4
                color: isActive ? "#ffffff" : (hasWindow ? "#242424" : "transparent")
                border.width: (!isActive && !hasWindow) ? 1 : 0
                border.color: "#222222"

                Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: 150 } }

                Text {
                    anchors.centerIn: parent
                    text: wsId
                    color: isActive ? "#0a0a0a" : (hasWindow ? "#e5e5e5" : "#525252")
                    font.bold: isActive
                    font.pixelSize: 10
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: Hyprland.dispatch("workspace " + wsId)
                }
            }
        }
    }

    // === TENGAH: Judul Jendela Aktif (Presisi di Tengah Layar) ===
    Text {
        anchors.centerIn: parent
        text: Hyprland.activeToplevel?.title ?? "Desktop"
        color: "#d4d4d4"
        font.pixelSize: 11
        font.weight: Font.Medium
        elide: Text.ElideRight
        width: Math.min(implicitWidth, 240)
        horizontalAlignment: Text.AlignHCenter
    }

    // === KANAN: Jam Monokrom ===
    Rectangle {
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        color: "#171717"
        border.width: 1
        border.color: "#262626"
        radius: 4
        implicitWidth: clockText.implicitWidth + 14
        implicitHeight: 18

        Text {
            id: clockText
            anchors.centerIn: parent
            color: "#ffffff"
            font.bold: true
            font.pixelSize: 10
            text: Qt.formatDateTime(new Date(), "HH:mm")

            Timer {
                interval: 1000
                running: true
                repeat: true
                onTriggered: clockText.text = Qt.formatDateTime(new Date(), "HH:mm")
            }
        }
    }
}
