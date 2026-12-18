pragma ComponentBehavior: Bound
import Quickshell
import QtQuick

// The USBGuard decision panel (DEB-7, 000619): a centered overlay,
// not a notification. A blocked insert deserves the middle of the
// screen and buttons with room, OpenSnitch-style -- the notification
// layer crams three buttons into a corner toast and clips them.
//
// Every dismissal path is the safe one: Esc, Enter, and a click on
// the scrim all decide "keep" -- the device stays blocked unless a
// button is clicked. There is no timeout that could auto-allow.
Overlay {
  id: prompt

  panelWidth: 460
  panelHeight: 330

  visible: Overlays.current === Overlays.usbguardPrompt

  // Scrim click: keep blocked.
  onDismissed: Usbguard.decide("keep")

  onVisibleChanged: {
    if (prompt.visible)
      keySink.forceActiveFocus();
  }

  Column {
    anchors {
      fill: parent
      margins: 24
    }

    spacing: 12

    Text {
      text: "USB DEVICE BLOCKED"
      color: Theme.red
      font.family: Theme.fontFamily
      font.pixelSize: Theme.fontSize
    }

    Text {
      text: Usbguard.pending ? Usbguard.pending.name : ""
      color: Theme.text
      font.family: Theme.fontFamily
      font.pixelSize: Theme.fontSize + 8
      wrapMode: Text.WordWrap
      width: parent.width
    }

    Text {
      text: Usbguard.pending
        ? "id " + (Usbguard.pending.vpid || "?")
          + "  -  serial " + (Usbguard.pending.serial || "none")
        : ""
      color: Theme.subtext0
      font.family: Theme.fontFamily
      font.pixelSize: Theme.fontSize
    }

    Text {
      text: Usbguard.queue.length > 1
        ? (Usbguard.queue.length - 1) + " more device(s) waiting after this one."
        : "Read the identity above. Allow is a decision, not a reflex."
      color: Theme.subtext0
      font.family: Theme.fontFamily
      font.pixelSize: Theme.fontSize
      wrapMode: Text.WordWrap
      width: parent.width
    }

    // The focused no-op: without an Item holding focus the panel
    // eats the exclusive keyboard grab and keys reach nothing.
    Item {
      id: keySink

      width: parent.width
      height: 1

      Keys.onEscapePressed: Usbguard.decide("keep")
      Keys.onReturnPressed: Usbguard.decide("keep")
    }

    Repeater {
      model: [
        { choice: "allow-perm", label: "Allow permanently", tint: Theme.green },
        { choice: "allow-session", label: "Allow this session", tint: Theme.yellow },
        { choice: "keep", label: "Keep blocked", tint: Theme.red }
      ]

      Rectangle {
        required property var modelData

        width: parent.width
        height: 40
        radius: Theme.roundingSmall
        color: chipHover.hovered ? Theme.surface1 : Theme.surface0

        HoverHandler {
          id: chipHover
        }

        Text {
          anchors.centerIn: parent
          text: modelData.label
          color: modelData.tint
          font.family: Theme.fontFamily
          font.pixelSize: Theme.fontSize + 1
        }

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor
          onClicked: Usbguard.decide(modelData.choice)
        }
      }
    }

    Text {
      text: "Esc or Enter keeps it blocked"
      color: Theme.overlay0
      font.family: Theme.fontFamily
      font.pixelSize: Theme.fontSize - 2
    }
  }
}
