/* Copyright (C) 2023-2026 Michal Kosciesza <michal@mkiol.net>
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.mkiol.dsnote.Dsnote 1.0
import org.mkiol.dsnote.Settings 1.0

ColumnLayout {
    id: root

    property bool showing: false
    property alias noteTextArea: _noteTextArea
    property alias translatedNoteTextArea: _translatedNoteTextArea
    property bool readOnly: false
    readonly property bool canCancelMnt: app.state === DsnoteApp.StateTranslating &&
                                         app.task_state !== DsnoteApp.TaskStateCancelling
    readonly property int _mntComboSize: Math.max(mntInCombo.first.combo.implicitWidth,
                                                  mntOutCombo.first.combo.implicitWidth)
    readonly property string placeholderText: qsTr("Translator model has not been set up yet.") + " " +
                                              qsTr("Go to the %1 to download models for the languages you intend to use.")
                                                .arg("<i>" + qsTr("Languages and Models") + "</i>")
    readonly property alias verticalMode: grid.verticalMode
    readonly property bool showStt: _settings.ui_translator_layout === Settings.UiTranslatorLayoutInStt
    onShowSttChanged: update()
    onShowingChanged: {
        // reset selection
        noteTextArea.textArea.select(0, 0)
        
        update()
    }

    Connections {
        target: app

        function onAvailable_mnt_langs_changed() { root.update() }
        function onAvailable_mnt_out_langs_changed() { root.update() }
        function onAvailable_tts_models_for_in_mnt_changed() { root.update() }
        function onAvailable_tts_models_for_out_mnt_changed() { root.update() }
        function onBusyChanged() { root.update() }
        function onActive_mnt_lang_changed() { root.update() }
        function onActive_mnt_out_lang_changed() { root.update() }
        function onActive_tts_model_for_in_mnt_changed() { root.update() }
        function onActive_tts_model_for_out_mnt_changed() { update() }
        function onNote_changed() { update() }
        function onTranslated_text_changed() { update() }
        function onLast_cursor_position_changed() { root.updateCursor() }
    }

    Connections {
        target: _settings
        
        function onUi_translator_layout_changed() { root.update() }
    }

    function update() {
        if (!showing) return

        if (noteTextArea.textArea.text !== app.note) {
            noteTextArea.textArea.text = app.note
            noteTextArea.scrollToBottom()
        }

        if (translatedNoteTextArea.textArea.text !== app.translated_text) {
            translatedNoteTextArea.textArea.text = app.translated_text
            translatedNoteTextArea.scrollToBottom()
        }

        noteTextArea.updateCursorIndicator(app.last_cursor_position)

        if (!app.busy && !service.busy) {
            if (app.mnt_configured) {
                mntInCombo.first.combo.currentIndex = app.active_mnt_lang_idx
                mntOutCombo.first.combo.currentIndex = app.active_mnt_out_lang_idx

                if (showStt) {
                    if (app.stt_configured) {
                        mntInCombo.second.combo.currentIndex = app.active_stt_model_for_in_mnt_idx
                    }
                    if (app.tts_configured) {
                        mntOutCombo.second.combo.currentIndex = app.active_tts_model_for_out_mnt_idx
                    }
                } else {
                    if (app.tts_configured) {
                        mntInCombo.second.combo.currentIndex = app.active_tts_model_for_in_mnt_idx
                        mntOutCombo.second.combo.currentIndex = app.active_tts_model_for_out_mnt_idx
                    }
                }
            }
        }
    }

    function updateLastCursorPosition() {
        if (!showing || !noteTextArea.textArea.cursorVisible) return
        if (noteTextArea.textArea.cursorVisible === 0) {
            cursorTimer.start()
        } else {
            app.last_cursor_position = noteTextArea.textArea.cursorPosition
        }
    }

    function updateCursor() {
        if (!showing) return
        var position = app.last_cursor_position
        noteTextArea.updateCursorIndicator(position)

        if (!noteTextArea.textArea.cursorVisible || noteTextArea.textArea.cursorPosition === position) return

        noteTextArea.textArea.cursorPosition = position
    }

    visible: opacity > 0.0
    opacity: showing ? 1.0 : 0.0
    Behavior on opacity { OpacityAnimator { duration: 100 } }

    Timer {
        id: cursorTimer

        interval: 100
        onTriggered: {
            // update only if position is still 0
            if (!root.showing || !root.noteTextArea.textArea.cursorVisible || 
                root.noteTextArea.textArea.cursorPosition !== 0) return
            app.last_cursor_position = 0
        }
    }

    GridLayout {
        id: grid

        property bool verticalMode: appWin.width <= appWin.height

        columns: verticalMode ? 1 : 3
        Layout.fillHeight: true
        Layout.fillWidth: true

        ColumnLayout {
            id: mntInColumn

            Layout.fillHeight: true
            Layout.fillWidth: true

            Frame {
                Layout.fillHeight: true
                Layout.fillWidth: true
                background: Item {}
                bottomPadding: 0
                leftPadding: appWin.padding
                topPadding: 0
                rightPadding: grid.verticalMode ? appWin.padding : 0
                // enabled: app.mnt_configured

                ScrollTextArea {
                    id: _noteTextArea

                    name: qsTr("Text to translate from")
                    _enabled: root.showing && app.mnt_configured
                    anchors.fill: parent
                    canUndoFallback: app.can_undo_note
                    canReadSelected: mntInCombo.second.button.enabled
                    canReadAll: canReadSelected
                    showTranslate: true
                    canTranslateSelected: mntInCombo.first.enabled && mntInCombo.first.combo.model.length !== 0
                    canTranslateAll: canTranslateSelected
                    showControlTags: canReadSelected
                    showInsertIndicator: _settings.insert_mode === Settings.InsertAtCursor
                    canPinyin: app.feature_pinyin && app.active_mnt_lang === "zh"
                    textArea {
                        placeholderText: app.mnt_configured ? qsTr("Type here text to translate from...") : ""
                        text: app.note
                        onTextChanged: app.note = root.noteTextArea.textArea.text
                        onCursorPositionChanged: root.updateLastCursorPosition()
                        onCursorVisibleChanged: root.updateLastCursorPosition()
                    }
                    textFormatInvalid: {
                        if (root.noteTextArea.textArea.text.length == 0) return false
                        if (app.auto_text_format === DsnoteApp.AutoTextFormatSubRip)
                            return _settings.mnt_text_format !== Settings.TextFormatSubRip
                        else
                            return _settings.mnt_text_format === Settings.TextFormatSubRip
                    }
                    textFormatCombo {
                        currentIndex: {
                            if (_settings.mnt_text_format === Settings.TextFormatRaw) return 0
                            if (_settings.mnt_text_format === Settings.TextFormatHtml) return 1
                            if (_settings.mnt_text_format === Settings.TextFormatMarkdown) return 2
                            if (_settings.mnt_text_format === Settings.TextFormatSubRip) return 3
                            if (_settings.mnt_text_format === Settings.TextFormatInlineTimestamp) return 4
                            return 0
                        }
                        model: [
                            qsTr("Plain text"),
                            "HTML",
                            "Markdown",
                            qsTr("SRT Subtitles"),
                            qsTr("Inline timestamps")
                        ]
                        onActivated: (index) => {
                            if (index === 0)
                                _settings.mnt_text_format = Settings.TextFormatRaw
                            else if (index === 1)
                                _settings.mnt_text_format = Settings.TextFormatHtml
                            else if (index === 2)
                                _settings.mnt_text_format = Settings.TextFormatMarkdown
                            else if (index === 3)
                                _settings.mnt_text_format = Settings.TextFormatSubRip
                            else if (index === 4)
                                _settings.mnt_text_format = Settings.TextFormatInlineTimestamp
                        }
                    }
                    onCopyClicked: app.copy_to_clipboard()
                    onClearClicked: {
                        app.make_undo()
                        root.noteTextArea.textArea.text = ""
                        if (app.state === DsnoteApp.StateTranslating) {
                            app.cancel()
                        }
                    }
                    onUndoFallbackClicked: app.undo_or_redu_note()
                    onReadSelectedClicked: {
                        app.play_speech_translator_selected(start, end, false)
                    }
                    onTranslateSelectedClicked: {
                        app.translate_selected(start, end)
                    }
                    onPinyinClicked: {
                        app.pinyin_hanzi_toggle()
                    }
                }
            }

            DuoComboButton {
                id: mntInCombo

                readonly property bool refVoiceNeeded: app.tts_for_in_mnt_ref_voice_needed && app.available_tts_ref_voice_names.length !== 0
                readonly property bool refPromptNeeded: app.tts_for_in_mnt_ref_prompt_needed && _settings.tts_voice_prompts.length !== 0

                Layout.fillWidth: true
                verticalMode: width < appWin.height
                first {
                    enabled: app.mnt_configured && app.state === DsnoteApp.StateIdle
                    comboToolTip: qsTr("Pick the language to translate from.")
                    comboPlaceholderText: qsTr("No Translator model")
                    comboPrefWidth: root._mntComboSize
                    comboFillWidth: false
                    showBorder: false
                    combo {
                        model: app.available_mnt_langs
                        onActivated: (index) => app.set_active_mnt_lang_idx(index)
                        currentIndex: app.active_mnt_lang_idx
                    }
                    frame {
                        rightPadding: grid.verticalMode || !mntInCombo.verticalMode ? appWin.padding : 0
                        rightInset: grid.verticalMode || !mntInCombo.verticalMode ? appWin.padding : 3
                    }
                }
                second {
                    active: root.showStt ? app.listening_state : (app.task_state === DsnoteApp.TaskStateSpeechPlaying && app.current_tts_mnt_in)
                    icon.name: root.showStt ? "audio-input-microphone-symbolic" : "text-speak-symbolic"
                    _enabled: root.showStt ? app.mnt_configured && app.stt_configured && (app.state === DsnoteApp.StateIdle || app.state === DsnoteApp.StateListeningManual) :
                                            app.mnt_configured && app.tts_configured && app.state === DsnoteApp.StateIdle
                    comboToolTip: root.showStt ? qsTr("Speech to Text model for language to translate from.") :
                                                 mntInCombo.second.combo2RedBorder ?
                                                    qsTr("This model requires a voice profile.") + " " +
                                                    qsTr("Create one in %1.").arg("<i>" + qsTr("Voice profiles") + "</i>") :
                                                    qsTr("Text to Speech model for language to translate from.")
                    comboPlaceholderText: root.showStt ? qsTr("No Speech to Text model") : qsTr("No Text to Speech model")
                    combo2PlaceholderText: root.showStt ? "" : qsTr("No voice profile")
                    combo2ToolTip: root.showStt ? "" : qsTr("Voice profile")
                    comboFillWidth: true
                    comboRedBorder: !root.showStt && !mntInCombo.second.off && ((app.tts_for_in_mnt_ref_voice_needed && app.available_tts_ref_voice_names.length === 0) ||
                                                                                (app.tts_for_in_mnt_ref_prompt_needed && _settings.tts_voice_prompts.length === 0))
                    combo {
                        model: root.showStt ? app.available_stt_models_for_in_mnt : app.available_tts_models_for_in_mnt
                        enabled: mntInCombo.second._enabled && !mntInCombo.second.off && app.state === DsnoteApp.StateIdle
                        onActivated: (index) => {
                            if (root.showStt) app.set_active_stt_model_for_in_mnt_idx(index)
                            else app.set_active_tts_model_for_in_mnt_idx(index)
                        }
                        currentIndex: root.showStt ? app.active_stt_model_for_in_mnt_idx : app.active_tts_model_for_in_mnt_idx
                    }
                    combo2 {
                        visible: !root.showStt && (mntInCombo.refVoiceNeeded || mntInCombo.refPromptNeeded)
                        enabled: !root.showStt && mntInCombo.second._enabled && !mntInCombo.second.off && app.state === DsnoteApp.StateIdle
                        model: mntInCombo.refVoiceNeeded ? app.available_tts_ref_voice_names : _settings.tts_voice_prompt_names
                        onActivated: (index) => {
                            if (mntInCombo.refVoiceNeeded)
                                app.set_active_tts_for_in_mnt_ref_voice_idx(index)
                            else
                                _settings.tts_active_voice_prompt_for_in_mnt_idx = index
                        }
                        currentIndex: mntInCombo.refVoiceNeeded ? app.active_tts_for_in_mnt_ref_voice_idx : _settings.tts_active_voice_prompt_for_in_mnt_idx
                    }
                    frame {
                        rightInset: grid.verticalMode ? appWin.padding : 0
                        rightPadding: grid.verticalMode ? appWin.padding + 3 : 3
                    }
                    buttonToolTip: root.showStt ? (qsTr("Listen") + " (Ctrl+Alt+Shift+L)") : qsTr("Read")
                    button {
                        enabled: root.showStt ? mntInCombo.second._enabled && !mntInCombo.second.off :
                                                mntInCombo.second._enabled && !mntInCombo.second.off && app.note.length !== 0 &&
                                                (!app.tts_for_in_mnt_ref_voice_needed || app.available_tts_ref_voice_names.length !== 0) &&
                                                (!app.tts_for_in_mnt_ref_prompt_needed || _settings.tts_voice_prompts.length !== 0)
                        onClicked: {
                            if (!root.showStt) return
                            if (_settings.speech_mode !== Settings.SpeechManual &&
                                    app.state === DsnoteApp.StateIdle &&
                                    app.task_state === DsnoteApp.TaskStateIdle)
                                app.listen_mnt()
                        }
                        onReleased: {
                            if (!root.showStt) return
                            if (app.state === DsnoteApp.StateListeningManual || _settings.speech_mode === Settings.SpeechManual)
                                app.stop_listen()
                        }
                        onPressed: {
                            if (!root.showStt) return
                            if (_settings.speech_mode === Settings.SpeechManual &&
                                    app.state === DsnoteApp.StateIdle &&
                                    app.task_state === DsnoteApp.TaskStateIdle) {
                                app.listen_mnt()
                            }
                        }

                        action: Action {
                            text: root.showStt ? qsTr("Listen") : qsTr("Read")
                            shortcut: root.showStt ? "Ctrl+Alt+Shift+L" : "Ctrl+Alt+Shift+R"
                            onTriggered: {
                                if (root.showStt) return
                                app.play_speech_translator(false)
                            }
                        }
                    }
                    button2ToolTip: qsTr("Toggle %1/%2").arg("<i>" + qsTr("Read") + "</i>").arg("<i>" + qsTr("Listen") + "</i>")
                    button2 {
                        icon.name: "swap-panels-symbolic"
                        display: AbstractButton.IconOnly
                        action: Action {
                            text: qsTr("Toggle %1/%2").arg("<i>" + qsTr("Read") + "</i>").arg("<i>" + qsTr("Listen") + "</i>")
                            onTriggered: {
                                switch (_settings.ui_translator_layout) {
                                    case Settings.UiTranslatorLayoutInStt:
                                        _settings.ui_translator_layout = Settings.UiTranslatorLayoutInBoth
                                        break
                                    case Settings.UiTranslatorLayoutInTts:
                                    case Settings.UiTranslatorLayoutInBoth:
                                        _settings.ui_translator_layout = Settings.UiTranslatorLayoutInStt
                                        break
                                }
                            }
                        }
                    }
                }
            }
        }

        GridLayout {
            columns: grid.verticalMode ? 4 : 1
            Layout.alignment: Qt.AlignCenter

            Button {
                text: qsTr("Translate")
                display: grid.verticalMode ? AbstractButton.TextBesideIcon : AbstractButton.IconOnly
                Layout.alignment: Qt.AlignCenter
                ToolTip.delay: Qt.styleHints.mousePressAndHoldInterval
                ToolTip.visible: hovered
                ToolTip.text: qsTr("Translate") + " (Ctrl+Alt+Shift+T)"
                hoverEnabled: true
                action: Action {
                    enabled: app.mnt_configured && app.state === DsnoteApp.StateIdle && !_settings.translate_when_typing && app.note.length !== 0
                    icon.name: grid.verticalMode ? "go-down-symbolic" : "go-next-symbolic"
                    text: qsTr("Translate")
                    shortcut: "Ctrl+Alt+Shift+T"
                    onTriggered: app.translate()
                }
            }

            ToolSeparator {
                orientation: grid.verticalMode ? Qt.Vertical : Qt.Horizontal
            }

            Button {
                display: AbstractButton.IconOnly
                Layout.alignment: Qt.AlignCenter
                ToolTip.delay: Qt.styleHints.mousePressAndHoldInterval
                ToolTip.visible: hovered
                ToolTip.text: qsTr("Replace the note with translated text and switch languages.") + " (Ctrl+Alt+Shift+O)"
                hoverEnabled: true
                action: Action {
                    enabled: app.mnt_configured && app.state === DsnoteApp.StateIdle
                    icon.name: "media-playlist-repeat-symbolic"
                    text: qsTr("Switch languages")
                    shortcut: "Ctrl+Alt+Shift+O"
                    onTriggered: app.switch_translated_text()
                }
            }

            Button {
                text: qsTr("Add")
                display: AbstractButton.IconOnly
                icon.name: grid.verticalMode ? "go-up-symbolic" : "go-previous-symbolic"
                Layout.alignment: Qt.AlignCenter
                enabled: app.translated_text.length !== 0
                ToolTip.delay: Qt.styleHints.mousePressAndHoldInterval
                ToolTip.visible: hovered
                ToolTip.text: qsTr("Add the translated text to the note.")
                hoverEnabled: true

                onClicked: {
                    if (app.note.length === 0) app.switch_translated_text()
                    else app.update_note(app.translated_text, false)
                }
            }
        }

        ColumnLayout {
            id: mntOutColumn

            Layout.preferredHeight: mntInColumn.implicitHeight
            Layout.preferredWidth: mntInColumn.implicitWidth

            Frame {
                Layout.fillHeight: true
                Layout.fillWidth: true
                background: Item {}
                bottomPadding: 0
                rightPadding: appWin.padding
                topPadding: 0
                leftPadding: grid.verticalMode ? appWin.padding : 0

                ScrollTextArea {
                    id: _translatedNoteTextArea

                    name: qsTr("Translated text")
                    _enabled: !root.readOnly && app.mnt_configured && app.translated_text.length !== 0
                    anchors.fill: parent
                    textColor: {
                        var c = appWin.appTextColor
                        return Qt.rgba(c.r, c.g, c.b, 0.8)
                    }
                    canClear: false
                    canUndo: false
                    canRedo: false
                    canPaste: false
                    canReadSelected: mntOutCombo.second.button.enabled
                    canReadAll: canReadSelected
                    canPinyin: app.feature_pinyin && app.active_mnt_out_lang === "zh"
                    textArea {
                        text: app.translated_text
                        onTextChanged: {
                            app.translated_text = root.translatedNoteTextArea.textArea.text
                        }
                    }
                    onCopyClicked: app.copy_translation_to_clipboard()
                    onReadSelectedClicked: {
                        app.play_speech_translator_selected(start, end, true)
                    }
                    onPinyinClicked: {
                        app.pinyin_hanzi_toggle_translate()
                    }
                }

                PlaceholderLabel {
                    enabled: !app.mnt_configured
                    text: root.placeholderText
                    color: appWin.appTextColor
                }
            }

            DuoComboButton {
                id: mntOutCombo

                readonly property bool refVoiceNeeded: app.tts_for_out_mnt_ref_voice_needed && app.available_tts_ref_voice_names.length !== 0
                readonly property bool refPromptNeeded: app.tts_for_out_mnt_ref_prompt_needed && _settings.tts_voice_prompts.length !== 0

                Layout.fillWidth: true
                verticalMode: width < appWin.height
                first {
                    enabled: app.mnt_configured && app.state === DsnoteApp.StateIdle
                    comboToolTip: qsTr("Pick the language to translate into.")
                    comboPlaceholderText: qsTr("No Translator model")
                    comboPrefWidth: root._mntComboSize
                    comboFillWidth: false
                    showBorder: false
                    combo {
                        model: app.available_mnt_out_langs
                        onActivated: (index) => app.set_active_mnt_out_lang_idx(index)
                        currentIndex: app.active_mnt_out_lang_idx
                    }
                    frame {
                        leftPadding: grid.verticalMode ? appWin.padding : 0
                    }
                }
                second {
                    icon.name: "text-speak-symbolic"
                    active: app.task_state === DsnoteApp.TaskStateSpeechPlaying && app.current_tts_mnt_out
                    _enabled: app.mnt_configured && app.tts_configured &&
                             app.state === DsnoteApp.StateIdle
                    comboToolTip: mntOutCombo.second.combo2RedBorder ?
                                      qsTr("This model requires a voice profile.") + " " +
                                      qsTr("Create one in %1 menu").arg("<i>" + qsTr("Voice profiles") + "</i>") :
                                      qsTr("Text to Speech model for language to translate into.")
                    comboPlaceholderText: qsTr("No Text to Speech model")
                    combo2PlaceholderText: qsTr("No voice profile")
                    combo2ToolTip: qsTr("Voice profile")
                    comboFillWidth: true
                    comboRedBorder: !mntOutCombo.second.off && ((app.tts_for_out_mnt_ref_voice_needed && app.available_tts_ref_voice_names.length === 0) ||
                                                               (app.tts_for_out_mnt_ref_prompt_needed && _settings.tts_voice_prompts.length === 0))
                    combo {
                        model: app.available_tts_models_for_out_mnt
                        enabled: mntOutCombo.second._enabled &&
                                 !mntOutCombo.second.off &&
                                 app.state === DsnoteApp.StateIdle
                        onActivated: (index) => app.set_active_tts_model_for_out_mnt_idx(index)
                        currentIndex: app.active_tts_model_for_out_mnt_idx
                    }
                    combo2 {
                        visible: mntOutCombo.refVoiceNeeded || mntOutCombo.refPromptNeeded
                        enabled: mntOutCombo.second._enabled &&
                                 !mntOutCombo.second.off &&
                                 app.state === DsnoteApp.StateIdle
                        model: mntOutCombo.refVoiceNeeded ? app.available_tts_ref_voice_names :
                                                           _settings.tts_voice_prompt_names
                        onActivated: (index) => {
                            if (mntOutCombo.refVoiceNeeded)
                                app.set_active_tts_for_out_mnt_ref_voice_idx(index)
                            else
                                _settings.tts_active_voice_prompt_for_out_mnt_idx = index
                        }
                        currentIndex:
                            mntOutCombo.refVoiceNeeded ?
                                app.active_tts_for_out_mnt_ref_voice_idx :
                                _settings.tts_active_voice_prompt_for_out_mnt_idx
                    }
                    frame {
                        leftPadding: grid.verticalMode || !mntOutCombo.verticalMode ? appWin.padding : 0
                        leftInset: grid.verticalMode || !mntOutCombo.verticalMode ? appWin.padding : 0
                    }
                    buttonToolTip: qsTr("Read") + " (Ctrl+Alt+Shift+R)"
                    button {
                        enabled: mntOutCombo.second._enabled &&
                                 !mntOutCombo.second.off &&
                                 app.translated_text.length !== 0 &&
                                 app.state !== DsnoteApp.StateTranslating &&
                                 (!app.tts_for_out_mnt_ref_voice_needed || app.available_tts_ref_voice_names.length !== 0) &&
                                 (!app.tts_for_out_mnt_ref_prompt_needed || _settings.tts_voice_prompts.length !== 0)
                        action: Action {
                            text: qsTr("Read")
                            onTriggered: app.play_speech_translator(true)
                        }
                    }
                }
            }
        }
    }

    Frame {
        visible: app.mnt_configured
        Layout.alignment: Qt.AlignHCenter
        background: Item {}
        bottomPadding: 0
        topPadding: 0
        rightPadding: appWin.padding
        leftPadding: appWin.padding

        GridLayout {
            columns: (translateSwitch.implicitWidth + cleanSwitch.implicitWidth + echoSwitch.implicitWidth + 2 * columnSpacing) > appWin.width ? 1 : 3

            columnSpacing: appWin.padding
            rowSpacing: appWin.padding

            Switch {
                id: translateSwitch

                enabled: app.state === DsnoteApp.StateIdle
                text: qsTr("Translate as you type")
                checked: _settings.translate_when_typing
                onClicked: {
                    _settings.translate_when_typing = !_settings.translate_when_typing
                }
            }

            Switch {
                id: cleanSwitch

                Layout.alignment: Qt.AlignCenter
                enabled: app.state === DsnoteApp.StateIdle &&
                         _settings.mnt_text_format !== Settings.TextFormatSubRip
                text: qsTr("Clean up the text")
                checked: _settings.mnt_clean_text
                onClicked: {
                    _settings.mnt_clean_text = !_settings.mnt_clean_text
                }

                ToolTip.delay: Qt.styleHints.mousePressAndHoldInterval
                ToolTip.visible: hovered
                ToolTip.text: qsTr("Remove duplicate whitespaces and extra line breaks in the text before translation.") + " " +
                              qsTr("If the input text is incorrectly formatted, this option may improve the translation quality.")
                hoverEnabled: true
            }

            Switch {
                id: echoSwitch

                Layout.alignment: Qt.AlignCenter
                enabled: app.state === DsnoteApp.StateIdle
                text: qsTranslate("SettingsPage", "Echo translation")
                checked: _settings.mnt_echo
                onClicked: {
                    _settings.mnt_echo = !_settings.mnt_echo
                }

                ToolTip.delay: Qt.styleHints.mousePressAndHoldInterval
                ToolTip.visible: hovered
                ToolTip.text: qsTranslate("SettingsPage", "When text is inserted using Speech to Text (%1 button), it is translated to the chosen language and immediately read aloud using the selected Text to Speech model.")
                     .arg("<i>" + qsTranslate("SettingsPage", "Listen") + "</i>")
                hoverEnabled: true
            }
        }
    }
}
