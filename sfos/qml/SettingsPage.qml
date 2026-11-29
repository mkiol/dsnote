/* Copyright (C) 2021-2026 Michal Kosciesza <michal@mkiol.net>
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

import QtQuick 2.0
import Sailfish.Silica 1.0

import harbour.dsnote.Settings 1.0

Page {
    id: root

    allowedOrientations: Orientation.All

    SilicaFlickable {
        id: flick
        anchors.fill: parent
        contentHeight: column.height

        Column {
            id: column

            width: root.width
            spacing: Theme.paddingMedium

            PageHeader {
                title: qsTr("Settings")
            }

            ExpandingSectionGroup {
                ExpandingSection {
                    title: qsTr("User Interface")

                    content.sourceComponent: Column {
                        TextSwitch {
                            checked: _settings.keep_last_note
                            automaticCheck: false
                            text: qsTr("Remember the last note")
                            description: qsTr("The note will be saved automatically, so when you restart the app, your last note will always be available.")
                            onClicked: {
                                _settings.keep_last_note = !_settings.keep_last_note
                            }
                        }

                        ComboBox {
                            label: qsTr("Language")
                            currentIndex: _settings.translate_ui ? 0 : 1
                            menu: ContextMenu {
                                MenuItem { text: qsTr("Auto") }
                                MenuItem { text: qsTr("English") }
                            }
                            onCurrentIndexChanged: {
                                _settings.translate_ui = (currentIndex === 0 ? true : false)
                            }
                        }

                        ComboBox {
                            label: qsTr("File import action")
                            currentIndex: {
                                if (_settings.file_import_action === Settings.FileImportActionAsk) return 0
                                if (_settings.file_import_action === Settings.FileImportActionAppend) return 1
                                if (_settings.file_import_action === Settings.FileImportActionReplace) return 2
                                return 0
                            }
                            menu: ContextMenu {
                                MenuItem { text: qsTr("Ask whether to add or replace") }
                                MenuItem { text: qsTr("Add to an existing note") }
                                MenuItem { text: qsTr("Replace an existing note") }
                            }
                            onCurrentIndexChanged: {
                                if (currentIndex === 1) {
                                    _settings.file_import_action = Settings.FileImportActionAppend
                                } else if (currentIndex === 2) {
                                    _settings.file_import_action = Settings.FileImportActionReplace
                                } else {
                                    _settings.file_import_action = Settings.FileImportActionAsk
                                }
                            }
                            description: qsTr("The action when importing a note from a file. You can add imported text to an existing note or replace an existing note.")
                        }

                        ComboBox {
                            label: qsTr("Text appending mode")
                            currentIndex: {
                                if (_settings.insert_mode === Settings.InsertInLine) return 0
                                if (_settings.insert_mode === Settings.InsertNewLine) return 1
                                if (_settings.insert_mode === Settings.InsertAfterEmptyLine) return 2
                                if (_settings.insert_mode === Settings.InsertReplace) return 3
                                return 1
                            }
                            menu: ContextMenu {
                                MenuItem { text: qsTr("Add to last line") }
                                MenuItem { text: qsTr("Add after line break") }
                                MenuItem { text: qsTr("Add after empty line") }
                                MenuItem { text: qsTr("Replace an existing note") }
                            }
                            onCurrentIndexChanged: {
                                if (currentIndex === 0) {
                                    _settings.insert_mode = Settings.InsertInLine
                                } else if (currentIndex === 1) {
                                    _settings.insert_mode = Settings.InsertNewLine
                                } else if (currentIndex === 2) {
                                    _settings.insert_mode = Settings.InsertAfterEmptyLine
                                } else if (currentIndex === 3) {
                                    _settings.insert_mode = Settings.InsertReplace
                                } else {
                                    _settings.insert_mode = Settings.InsertNewLine
                                }
                            }
                            description: qsTr("Specifies where to add new text to a note.")
                        }

                        TextSwitch {
                            checked: _settings.subtitles_support
                            automaticCheck: false
                            text: qsTr("Subtitles and inline timestamps support")
                            description: qsTr("Enable support for subtitles and inline timestamps.") + " " +
                                         qsTr("When this option is enabled, options related to subtitles and inline timestamps are visible in the user interface.")
                            onClicked: {
                                _settings.subtitles_support = !_settings.subtitles_support
                            }
                        }

                        ComboBox {
                            label: qsTr("Keep content below camera cutout")
                            currentIndex: {
                                switch(_settings.ui_cutout_policy) {
                                    case Settings.UiCutoutPolicyAuto: return 0
                                    case Settings.UiCutoutPolicyNone: return 1
                                    case Settings.UiCutoutPolicyAvoid: return 2
                                }
                                return 0
                            }
                            menu: ContextMenu {
                                MenuItem { text: qsTr("Auto") }
                                MenuItem { text: qsTr("Don't add extra padding") }
                                MenuItem { text: qsTr("Add extra padding") }
                            }
                            onCurrentIndexChanged: {
                                if (currentIndex === 1) {
                                    _settings.ui_cutout_policy = Settings.UiCutoutPolicyNone
                                } else if (currentIndex === 2) {
                                    _settings.ui_cutout_policy = Settings.UiCutoutPolicyAvoid
                                } else {
                                    _settings.ui_cutout_policy = Settings.UiCutoutPolicyAuto
                                }
                            }
                            description: qsTr("Controls whether extra padding is added to keep content below the camera cutout (the notch at the top of the screen).")
                        }
                    }
                }

                ExpandingSection {
                    title: qsTr("Speech to Text")

                    content.sourceComponent: Column {
                        ComboBox {
                            label: qsTr("Listening mode")
                            currentIndex: {
                                if (_settings.speech_mode === Settings.SpeechSingleSentence) return 0
                                if (_settings.speech_mode === Settings.SpeechAutomatic) return 2
                                return 1
                            }
                            menu: ContextMenu {
                                MenuItem { text: qsTr("One sentence") }
                                MenuItem { text: qsTr("Press and hold") }
                                MenuItem { text: qsTr("Always on") }
                            }
                            onCurrentIndexChanged: {
                                if (currentIndex === 0) {
                                    _settings.speech_mode = Settings.SpeechSingleSentence
                                } else if (currentIndex === 2) {
                                    _settings.speech_mode = Settings.SpeechAutomatic
                                } else {
                                    _settings.speech_mode = Settings.SpeechManual
                                }
                            }
                            description: "<i>" + qsTr("One sentence") + "</i>" + " — " + qsTr("Clicking on the %1 button starts listening, which ends when the first sentence is recognized.")
                                            .arg("<i>" + qsTr("Listen") + "</i>") + "<br/>" +
                                         "<i>" + qsTr("Press and hold") + "</i>" + " — " + qsTr("Pressing and holding the %1 button enables listening. When you stop holding, listening will turn off.")
                                            .arg("<i>" + qsTr("Listen") + "</i>") + "<br/>" +
                                         "<i>" + qsTr("Always on") + "</i>" + " — " + qsTr("After clicking on the %1 button, listening is always turn on.")
                                            .arg("<i>" + qsTr("Listen") + "</i>")
                        }

                        ComboBox {
                            label: qsTr("Profile")
                            currentIndex: {
                                switch(_settings.whisper_profile) {
                                case Settings.EngineProfilePerformance: return 0
                                case Settings.EngineProfileQuality: return 1
                                }
                                return 0
                            }
                            menu: ContextMenu {
                                MenuItem { text: qsTr("Best performance") }
                                MenuItem { text: qsTr("Best quality") }
                            }
                            onCurrentIndexChanged: {
                                if (currentIndex === 0) {
                                    _settings.whisper_profile = Settings.EngineProfilePerformance
                                } else if (currentIndex === 1) {
                                    _settings.whisper_profile = Settings.EngineProfileQuality
                                } else {
                                    _settings.whisper_profile = Settings.EngineProfilePerformance
                                }
                            }
                            description: qsTr("Profiles allow you to change the processing parameters in the engine.") + " " +
                                         qsTr("You can set the parameters to get the fastest processing (%1) or the highest accuracy (%2).")
                                         .arg("<i>" + qsTr("Best performance") + "</i>")
                                         .arg("<i>" + qsTr("Best quality") + "</i>") + " " +
                                         qsTr("The option works only with %1 models.").arg("<i>WhisperCpp</i>")
                        }

                        TextSwitch {
                            checked: _settings.whisper_translate
                            automaticCheck: false
                            text: qsTr("Translate to English")
                            description: qsTr("Speech will be automatically translated into English.") + " " +
                                         qsTr("The option works only with %1 models.").arg("<i>WhisperCpp</i>")
                            onClicked: {
                                _settings.whisper_translate = !_settings.whisper_translate
                            }
                        }

                        TextSwitch {
                            checked: _settings.stt_echo
                            automaticCheck: false
                            text: qsTr("Echo mode")
                            onClicked: {
                                _settings.stt_echo = !_settings.stt_echo
                            }
                            description: qsTranslate("SettingsPage", "After processing, the decoded text will be immediately read out using the currently set Text to Speech model.") + " " +
                                         qsTranslate("SettingsPage", "To read translated text, enable the %1 option in Translator settings.").arg("<i>" + qsTranslate("SettingsPage", "Echo translation") + "</i>") + " " +
                                         qsTranslate("SettingsPage", "When both options are on, %1 takes precedence.").arg("<i>" + qsTranslate("SettingsPage", "Echo translation") + "</i>")
                        }

                        TextSwitch {
                            checked: _settings.stt_use_note_as_prompt
                            automaticCheck: false
                            text: qsTr("Use note as context")
                            onClicked: {
                                _settings.stt_use_note_as_prompt = !_settings.stt_use_note_as_prompt
                            }
                            description: qsTr("Use an existing note as the initial context in decoding.") + " " +
                                         qsTr("The option works only with %1 models.").arg("<i>WhisperCpp</i>")
                        }

                        TextSwitch {
                            checked: _settings.stt_clear_mic_audio_when_decoding
                            automaticCheck: false
                            text: qsTr("Pause listening while processing")
                            onClicked: {
                                _settings.stt_clear_mic_audio_when_decoding = !_settings.stt_clear_mic_audio_when_decoding
                            }
                            description: qsTr("Temporarily pause listening for the duration of audio processing.") + " " +
                                         qsTr("This option can be useful when %1 is %2.")
                                            .arg("<i>" + qsTr("Listening mode") + "</i>")
                                            .arg("<i>" + qsTr("Always on") + "</i>")
                        }

                        TextSwitch {
                            checked: _settings.stt_play_beep
                            automaticCheck: false
                            text: qsTr("Play tone when starting and stopping listening")
                            onClicked: {
                                _settings.stt_play_beep = !_settings.stt_play_beep
                            }
                            description: qsTr("Play an audible tone when starting and stopping listening.")
                        }

                        TextSwitch {
                            checked: _settings.stt_insert_stats
                            automaticCheck: false
                            text: qsTr("Insert statistics")
                            onClicked: {
                                _settings.stt_insert_stats = !_settings.stt_insert_stats
                            }
                            description: qsTr("Inserts processing related information to the text, such as processing time and audio length.") + " " +
                                         qsTr("This option can be useful for comparing the performance of different models, engines and their parameters.") + " " +
                                         qsTr("This option does not work with all engines.")
                        }

                        TextSwitch {
                            checked: _settings.stt_pinyin
                            automaticCheck: false
                            text: qsTr("Use Pinyin")
                            onClicked: {
                                _settings.stt_pinyin = !_settings.stt_pinyin
                            }
                            description: qsTr("When transcribing Chinese, use Pinyin instead of Chinese characters.")
                        }

//                        TextSwitch {
//                            checked: _settings.whisper_autolang_with_sup
//                            automaticCheck: false
//                            text: qsTr("Use %1 model for automatic language detection").arg("<i>Tiny</i>")
//                            onClicked: {
//                                _settings.whisper_autolang_with_sup = !_settings.whisper_autolang_with_sup
//                            }
//                            description: qsTr("In automatic language detection, the %1 model is used instead of the selected model.").arg("<i>Tiny</i>") + " " +
//                                         qsTr("This reduces processing time, but the automatically detected language may be incorrect.")
//                        }

//                        TextSwitch {
//                            visible: _settings.hw_accel_supported() && app.feature_whispercpp_gpu
//                            checked: _settings.whisper_use_gpu
//                            automaticCheck: false
//                            text: qsTr("Use hardware acceleration")
//                            onClicked: {
//                                _settings.whisper_use_gpu = !_settings.whisper_use_gpu
//                            }
//                            description: qsTr("If a suitable hardware accelerator (CPU or graphics card) is found in the system, it will be used to speed up processing.") + " " +
//                                         qsTr("Hardware acceleration significantly reduces the time of decoding.") + " " +
//                                         qsTr("Disable this option if you observe problems.")
//                        }

//                        PaddedLabel {
//                            visible: _settings.hw_accel_supported() && app.feature_whispercpp_gpu &&
//                                     _settings.whisper_use_gpu && _settings.whisper_gpu_devices.length <= 1
//                            font.pixelSize: Theme.fontSizeExtraSmall
//                            color: Theme.errorColor
//                            text: qsTr("A suitable hardware accelerator could not be found.")
//                        }

//                        ComboBox {
//                            label: qsTr("Hardware accelerator")
//                            visible: _settings.hw_accel_supported() && app.feature_whispercpp_gpu &&
//                                     _settings.whisper_use_gpu && _settings.whisper_gpu_devices.length > 1
//                            currentIndex: _settings.whisper_gpu_device_idx
//                            menu: ContextMenu {
//                                Repeater {
//                                    model: _settings.whisper_gpu_devices
//                                    MenuItem { text: modelData }
//                                }
//                            }
//                            onCurrentIndexChanged: {
//                                _settings.whisper_gpu_device_idx = currentIndex
//                            }
//                            description: qsTr("Select preferred hardware accelerator.")
//                        }

                        SectionHeader {
                            visible: _settings.subtitles_support
                            text: qsTr("Subtitles")
                        }

                        Slider {
                            id: subSegDurSlider

                            visible: _settings.subtitles_support
                            label: qsTr("Minimum segment duration")
                            opacity: enabled ? 1.0 : Theme.opacityLow
                            width: parent.width
                            minimumValue: 1
                            maximumValue: 60
                            stepSize: 1
                            value: _settings.sub_min_segment_dur
                            valueText: "" + value + " s"
                            onValueChanged: {
                                _settings.sub_min_segment_dur = subSegDurSlider.value;
                            }

                            Connections {
                                target: _settings
                                onSub_min_segment_durChanged: {
                                    subSegDurSlider.value = _settings.sub_min_segment_dur
                                }
                            }
                        }

                        PaddedLabel {
                            visible: _settings.subtitles_support
                            font.pixelSize: Theme.fontSizeExtraSmall
                            color: Theme.secondaryColor
                            text: qsTr("Set the minimum duration (in seconds) of the subtitle segment.") + " " +
                                  qsTr("This option only works with %1 and %2 models.").arg("<i>DeepSpeech/Coqui</i>").arg("<i>Vosk</i>")
                        }

                        TextSwitch {
                            visible: _settings.subtitles_support
                            checked: _settings.sub_break_lines
                            automaticCheck: false
                            text: qsTr("Break text lines")
                            onClicked: {
                                _settings.sub_break_lines = !_settings.sub_break_lines
                            }
                        }

                        Slider {
                            id: subMinLineSlider

                            visible: _settings.sub_break_lines && _settings.subtitles_support
                            label: qsTr("Minimum line length")
                            opacity: enabled ? 1.0 : Theme.opacityLow
                            width: parent.width
                            minimumValue: 1
                            maximumValue: 1000
                            stepSize: 1
                            value: _settings.sub_min_line_length
                            valueText: value
                            onValueChanged: {
                                _settings.sub_min_line_length = subMinLineSlider.value;
                                if (_settings.sub_max_line_length < subMinLineSlider.value)
                                    _settings.sub_max_line_length = subMinLineSlider.value
                            }

                            Connections {
                                target: _settings
                                onSub_min_line_lengthChanged: {
                                    subMinLineSlider.value = _settings.sub_min_line_length
                                }
                            }
                        }

                        Slider {
                            id: subMaxLineSlider

                            visible: _settings.sub_break_lines && _settings.subtitles_support
                            label: qsTr("Maximum line length")
                            opacity: enabled ? 1.0 : Theme.opacityLow
                            width: parent.width
                            minimumValue: 1
                            maximumValue: 1000
                            stepSize: 1
                            value: _settings.sub_max_line_length
                            valueText: value
                            onValueChanged: {
                                _settings.sub_max_line_length = subMaxLineSlider.value;
                                if (_settings.sub_min_line_length > subMaxLineSlider.value)
                                    _settings.sub_min_line_length = subMaxLineSlider.value;
                            }

                            Connections {
                                target: _settings
                                onSub_max_line_lengthChanged: {
                                    subMaxLineSlider.value = _settings.sub_max_line_length
                                }
                            }
                        }

                        SectionHeader {
                            visible: _settings.subtitles_support
                            text: qsTr("Inline timestamp")
                        }

                        Slider {
                            id: inlineIntervalSlider

                            visible: _settings.subtitles_support
                            label: qsTr("Timestamp interval")
                            opacity: enabled ? 1.0 : Theme.opacityLow
                            width: parent.width
                            minimumValue: 5
                            maximumValue: 3600
                            stepSize: 5
                            value: _settings.inline_timestamp_min_interval
                            valueText: value + " s"
                            onValueChanged: {
                                _settings.inline_timestamp_min_interval = value
                            }

                            Connections {
                                target: _settings
                                onInline_timestamp_min_intervalChanged: {
                                    inlineIntervalSlider.value = _settings.inline_timestamp_min_interval
                                }
                            }
                        }
                    }
                }

                ExpandingSection {
                    title: qsTr("Text to Speech")

                    content.sourceComponent: Column {
                        Slider {
                            id: speechSpeedSlider

                            opacity: enabled ? 1.0 : Theme.opacityLow
                            width: parent.width
                            minimumValue: 1
                            maximumValue: 20
                            stepSize: 1
                            handleVisible: true
                            label: qsTr("Speech speed")
                            value: _settings.speech_speed
                            valueText: "x " + (value / 10).toFixed(1)
                            onValueChanged: _settings.speech_speed = value

                            Connections {
                                target: _settings
                                onSpeech_speedChanged: {
                                    speechSpeedSlider.value = _settings.speech_speed
                                }
                            }
                        }

                        TextSwitch {
                            checked: _settings.diacritizer_enabled
                            automaticCheck: false
                            text: qsTr("Restore diacritics before speech synthesis")
                            description: qsTr("This works only for Arabic language.")
                            onClicked: {
                                _settings.diacritizer_enabled = !_settings.diacritizer_enabled
                            }
                        }

                        TextSwitch {
                            checked: _settings.tts_split_into_sentences
                            automaticCheck: false
                            text: qsTr("Split text into sentences")
                            description: qsTr("The text will be divided into sentences and speech synthesis for each sentence will be performed in parallel.") + " " +
                                         qsTr("This speeds up reading, but in some models the naturalness of speech may be reduced.")
                            onClicked: {
                                _settings.tts_split_into_sentences = !_settings.tts_split_into_sentences
                            }
                        }

                        TextSwitch {
                            checked: _settings.tts_use_engine_speed_control
                            automaticCheck: false
                            text: qsTr("Use engine speed control")
                            description: qsTr("If the TTS engine supports speed control, it will be used.") + " " +
                                         qsTr("When this option is disabled, speed manipulation takes place during audio post-processing.") + " " +
                                         qsTr("The actual speed after audio post-processing is much more predictable, but the naturalness of speech may be reduced.")
                            onClicked: {
                                _settings.tts_use_engine_speed_control = !_settings.tts_use_engine_speed_control
                            }
                        }

                        TextSwitch {
                            checked: _settings.tts_normalize_audio
                            automaticCheck: false
                            text: qsTr("Normalize audio")
                            description: qsTr("The volume of the audio will be normalized.") + " " +
                                         qsTr("The volume is normalized independently for each sentence, which can lead to unstable volume levels in different sentences.") + " " +
                                         qsTr("Disable this option if you observe this problem.")
                            onClicked: {
                                _settings.tts_normalize_audio = !_settings.tts_normalize_audio
                            }
                        }

                        Slider {
                            id: volumeSlider

                            visible: _settings.tts_normalize_audio
                            opacity: enabled ? 1.0 : Theme.opacityLow
                            width: parent.width
                            minimumValue: 1
                            maximumValue: 100
                            stepSize: 1
                            handleVisible: true
                            label: qsTr("Normalized volume")
                            value: _settings.tts_volume
                            valueText: value + "%"
                            onValueChanged: _settings.tts_volume = value

                            Connections {
                                target: _settings
                                onTts_volumeChanged: {
                                    volumeSlider.value = _settings.tts_volume
                                }
                            }
                        }

                        PaddedLabel {
                            visible: _settings.tts_normalize_audio
                            font.pixelSize: Theme.fontSizeExtraSmall
                            color: Theme.secondaryColor
                            text: qsTr("Adjusts final playback volume after normalization.") + " " + 
                                  qsTr("Set below 100% to reduce loudness.")
                        }

                        // TextSwitch {
                        //     checked: _settings.tts_pinyin
                        //     automaticCheck: false
                        //     text: qsTr("Enable Pinyin support")
                        //     onClicked: {
                        //         _settings.tts_pinyin = !_settings.tts_pinyin
                        //     }
                        //     description: qsTr("When generating Chinese speech, detect Pinyin in the input text and convert it into Chinese characters.")
                        // }

                        TextSwitch {
                            checked: _settings.tts_trim_trailing_silence
                            automaticCheck: false
                            text: qsTr("Insert custom pause between sentences")
                            onClicked: {
                                _settings.tts_trim_trailing_silence = !_settings.tts_trim_trailing_silence
                            }
                            description: qsTr("Override default TTS engine sentence pauses with a custom silence duration.") + " " +
                                         qsTr("This option has no effect when %1 is disabled.").arg("<i>" + qsTr("Split text into sentences" + "</i>"))
                        }

                        Slider {
                            id: ttsTrimTrailingSilenceSlider

                            visible: _settings.tts_trim_trailing_silence
                            opacity: enabled ? 1.0 : Theme.opacityLow
                            width: parent.width
                            minimumValue: 0
                            maximumValue: 10000
                            stepSize: 100
                            handleVisible: true
                            label: qsTr("Sentence pause duration")
                            value: _settings.tts_trailing_silence_dur_msec
                            valueText: value + " ms"
                            onValueChanged: _settings.tts_trailing_silence_dur_msec = value

                            Connections {
                                target: _settings
                                onSpeech_speedChanged: {
                                    speechSpeedSlider.value = _settings.tts_trailing_silence_dur_msec
                                }
                            }
                        }

                        SectionHeader {
                            visible: _settings.subtitles_support
                            text: qsTr("Subtitles")
                        }

                        ComboBox {
                            visible: _settings.subtitles_support
                            label: qsTr("Sync speech with timestamps")
                            currentIndex: {
                                if (_settings.tts_subtitles_sync === Settings.TtsSubtitleSyncOff) return 0
                                if (_settings.tts_subtitles_sync === Settings.TtsSubtitleSyncOnDontFit) return 1
                                if (_settings.tts_subtitles_sync === Settings.TtsSubtitleSyncOnFitOnlyIfLonger) return 2
                                if (_settings.tts_subtitles_sync === Settings.TtsSubtitleSyncOnAlwaysFit) return 3
                                return 1
                            }
                            menu: ContextMenu {
                                MenuItem { text: qsTr("Don't sync") }
                                MenuItem { text: qsTr("Sync but don't adjust speed") }
                                MenuItem { text: qsTr("Sync and increase speed to fit") }
                                MenuItem { text: qsTr("Sync and increase or decrease speed to fit") }
                            }
                            onCurrentIndexChanged: {
                                if (currentIndex === 1) {
                                    _settings.tts_subtitles_sync = Settings.TtsSubtitleSyncOnDontFit
                                } else if (currentIndex === 2) {
                                    _settings.tts_subtitles_sync = Settings.TtsSubtitleSyncOnFitOnlyIfLonger
                                } else if (currentIndex === 3) {
                                    _settings.tts_subtitles_sync = Settings.TtsSubtitleSyncOnAlwaysFit
                                } else {
                                    _settings.tts_subtitles_sync = Settings.TtsSubtitleSyncOff
                                }
                            }
                            description: "<i>" + qsTr("Don't sync") + "</i>" + " — " + qsTr("Subtitle timestamps are ignored when reading or exporting to a file.") + "<br/> " +
                                         "<i>" + qsTr("Sync but don't adjust speed") + "</i>" + " — " + qsTr("Speech is synchronized according to timestamps.") + "<br/> " +
                                         "<i>" + qsTr("Sync and increase speed to fit") + "</i>" + " — " + qsTr("Speech is synchronized according to timestamps. The speed is adjusted automatically so that the duration of the speech is never longer than the duration of the subtitle segment.")  + "<br/> " +
                                         "<i>" + qsTr("Sync and increase or decrease speed to fit") + "</i>" + " — " + qsTr("Speech is synchronized according to timestamps. The speed is adjusted automatically so that the duration of the speech is exactly the same as the duration of the subtitle segment.")
                        }

                        PaddedLabel {
                            visible: _settings.subtitles_support && (_settings.tts_subtitles_sync === Settings.TtsSubtitleSyncOnFitOnlyIfLonger ||
                                     _settings.tts_subtitles_sync === Settings.TtsSubtitleSyncOnAlwaysFit)
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.secondaryColor
                            text: qsTr("When SRT Subtitles text format is set, changing the speech speed is disabled because the speed will be adjusted automatically.")
                        }
                    }
                }

                ExpandingSection {
                    title: qsTr("Translator")

                    content.sourceComponent: Column {
                        TextSwitch {
                            checked: _settings.translate_when_typing
                            automaticCheck: false
                            text: qsTr("Translate as you type")
                            onClicked: {
                                _settings.translate_when_typing = !_settings.translate_when_typing
                            }
                        }

                        TextSwitch {
                            checked: _settings.mnt_clean_text
                            automaticCheck: false
                            text: qsTr("Clean up the text")
                            onClicked: {
                                _settings.mnt_clean_text = !_settings.mnt_clean_text
                            }
                            description: qsTr("Remove duplicate whitespaces and extra line breaks in the text before translation.") + " " +
                                         qsTr("If the input text is incorrectly formatted, this option may improve the translation quality.")
                        }

                        TextSwitch {
                            checked: _settings.mnt_echo
                            automaticCheck: false
                            text: qsTr("Echo translation")
                            onClicked: {
                                _settings.mnt_echo = !_settings.mnt_echo
                            }
                            description: qsTranslate("SettingsPage", "When text is inserted using Speech to Text (%1 button), it is translated to the chosen language and immediately read aloud using the selected Text to Speech model.")
                                        .arg("<i>" + qsTranslate("SettingsPage", "Listen") + "</i>") + " " +
                                        qsTranslate("SettingsPage", "This option works in Translator only. To echo text before translation, enable the %1 option in Speech to Text settings.")
                                        .arg("<i>" + qsTranslate("SettingsPage", "Echo mode") + "</i>") + " " +
                                        qsTranslate("SettingsPage", "When both options are on, %1 takes precedence.").arg("<i>" + qsTranslate("SettingsPage", "Echo translation") + "</i>")
                        }

                        ComboBox {
                            label: qsTr("Voice options in translator mode")
                            currentIndex: {
                                switch (_settings.ui_translator_layout) {
                                case Settings.UiTranslatorLayoutInTts: return 0
                                case Settings.UiTranslatorLayoutInStt: return 1
                                case Settings.UiTranslatorLayoutInBoth: return 2
                                }
                                return 0
                            }
                            menu: ContextMenu {
                                MenuItem { text: qsTr("Show %1 option").arg("<i>" + qsTr("Read") + "</i>") }
                                MenuItem { text: qsTr("Show %1 option").arg("<i>" + qsTr("Listen") + "</i>") }
                                MenuItem { text: qsTr("Show both options") }
                            }
                            onCurrentIndexChanged: {
                                if (currentIndex === 0) {
                                    _settings.ui_translator_layout = Settings.UiTranslatorLayoutInTts
                                } else if (currentIndex === 1) {
                                    _settings.ui_translator_layout = Settings.UiTranslatorLayoutInStt
                                } else if (currentIndex === 2) {
                                    _settings.ui_translator_layout = Settings.UiTranslatorLayoutInBoth
                                } else {
                                    _settings.ui_translator_layout = Settings.UiTranslatorLayoutInBoth
                                }
                            }
                            description: qsTr("Choose which voice options appear in translator mode.")
                        }

                        TextSwitch {
                            checked: _settings.mnt_pinyin
                            automaticCheck: false
                            text: qsTr("Translate to Pinyin")
                            onClicked: {
                                _settings.mnt_pinyin = !_settings.mnt_pinyin
                            }
                            description: qsTr("When translating into Chinese, use Pinyin instead of Chinese characters.")
                        }
                    }
                }

                ExpandingSection {
                    title: qsTr("Other")

                    content.sourceComponent: Column {
                        TextSwitch {
                            checked: _settings.import_extract_readable
                            automaticCheck: false
                            text: qsTr("When importing an HTML, extract only the readable text")
                            onClicked: {
                                _settings.keep_last_note = !_settings.keep_last_note
                            }
                        }

                        TextSwitch {
                            checked: _settings.cache_policy === Settings.CacheRemove
                            automaticCheck: false
                            text: qsTr("Clear cache on close")
                            description: qsTr("When closing, delete all cached audio files.")
                            onClicked: {
                                _settings.cache_policy =
                                        _settings.cache_policy === Settings.CacheRemove ?
                                            Settings.CacheNoRemove : Settings.CacheRemove
                            }
                        }

                        Button {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: qsTr("Clear cache")
                            onClicked: app.clear_cache()
                        }

                        TextSwitch {
                            checked: _settings.inactivity_reset
                            automaticCheck: false
                            text: qsTr("Unload model after inactivity")
                            description: qsTr("Automatically unload the model from memory after a period of inactivity.") + " " +
                                         qsTr("This frees up memory, but the model will need to reload the next time it's used.")
                            onClicked: {
                                _settings.inactivity_reset = !_settings.inactivity_reset
                            }
                        }

                        Button {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: qsTr("Unload all models")
                            onClicked: app.unload_models()
                        }

                        ItemBox {
                            title: qsTr("Location of language files")
                            value: _settings.models_dir_name
                            description: qsTr("Directory where language files are downloaded to and stored.")

                            menu: ContextMenu {
                                MenuItem {
                                    text: qsTr("Change")
                                    onClicked: {
                                        var obj = pageStack.push(Qt.resolvedUrl("DirPage.qml"), {path: _settings.models_dir});
                                        obj.accepted.connect(function() {
                                            _settings.models_dir = obj.selectedPath
                                        })
                                    }
                                }
                                MenuItem {
                                    text: qsTr("Set default")
                                    onClicked: {
                                        _settings.models_dir = ""
                                    }
                                }
                            }
                        }

                        Button {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: qsTr("Reset tips and hints")
                            onClicked: {
                                remorse.execute(qsTr("Resetting tips and hints"), function() { _settings.reset_hints() } )
                            }
                        }

                        TextSwitch {
                            automaticCheck: false
                            checked: _settings.logger_log_to_file
                            text: qsTr("Log to file")
                            description: qsTr("Writes diagnostic logs to a file.") + " " + 
                                         qsTr("Helps with troubleshooting.") + " " +
                                         qsTr("Logs are saved to: %1").arg(_settings.logger_file)
                            onClicked: {
                                _settings.logger_log_to_file = !_settings.logger_log_to_file
                            }
                        }
                    }
                }
            }
        }
    }

    RemorsePopup {
        id: remorse
    }

    VerticalScrollDecorator {
        flickable: flick
    }
}
