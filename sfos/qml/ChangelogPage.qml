/* Copyright (C) 2021-2026 Michal Kosciesza <michal@mkiol.net>
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

import QtQuick 2.0
import Sailfish.Silica 1.0

Page {
    id: root

    allowedOrientations: Orientation.All

    SilicaFlickable {
        id: flick
        anchors.fill: parent
        contentHeight: content.height

        Column {
            id: content

            width: root.width
            spacing: Theme.paddingLarge

            PageHeader {
                title: qsTr("Changes")
            }

            SectionHeader {
                text: qsTr("Version %1").arg("4.9.2")
            }

            LogItem {
                text: "<p>" + qsTr("General") + "</p>
                <ul>
                <li>Show missing models message if some of the model files are missing or outdated.
                    Users will see a notification indicating which models need to be re-downloaded.</li>
                <li>Fix: All models were disabled after changing directory for storing model files.
                    The application now correctly enables models after updating the model storage path.</li>
                </ul>
                <p>" + qsTr("User Interface") + "</p>
                <ul>
                <li>Updated Chinese translation</li>
                </ul>
                <p>" + qsTr("Speech to Text") + "</p>
                <ul>
                <li>Added new Parakeet TDT fine-tuned models, including <i>Parakeet Ultra</i>, which provides improved
                    transcription quality and faster inference.</li>
                <li>New supported languages in Whisper: Galician, Urdu</li>
                <li>Fix: The model was reloaded on every note change, delaying the start of transcoding.</li>
                </ul>
                <p>" + qsTr("Translator") + "</p>
                <ul>
                <li>New supported languages: Afrikaans, Belarusian, Basque, Galician, Marathi, Tagalog, Urdu, Uighur</li>
                </ul>"
            }

            SectionHeader {
                text: qsTr("Version %1").arg("4.9.1")
            }

            LogItem {
                text: "<p>" + qsTr("General") + "</p>
                <ul>
                <li>Pinyin support for the Chinese language. You can convert Chinese text from Hanzi to Pinyin and vice versa.
                    To switch between Pinyin and Hanzi, use the <i>Toggle Hanzi/Pinyin</i> button in the text area.
                    Option is visible only when Chinese model is active (either STT, TTS, or Translator).</li>
                <li>Unload model after inactivity option.
                    After a specified number of seconds of inactivity, the model will be unloaded to free up memory
                    (<i>Settings</i> &rarr; <i>Other</i> &rarr; <i>Unload model after inactivity</i>).</li>
                </ul>
                <p>" + qsTr("User Interface") + "</p>
                <ul>
                <li>Improvements for devices with camera cutout (the notch at the top of the screen).
                    Use setting option to add extra padding to keep content below camera cutout
                    (<i>Settings</i> &rarr; <i>User Interface</i> &rarr; <i>Keep content below camera cutout</i>).</li>
                <li>New Cover actions: Start listen and Pause read.</li>
                <li>Pull-down menu option to share a note</li>
                </ul>
                <p>" + qsTr("Speech to Text") + "</p>
                <ul>
                <li>Improved transcription performance in <i>WhisperCpp</i>.
                    The updated <i>WhisperCpp</i> engine reduces transcription time by 10%.
                    Additionally, WhisperCpp models now support also older ARM32 CPUs, such as those in the Jolla C1.</li>
                <li>Support for <i>Parakeet</i> TDT model. Parakeet TDT is NVIDIA multilingual STT model designed for high-throughput speech to text transcription.
                    The model automatically detects the language of the audio, therefore is enabled in <i>Auto detected</i> category.
                    Parakeet TDT is available for the following languages:
                    Bulgarian, Croatian, Czech, Danish, Dutch, English, Estonian, Finnish, French, German, Greek, Hungarian, Italian, Latvian, Lithuanian,
                    Maltese, Polish, Portuguese, Romanian, Slovak, Slovenian, Spanish, Swedish, Russian and Ukrainian.
                    This model offers an excellent balance of speed and quality.</li>
                <li>Pinyin support for Chinese language (<i>Settings</i> &rarr; <i>Speech to Text</i> &rarr; <i>Use pinyin</i>).
                    Enable this option to transcribe Chinese speech directly into Pinyin.
                    Pinyin is supported only for Simplified Chinese script.</li>
                <li>Better speech detection in noisy environments</li>
                <li>You can now dictate text in Translator mode using Speech to Text.</li>
                <li>Fixed dropped audio in <i>Always on</i> listening mode.
                    Some speech was lost when decoding of the previous sentence took too long.
                    Now everything you say is transcribed, even while long sentences are still being processed.</li>
                </ul>
                <p>" + qsTr("Text to Speech") + "</p>
                <ul>
                <li>Pinyin support for Chinese language.
                    If the text you enter is written in Pinyin, it will be internally converted to Chinese characters to ensure accurate speech synthesis.
                    Pinyin is supported only for Simplified Chinese script.</li>
                <li>An option to insert custom pause between sentences.
                    Override default TTS engine sentence pauses with a custom silence duration
                    (<i>Settings</i> &rarr; <i>Text to Speech</i> &rarr; <i>Insert custom pause between sentences</i>).</li>
                <li>Normalized volume option.
                    With this setting option you can adjusts final playback volume after normalization.
                    (<i>Settings</i> &rarr; <i>Text to Speech</i> &rarr; <i>Normalized volume</i>).</li>
                </ul>
                <p>" + qsTr("Translator") + "</p>
                <ul>
                <li>Pinyin support for Chinese language.
                    If the text you enter is written in Pinyin, the translator will recognize it and translate it correctly into the selected language.
                    In addition, you can force the use of Pinyin as the translation output (<i>Settings</i> &rarr; <i>Translator</i> &rarr; <i>Translate to Pinyin</i>).
                    Pinyin is supported only for Simplified Chinese script.</li>
                <li>Setting to choose whether the Read, Listen, or both options are available in translator mode.
                    Listen lets you dictate text directly using Speech to Text
                    (<i>Settings</i> &rarr; <i>Translator</i> &rarr; <i>Voice options in translator mode</i>).</li>
                <li>Echo mode in the Translator. When text is inserted using Speech to Text (<i>Listen</i> button), it is translated to the chosen language and immediately
                    read aloud using the selected Text to Speech model
                    (<i>Settings</i> &rarr; <i>Translator</i> &rarr; <i>Echo translation</i>).</li>
                </ul>
                <p>" + qsTr("Libraries") + "</p>
                <ul>
                <li>whisper.cpp update to version 1.9.1</li>
                <li>OpenBLAS update to version 0.3.33</li>
                </ul>"
            }

            SectionHeader {
                text: qsTr("Version %1").arg("4.9.0")
            }

            LogItem {
                text: "<p>" + qsTr("General") + "</p>
                <ul>
                <li>Fix: Python dependency blocked the installation on SFOS 5.1</li>
                </ul>
                <p>" + qsTr("Speech to Text") + "</p>
                <ul>
                <li>Inline timestamps in text output.
                A new output format is now available, displaying timestamps that show when each segment of text was recognized in the audio.
                To enable new format set <i>Text format</i> to <i>Inline timestamps</i>.
                You can also customize the timestamp interval and format in the settings.
                <i>Inline timestamps</i> option is available only when <i>Subtitles and inline timestamps support</i> is enabled in the settings.</li>
                </ul>
                <p>" + qsTr("Text to Speech") + "</p>
                <ul>
                <li>New RHVoice models for: Belarusian, Croatian, English, Romanian, Russian</li>
                <li>Updated RHVoice models for: Czech, Serbian, Spanish</li>
                <li>New Piper models for: Albanian, Bulgarian, Dutch, Greek, Hindi, Indonesian, Kurdish, Latvian, Polish, Swedish, Telugu, Ukrainian, Urdu</li>
                </ul>
                <p>" + qsTr("User Interface") + "</p>
                <ul>
                <li>Import a note from a URL. Use the <i>Import a note from URL</i> option in the main app toolbar to import text content from a link.
                    The URL must use HTTP or HTTPS. For HTML pages, you can choose to extract only the readable text or import the entire page.</li>
                <li>Setting option to force the English language in the user interface</li>
                <li>Switch between Notepad and Translator with a tab interface</li>
                <li><i>Speech Note</i> has been translated into Portuguese-Brazilian language.</li>
                </ul>"
            }

            SectionHeader {
                text: qsTr("Version %1").arg("4.8.4")
            }

            LogItem {
                text: "<p>" + qsTr("Translator") + "</p>
                <ul>
                <li>Updated models for: Catalan, Czech, German, Danish, Spanish, Persian, French, Icelandic, Italian, Korean, Dutch, Polish, Portuguese, Tamil, Ukrainian</li>
                <li>Fix: Translation models cannot be downloaded.</li>
                </ul>"
            }

            SectionHeader {
                text: qsTr("Version %1").arg("4.8.3")
            }

            LogItem {
                text: "<p>" + qsTr("Text to Speech") + "</p>
                <ul>
                <li>New <i>Piper</i> voices for Argentine Spanish, Hindi, Malayalam and Nepali</li>
                <li>Fix: Crash when the TTS engine generates a corrupted audio file</li>
                </ul>
                <p>" + qsTr("Speech to Text") + "</p>
                <ul>
                <li>New languages enabled in Whisper: Azerbaijani, Belarusian, Kannada, Malayalam, Tamil</li>
                </ul>"
            }

            SectionHeader {
                text: qsTr("Version %1").arg("4.8.1")
            }

            LogItem {
                text: "<p>" + qsTr("Translator") + "</p>
                <ul>
                <li>Fix: Model download error for Portuguese, Dutch, Persian, Norwegian and Icelandic languages.</li>
                <li>Updated models with improved accuracy: German to English, Dutch to English, English to Ukrainian,
                    English to Hungarian, English to Catalan, Catalan to English, English to Lithuanian, English to Latvian,
                    English to Slovenian, Slovenian to English, English to Slovak, English to Russian.</li>
                <li>New models: Azerbaijani to English, Belarusian to English, Bengali to English, Gujarati to English,
                    Hebrew to English, Hindi to English, Kannada to English, Malayalam to English, Malay to English,
                    Albanian to English, Tamil to English.</li>
                </ul>
                <p>" + qsTr("User Interface") + "</p>
                <ul>
                <li><i>Speech Note</i> has been translated into German language.</li>
                </ul>"
            }

            SectionHeader {
                text: qsTr("Version %1").arg("4.8.0")
            }

            LogItem {
                text: "<p>" + qsTr("User Interface") + "</p>
                <ul>
                <li><i>Speech Note</i> has been translated into Arabic, Chinese, Catalan, Spanish, Turkish and French-Canadian languages.</li>
                </ul>
                <p>" + qsTr("Speech to Text") + "</p>
                <ul>
                <li><i><a href='https://huggingface.co/KBLab'>KBLab Whisper</a></i> models for Swedish.
                    The National Library of Sweden has released fine-tuned STT models trained on its library collections.
                    The models have significantly improved accuracy compared to regular Whisper models.
                    Even \"Tiny\" model provides decent quality.</li>
                <li><i><a href='https://keyboard.futo.org/voice-input-models'>FUTO<a/></i> Whisper models.
                    New models used in the FUTO mobile keyboard app.</li>
                <li>Using an existing note as the initial context in decoding.
                    This has the potential to improve transcription quality and reduce \"hallucination\" problem.
                    If you observe a degradation in quality, turn off the <i>Use note as context</i> option.</li>
                <li>Option to pause listening while processing.
                    This option can be useful when <i>Listening mode</i> is <i>Always on</i>.
                    By default, listening continues even when a piece of audio data is being processed.
                    Using this option, you can temporarily pause listening for the duration of processing.</li>
                <li>Option to play an audible tone when starting and stopping listening</li>
                </ul>
                <p>" + qsTr("Text to Speech") + "</p>
                <ul>
                <li>S.A.M. TTS engine. S.A.M. is a small speech synthesizer designed for the Commodore 64.
                    It features a robotic voice that evokes a strong sense of nostalgia.
                    The S.A.M. voice is available in English only.</li>
                <li><i>Normalize audio</i> setting option.
                    Use this option to enable/disable audio volume normalization.
                    The volume is normalized independently for each sentence, which can lead to unstable volume levels in different sentences.
                    Disable this option if you observe this problem.</li>
                <li>New <i>Piper</i> voices for Dutch, Finnish, German and Luxembourgish</li>
                <li>New <i>RHVoice</i> voice for Spanish</li>
                <li>Updated <i>RHVoice</i> voice for Czech</li>
                </ul>
                <p>" + qsTr("Translator") + "</p>
                <ul>
                <li>New models: English to Chinese, English to Arabic, Arabic to English, English to Korean, English to Japanese</li>
                </ul>"
            }

            SectionHeader {
                text: qsTr("Version %1").arg("4.7.0")
            }

            LogItem {
                text: "<p>" + qsTr("General") + "</p>
                <ul>
                <li>New mode for replacing the current note instead of appending new text to it.
                    When the <i>Replace an existing note</i> option is set, whenever new text is added, it will replace the existing note.</li>
                </ul>
                <p>" + qsTr("User Interface") + "</p>
                <ul>
                <li><i>Speech Note</i> has been translated into Slovenian language.</li>
                </ul>
                <p>" + qsTr("Speech to Text") + "</p>
                <ul>
                <li>Settings option <i>Profile</i> which allows you to change <i>WhisperCpp</i> processing parameters.
                    There are two profiles to choose from: <i>Best Performance</i>, <i>Best Quality</i>.</li>
                <li>Echo mode. After processing, the decoded text will be immediately read out using the currently set Text to Speech model.
                    To enable, use the option in the settings (<i>Speech to Text</i> &rarr; <i>Echo mode</i>).</li>
                <li>Update the <i>whisper.cpp</i> library to version 1.7.1. This provides a 10% increase in STT speed with <i>WhisperCpp</i> models.</li>
                </ul>
                <p>" + qsTr("Text to Speech") + "</p>
                <ul>
                <li>New <i>Piper</i> voice for Latvian</li>
                </ul>
                <p>" + qsTr("Translator") + "</p>
                <ul>
                <li>New models: English to Finnish, English to Turkish, English to Swedish, Swedish to English,
                    English to Slovak, English to Indonesian, English to Romanian, English to Greek, Chinese to English</li>
                <li>Updated models: English to Catalan, English to Russian, English to Ukrainian, English to Czech</li>
                </ul>"
            }

            SectionHeader {
                text: qsTr("Version %1").arg("4.6.1")
            }

            LogItem {
                text: "<p>" + qsTr("User Interface") + "</p>
                <ul>
                <li>Swedish translation has been updated.</li>
                </ul>
                <p>" + qsTr("Translator") + "</p>
                <ul>
                <li>New models: English to Latvian, English to Danish, English to Croatian, English to Slovenian,
                    Indonesian to English, Romanian to English</li>
                <li>Updated models: English to Hungarian, Czech to English, Greek to English</li>
                </ul>"
            }

            SectionHeader {
                text: qsTr("Version %1").arg("4.6.0")
            }

            LogItem {
                text: "<p>" + qsTr("User Interface") + "</p>
                <ul>
                <li><i>Speech Note</i> has been translated into Norwegian language.</li>
                <li>Grouped models.
                    Models that provide multiple sub-models (for example, TTS models that provide different voices)
                    are shown in groups. This makes it easier to find models in the model browser.</li>
                <li>Option to enable/disable support for subtitles. Subtitle support is a niche functionality.
                    To simplify the user interface, the subtitle options is not visible by default.
                    To enable them, use the <i>Subtitles support</i> option in the settings.</li>
                </ul>
                <p>" + qsTr("Speech to Text") + "</p>
                <ul>
                <li>The name of the all Whisper models has been changed to <i>WhisperCpp</i> to better reflect the engine behind them.
                    Whisper is currently supported by the <i>WhisperCpp</i> engine, which is optimized for best performance.</li>
                <li>Automatic language detection in STT.
                    To automatically detect the language during STT, select one of the models that is in the <i>Auto detected</i>
                    category in the language list. STT with <i>Auto detected</i> models are slower than models with a defined language,
                    so if you know the language, it is recommended to use models for a specific language.</li>
                <li>Quicker decoding with <i>WhisperCpp</i>.
                    Optimization for short sentences has been added to <i>WhisperCpp</i> engine. With it, the speed of STT has doubled.</li>
                <li>Translate to English option for <i>WhisperCpp</i> models.
                    When enabled, speech is automatically translated into English.</li>
                <li>Option for inserting processing statistics.
                    New settings option allows inserting processing related information to the text after decoding,
                    such as processing time and audio length. This can be useful for comparing the performance of different models,
                    engines and their parameters. Option works only with <i>WhisperCpp</i> engine.
                </ul>
                <p>" + qsTr("Text to Speech") + "</p>
                <ul>
                <li>Welsh language. New language is enabled with <i>Piper</i> voice.</li>
                <li>New <i>Piper</i> voices for Spanish, Italian and English</li>
                <li>New <i>RHVoice</i> voices for Slovak and Croatian</li>
                </ul>
                <p>" + qsTr("Translator") + "</p>
                <ul>
                <li>New button for switching languages. <i>Switch languages</i> button have been placed is translated text area.</li>
                <li>New models: English to Lithuanian, Croatian to English, Latvian to English, Danish to English, Serbian to English,
                    Slovak to English, Bosnian to English, Vietnamese to English</li>
                <li>Updated models: Lithuanian to English, Slovenian to English, Russian to English, Ukrainian to English</li>
                </ul>"
            }

            SectionHeader {
                text: qsTr("Version %1").arg("4.5.0")
            }

            LogItem {
                text: "<p>" + qsTr("User Interface") + "</p>
                <ul>
                <li>Import subtitles in many formats and subtitles embedded into video file.
                    You can import and export subtitles in SRT, WebVTT and ASS formats.
                    If your video file contains one or many subtitle streams, you can import the selected subtitles into notepad.</li>
                <li>Unified file importing and exporting.
                    Text, subtitles, audio and video files can be imported or exported using unified pull-down menu option
                    (<i>Import from file</i> or <i>Export to file</i>).</li>
                <li>Settings option to enable/disable remembering the last note.
                    If the option is disabled, the last note will not be available after restarting the app.
                    (<i>User Interface</i> &rarr; <i>Remember the last note</i>)</li>
                <li>Settings option for default action when importing note from a file (<i>User Interface</i> &rarr; <i>File import action</i>).
                    You can set <i>Ask whether to add or replace</i>, <i>Add to an existing note</i> or <i>Replace an existing note</i>.</li>
                <li>New text appending style: <i>After empty line</i></li>
                <li><i>Speech Note</i> has been translated into Ukrainian and Russian languages.</li>
                <li>Fix: Cancellation was blocking the user interface.</li>
                </ul>
                <p>" + qsTr("Speech to Text") + "</p>
                <ul>
                <li>Subtitles support in STT. To generate timestamped text in SRT format, change the text format to <i>SRT Subtitles</i> using
                    the button at the bottom of the text area. Check the settings to find more subtitle options.</li>
                </ul>
                <p>" + qsTr("Text to Speech") + "</p>
                <ul>
                <li>Speech synchronized with subtitle timestamps in TTS. When the text format is set to <i>SRT Subtitles</i>,
                    the generated speech will be synchronized with the subtitle timestamps.
                    This can be useful if you want to make voice over.</li>
                <li>New Piper voices for English, Persian, Slovenian, Turkish, French and Spanish</li>
                <li>New RHVoice voice for Czech</li>
                <li>Settings option to enable/disable speech synchronization with subtitle timestamps
                    (<i>Text to Speech</i> &rarr; <i>Sync speech with timestamps</i>).
                    This may be useful for creating voice overs.</li>
                <li>Speech audio is always normalized after TTS processing.</li>
                </ul>
                <p>" + qsTr("Translator") + "</p>
                <ul>
                <li>New models: Greek to English, Maltese to English,
                    Slovenian to English, Turkish to English, English to Catalan</li>
                <li>Updated models: Czech and Lithuanian</li>
                </ul>"
            }

            Spacer {}
        }
    }

    VerticalScrollDecorator {
        flickable: flick
    }
}
