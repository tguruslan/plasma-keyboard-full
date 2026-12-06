// SPDX-FileCopyrightText: 2026 KDE Contributors
// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL

import QtQuick
import org.kde.plasma.keyboard
import org.kde.plasma.keyboard.virtualkeyboard
import org.kde.plasma.keyboard.virtualkeyboard.components

Item {
    id: root

    property var inputEngine
    property var decoratedLayout: null
    property var addedItems: []
    property real originalHeightFactor: 1
    property bool originalFullDesktopLayout: false

    visible: false

    function clear() {
        for (const item of addedItems) {
            if (item) {
                item.visible = false;
                item.parent = null;
                item.destroy();
            }
        }
        addedItems = [];
        if (decoratedLayout) {
            decoratedLayout.panelHeightFactor = originalHeightFactor;
            decoratedLayout.fullDesktopLayout = originalFullDesktopLayout;
        }
        decoratedLayout = null;
    }

    function add(component, parent, properties, before) {
        const item = component.createObject(parent, properties);
        if (!item) {
            console.error("Could not create full desktop key");
            return;
        }
        if (before) {
            root.VirtualKeyboard.stackBefore(item, before);
        }
        addedItems.push(item);
    }

    function apply(layout, enabled) {
        if (enabled && layout && decoratedLayout === layout) {
            return;
        }
        clear();
        if (!layout || !enabled) {
            return;
        }
        const rows = layout.children.filter(item => item.heightWeight !== undefined && item.defaultKeyWeight !== undefined);
        if (rows.length !== 4 || layout.panelHeightFactor === undefined || layout.fullDesktopLayout === undefined) {
            console.error("Cannot extend keyboard layout: expected four keyboard rows");
            return;
        }

        decoratedLayout = layout;
        originalHeightFactor = layout.panelHeightFactor;
        originalFullDesktopLayout = layout.fullDesktopLayout;
        layout.panelHeightFactor = 1.1875;
        layout.fullDesktopLayout = true;

        add(functionRow, layout, {}, rows[0]);
        add(ordinaryKey, rows[0], {key: Qt.Key_Tab, displayText: "Tab", weight: rows[0].defaultKeyWeight * 1.5}, rows[0].children[0]);
        add(ordinaryKey, rows[0], {key: Qt.Key_Delete, displayText: "Del"}, null);
        add(capsKey, rows[1], {weight: rows[1].defaultKeyWeight * 1.5}, rows[1].children[0]);
        add(arrowKey, rows[2], {key: Qt.Key_Up, iconName: "go-up-symbolic"}, null);

        const firstBottomKey = rows[3].children[0];
        add(modifierKey, rows[3], {key: Qt.Key_Control, displayText: "Ctrl"}, firstBottomKey);
        add(modifierKey, rows[3], {key: KeyCodes.KeyFn, displayText: "Fn"}, firstBottomKey);
        add(modifierKey, rows[3], {key: Qt.Key_Meta, iconName: "start-here-symbolic"}, firstBottomKey);
        add(modifierKey, rows[3], {key: Qt.Key_Alt, displayText: "Alt"}, firstBottomKey);
        add(arrowKey, rows[3], {key: Qt.Key_Left, iconName: "go-previous-symbolic"}, null);
        add(arrowKey, rows[3], {key: Qt.Key_Down, iconName: "go-down-symbolic"}, null);
        add(arrowKey, rows[3], {key: Qt.Key_Right, iconName: "go-next-symbolic"}, null);
    }

    Component {
        id: functionRow

        KeyboardRow {
            id: row
            readonly property bool fnActive: root.inputEngine && root.inputEngine.pressedKeys.indexOf(KeyCodes.KeyFn) !== -1
            heightWeight: parent && parent.defaultRowHeightWeight !== undefined ? parent.defaultRowHeightWeight * 0.75 : 75
            visible: PlasmaKeyboardSettings.showFunctionRow

            KeysymKey { key: Qt.Key_Escape; displayText: "Esc" }
            Repeater {
                model: [
                    {key: Qt.Key_1, text: "1", shifted: "!"},
                    {key: Qt.Key_2, text: "2", shifted: "@"},
                    {key: Qt.Key_3, text: "3", shifted: "#"},
                    {key: Qt.Key_4, text: "4", shifted: "$"},
                    {key: Qt.Key_5, text: "5", shifted: "%"},
                    {key: Qt.Key_6, text: "6", shifted: "^"},
                    {key: Qt.Key_7, text: "7", shifted: "&"},
                    {key: Qt.Key_8, text: "8", shifted: "*"},
                    {key: Qt.Key_9, text: "9", shifted: "("},
                    {key: Qt.Key_0, text: "0", shifted: ")"},
                    {key: Qt.Key_Minus, text: "-", shifted: "_"},
                    {key: Qt.Key_Equal, text: "=", shifted: "+"}
                ]
                Key {
                    required property int index
                    required property var modelData
                    key: row.fnActive ? Qt.Key_F1 + index : modelData.key
                    text: row.fnActive ? "" : modelData.text
                    displayText: row.fnActive ? "F" + (index + 1) : text
                    alternativeKeys: row.fnActive ? [] : modelData.text + modelData.shifted
                    smallText: row.fnActive ? "" : modelData.shifted
                }
            }
            BackspaceKey { weight: row.defaultKeyWeight * 1.5 }
        }
    }

    Component {
        id: ordinaryKey
        KeysymKey {}
    }

    Component {
        id: modifierKey
        KeysymKey {
            sticky: true
            visible: PlasmaKeyboardSettings.showModifierKeys && (key !== KeyCodes.KeyFn || PlasmaKeyboardSettings.showFunctionRow)
        }
    }

    Component {
        id: arrowKey
        KeysymKey {
            repeat: true
            visible: PlasmaKeyboardSettings.showArrowKeys
        }
    }

    Component {
        id: capsKey
        ActionKey {
            displayText: "Caps"
            functionKey: true
            secondaryStyle: true
            noModifier: true
            highlighted: root.inputEngine && root.inputEngine.capsLockActive
            onClicked: {
                if (root.inputEngine) {
                    root.inputEngine.capsLockActive = !root.inputEngine.capsLockActive;
                    root.inputEngine.shiftActive = false;
                }
            }
        }
    }
}
