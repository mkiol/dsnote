/* Copyright (C) 2024-2026 Michal Kosciesza <michal@mkiol.net>
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs as Dialogs
import QtQuick.Layouts

import org.mkiol.dsnote.Settings 1.0

ColumnLayout {
    id: root

    property bool verticalMode: parent ? parent.verticalMode : false
    // property bool has_audio_sources: app.audio_sources.length > 1

    function clamp(val, min, max) {
        return Math.min(Math.max(val, min), max);
    }

    ComboBoxForm {
        // visible: speechToTextTab.has_audio_sources
        label.text: qsTranslate("SettingsPage", "Audio input device")
        toolTip: qsTranslate("SettingsPage", "Select preferred audio input device.")
        comboBox {
            currentIndex: app.audio_source_idx
            model: app.audio_sources
            onActivated: (index) => {
                app.audio_source_idx = index
            }
        }
    }

    // TipMessage {
    //     indends: 1
    //     visible: !speechToTextTab.has_audio_sources
    //     text: qsTranslate("SettingsPage", "No audio source could be found.") + " " +
    //           qsTranslate("SettingsPage", "Make sure the microphone is properly connected.")
    // }

    ComboBoxForm {
        // visible: speechToTextTab.has_audio_sources
        label.text: qsTranslate("SettingsPage", "Listening mode")
        toolTip: "<i>" + qsTranslate("SettingsPage", "One sentence") + "</i>" + " — " + qsTranslate("SettingsPage", "Clicking on the %1 button starts listening, which ends when the first sentence is recognized.")
                 .arg("<i>" + qsTranslate("SettingsPage", "Listen") + "</i>") + "<br/>" +
                 "<i>" + qsTranslate("SettingsPage", "Press and hold") + "</i>" + " — " + qsTranslate("SettingsPage", "Pressing and holding the %1 button enables listening. When you stop holding, listening will turn off.")
                 .arg("<i>" + qsTranslate("SettingsPage", "Listen") + "</i>") + "<br/>" +
                 "<i>" + qsTranslate("SettingsPage", "Always on") + "</i>" + " — " + qsTranslate("SettingsPage", "After clicking on the %1 button, listening is always turn on.")
                 .arg("<i>" + qsTranslate("SettingsPage", "Listen") + "</i>")
        comboBox {
            currentIndex: {
                if (_settings.speech_mode === Settings.SpeechSingleSentence) return 0
                if (_settings.speech_mode === Settings.SpeechAutomatic) return 2
                return 1
            }
            model: [
                qsTranslate("SettingsPage", "One sentence"),
                qsTranslate("SettingsPage", "Press and hold"),
                qsTranslate("SettingsPage", "Always on")
            ]
            onActivated: (index) => {
                if (index === 0) {
                    _settings.speech_mode = Settings.SpeechSingleSentence
                } else if (index === 2) {
                    _settings.speech_mode = Settings.SpeechAutomatic
                } else {
                    _settings.speech_mode = Settings.SpeechManual
                }
            }
        }
    }

    CheckBoxSetting {
        id: puncCheckBox

        visible: app.feature_punctuator
        optionName: "restore_punctuation"
        text: qsTranslate("SettingsPage", "Restore punctuation")
        toolTipText: qsTranslate("SettingsPage", "Enable advanced punctuation restoration after speech recognition. To make it work, " +
                           "make sure you have enabled %1 model for your language.")
                      .arg("<i>" + qsTranslate("SettingsPage", "Punctuation") + "</i>") + " " +
                     qsTranslate("SettingsPage", "When this option is enabled model initialization takes much longer and memory usage is much higher.") + " " +
                     qsTranslate("SettingsPage", "This option only works with models that do not natively support punctuation.")
    }

    TipMessage {
        indends: 1
        visible: app.feature_punctuator &&
                 _settings.restore_punctuation &&
                 !app.ttt_punctuation_configured
        text: qsTranslate("SettingsPage", "To make %1 work, download %2 model.")
              .arg("<i>" + qsTranslate("SettingsPage", "Restore punctuation") + "</i>").arg("<i>" + qsTranslate("SettingsPage", "Punctuation") + "</i>")
    }

    CheckBoxSetting {
        optionName: "stt_echo"
        text: qsTranslate("SettingsPage", "Echo mode")
        toolTipText: qsTranslate("SettingsPage", "After processing, the decoded text will be immediately read out using the currently set Text to Speech model.") + " " +
                     qsTranslate("SettingsPage", "To read translated text, enable the %1 option in Translator settings.").arg("<i>" + qsTranslate("SettingsPage", "Echo translation") + "</i>") + " " +
                     qsTranslate("SettingsPage", "When both options are on, %1 takes precedence.").arg("<i>" + qsTranslate("SettingsPage", "Echo translation") + "</i>")
    }

    CheckBoxSetting {
        optionName: "stt_use_note_as_prompt"
        text: qsTranslate("SettingsPage", "Use note as context")
        toolTipText: qsTranslate("SettingsPage", "Use an existing note as the initial context in decoding.") + " " +
                     qsTranslate("SettingsPage", "This option only works with %1, %2 and %3 models.")
                     .arg("<i>WhisperCpp</i>")
                     .arg("<i>FasterWhisper</i>")
                     .arg("<i>Qwen3-ASR</i>")
    }

    CheckBoxSetting {
        optionName: "stt_clear_mic_audio_when_decoding"
        text: qsTranslate("SettingsPage", "Pause listening while processing")
        toolTipText: qsTranslate("SettingsPage", "Temporarily pause listening for the duration of audio processing.") + " " +
                     qsTranslate("SettingsPage", "This option can be useful when %1 is %2.")
                        .arg("<i>" + qsTranslate("SettingsPage", "Listening mode") + "</i>")
                        .arg("<i>" + qsTranslate("SettingsPage", "Always on") + "</i>")
    }

    CheckBoxSetting {
        optionName: "stt_play_beep"
        text: qsTranslate("SettingsPage", "Play tone when starting and stopping listening")
        toolTipText: qsTranslate("SettingsPage", "Play an audible tone when starting and stopping listening.")
    }

    CheckBoxSetting {
        optionName: "stt_insert_stats"
        text: qsTranslate("SettingsPage", "Insert statistics")
        toolTipText: qsTranslate("SettingsPage", "Inserts processing related information to the text, such as processing time and audio length.") + " " +
                     qsTranslate("SettingsPage", "This option can be useful for comparing the performance of different models, engines and their parameters.") + " " +
                     qsTranslate("SettingsPage", "This option does not work with all engines.")
    }

    CheckBoxSetting {
        optionName: "stt_pinyin"
        text: qsTranslate("SettingsPage", "Use Pinyin")
        toolTipText: qsTranslate("SettingsPage", "When transcribing Chinese, use Pinyin instead of Chinese characters.")
    }

    SectionLabel {
        text: qsTranslate("SettingsPage", "Subtitles")
    }

    SpinBoxForm {
        label.text: qsTranslate("SettingsPage", "Minimum segment duration")
        toolTip: qsTranslate("SettingsPage", "Set the minimum duration (in seconds) of the subtitle segment.") + " " +
                 qsTranslate("SettingsPage", "This option only works with %1 and %2 models.").arg("<i>DeepSpeech/Coqui</i>").arg("<i>Vosk</i>")
        spinBox {
            from: 1
            to: 60
            stepSize: 1
            value: _settings.sub_min_segment_dur
            onValueChanged: {
                _settings.sub_min_segment_dur = spinBox.value;
            }
        }
    }

    CheckBox {
        checked: _settings.sub_break_lines
        text: qsTranslate("SettingsPage", "Break text lines")
        onCheckedChanged: {
            _settings.sub_break_lines = checked
        }
    }

    SpinBoxForm {
        indends: 1
        visible: _settings.sub_break_lines
        label.text: qsTranslate("SettingsPage", "Minimum line length")
        spinBox {
            from: 1
            to: 1000
            stepSize: 1
            value: _settings.sub_min_line_length
            onValueChanged: {
                _settings.sub_min_line_length = spinBox.value;
                if (_settings.sub_max_line_length < spinBox.value)
                    _settings.sub_max_line_length = spinBox.value
            }
        }
    }

    SpinBoxForm {
        indends: 1
        visible: _settings.sub_break_lines
        label.text: qsTranslate("SettingsPage", "Maximum line length")
        spinBox {
            from: 1
            to: 1000
            stepSize: 1
            value: _settings.sub_max_line_length
            onValueChanged: {
                _settings.sub_max_line_length = spinBox.value;
                if (_settings.sub_min_line_length > spinBox.value)
                    _settings.sub_min_line_length = spinBox.value;
            }
        }
    }

    SectionLabel {
        text: qsTranslate("SettingsPage", "Inline timestamp settings")
    }

    TextFieldForm {
        label.text: qsTranslate("SettingsPage", "Template")
        compact: true
        textField {
            text: _settings.inline_timestamp_template
            readOnly: true
        }
        button {
            text: qsTranslate("SettingsPage", "Edit")
            onClicked: inlineTimestampDialog.open()
        }
    }

    SpinBoxForm {
        label.text: qsTranslate("SettingsPage", "Timestamp interval")
        toolTip: qsTranslate("SettingsPage", "Minimum seconds between timestamps.")
        spinBox {
            from: 5
            to: 3600
            stepSize: 5
            value: _settings.inline_timestamp_min_interval
            editable: true
            textFromValue: function(value) { return value + " s" }
            valueFromText: function(text) { return parseInt(text) }
            onValueModified: {
                _settings.inline_timestamp_min_interval = value
            }
        }
    }

    Dialog {
        id: inlineTimestampDialog

        modal: true
        title: qsTranslate("SettingsPage", "Edit Timestamp Template")
        parent: Overlay.overlay
        anchors.centerIn: parent
        width: Math.min(450, parent.width - 40)
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        standardButtons: Dialog.Ok | Dialog.Cancel

        onAccepted: {
            var newText = templateEditField.text.trim()
            if (newText === "") newText = "[{mm}:{ss}] {text}"
            _settings.inline_timestamp_template = newText
        }

        onOpened: {
            templateEditField.text = _settings.inline_timestamp_template
            templateEditField.forceActiveFocus()
            templateEditField.selectAll()
        }

        ColumnLayout {
            width: parent.width
            spacing: 12

            TextField {
                id: templateEditField
                Layout.fillWidth: true
                placeholderText: "[{hh}:{mm}:{ss}] {text}"
                selectByMouse: true
                color: appWin.appTextColor
            }

            Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                font.pixelSize: appWin.textFontSize * 0.9
                textFormat: Text.RichText
                text: qsTranslate("SettingsPage", "Available tokens:<br><b>{hh}</b> (hours), <b>{mm}</b> (minutes), <b>{ss}</b> (seconds), <b>{text}</b> (transcribed text)")
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: appWin.appTextColor
                opacity: 0.5
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Label {
                    text: qsTranslate("SettingsPage", "Presets:")
                    opacity: 0.8
                }

                Button {
                    text: qsTranslate("SettingsPage", "Standard")
                    onClicked: templateEditField.text = "[{hh}:{mm}:{ss}] {text}"
                }

                Button {
                    text: qsTranslate("SettingsPage", "Short")
                    onClicked: templateEditField.text = "[{mm}:{ss}] {text}"
                }
            }
        }
    }

    BusyIndicator {
        visible: app.busy && !sttEnginesBar.visible
        running: visible
    }

    SectionLabel {
        text: qsTranslate("SettingsPage", "Engine options")
        visible: sttEnginesBar.visible
    }

    TabBar {
        id: sttEnginesBar

        Layout.fillWidth: true
        Layout.leftMargin: 1
        Layout.rightMargin: 1
        currentIndex: {
            var idx = _settings.settings_stt_engine_idx
            // Qwen3-ASR tab has only hardware acceleration options
            var qwen3asr_enable = app.feature_qwen3asr_stt && app.feature_qwen3asr_gpu
            if (idx === 0) {
                if (app.feature_whispercpp_stt) {
                    return 0;
                }
                if (app.feature_fasterwhisper_stt) {
                    return 1
                }
                if (app.feature_parakeet_stt) {
                    return 2
                }
                if (qwen3asr_enable) {
                    return 3
                }
            } else if (idx === 1) {
                if (app.feature_fasterwhisper_stt) {
                    return 1
                }
                if (app.feature_whispercpp_stt) {
                    return 0;
                }
                if (app.feature_parakeet_stt) {
                    return 2
                }
                if (qwen3asr_enable) {
                    return 3
                }
            } else if (idx === 2) {
                if (app.feature_parakeet_stt) {
                    return 2
                }
                if (app.feature_fasterwhisper_stt) {
                    return 1
                }
                if (app.feature_whispercpp_stt) {
                    return 0;
                }
                if (qwen3asr_enable) {
                    return 3
                }
            } else if (idx === 3) {
                if (qwen3asr_enable) {
                    return 3
                }
                if (app.feature_parakeet_stt) {
                    return 2
                }
                if (app.feature_fasterwhisper_stt) {
                    return 1
                }
                if (app.feature_whispercpp_stt) {
                    return 0;
                }
            }
            return -1
        }
        onCurrentIndexChanged: _settings.settings_stt_engine_idx = currentIndex
        visible: app.feature_whispercpp_stt || app.feature_fasterwhisper_stt ||  app.feature_parakeet_stt ||
                 (app.feature_qwen3asr_stt && app.feature_qwen3asr_gpu)

        TabButton {
            enabled: app.feature_whispercpp_stt
            text: "WhisperCpp"
            width: implicitWidth
        }

        TabButton {
            enabled: app.feature_fasterwhisper_stt
            text: "FasterWhisper"
            width: implicitWidth
        }

        TabButton {
            enabled: app.feature_parakeet_stt
            text: "Parakeet"
            width: implicitWidth
        }

        TabButton {
            enabled: app.feature_qwen3asr_stt && app.feature_qwen3asr_gpu
            text: "Qwen3-ASR"
            width: implicitWidth
        }

        Accessible.name: qsTranslate("SettingsPage", "Engine options")
    }

    StackLayout {
        property alias verticalMode: root.verticalMode

        Layout.fillWidth: true
        Layout.topMargin: appWin.padding
        currentIndex: sttEnginesBar.currentIndex
        visible: sttEnginesBar.visible

        Loader {
            active: app.feature_whispercpp_stt
            sourceComponent: Component {
                ColumnLayout {
                    id: whispercppTab

                    Connections {
                        target: _settings
                        function onWhisper_changed() {
                            whispercppThreadsSpinBox.spinBox.value = _settings.whisper_cpu_threads < 1 ? 1 : _settings.whisper_cpu_threads > 32 ? 32 : _settings.whisper_cpu_threads
                            whispercppBeamSpinBox.spinBox.value = _settings.whisper_beam_search < 1 ? 1 : _settings.whisper_beam_search > 100 ? 100 : _settings.whisper_beam_search
                            whispercppContextSizeSpinBox.spinBox.value = _settings.whisper_audioctx_size_value
                            whispercppTemperatureSpinBox.spinBox.value = _settings.whisper_temperature
                        }
                    }

                    ComboBoxForm {
                        label.text: qsTranslate("SettingsPage", "Profile")
                        toolTip: qsTranslate("SettingsPage", "Profiles allow you to change the processing parameters in the engine.") + " " +
                                 qsTranslate("SettingsPage", "You can set the parameters to get the fastest processing (%1) or the highest accuracy (%2).")
                        .arg("<i>" + qsTranslate("SettingsPage", "Best performance") + "</i>")
                        .arg("<i>" + qsTranslate("SettingsPage", "Best quality") + "</i>") + " " +
                        qsTranslate("SettingsPage", "If you want to manually set individual engine parameters, select %1.")
                        .arg("<i>" + qsTranslate("SettingsPage", "Custom") + "</i>")
                        comboBox {
                            currentIndex: {
                                switch(_settings.whisper_profile) {
                                case Settings.EngineProfilePerformance: return 0
                                case Settings.EngineProfileQuality: return 1
                                case Settings.EngineProfileCustom: return 2
                                }
                                return 0
                            }
                            model: [
                                qsTranslate("SettingsPage", "Best performance"),
                                qsTranslate("SettingsPage", "Best quality"),
                                qsTranslate("SettingsPage", "Custom")
                            ]
                            onActivated: (index) => {
                                             if (index === 0) {
                                                 _settings.whisper_profile = Settings.EngineProfilePerformance
                                             } else if (index === 1) {
                                                 _settings.whisper_profile = Settings.EngineProfileQuality
                                             } else if (index === 2) {
                                                 _settings.whisper_profile = Settings.EngineProfileCustom
                                             } else {
                                                 _settings.whisper_profile = Settings.EngineProfilePerformance
                                             }
                                         }
                        }
                    }

                    SpinBoxForm {
                        id: whispercppThreadsSpinBox

                        visible: _settings.whisper_profile === Settings.EngineProfileCustom
                        label.text: qsTranslate("SettingsPage", "Number of simultaneous threads")
                        toolTip: qsTranslate("SettingsPage", "Set the maximum number of simultaneous CPU threads.") + " " +
                                 qsTranslate("SettingsPage", "A higher value does not necessarily speed up decoding.")
                        spinBox {
                            from: 0
                            to: 32
                            stepSize: 1
                            value: _settings.whisper_cpu_threads < 1 ? 1 : _settings.whisper_cpu_threads > 32 ? 32 : _settings.whisper_cpu_threads
                            textFromValue: function(value) { return value.toString() }
                            valueFromText: function(text) { return parseInt(text) }
                            onValueChanged: {
                                _settings.whisper_cpu_threads = spinBox.value;
                            }
                        }
                        button {
                            icon.name: "edit-reset-symbolic"
                            display: root.verticalMode ? AbstractButton.TextBesideIcon : AbstractButton.IconOnly
                            text: qsTranslate("SettingsPage", "Reset")
                            onClicked: _settings.reset_whisper_cpu_threads()
                        }
                    }

                    SpinBoxForm {
                        id: whispercppBeamSpinBox

                        visible: _settings.whisper_profile === Settings.EngineProfileCustom
                        label.text: qsTranslate("SettingsPage", "Beam search width")
                        toolTip: qsTranslate("SettingsPage", "A higher value may improve quality, but decoding time may also increase.")
                        spinBox {
                            from: 0
                            to: 100
                            stepSize: 1
                            value: _settings.whisper_beam_search < 1 ? 1 : _settings.whisper_beam_search > 100 ? 100 : _settings.whisper_beam_search
                            textFromValue: function(value) { return value.toString() }
                            valueFromText: function(text) { return parseInt(text) }
                            onValueChanged: {
                                _settings.whisper_beam_search = spinBox.value;
                            }
                        }
                        button {
                            icon.name: "edit-reset-symbolic"
                            display: root.verticalMode ? AbstractButton.TextBesideIcon : AbstractButton.IconOnly
                            text: qsTranslate("SettingsPage", "Reset")
                            onClicked: _settings.reset_whisper_beam_search()
                        }
                    }

                    ComboBoxForm {
                        id: whispercppContextSizeComboBox

                        visible: _settings.whisper_profile === Settings.EngineProfileCustom
                        label.text: qsTranslate("SettingsPage", "Audio context size")
                        toolTip: qsTranslate("SettingsPage", "When %1 is set, the size is adjusted dynamically for each audio chunk.").arg("<i>" + qsTranslate("SettingsPage", "Dynamic") + "</i>") + " " +
                                 qsTranslate("SettingsPage", "When %1 is set, the default fixed size is used.").arg("<i>" + qsTranslate("SettingsPage", "Default") + "</i>") + " " +
                                 qsTranslate("SettingsPage", "To define a custom size, use the %1 option.").arg("<i>" + qsTranslate("SettingsPage", "Custom") + "</i>") + " " +
                                 qsTranslate("SettingsPage", "A smaller value speeds up decoding, but can have a negative impact on accuracy.")
                        comboBox {
                            currentIndex: {
                                switch(_settings.whisper_audioctx_size) {
                                case Settings.OptionAuto: return 0
                                case Settings.OptionDefault: return 1
                                case Settings.OptionCustom: return 2
                                }
                                return 0
                            }
                            model: [
                                qsTranslate("SettingsPage", "Dynamic"),
                                qsTranslate("SettingsPage", "Default"),
                                qsTranslate("SettingsPage", "Custom")
                            ]
                            onActivated: (index) => {
                                             if (index === 0) {
                                                 _settings.whisper_audioctx_size = Settings.OptionAuto
                                             } else if (index === 1) {
                                                 _settings.whisper_audioctx_size = Settings.OptionDefault
                                             } else if (index === 2) {
                                                 _settings.whisper_audioctx_size = Settings.OptionCustom
                                             }
                                         }
                        }
                        button {
                            icon.name: "edit-reset-symbolic"
                            display: root.verticalMode ? AbstractButton.TextBesideIcon : AbstractButton.IconOnly
                            text: qsTranslate("SettingsPage", "Reset")
                            onClicked: {
                                _settings.reset_whisper_audioctx_size()
                                _settings.reset_whisper_audioctx_size_value()
                            }
                        }
                    }

                    SpinBoxForm {
                        id: whispercppContextSizeSpinBox

                        indends: 1
                        visible: _settings.whisper_profile === Settings.EngineProfileCustom &&
                                 _settings.whisper_audioctx_size === Settings.OptionCustom
                        label.text: qsTranslate("SettingsPage", "Size")
                        spinBox {
                            from: 1
                            to: 3000
                            stepSize: 1
                            value: _settings.whisper_audioctx_size_value
                            onValueChanged: {
                                _settings.whisper_audioctx_size_value = spinBox.value;
                            }
                        }
                        button {
                            icon.name: "edit-reset-symbolic"
                            display: root.verticalMode ? AbstractButton.TextBesideIcon : AbstractButton.IconOnly
                            text: qsTranslate("SettingsPage", "Reset")
                            onClicked: _settings.reset_whisper_audioctx_size_value()
                        }
                        toolTip: qsTranslate("SettingsPage", "A smaller value speeds up decoding, but can have a negative impact on accuracy.")
                    }

                    SpinBoxForm {
                        id: whispercppTemperatureSpinBox

                        visible: _settings.whisper_profile === Settings.EngineProfileCustom
                        label.text: qsTranslate("SettingsPage", "Temperature")
                        spinBox {
                            from: 0
                            to: 10
                            stepSize: 1
                            value: _settings.whisper_temperature
                            textFromValue: function(value) { return (value / 10).toFixed(1).toString() }
                            valueFromText: function(text) { return root.clamp(Math.floor(parseFloat(text) * 10), 0, 10) }
                            onValueChanged: {
                                _settings.whisper_temperature = spinBox.value;
                            }
                        }
                        button {
                            icon.name: "edit-reset-symbolic"
                            display: root.verticalMode ? AbstractButton.TextBesideIcon : AbstractButton.IconOnly
                            text: qsTranslate("SettingsPage", "Reset")
                            onClicked: _settings.reset_whisper_temperature()
                        }
                        toolTip: qsTranslate("SettingsPage", "With a higher value the model produces more diverse, creative, and sometimes unpredictable outputs.")
                    }

                    CheckBox {
                        id: whispercppFlashAttnCheckBox

                        visible: _settings.whisper_profile === Settings.EngineProfileCustom
                        checked: _settings.whisper_gpu_flash_attn
                        text: qsTranslate("SettingsPage", "Use Flash Attention")
                        onCheckedChanged: {
                            _settings.whisper_gpu_flash_attn = checked
                        }

                        ToolTip.delay: Qt.styleHints.mousePressAndHoldInterval
                        ToolTip.visible: hovered
                        ToolTip.text: qsTranslate("SettingsPage", "Flash Attention may reduce the time of decoding when using GPU acceleration.") + " " +
                                      qsTranslate("SettingsPage", "Disable this option if you observe problems.")
                        hoverEnabled: true
                    }

                    CheckBox {
                        id: whispercppAutolangSupCheckBox

                        checked: _settings.whisper_autolang_with_sup
                        text: qsTranslate("SettingsPage", "Use %1 model for automatic language detection").arg("<i>Tiny</i>")
                        onCheckedChanged: {
                            _settings.whisper_autolang_with_sup = checked
                        }

                        ToolTip.delay: Qt.styleHints.mousePressAndHoldInterval
                        ToolTip.visible: hovered
                        ToolTip.text: qsTranslate("SettingsPage", "In automatic language detection, the %1 model is used instead of the selected model.").arg("<i>Tiny</i>") + " " +
                                      qsTranslate("SettingsPage", "This reduces processing time, but the automatically detected language may be incorrect.")
                        hoverEnabled: true
                    }

                    GpuComboBox {
                        id: whispercppGpuComboBox

                        visible: _settings.hw_accel_supported() && app.feature_whispercpp_gpu
                        devices: _settings.whisper_gpu_devices
                        device_index: _settings.whisper_gpu_device_idx
                        use_gpu: _settings.whisper_use_gpu
                        onUse_gpuChanged: _settings.whisper_use_gpu = use_gpu
                        onDevice_indexChanged: _settings.whisper_gpu_device_idx = device_index
                    }

                    Item {
                        Layout.fillHeight: true
                    }
                }
            }
        }
        Loader {
            active: app.feature_fasterwhisper_stt
            sourceComponent: Component {
                ColumnLayout {
                    id: fasterwhisperTab

                    Connections {
                        target: _settings

                        function onFasterwhisper_changed() {
                            fasterwhisperThreadsSpinBox.spinBox.value = _settings.fasterwhisper_cpu_threads < 1 ? 1 : _settings.fasterwhisper_cpu_threads > 32 ? 32 : _settings.fasterwhisper_cpu_threads
                            fasterwhisperBeamSpinBox.spinBox.value = _settings.fasterwhisper_beam_search < 1 ? 1 : _settings.fasterwhisper_beam_search > 100 ? 100 : _settings.fasterwhisper_beam_search
                            fasterwhisperTemperatureSpinBox.spinBox.value = _settings.fasterwhisper_temperature
                            fasterwhisperRepetitionPenaltySpinBox.spinBox.value = _settings.fasterwhisper_repetition_penalty
                        }
                    }

                    ComboBoxForm {
                        label.text: qsTranslate("SettingsPage", "Profile")
                        toolTip: qsTranslate("SettingsPage", "Profiles allow you to change the processing parameters in the engine.") + " " +
                                 qsTranslate("SettingsPage", "You can set the parameters to get the fastest processing (%1) or the highest accuracy (%2).")
                        .arg("<i>" + qsTranslate("SettingsPage", "Best performance") + "</i>")
                        .arg("<i>" + qsTranslate("SettingsPage", "Best quality") + "</i>") + " " +
                        qsTranslate("SettingsPage", "If you want to manually set individual engine parameters, select %1.")
                        .arg("<i>" + qsTranslate("SettingsPage", "Custom") + "</i>")
                        comboBox {
                            currentIndex: {
                                switch(_settings.fasterwhisper_profile) {
                                case Settings.EngineProfilePerformance: return 0
                                case Settings.EngineProfileQuality: return 1
                                case Settings.EngineProfileCustom: return 2
                                }
                                return 0
                            }
                            model: [
                                qsTranslate("SettingsPage", "Best performance"),
                                qsTranslate("SettingsPage", "Best quality"),
                                qsTranslate("SettingsPage", "Custom")
                            ]
                            onActivated: (index) => {
                                             if (index === 0) {
                                                 _settings.fasterwhisper_profile = Settings.EngineProfilePerformance
                                             } else if (index === 1) {
                                                 _settings.fasterwhisper_profile = Settings.EngineProfileQuality
                                             } else if (index === 2) {
                                                 _settings.fasterwhisper_profile = Settings.EngineProfileCustom
                                             } else {
                                                 _settings.fasterwhisper_profile = Settings.EngineProfilePerformance
                                             }
                                         }
                        }
                    }

                    SpinBoxForm {
                        id: fasterwhisperThreadsSpinBox

                        visible: _settings.fasterwhisper_profile === Settings.EngineProfileCustom
                        label.text: qsTranslate("SettingsPage", "Number of simultaneous threads")
                        toolTip: qsTranslate("SettingsPage", "Set the maximum number of simultaneous CPU threads.") + " " +
                                 qsTranslate("SettingsPage", "A higher value does not necessarily speed up decoding.")
                        spinBox {
                            from: 0
                            to: 32
                            stepSize: 1
                            value: _settings.fasterwhisper_cpu_threads < 1 ? 1 : _settings.fasterwhisper_cpu_threads > 32 ? 32 : _settings.fasterwhisper_cpu_threads
                            textFromValue: function(value) { return value.toString() }
                            valueFromText: function(text) { return parseInt(text) }
                            onValueChanged: {
                                _settings.fasterwhisper_cpu_threads = spinBox.value;
                            }
                        }
                        button {
                            icon.name: "edit-reset-symbolic"
                            display: root.verticalMode ? AbstractButton.TextBesideIcon : AbstractButton.IconOnly
                            text: qsTranslate("SettingsPage", "Reset")
                            onClicked: _settings.reset_fasterwhisper_cpu_threads()
                        }
                    }

                    SpinBoxForm {
                        id: fasterwhisperBeamSpinBox

                        visible: _settings.fasterwhisper_profile === Settings.EngineProfileCustom
                        label.text: qsTranslate("SettingsPage", "Beam search width")
                        toolTip: qsTranslate("SettingsPage", "A higher value may improve quality, but decoding time may also increase.")
                        spinBox {
                            from: 0
                            to: 100
                            stepSize: 1
                            value: _settings.fasterwhisper_beam_search < 1 ? 1 : _settings.fasterwhisper_beam_search > 100 ? 100 : _settings.fasterwhisper_beam_search
                            textFromValue: function(value) { return value.toString() }
                            valueFromText: function(text) { return parseInt(text) }
                            onValueChanged: {
                                _settings.fasterwhisper_beam_search = spinBox.value;
                            }
                        }
                        button {
                            icon.name: "edit-reset-symbolic"
                            display: root.verticalMode ? AbstractButton.TextBesideIcon : AbstractButton.IconOnly
                            text: qsTranslate("SettingsPage", "Reset")
                            onClicked: _settings.reset_fasterwhisper_beam_search()
                        }

                    }

                    SpinBoxForm {
                        id: fasterwhisperTemperatureSpinBox

                        visible: _settings.fasterwhisper_profile === Settings.EngineProfileCustom
                        label.text: qsTranslate("SettingsPage", "Temperature")
                        spinBox {
                            from: 0
                            to: 10
                            stepSize: 1
                            value: _settings.fasterwhisper_temperature
                            textFromValue: function(value) { return (value / 10).toFixed(1).toString() }
                            valueFromText: function(text) { return root.clamp(Math.floor(parseFloat(text) * 10), 0, 10) }
                            onValueChanged: {
                                _settings.fasterwhisper_temperature = spinBox.value;
                            }
                        }
                        button {
                            icon.name: "edit-reset-symbolic"
                            display: root.verticalMode ? AbstractButton.TextBesideIcon : AbstractButton.IconOnly
                            text: qsTranslate("SettingsPage", "Reset")
                            onClicked: _settings.reset_fasterwhisper_temperature()
                        }
                        toolTip: qsTranslate("SettingsPage", "With a higher value the model produces more diverse, creative, and sometimes unpredictable outputs.")
                    }


                    SpinBoxForm {
                        id: fasterwhisperRepetitionPenaltySpinBox

                        visible: _settings.fasterwhisper_profile === Settings.EngineProfileCustom
                        label.text: qsTranslate("SettingsPage", "Repetition Penalty")
                        spinBox {
                            from: 0
                            to: 20
                            stepSize: 1
                            value: _settings.fasterwhisper_repetition_penalty
                            textFromValue: function(value) { return (value / 10).toFixed(1).toString() }
                            valueFromText: function(text) { return root.clamp(Math.floor(parseFloat(text) * 10), 0, 20) }
                            onValueChanged: {
                                _settings.fasterwhisper_repetition_penalty = spinBox.value;
                            }
                        }
                        button {
                            icon.name: "edit-reset-symbolic"
                            display: root.verticalMode ? AbstractButton.TextBesideIcon : AbstractButton.IconOnly
                            text: qsTranslate("SettingsPage", "Reset")
                            onClicked: _settings.reset_fasterwhisper_repetition_penalty()
                        }
                        toolTip: qsTranslate("SettingsPage", "A higher value makes model less likely to repeat the same content.")
                    }

                    CheckBox {
                        id: fasterwhisperFlashAttnCheckBox

                        visible: _settings.fasterwhisper_profile === Settings.EngineProfileCustom
                        checked: _settings.fasterwhisper_gpu_flash_attn
                        text: qsTranslate("SettingsPage", "Use Flash Attention")
                        onCheckedChanged: {
                            _settings.fasterwhisper_gpu_flash_attn = checked
                        }

                        ToolTip.delay: Qt.styleHints.mousePressAndHoldInterval
                        ToolTip.visible: hovered
                        ToolTip.text: qsTranslate("SettingsPage", "Flash Attention may reduce the time of decoding when using GPU acceleration.") + " " +
                                      qsTranslate("SettingsPage", "Disable this option if you observe problems.")
                        hoverEnabled: true
                    }

                    ComboBoxForm {
                        label.text: "Compute-Type"
                        comboBox {
                            currentIndex: {
                                switch(_settings.fasterwhisper_compute_type) {
                                case "int8": return 1
                                case "int8_float32": return 2
                                case "int8_float16": return 3
                                case "int8_bfloat16": return 4
                                case "int16": return 5
                                case "float16": return 6
                                case "bfloat16": return 7
                                case "float32": return 8
                                }
                                return 0
                            }
                            model: [
                                qsTranslate("SettingsPage", "Default"),
                                "int8",
                                "int8_float32",
                                "int8_float16",
                                "int8_bfloat16",
                                "int16",
                                "float16",
                                "bfloat16",
                                "float32"
                            ]
                            onActivated: (index) => {
                                var type = ""
                                switch(index) {
                                case 1: type = "int8"; break
                                case 2: type = "int8_float32"; break
                                case 3: type = "int8_float16"; break
                                case 4: type = "int8_bfloat16"; break
                                case 5: type = "int16"; break
                                case 6: type = "float16"; break
                                case 7: type = "bfloat16"; break
                                case 8: type = "float32"; break
                                }
                                _settings.fasterwhisper_compute_type = type
                            }
                        }
                    }

                    GpuComboBox {
                        id: fasterwhisperGpuComboBox

                        visible: _settings.hw_accel_supported() && app.feature_fasterwhisper_gpu
                        devices: _settings.fasterwhisper_gpu_devices
                        device_index: _settings.fasterwhisper_gpu_device_idx
                        use_gpu: _settings.fasterwhisper_use_gpu
                        onUse_gpuChanged: _settings.fasterwhisper_use_gpu = use_gpu
                        onDevice_indexChanged: _settings.fasterwhisper_gpu_device_idx = device_index
                    }

                    Item {
                        Layout.fillHeight: true
                    }
                }
            }
        }
        Loader {
            active: app.feature_parakeet_stt
            sourceComponent: Component {
                ColumnLayout {
                    id: parakeetTab

                    Connections {
                        target: _settings
                        function onParakeet_changed() {
                            parakeetThreadsSpinBox.spinBox.value = _settings.parakeet_cpu_threads < 1 ? 1 : _settings.parakeet_cpu_threads > 32 ? 32 : _settings.parakeet_cpu_threads
                        }
                    }

                    ComboBoxForm {
                        label.text: qsTranslate("SettingsPage", "Profile")
                        toolTip: qsTranslate("SettingsPage", "Profiles allow you to change the processing parameters in the engine.") + " " +
                                 qsTranslate("SettingsPage", "You can set the parameters to get the fastest processing (%1) or the highest accuracy (%2).")
                        .arg("<i>" + qsTranslate("SettingsPage", "Best performance") + "</i>")
                        .arg("<i>" + qsTranslate("SettingsPage", "Best quality") + "</i>") + " " +
                        qsTranslate("SettingsPage", "If you want to manually set individual engine parameters, select %1.")
                        .arg("<i>" + qsTranslate("SettingsPage", "Custom") + "</i>")
                        comboBox {
                            currentIndex: {
                                switch(_settings.parakeet_profile) {
                                case Settings.EngineProfilePerformance: return 0
                                case Settings.EngineProfileQuality: return 1
                                case Settings.EngineProfileCustom: return 2
                                }
                                return 0
                            }
                            model: [
                                qsTranslate("SettingsPage", "Best performance"),
                                qsTranslate("SettingsPage", "Best quality"),
                                qsTranslate("SettingsPage", "Custom")
                            ]
                            onActivated: (index) => {
                                if (index === 0) {
                                    _settings.parakeet_profile = Settings.EngineProfilePerformance
                                } else if (index === 1) {
                                    _settings.parakeet_profile = Settings.EngineProfileQuality
                                } else if (index === 2) {
                                    _settings.parakeet_profile = Settings.EngineProfileCustom
                                } else {
                                    _settings.parakeet_profile = Settings.EngineProfilePerformance
                                }
                            }
                        }
                    }

                    SpinBoxForm {
                        id: parakeetThreadsSpinBox

                        visible: _settings.parakeet_profile === Settings.EngineProfileCustom
                        label.text: qsTranslate("SettingsPage", "Number of simultaneous threads")
                        toolTip: qsTranslate("SettingsPage", "Set the maximum number of simultaneous CPU threads.") + " " +
                                 qsTranslate("SettingsPage", "A higher value does not necessarily speed up decoding.")
                        spinBox {
                            from: 0
                            to: 32
                            stepSize: 1
                            value: _settings.parakeet_cpu_threads < 1 ? 1 : _settings.parakeet_cpu_threads > 32 ? 32 : _settings.parakeet_cpu_threads
                            textFromValue: function(value) { return value.toString() }
                            valueFromText: function(text) { return parseInt(text) }
                            onValueChanged: {
                                _settings.parakeet_cpu_threads = spinBox.value;
                            }
                        }
                        button {
                            icon.name: "edit-reset-symbolic"
                            display: root.verticalMode ? AbstractButton.TextBesideIcon : AbstractButton.IconOnly
                            text: qsTranslate("SettingsPage", "Reset")
                            onClicked: _settings.reset_parakeet_cpu_threads()
                        }
                    }

                    GpuComboBox {
                        id: parakeetGpuComboBox

                        visible: _settings.hw_accel_supported() && app.feature_parakeet_gpu
                        devices: _settings.parakeet_gpu_devices
                        device_index: _settings.parakeet_gpu_device_idx
                        use_gpu: _settings.parakeet_use_gpu
                        onUse_gpuChanged: _settings.parakeet_use_gpu = use_gpu
                        onDevice_indexChanged: _settings.parakeet_gpu_device_idx = device_index
                    }

                    Item {
                        Layout.fillHeight: true
                    }
                }
            }
        }
        Loader {
            active: app.feature_qwen3asr_stt && app.feature_qwen3asr_gpu
            sourceComponent: Component {
                ColumnLayout {
                    id: qwen3asrTab

                    GpuComboBox {
                        id: qwen3asrGpuComboBox

                        devices: _settings.qwen3asr_gpu_devices
                        device_index: _settings.qwen3asr_gpu_device_idx
                        use_gpu: _settings.qwen3asr_use_gpu
                        onUse_gpuChanged: _settings.qwen3asr_use_gpu = use_gpu
                        onDevice_indexChanged: _settings.qwen3asr_gpu_device_idx = device_index
                    }

                    Item {
                        Layout.fillHeight: true
                    }
                }
            }
        }
    }

    Item {
        Layout.fillHeight: true
    }
}
