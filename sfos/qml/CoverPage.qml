/* Copyright (C) 2021-2026 Michal Kosciesza <michal@mkiol.net>
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

import QtQuick 2.0
import Sailfish.Silica 1.0

import harbour.dsnote.Settings 1.0
import harbour.dsnote.Dsnote 1.0

CoverBackground {
    id: root

    readonly property url stopIconUrl: _settings.url_to_icon("icon-cover-stop")

    property string note: ""
    property bool showActionListen: false
    property bool showActionRead: false
    property bool showActionStopListen: false
    property bool showActionCancelRead: false
    property bool showActionPauseRead: false
    property bool showActionResumeRead:  false
    property bool showActionCancelListen: false
    property int actionCount: 0

    onStatusChanged: reconnect_update_data()
    Component.onCompleted: reconnect_update_data()

    function reconnect_update_data() {
        if (status === Cover.Active) {
            update_data()
            start_updating_data()
        } else {
            stop_updating_data()

            // disable all animations
            indicator.status = 0
        }
    }

    function start_updating_data() {
        app.note_changed.connect(update_data)
        app.translated_text_changed.connect(update_data)
        app.service_state_changed.connect(update_data)
        app.task_state_changed.connect(update_data)
        app.listening_state_changed.connect(update_data)
    }

    function stop_updating_data() {
        app.note_changed.disconnect(update_data)
        app.translated_text_changed.disconnect(update_data)
        app.service_state_changed.disconnect(update_data)
        app.task_state_changed.disconnect(update_data)
        app.listening_state_changed.disconnect(update_data)
    }
    
    function update_data() {
        var _note = _settings.translator_mode && app.translated_text.length > 0 ? app.translated_text.slice(-150) : app.note.slice(-150)
        var canRead = _note.length > 0 && app.tts_configured
        var canListen = (!_settings.translator_mode || app.mnt_configured) && app.stt_configured
        var state = app.state
        var task_state = app.task_state
        var listening_state = app.listening_state

        note = _note
        showActionListen = canListen && state === DsnoteApp.StateIdle && task_state === DsnoteApp.TaskStateIdle
        showActionRead = canRead && state === DsnoteApp.StateIdle && task_state === DsnoteApp.TaskStateIdle
        showActionStopListen = canListen && listening_state && (state === DsnoteApp.StateListeningSingleSentence || state === DsnoteApp.StateListeningAuto) && 
                               task_state !== DsnoteApp.TaskStateInitializing && task_state !== DsnoteApp.TaskStateCancelling
        showActionCancelRead = state === DsnoteApp.StatePlayingSpeech && app.task_state !== DsnoteApp.TaskStateCancelling
        showActionPauseRead = state === DsnoteApp.StatePlayingSpeech && app.task_state === DsnoteApp.TaskStateSpeechPlaying
        showActionResumeRead = state === DsnoteApp.StatePlayingSpeech && app.task_state === DsnoteApp.TaskStateSpeechPaused
        showActionCancelListen = (state === DsnoteApp.StateListeningSingleSentence || state === DsnoteApp.StateListeningAuto) && 
                                 task_state !== DsnoteApp.TaskStateCancelling
        actionCount = (showActionListen ? 1 : 0) + (showActionRead ? 1 : 0) + (showActionStopListen ? 1 : 0) + (showActionCancelRead ? 1 : 0) +
                      (showActionPauseRead ? 1 : 0) + (showActionResumeRead ? 1 : 0) + (showActionCancelListen ? 1 : 0)
        

        switch (task_state) {
        case DsnoteApp.TaskStateIdle: indicator.status = 0; break;
        case DsnoteApp.TaskStateSpeechDetected: indicator.status = 1; break;
        case DsnoteApp.TaskStateProcessing: indicator.status = 2; break;
        case DsnoteApp.TaskStateInitializing: indicator.status = 3; break;
        case DsnoteApp.TaskStateSpeechPlaying: indicator.status = 4; break;
        case DsnoteApp.TaskStateSpeechPaused: indicator.status = 5; break;
        default: indicator.status = 0; break;
        }
        indicator.off = !app.connected
        indicator.color = listening_state ? Theme.highlightColor : Theme.primaryColor
    }

    Label {
        id: noteLabel

        anchors.margins: Theme.paddingLarge
        anchors.bottomMargin: Theme.itemSizeSmall
        anchors.fill: parent
        clip: true
        wrapMode: Text.Wrap
        text: root.showActionListen || root.showActionRead ? root.note : app.intermediate_text
        font.pixelSize: Theme.fontSizeSmall
        verticalAlignment: Text.AlignBottom
    }

    OpacityRampEffect {
         sourceItem: noteLabel
         direction: OpacityRamp.BottomToTop
         offset: 0.3
    }

    SpeechIndicator {
        id: indicator

        y: noteLabel.text.length > 0 ? 2 * Theme.paddingLarge : (root.height - height) / 2
        anchors.horizontalCenter: parent.horizontalCenter
        width: Theme.coverSizeLarge.width - 2 * Theme.paddingMedium
        height: width / 2
        Behavior on y { NumberAnimation { duration: 300; easing {type: Easing.OutBack} } }
    }

    CoverActionList {
        enabled: root.actionCount > 1

        CoverAction {
            iconSource: {
                if (root.showActionListen) return "image://theme/icon-cover-unmute"
                if (root.showActionStopListen) return root.stopIconUrl
                if (root.showActionPauseRead) return "image://theme/icon-cover-pause"
                if (root.showActionResumeRead) return "image://theme/icon-cover-play"
                return ""
            }
            onTriggered: {
                if (root.showActionListen) {
                    if (_settings.translator_mode) app.listen_mnt()
                    else app.listen()
                    return
                }
                if (root.showActionStopListen) { app.stop_listen(); return }
                if (root.showActionPauseRead) { app.pause_speech(); return }
                if (root.showActionResumeRead) { app.resume_speech(); return }
            }
        }

        CoverAction {
            iconSource: {
                if (root.showActionRead) return "image://theme/icon-cover-play"
                if (root.showActionCancelRead || root.showActionCancelListen) return "image://theme/icon-cover-cancel"
                return ""
            }
            onTriggered: {
                if (root.showActionRead) {
                    if (_settings.translator_mode) app.play_speech_translator(app.translated_text.length > 0)
                    else app.play_speech()
                    return
                }
                if (root.showActionCancelRead || root.showActionCancelListen) { app.cancel(); return }
            }
        }
    }

    CoverActionList {
        enabled: root.actionCount === 1

        CoverAction {
            iconSource: {
                if (root.showActionListen) return "image://theme/icon-cover-unmute"
                if (root.showActionRead) return "image://theme/icon-cover-play"
                if (root.showActionStopListen) return root.stopIconUrl
                if (root.showActionPauseRead) return "image://theme/icon-cover-pause"
                if (root.showActionResumeRead) return "image://theme/icon-cover-play"
                if (root.showActionCancelRead || root.showActionCancelListen) return "image://theme/icon-cover-cancel"
                return ""
            }
            onTriggered: {
                if (root.showActionListen) {
                    if (_settings.translator_mode) app.listen_mnt()
                    else app.listen()
                    return
                }
                if (root.showActionRead) {
                    if (_settings.translator_mode) app.play_speech_translator(app.translated_text.length > 0)
                    else app.play_speech()
                    return
                }
                if (root.showActionStopListen) { app.stop_listen(); return }
                if (root.showActionPauseRead) { app.pause_speech(); return }
                if (root.showActionResumeRead) { app.resume_speech(); return }
                if (root.showActionCancelRead || root.showActionCancelListen) { app.cancel(); return }
            }
        }
    }
}
