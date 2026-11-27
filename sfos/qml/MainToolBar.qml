/* Copyright (C) 2023-2026 Michal Kosciesza <michal@mkiol.net>
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

import QtQuick 2.0
import Sailfish.Silica 1.0
import Sailfish.Pickers 1.0

import harbour.dsnote.Settings 1.0
import harbour.dsnote.Dsnote 1.0

PullDownMenu {
    id: root

    busy: app.busy || service.busy || (app.state !== DsnoteApp.StateIdle && app.state !== DsnoteApp.StateNotConfigured)

    MenuItem {
        text: qsTr("About %1").arg(APP_NAME)
        onClicked: pageStack.push(Qt.resolvedUrl("AboutPage.qml"))
    }

    MenuItem {
        text: qsTr("Settings")
        onClicked: pageStack.push(Qt.resolvedUrl("SettingsPage.qml"))
    }

    MenuItem {
        text: qsTr("Languages and Models")
        onClicked: pageStack.push(Qt.resolvedUrl("LangsPage.qml"))
    }

    MenuItem {
        visible: !_settings.translator_mode
        enabled: !app.busy
        text: qsTr("Import from file")
        onClicked: {
            pageStack.push(fileReadDialog)
        }
    }

    MenuItem {
        visible: !_settings.translator_mode
        enabled: !app.busy
        text: qsTr("Import from URL")
        onClicked: {
            pageStack.push(Qt.resolvedUrl("ImportUrlDialog.qml"))
        }
    }

    MenuItem {
        enabled: app.note.length !== 0 && !app.busy
        text: qsTr("Export to file")
        onClicked: {
            pageStack.push(Qt.resolvedUrl("ExportFilePage.qml"), {translated: false})
        }
    }

    MenuItem {
        enabled: app.note.length !== 0 && !app.busy
        text: qsTr("Share")
        onClicked: appWin.shareText(app.note, qsTr("Share note"))
    }

    MenuItem {
        visible: _settings.translator_mode && app.mnt_configured
        enabled: app.translated_text.length !== 0 && !app.busy
        text: qsTr("Export translation to file")
        onClicked: {
            pageStack.push(Qt.resolvedUrl("ExportFilePage.qml"), {translated: true})
        }
    }

    MenuItem {
        visible: _settings.translator_mode && app.mnt_configured
        enabled: app.translated_text.length !== 0 && !app.busy
        text: qsTr("Share translation")
        onClicked: appWin.shareText(app.translated_text, qsTr("Share translation"))
    }

    IconMenuItem {
        visible: _settings.translator_mode && app.mnt_configured
        icon.source: "image://theme/icon-m-transfer?" + (down ? Theme.primaryColor : color)
        enabled: !app.busy && app.mnt_configured && app.state === DsnoteApp.StateIdle
        text: qsTr("Switch languages")
        anchors.horizontalCenter: parent.horizontalCenter
        verticalAlignment: Text.AlignVCenter
        width: implicitWidth
        onClicked: {
            app.switch_translated_text()
        }
    }

    IconMenuItem {
        visible: app.feature_pinyin && ((_settings.translator_mode && (app.active_mnt_lang == "zh" || app.active_mnt_out_lang == "zh")) ||
                 (!_settings.translator_mode && (app.active_stt_model.lastIndexOf("zh") === 0 || (app.mnt_configured && app.active_tts_model.lastIndexOf("zh") === 0))))
        icon.source: "image://icons/icon-m-pinyin?" + (down ? Theme.primaryColor : color)
        enabled: !app.busy && app.state === DsnoteApp.StateIdle && app.note.length !== 0
        text: qsTr("Toggle Hanzi/Pinyin")
        anchors.horizontalCenter: parent.horizontalCenter
        verticalAlignment: Text.AlignVCenter
        width: implicitWidth
        onClicked: {
            if (_settings.translator_mode && app.active_mnt_out_lang == "zh") {
                app.pinyin_hanzi_toggle_translate()
            } else {
                app.pinyin_hanzi_toggle()
            }
        }
    }

    readonly property bool canCancelMnt: app.state === DsnoteApp.StateTranslating &&
                                         app.task_state !== DsnoteApp.TaskStateCancelling
    MenuItem {
        visible: _settings.translator_mode && app.mnt_configured && app.state === DsnoteApp.StateTranslating
        enabled: root.canCancelMnt
        text: app.task_state === DsnoteApp.TaskStateCancelling ? qsTr("Cancelling...") : qsTr("Cancel")
        onClicked: {
            if (root.canCancelMnt) {
                app.cancel()
            }
        }
    }
//
//    MenuItem {
//        text: qsTr("Mode: %1").arg(_settings.translator_mode ? qsTr("Translator") :
//                                                               qsTr("Notepad"))
//        onClicked: {
//            if (!_settings.translator_mode)
//                _settings.hint_translator = false
//            _settings.translator_mode = !_settings.translator_mode
//        }
//    }
}
