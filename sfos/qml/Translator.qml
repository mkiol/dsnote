/* Copyright (C) 2023-2026 Michal Kosciesza <michal@mkiol.net>
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

import QtQuick 2.0
import Sailfish.Silica 1.0

import harbour.dsnote.Settings 1.0
import harbour.dsnote.Dsnote 1.0

Item {
    id: root

    property bool verticalMode: true
    property double maxHeight: parent.height
    property alias noteTextArea: _noteTextArea
    property alias translatedNoteTextArea: _translatedNoteTextArea
    property bool readOnly: false
    readonly property bool canCancelMnt: app.state === DsnoteApp.StateTranslating &&
                                         app.task_state !== DsnoteApp.TaskStateCancelling
    readonly property double textAreaHeight: root.verticalMode ?
                                        (root.maxHeight -
                                         mntInCombo.height - mntOutCombo.height -
                                         translatorButton.height) / 2 :
                                        root.maxHeight -
                                        Math.max(mntInCombo.height, mntOutCombo.height) -
                                        translatorButton.height
    readonly property bool textHighlighted: noteTextArea.textArea.highlighted ||
                                            translatedNoteTextArea.textArea.highlighted

    Connections {
        target: app

        onAvailable_mnt_langs_changed: root.update()
        onAvailable_mnt_out_langs_changed: root.update()
        onAvailable_tts_models_for_in_mnt_changed: root.update()
        onAvailable_tts_models_for_out_mnt_changed: root.update()
        onBusyChanged: root.update()
        onActive_mnt_lang_changed: root.update()
        onActive_mnt_out_lang_changed: root.update()
        onActive_tts_model_for_in_mnt_changed: root.update()
        onActive_tts_model_for_out_mnt_changed: root.update()
        onActive_stt_model_for_in_mnt_changed: root.update()
        onNote_changed: root.update()
        onTranslated_text_changed: root.update()
    }

    Connections {
        target: _settings
        
        onUi_translator_layout_changed: root.update()
    }

    onEnabledChanged: root.update()
    Component.onCompleted: root.update()
    // onTextAreaHeightChanged: {
    //     noteTextArea.scrollToBottom()
    //     translatedNoteTextArea.scrollToBottom()
    // }

    function update() {
        if (!root.enabled || app.busy || service.busy) return;

        if (app.mnt_configured) {
            mntInCombo.first.combo.currentIndex = app.active_mnt_lang_idx
            mntOutCombo.first.combo.currentIndex = app.active_mnt_out_lang_idx

            if (app.tts_configured) {
                mntInCombo.third.combo.currentIndex = app.active_tts_model_for_in_mnt_idx
                mntOutCombo.second.combo.currentIndex = app.active_tts_model_for_out_mnt_idx
            }

            if (app.stt_configured) {
                mntInCombo.second.combo.currentIndex = app.active_stt_model_for_in_mnt_idx
            }
        }

        if (noteTextArea.textArea.text !== app.note) {
            noteTextArea.textArea.text = app.note
            noteTextArea.scrollToBottom()
        }
        if (translatedNoteTextArea.textArea.text !== app.translated_text) {
            translatedNoteTextArea.textArea.text = app.translated_text
            translatedNoteTextArea.scrollToBottom()
        }
    }

    PlaceholderLabel {
        enabled: !appWin.showingModelDownloadHint && !app.mnt_configured
        text: qsTr("Translator model has not been set up yet.") + " " +
              qsTr("Go to the %1 to download models for the languages you intend to use.")
                .arg("<i>" + qsTr("Languages and Models") + "</i>")
    }

    Column {
        id: column

        width: parent.width
        visible: app.mnt_configured

        Grid {
            enabled: root.enabled
            columns: root.verticalMode ? 1 : 2
            width: parent.width

            Column {
                id: mntInColumn

                width: root.verticalMode ? parent.width : parent.width / 2

                ScrollTextArea {
                    id: _noteTextArea

                    enabled: !root.readOnly
                    width: parent.width
                    height: root.textAreaHeight
                    canUndo: app.can_undo_note
                    canRedo: app.can_redo_note
                    canClear: true
                    canPinyin: app.feature_pinyin && app.active_mnt_lang === "zh"
                    placeholderLabel: qsTr("Type here text to translate from...")
                    textArea {
                        onTextChanged: {
                            app.note = root.noteTextArea.textArea.text
                        }
                    }
                    onClearClicked: {
                        app.make_undo()
                        root.noteTextArea.textArea.text = ""
                        if (root.canCancelMnt) {
                            app.cancel()
                        }
                    }
                    onCopyClicked: app.copy_to_clipboard()
                    onUndoClicked: app.undo_or_redu_note()
                    formatInvalid: {
                        if (root.noteTextArea.textArea.text.length == 0) return false
                        if (app.auto_text_format === DsnoteApp.AutoTextFormatSubRip)
                            return _settings.mnt_text_format !== Settings.TextFormatSubRip
                        else
                            return _settings.mnt_text_format === Settings.TextFormatSubRip
                    }
                    onFormatClicked: {
                        switch(_settings.mnt_text_format) {
                        case Settings.TextFormatRaw:
                            _settings.mnt_text_format = Settings.TextFormatHtml
                            break;
                        case Settings.TextFormatHtml:
                            _settings.mnt_text_format = Settings.TextFormatMarkdown
                            break;
                        case Settings.TextFormatMarkdown:
                            _settings.mnt_text_format = Settings.TextFormatSubRip
                            break;
                        case Settings.TextFormatSubRip:
                            _settings.mnt_text_format = Settings.TextFormatInlineTimestamp
                            break;
                        case Settings.TextFormatInlineTimestamp:
                            _settings.mnt_text_format = Settings.TextFormatRaw
                            break;
                        }
                    }
                    onPinyinClicked: {
                        app.pinyin_hanzi_toggle()
                    }
                    formatName: {
                        switch(_settings.mnt_text_format) {
                        case Settings.TextFormatRaw:
                            return qsTr("Plain text")
                        case Settings.TextFormatHtml:
                            return "HTML"
                        case Settings.TextFormatMarkdown:
                            return "Markdown"
                        case Settings.TextFormatSubRip:
                            return qsTr("SRT Subtitles")
                        case Settings.TextFormatInlineTimestamp:
                            return qsTr("Inline timestamps")
                        }
                    }
                }

                TripleComboButtonCompact {
                    id: mntInCombo

                    visible: !root.noteTextArea.textArea.highlighted && !root.translatedNoteTextArea.textArea.highlighted
                    secondVisible: _settings.ui_translator_layout === Settings.UiTranslatorLayoutInStt ||
                                   _settings.ui_translator_layout === Settings.UiTranslatorLayoutInBoth
                    thirdVisible: _settings.ui_translator_layout === Settings.UiTranslatorLayoutInTts ||
                                  _settings.ui_translator_layout === Settings.UiTranslatorLayoutInBoth
                    verticalMode: true
                    showExpandHint: expandHint.enabled
                    width: parent.width
                    first {
                        enabled: app.mnt_configured && app.state === DsnoteApp.StateIdle
                        comboModel: app.available_mnt_langs
                        comboPlaceholderText: qsTr("No Translator model")
                        onComboActivated: app.set_active_mnt_lang_idx(index)
                        onComboUpdated: app.set_active_mnt_lang_idx(app.active_mnt_lang_idx, true)
                        combo {
                            label: qsTr("Translate from")
                            currentIndex: app.active_mnt_lang_idx
                        }
                        expandedHeight: root.verticalMode || !mntOutCombo.first.combo.menu ? 0 : mntOutCombo.first.combo.menu.height
                        height: root.verticalMode ? mntInCombo.first.implicitHeight :
                                                    Math.max(mntOutCombo.first.implicitHeight, mntInCombo.first.implicitHeight)
                    }

                    second {
                        enabled: app.mnt_configured && app.stt_configured && (app.state === DsnoteApp.StateIdle ||
                                                                              app.state === DsnoteApp.StateListeningManual)
                        comboModel: app.available_stt_models_for_in_mnt
                        comboPlaceholderText: qsTr("No Speech to Text model")
                        onComboActivated: app.set_active_stt_model_for_in_mnt_idx(index)
                        onComboUpdated: app.set_active_stt_model_for_in_mnt_idx(app.active_stt_model_for_in_mnt_idx, true)
                        combo {
                            label: qsTr("Speech to Text")
                            enabled: mntInCombo.second.enabled && !mntInCombo.second.off && app.state === DsnoteApp.StateIdle
                            currentIndex: app.active_stt_model_for_in_mnt_idx
                        }
                        expandedHeight: root.verticalMode || !mntOutCombo.second.combo.menu ? 0 : mntOutCombo.second.combo.menu.height
                        height: root.verticalMode ? mntInCombo.second.implicitHeight :
                                                    Math.max(mntOutCombo.second.implicitHeight, mntInCombo.second.implicitHeight)
                        button {
                            enabled: mntInCombo.second.enabled && !mntInCombo.second.off
                            text: qsTr("Listen")
                            onClicked: {
                                if (_settings.speech_mode !== Settings.SpeechManual &&
                                        app.state === DsnoteApp.StateIdle &&
                                        app.task_state === DsnoteApp.TaskStateIdle)
                                    app.listen_mnt()
                            }
                            onReleased: {
                                if (app.state === DsnoteApp.StateListeningManual || _settings.speech_mode === Settings.SpeechManual)
                                    app.stop_listen()
                            }
                            onPressed: {
                                if (_settings.speech_mode === Settings.SpeechManual &&
                                        app.state === DsnoteApp.StateIdle &&
                                        app.task_state === DsnoteApp.TaskStateIdle) {
                                    app.listen_mnt()
                                }
                            }
                        }
                    }

                    third {
                        enabled: app.mnt_configured && app.tts_configured && app.state === DsnoteApp.StateIdle
                        comboModel: app.available_tts_models_for_in_mnt
                        comboPlaceholderText: qsTr("No Text to Speech model")
                        onComboActivated: app.set_active_tts_model_for_in_mnt_idx(index)
                        onComboUpdated: app.set_active_tts_model_for_in_mnt_idx(app.active_tts_model_for_in_mnt_idx, true)
                        combo {
                            label: qsTr("Text to Speech")
                            enabled: mntInCombo.third.enabled && !mntInCombo.third.off && app.state === DsnoteApp.StateIdle
                            currentIndex: app.active_tts_model_for_in_mnt_idx
                        }
                        expandedHeight: root.verticalMode || !mntOutCombo.second.combo.menu ? 0 : mntOutCombo.second.combo.menu.height
                        height: root.verticalMode ? mntInCombo.third.implicitHeight :
                                                    Math.max(mntOutCombo.second.implicitHeight, mntInCombo.third.implicitHeight)

                        button {
                            enabled: mntInCombo.third.enabled && !mntInCombo.third.off && app.note.length !== 0
                            text: qsTr("Read")
                            onClicked: app.play_speech_translator(false)
                        }
                    }
                }
            }

            Column {
                id: mntOutColumn

                width: root.verticalMode ? parent.width : parent.width / 2

                ScrollTextArea {
                    id: _translatedNoteTextArea

                    enabled: !root.readOnly && app.mnt_configured
                             && app.state !== DsnoteApp.StateTranslating
                    width: parent.width
                    height: root.textAreaHeight
                    highlighted: true
                    canClear: false
                    canSwitch: app.mnt_configured && app.state === DsnoteApp.StateIdle
                    canPinyin: app.feature_pinyin && app.active_mnt_out_lang === "zh"
                    textArea {
                        //placeholderText: qsTr("Translation")
                        onTextChanged: {
                            app.translated_text = root.translatedNoteTextArea.textArea.text
                        }
                    }
                    onClearClicked: root.translatedNoteTextArea.textArea.text = ""
                    onCopyClicked: app.copy_translation_to_clipboard()
                    onSwitchClicked: app.switch_translated_text()
                    onPinyinClicked: {
                        app.pinyin_hanzi_toggle_translate()
                    }

                    BusyIndicatorWithProgress {
                        id: busyIndicator

                        anchors.centerIn: parent
                        size: BusyIndicatorSize.Large
                        running: app.state === DsnoteApp.StateTranslating
                        progress: app.translate_progress > 0.0 && app.task_state !== DsnoteApp.TaskStateCancelling ? app.translate_progress : -1.0
                        text: app.task_state === DsnoteApp.TaskStateCancelling ? qsTr("Cancelling...") : ""
                    }
                }

                DuoComboButtonCompact {
                    id: mntOutCombo

                    visible: !root.noteTextArea.textArea.highlighted && !root.translatedNoteTextArea.textArea.highlighted
                    verticalMode: true
                    width: parent.width

                    first {
                        enabled: app.mnt_configured && app.state === DsnoteApp.StateIdle
                        comboModel: app.available_mnt_out_langs
                        comboPlaceholderText: qsTr("No Translator model")
                        onComboActivated: app.set_active_mnt_out_lang_idx(index)
                        onComboUpdated: app.set_active_mnt_out_lang_idx(app.active_mnt_out_lang_idx, true)
                        combo {
                            label: qsTr("Translate to")
                            currentIndex: app.active_mnt_out_lang_idx
                        }
                        expandedHeight: root.verticalMode || !mntInCombo.first.combo.menu ? 0 : mntInCombo.first.combo.menu.height
                        height: root.verticalMode ? mntOutCombo.first.implicitHeight :
                                                    Math.max(mntOutCombo.first.implicitHeight, mntInCombo.first.implicitHeight)
                    }

                    second {
                        enabled: app.mnt_configured && app.tts_configured &&
                                 app.state === DsnoteApp.StateIdle
                        comboModel: app.available_tts_models_for_out_mnt
                        comboPlaceholderText: qsTr("No Text to Speech model")
                        onComboActivated: app.set_active_tts_model_for_out_mnt_idx(index)
                        onComboUpdated: app.set_active_tts_model_for_out_mnt_idx(app.active_tts_model_for_out_mnt_idx, true)
                        combo {
                            label: qsTr("Text to Speech")
                            enabled: mntOutCombo.second.enabled &&
                                     !mntOutCombo.second.off &&
                                     app.state === DsnoteApp.StateIdle
                            currentIndex: app.active_tts_model_for_out_mnt_idx
                        }
                        expandedHeight: root.verticalMode || !mntInCombo.second.combo.menu ? 0 : mntInCombo.second.combo.menu.height
                        height: root.verticalMode ? mntOutCombo.second.implicitHeight :
                                                    Math.max(mntOutCombo.second.implicitHeight, mntInCombo.second.implicitHeight)

                        button {
                            enabled: mntOutCombo.second.enabled &&
                                     !mntOutCombo.second.off &&
                                     app.translated_text.length !== 0 &&
                                     app.state !== DsnoteApp.StateTranslating
                            text: qsTr("Read")
                            onClicked: {
                                app.play_speech_translator(true)
                            }
                        }
                    }
                }
            }
        }

        Item {
            id: translatorButton

            width: parent.width
            height: visible ? _translatorButton.height + 2 * Theme.paddingMedium : 0
            visible: !_settings.translate_when_typing

            Row {
                anchors.centerIn: parent

                Button {
                    id: _translatorButton

                    anchors.verticalCenter: parent.verticalCenter
                    enabled: (app.state === DsnoteApp.StateIdle && !_settings.translate_when_typing) || root.canCancelMnt
                    text: root.canCancelMnt ? qsTr("Cancel") : app.task_state === DsnoteApp.TaskStateCancelling ? qsTr("Cancelling...") : qsTr("Translate")
                    onClicked: {
                        if (app.task_state === DsnoteApp.TaskStateCancelling) return
                        if (root.canCancelMnt) app.cancel()
                        else app.translate()
                    }
                }
            }
        }
    }

    HintLabel {
        id: expandHint

        enabled: _settings.translator_mode && app.mnt_configured &&
                 (_settings.hint_done_flags & Settings.HintDoneTranslator) &&
                 (_settings.hint_done_flags & Settings.HintDoneTranslatorExpand) == 0
        text: qsTr("Click to show %1 and %2 options.")
                  .arg("<i>" + qsTr("Listen") + "</i>").arg("<i>" + qsTr("Read") + "</i>")
        onClicked: _settings.set_hint_done(Settings.HintDoneTranslatorExpand)
    }
}
