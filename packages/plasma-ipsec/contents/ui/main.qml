import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root

    property var tunnels: []
    property string pendingOperation: ""
    property string pendingTunnel: ""
    property string lastError: ""
    property bool backendAvailable: false

    readonly property bool busy: pendingOperation !== ""

    readonly property int connectedCount: tunnels.filter(
        tunnel => tunnel.state === "connected"
    ).length

    Plasmoid.icon: connectedCount > 0
        ? "network-vpn"
        : "network-vpn-disconnected"

    Plasmoid.status: PlasmaCore.Types.ActiveStatus

    toolTipMainText: "IPsec VPN"
    toolTipSubText: connectedCount + " / " + tunnels.length + " connected"

    hideOnWindowDeactivate: false

    function statusText(tunnel) {
        if (!backendAvailable)
            return "Backend unavailable"

        if (pendingTunnel === tunnel.name) {
            if (pendingOperation === "connect")
                return "Connecting..."

            if (pendingOperation === "disconnect")
                return "Disconnecting..."
        }

        switch (tunnel.state) {
        case "connected":
            return "Connected"

        case "disconnected":
            return "Disconnected"

        case "connecting":
            return "Connecting..."

        case "degraded":
            return "Degraded"

        case "error":
            return "Error"

        default:
            return "Unknown"
        }
    }

    function statusColor(tunnel) {
        if (!backendAvailable)
            return Kirigami.Theme.negativeTextColor

        switch (tunnel.state) {
        case "connected":
            return Kirigami.Theme.positiveTextColor

        case "connecting":
        case "degraded":
            return Kirigami.Theme.neutralTextColor

        case "error":
            return Kirigami.Theme.negativeTextColor

        default:
            return Kirigami.Theme.disabledTextColor
        }
    }

    function execute(operation, tunnelName) {
        if (busy)
            return

        if (operation !== "connect" &&
            operation !== "disconnect" &&
            operation !== "status")
            return

        if (operation !== "status") {
            if (!/^[a-zA-Z0-9][a-zA-Z0-9_-]*$/.test(tunnelName))
                return

            if (!tunnels.some(tunnel => tunnel.name === tunnelName))
                return

            lastError = ""
        }

        pendingOperation = operation
        pendingTunnel = tunnelName || ""

        const command =
            "/run/wrappers/bin/pkexec " +
            "--disable-internal-agent " +
            "/run/current-system/sw/bin/hkk-ipsec-" +
            operation +
            (operation === "status" ? "" : " " + tunnelName)

        executable.connectSource(command)
    }

    function updateTunnels(output) {
        try {
            const result = JSON.parse(output)

            if (!Array.isArray(result.tunnels))
                throw new Error("Invalid tunnel list")

            for (const tunnel of result.tunnels) {
                if (!tunnel ||
                    typeof tunnel.name !== "string" ||
                    !/^[a-zA-Z0-9][a-zA-Z0-9_-]*$/.test(tunnel.name))
                    throw new Error("Invalid tunnel name")

                if (!["connected", "disconnected", "connecting",
                      "degraded", "error"].includes(tunnel.state))
                    throw new Error("Invalid tunnel state")
            }

            tunnels = result.tunnels
            backendAvailable = true

        } catch (error) {
            backendAvailable = false
            console.warn("IPsec VPN: invalid backend response")
        }
    }

    Plasma5Support.DataSource {
        id: executable

        engine: "executable"
        connectedSources: []

        onNewData: function(source, data) {
            if (data["exit code"] === undefined)
                return

            const operation = root.pendingOperation
            const exitCode = Number(data["exit code"])
            const output = String(data["stdout"] || "").trim()

            disconnectSource(source)

            root.pendingOperation = ""
            root.pendingTunnel = ""

            if (operation === "status") {
                if (exitCode !== 0) {
                    root.backendAvailable = false

                    console.warn(
                        "IPsec VPN: status helper exited with code " +
                        exitCode
                    )

                    return
                }

                root.updateTunnels(output)
                return
            }

            if (exitCode !== 0) {
                root.lastError = operation === "connect"
                    ? "Connection failed or cancelled"
                    : "Disconnection failed"
            }

            Qt.callLater(function() {
                root.execute("status", "")
            })
        }
    }

    Timer {
        interval: 5000
        repeat: true
        running: true
        triggeredOnStart: true

        onTriggered: root.execute("status", "")
    }

    fullRepresentation: Item {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 18
        Layout.preferredWidth: Kirigami.Units.gridUnit * 22
        Layout.preferredHeight: Kirigami.Units.gridUnit * 16

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing

            spacing: Kirigami.Units.largeSpacing

            RowLayout {
                Layout.fillWidth: true

                PlasmaComponents.Label {
                    text: "Available connections"
                    opacity: 0.7
                }

                Item {
                    Layout.fillWidth: true
                }

                PlasmaComponents.Label {
                    text: root.connectedCount + " / " +
                          root.tunnels.length + " connected"

                    opacity: 0.7
                }
            }

            Kirigami.Separator {
                Layout.fillWidth: true
            }

            ListView {
                id: tunnelList

                Layout.fillWidth: true
                Layout.fillHeight: true

                clip: true
                spacing: Kirigami.Units.smallSpacing

                model: root.tunnels

                delegate: Item {
                    id: tunnelDelegate

                    required property var modelData

                    width: tunnelList.width
                    height: tunnelLayout.implicitHeight

                    readonly property bool connected:
                        modelData.state === "connected"

                    readonly property bool disconnectable:
                        connected || modelData.state === "degraded"

                    ColumnLayout {
                        id: tunnelLayout

                        width: parent.width
                        spacing: Kirigami.Units.largeSpacing

                        RowLayout {
                            Layout.fillWidth: true

                            spacing: Kirigami.Units.largeSpacing

                            Kirigami.Icon {
                                source: tunnelDelegate.connected
                                    ? "network-vpn"
                                    : "network-vpn-disconnected"

                                Layout.preferredWidth:
                                    Kirigami.Units.iconSizes.large

                                Layout.preferredHeight:
                                    Kirigami.Units.iconSizes.large

                                Layout.alignment: Qt.AlignVCenter
                            }

                            ColumnLayout {
                                Layout.fillWidth: true

                                spacing: Kirigami.Units.smallSpacing

                                PlasmaComponents.Label {
                                    Layout.fillWidth: true

                                    text: modelData.name
                                    font.bold: true
                                    elide: Text.ElideRight
                                }

                                PlasmaComponents.Label {
                                    Layout.fillWidth: true

                                    text: root.statusText(modelData)
                                    color: root.statusColor(modelData)
                                }

                                PlasmaComponents.Label {
                                    Layout.fillWidth: true

                                    text: "IPsec · " +
                                          (modelData.protocol || "Unknown") +
                                          " · " +
                                          (modelData.encryption || "—")

                                    opacity: 0.7
                                    wrapMode: Text.WordWrap
                                }

                                PlasmaComponents.Label {
                                    Layout.fillWidth: true

                                    text: "DH " + (modelData.dh || "—")

                                    opacity: 0.7
                                    wrapMode: Text.WordWrap
                                }
                            }

                            PlasmaComponents.Button {
                                Layout.preferredWidth:
                                    Kirigami.Units.gridUnit * 6

                                Layout.alignment: Qt.AlignVCenter

                                text: tunnelDelegate.disconnectable
                                    ? "Disconnect"
                                    : "Connect"

                                enabled: !root.busy &&
                                         root.backendAvailable &&
                                         ["connected", "disconnected",
                                          "degraded"].includes(modelData.state)

                                onClicked: root.execute(
                                    tunnelDelegate.disconnectable
                                        ? "disconnect"
                                        : "connect",
                                    modelData.name
                                )
                            }
                        }

                        Kirigami.Separator {
                            Layout.fillWidth: true
                        }
                    }
                }
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true

                visible: !root.backendAvailable
                text: "VPN backend unavailable"

                color: Kirigami.Theme.negativeTextColor
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true

                visible: root.lastError !== ""
                text: root.lastError

                color: Kirigami.Theme.negativeTextColor
                wrapMode: Text.WordWrap
            }
        }
    }
}
