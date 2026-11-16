/*
 * NVazenMenu — volet « Système », façon Windows 11.
 * Fenêtre séparée collée au bord droit du menu (ou gauche si pas la place),
 * même hauteur que le menu. Ouverte/fermée par le bouton à droite de la recherche.
 *
 * Affiche les informations du système : distribution, noyau, Plasma,
 * session, machine, processeur, mémoire, carte graphique, disque, architecture,
 * temps de fonctionnement. Les données sont lues par contents/ui/code/system-info.sh
 * (rien n'est écrit en dur). Remplace l'ancien volet KDE Connect de Fenestra Menu 11.
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC3
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid

PlasmaCore.Dialog {
    id: panel

    // fenêtre du menu principal (renseignée par MenuRepresentation.qml)
    property var menuWindow: null

    flags: Qt.WindowStaysOnTopHint
    // posé sur le bord bas, comme le menu : pas de bordure ni d'arrondi en bas
    location: PlasmaCore.Types.BottomEdge
    hideOnWindowDeactivate: false
    visible: false

    // ── État ────────────────────────────────────────────────────────────────
    property bool hold: false          // une petite fenêtre du menu est ouverte : volet en pause
    property bool busy: false          // gardé pour la compatibilité avec le menu
    property bool loaded: false
    // champs lus par system-info.sh : préremplis pour éviter les TypeError / undefined des bindings
    property var info: ({ distro: "", kernel: "", plasma: "", session: "",
                          host: "", user: "", cpu: "",
                          memTotal: 0, memUsed: 0,
                          gpu: "", disk: "", uptime: "", arch: "" })
    property bool infoReady: false     // true quand les champs ont bien été lus
    property bool aRouvrir: false
    property int retardOuverture: 0
    readonly property int recentrageVolet: 4   // recentrage du volet (px vers la gauche)

    // l'état ouvert/fermé est gardé dans les réglages du widget
    function toggle() {
        Plasmoid.configuration.kdeConnectPanelOn = !visible;
        if (visible) close(); else open();
    }

    function open() {
        hold = false;
        if (!menuWindow) return;
        menuWindow.hideOnWindowDeactivate = false;
        visible = true;
        refresh();
    }

    // ferme le volet sans toucher au menu (une autre fenêtre du menu s'ouvre)
    function closeQuiet() { plusMenu.visible = false; if (visible) visible = false; }

    function close() {
        plusMenu.visible = false;
        if (!visible) return;
        visible = false;
        if (menuWindow) {
            menuWindow.hideOnWindowDeactivate = true;
            if (menuWindow.visible) menuWindow.requestActivate();
        }
    }

    onVisibleChanged: if (visible) Qt.callLater(reposition)

    // Fermeture native du menu (hideOnWindowDeactivate) :
    // coupée seulement quand la souris est sur le volet (pour pouvoir cliquer dedans),
    // réactivée dès que la souris en sort ET que le menu est actif.
    function syncFlag() {
        if (!menuWindow || !visible) return;
        var natif = menuWindow.active && !voletHover.hovered && !busy && !hold && !graceVolet.running;
        if (menuWindow.hideOnWindowDeactivate !== natif)
            menuWindow.hideOnWindowDeactivate = natif;
    }
    onBusyChanged: syncFlag()
    onHoldChanged: { if (!hold) graceVolet.restart(); syncFlag(); }

    onActiveChanged: syncFlag()

    // le volet rend le focus au menu juste APRÈS un clic (au relâchement) :
    // jamais pendant, sinon le clic serait coupé en deux et perdu.
    function rendreFocus() {
        if (!active || !menuWindow || !menuWindow.visible) return;
        if (busy || hold) return;
        menuWindow.requestActivate();
    }

    function reposition() {
        if (!menuWindow) return;
        var gap = Kirigami.Units.smallSpacing * 2;
        // écran du menu (au 1er clic, le volet n'est pas encore sur le bon écran)
        var mi = menuWindow.mainItem;
        var ecran = (mi && mi.Screen.width > 0) ? mi.Screen : content.Screen;
        var ecranDroite = ecran.virtualX + ecran.width;
        var ecranGauche = ecran.virtualX;
        var nx = menuWindow.x + menuWindow.width + gap;
        if (nx + width > ecranDroite)
            nx = Math.max(ecranGauche, menuWindow.x - width - gap);
        x = nx;
        y = menuWindow.y;
    }

    // menu ouvert avec le volet actif : réouverture dès que le menu est actif
    function rouvrirSiActif() {
        if (!aRouvrir || !menuWindow || !menuWindow.visible || visible) return;
        aRouvrir = false;
        graceVolet.restart();
        open();
        Qt.callLater(function () { if (menuWindow && menuWindow.visible) menuWindow.requestActivate(); });
    }

    // ── Lecture des informations système ────────────────────────────────────
    readonly property string readCmd:
        "sh '" + String(Qt.resolvedUrl("code/system-info.sh")).replace(/^file:\/\//, "") + "'"

    function refresh() { reader.connectSource(readCmd + " #" + Date.now()); }
    function run(cmd)   { runner.connectSource(cmd + " #" + Date.now()); }

    // ── Petits composants au style du thème ─────────────────────────────────
    component PanelButton: Item {
        id: pb
        property string text: ""
        property string iconName: ""
        property bool framed: true          // cadre visible au repos
        property string tip: ""
        signal clicked()
        implicitWidth: pbRow.implicitWidth + Kirigami.Units.largeSpacing * 2
        implicitHeight: Math.max(28, pbRow.implicitHeight + Kirigami.Units.smallSpacing * 2)
        Accessible.role: Accessible.Button
        Accessible.name: text !== "" ? text : tip

        Rectangle {
            anchors.fill: parent
            radius: 5
            color: (Kirigami.Theme.textColor.hslLightness > 0.5 ? "#26ffffff" : "#80ffffff")
            border.width: 1
            border.color: (Kirigami.Theme.textColor.hslLightness > 0.5 ? "#1affffff" : "#14000000")
            opacity: (pbMouse.containsMouse || pb.framed) ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: 100 } }
        }
        Row {
            id: pbRow
            anchors.centerIn: parent
            spacing: Kirigami.Units.smallSpacing
            Kirigami.Icon {
                visible: pb.iconName !== ""
                source: pb.iconName
                width: Kirigami.Units.iconSizes.small; height: width
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                visible: pb.text !== ""
                text: pb.text
                color: Kirigami.Theme.textColor
                font.pointSize: Kirigami.Theme.defaultFont.pointSize
                anchors.verticalCenter: parent.verticalCenter
            }
        }
        MouseArea {
            id: pbMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: pb.clicked()
        }
    }

    // ligne d'information : icône + libellé à gauche, valeur à droite
    component InfoRow: RowLayout {
        id: ir
        property string iconName: ""
        property string label: ""
        property string value: ""
        Layout.fillWidth: true
        implicitHeight: Math.max(Kirigami.Units.iconSizes.smallMedium, irValue.implicitHeight)
                        + Kirigami.Units.smallSpacing
        spacing: Kirigami.Units.smallSpacing + 2

        Kirigami.Icon {
            source: ir.iconName
            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
            Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
            Layout.alignment: Qt.AlignVCenter
        }
        Text {
            Layout.fillWidth: true
            text: ir.label
            color: Kirigami.Theme.textColor
            font.pointSize: Kirigami.Theme.defaultFont.pointSize
            elide: Text.ElideRight
            Layout.alignment: Qt.AlignVCenter
        }
        Text {
            id: irValue
            Layout.alignment: Qt.AlignVCenter
            // le volet fait 16 unités de large : la valeur garde la moitié au plus
            Layout.maximumWidth: Kirigami.Units.gridUnit * 8
            text: ir.value
            color: (Kirigami.Theme.textColor.hslLightness > 0.5
                    ? Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.7)
                    : "#4A4A4A")
            font.pointSize: Kirigami.Theme.smallFont.pointSize
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignRight
        }
    }

    // ligne de la fenêtre « ··· » : même présentation que la fenêtre Alimentation
    component PlusItem: Item {
        id: pi
        property string label: ""
        property string icone: ""          // icône du thème
        signal clicked()
        Layout.fillWidth: true
        implicitWidth: piRow.implicitWidth + (Kirigami.Units.smallSpacing + 6) * 2
        implicitHeight: Math.max(22, piText.implicitHeight) + Kirigami.Units.smallSpacing * 2
        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: Kirigami.Units.smallSpacing
            color: (Kirigami.Theme.textColor.hslLightness > 0.5 ? "#26ffffff" : "#80ffffff")
            border.width: 1
            border.color: (Kirigami.Theme.textColor.hslLightness > 0.5 ? "#1affffff" : "#14000000")
            opacity: piMouse.containsMouse ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: 100 } }
        }
        Row {
            id: piRow
            x: Kirigami.Units.smallSpacing + 6
            anchors.verticalCenter: parent.verticalCenter
            spacing: Kirigami.Units.smallSpacing + 6
            Kirigami.Icon {
                source: pi.icone
                width: 22; height: 22
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                id: piText
                text: pi.label
                color: Kirigami.Theme.textColor
                font.pointSize: Kirigami.Theme.defaultFont.pointSize
                anchors.verticalCenter: parent.verticalCenter
            }
        }
        MouseArea {
            id: piMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: pi.clicked()
        }
    }

    // ── Contenu du volet ────────────────────────────────────────────────────
    mainItem: Item {
        id: content
        width: Kirigami.Units.gridUnit * 16
        height: panel.menuWindow
                ? Math.max(Kirigami.Units.gridUnit * 12,
                           panel.menuWindow.height - panel.margins.top - panel.margins.bottom)
                : Kirigami.Units.gridUnit * 20

        focus: true
        Keys.onEscapePressed: panel.close()

        // objets non visuels (un Dialog n'accepte que son mainItem comme enfant)
        // le menu se ferme -> le volet aussi ; le menu bouge -> on suit
        // survol du volet (fonctionne sans focus)
        HoverHandler {
            id: voletHover
            onHoveredChanged: panel.syncFlag()
        }

        // après chaque clic dans le volet (au relâchement, une fois l'action faite),
        // le focus est rendu au menu : KWin l'accepte car c'est la suite d'un clic
        // (un simple déplacement de souris serait refusé sous Wayland).
        // Poignée passive : elle observe les clics sans jamais les intercepter.
        PointHandler {
            acceptedButtons: Qt.LeftButton
            onActiveChanged: if (!active) Qt.callLater(panel.rendreFocus)
        }

        Connections {
            target: panel.menuWindow
            function onActiveChanged() { panel.syncFlag(); }
            function onVisibleChanged() {
                if (!panel.menuWindow.visible) { panel.aRouvrir = false; panel.close(); }
                else { panel.aRouvrir = Plasmoid.configuration.kdeConnectMemoriser && Plasmoid.configuration.kdeConnectPanelOn; retardVolet.restart(); }
            }
            function onXChanged() { if (panel.visible) Qt.callLater(panel.reposition); }
            function onYChanged() { if (panel.visible) Qt.callLater(panel.reposition); }
            function onHeightChanged() { if (panel.visible) Qt.callLater(panel.reposition); }
        }

        // délai de grâce à l'ouverture : menu et volet apparaissent ensemble
        Timer { id: graceVolet; interval: 600; onTriggered: panel.syncFlag() }
        Timer { id: retardVolet; interval: panel.retardOuverture; onTriggered: panel.rouvrirSiActif() }
        // préchargement : 3 s après le démarrage, volet fermé (contenu prêt à la 1re ouverture)
        Timer { id: prechargementVolet; interval: 3000; running: true; onTriggered: if (!panel.visible) panel.refresh() }

        // clic en dehors du menu ET du volet -> tout se ferme
        Timer {
            interval: 250
            repeat: true
            running: panel.visible
            onTriggered: {
                if (!panel.menuWindow) return;
                panel.syncFlag();
                if (panel.busy || panel.hold || graceVolet.running) return;
                if (!panel.active && !panel.menuWindow.active) {
                    panel.close();
                    panel.menuWindow.visible = false;
                }
            }
        }

        // rafraîchissement régulier tant que le volet est ouvert (temps de fonctionnement…)
        Timer {
            interval: 5000
            repeat: true
            running: panel.visible
            onTriggered: panel.refresh()
        }

        P5Support.DataSource {
            id: reader
            engine: "executable"
            connectedSources: []
            onNewData: (source, data) => {
                disconnectSource(source);
                var out = String(data["stdout"] || "").trim();
                var f = out.split("\t");
                if (f.length < 13) { panel.infoReady = false; panel.loaded = true; return; }
                panel.info = {
                    distro: f[0], kernel: f[1], plasma: f[2], session: f[3],
                    host: f[4], user: f[5], cpu: f[6],
                    memTotal: parseInt(f[7]) || 0,
                    memUsed: parseInt(f[8]) || 0,
                    gpu: f[9], disk: f[10], uptime: f[11], arch: f[12]
                };
                panel.infoReady = true;
                panel.loaded = true;
            }
        }

        P5Support.DataSource {
            id: runner
            engine: "executable"
            connectedSources: []
            onNewData: (source, data) => {
                disconnectSource(source);
                Qt.callLater(panel.refresh);
            }
        }

        // texte du disque : « 20% / » -> « 20% used · / »
        function diskText() {
            if (!panel.infoReady) return "";
            var p = String(panel.info.disk).split(" ");
            if (p.length >= 2) return p[0] + " " + i18n("used") + " · " + p[1];
            return panel.info.disk;
        }
        function sessionText() {
            if (!panel.infoReady) return "";
            var s = String(panel.info.session).toLowerCase();
            if (s === "wayland") return "Wayland";
            if (s === "x11") return "X11";
            return panel.info.session;
        }

        // ── Contenu principal ──
        ColumnLayout {
            anchors.top: parent.top
            anchors.topMargin: Kirigami.Units.gridUnit
            anchors.bottom: piedVolet.top
            anchors.bottomMargin: Kirigami.Units.smallSpacing
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.horizontalCenterOffset: -panel.recentrageVolet
            width: parent.width - Kirigami.Units.gridUnit * 2
            spacing: Kirigami.Units.smallSpacing
            visible: panel.loaded && panel.infoReady

            // en-tête : distribution + machine
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing

                Kirigami.Icon {
                    source: Plasmoid.icon !== "" ? Plasmoid.icon : "computer"
                    Layout.preferredWidth: Kirigami.Units.iconSizes.large
                    Layout.preferredHeight: Kirigami.Units.iconSizes.large
                    Layout.alignment: Qt.AlignVCenter
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    Text {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        text: panel.info.distro
                        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.1
                        font.weight: Font.DemiBold
                        color: Kirigami.Theme.textColor
                    }
                    RowLayout {
                        spacing: Kirigami.Units.smallSpacing
                        Rectangle {
                            width: 8; height: 8; radius: 4
                            color: "#2ecc71"
                        }
                        Text {
                            text: panel.info.host + " · " + panel.info.user
                            color: (Kirigami.Theme.textColor.hslLightness > 0.5
                                    ? Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.7)
                                    : "#4A4A4A")
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                            elide: Text.ElideRight
                        }
                    }
                }
                PanelButton {
                    framed: false
                    iconName: "view-refresh"
                    tip: i18n("Refresh")
                    implicitWidth: implicitHeight
                    Layout.rightMargin: -Math.round(Kirigami.Units.smallSpacing * 1.25)
                    onClicked: panel.refresh()
                }
            }

            Rectangle {   // trait
                Layout.fillWidth: true
                Layout.topMargin: Kirigami.Units.smallSpacing
                height: 1
                color: (Kirigami.Theme.textColor.hslLightness > 0.5 ? Qt.rgba(1, 1, 1, 0.1) : Qt.rgba(0, 0, 0, 0.1))
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.topMargin: Kirigami.Units.smallSpacing
                spacing: Kirigami.Units.smallSpacing

                InfoRow { iconName: "utilities-system-monitor"; label: i18n("Kernel");       value: panel.info.kernel }
                InfoRow { iconName: "plasma";                   label: i18n("KDE Plasma");   value: panel.info.plasma }
                InfoRow { iconName: "video-display";            label: i18n("Session");      value: content.sessionText() }
                InfoRow { iconName: "cpu";                      label: i18n("CPU");          value: panel.info.cpu }
                InfoRow { iconName: "memory";                   label: i18n("Memory");       value: panel.info.memUsed + " / " + panel.info.memTotal + " GB" }
                InfoRow { iconName: "preferences-desktop-display"; label: i18n("GPU");        value: panel.info.gpu }
                InfoRow { iconName: "drive-harddisk";           label: i18n("Disk (root)");  value: content.diskText() }
                InfoRow { iconName: "computer";                 label: i18n("Architecture"); value: panel.info.arch }
                InfoRow { iconName: "chronometer";              label: i18n("Uptime");       value: panel.info.uptime }
            }

            // l'espace libre reste en bas
            Item { Layout.fillHeight: true }
        }

        // ── Lecture impossible ──
        ColumnLayout {
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: -panel.recentrageVolet
            width: parent.width - Kirigami.Units.gridUnit * 2
            spacing: Kirigami.Units.largeSpacing
            visible: panel.loaded && !panel.infoReady

            Kirigami.Icon {
                source: "dialog-warning"
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: Kirigami.Units.iconSizes.huge
                Layout.preferredHeight: Kirigami.Units.iconSizes.huge
                opacity: 0.4
            }
            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: i18n("Unable to read system information.")
                color: Kirigami.Theme.textColor
            }
        }

        // ── Chargement ──
        PC3.BusyIndicator {
            anchors.centerIn: parent
            running: visible
            visible: !panel.loaded
        }

        // ── Bandeau de pied : même composant et même hauteur que celui du menu ──
        PlasmaExtras.PlasmoidHeading {
            id: piedVolet
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            contentHeight: Kirigami.Units.gridUnit * 3 - 10   // même hauteur que le pied du menu
            position: PC3.ToolBar.Footer
            // le fond du bandeau va jusqu'aux bords de la fenêtre
            leftInset: -panel.margins.left
            rightInset: -panel.margins.right
            bottomInset: -panel.margins.bottom

            // « ··· » comme sous Windows 11 : menu d'options
            PanelButton {
                id: plusBouton
                anchors.right: parent.right
                anchors.rightMargin: Kirigami.Units.gridUnit + panel.recentrageVolet
                anchors.verticalCenter: parent.verticalCenter
                framed: false
                text: "···"
                implicitWidth: 32
                implicitHeight: 26
                tip: i18n("More options")
                onClicked: plusMenu.visible = !plusMenu.visible
            }
        }

        // fenêtre « ··· » : même type et même présentation que la fenêtre Alimentation
        PlasmaCore.Dialog {
            id: plusMenu
            flags: Qt.WindowStaysOnTopHint
            location: PlasmaCore.Types.Floating
            hideOnWindowDeactivate: true
            visible: false

            // ouverte : le volet et le menu restent ouverts (même principe qu'Alimentation)
            onVisibleChanged: {
                if (visible) {
                    panel.hold = true;
                    Qt.callLater(plusMenu.reposition);
                } else {
                    panel.hold = false;
                }
            }

            // au-dessus du bouton, alignée sur son bord droit
            function reposition() {
                var pos = plusBouton.mapToGlobal(plusBouton.width, 0);
                x = Math.round(pos.x - width);
                y = Math.round(pos.y - height - Kirigami.Units.smallSpacing);
            }

            mainItem: ColumnLayout {
                spacing: 0
                PlusItem {
                    label: i18n("Open System Info")
                    icone: "hwinfo"
                    onClicked: { plusMenu.visible = false; panel.run("kinfocenter"); }
                }
                PlusItem {
                    label: i18n("Hide this panel")
                    icone: "list-remove"
                    onClicked: { plusMenu.visible = false; Plasmoid.configuration.kdeConnectPanelOn = false; panel.close(); }
                }
                PlusItem {
                    label: i18n("About NVazenMenu")
                    icone: "help-about"
                    onClicked: {
                        plusMenu.visible = false;
                        panel.hold = true;        // menu et volet restent ouverts derrière
                        kicker.ouvrirAPropos(panel);
                    }
                }
            }
        }
    }
}
