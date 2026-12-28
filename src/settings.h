/* Copyright (C) 2021-2026 Michal Kosciesza <michal@mkiol.net>
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

#ifndef SETTINGS_H
#define SETTINGS_H

#include <QFont>
#include <QJsonObject>
#include <QObject>
#include <QSettings>
#include <QString>
#include <QStringList>
#include <QUrl>
#include <QVariantList>
#include <type_traits>
#ifdef USE_DESKTOP
#include <QQmlApplicationEngine>
#endif
#ifdef USE_SFOS
#include <QQuickImageProvider>
#include <memory>
#endif

#include <optional>

#include "engine_table.hxx"
#include "qdebug.h"
#include "singleton.h"
#ifdef USE_SFOS
#include "icon_provider.hpp"
#endif

// 1-property-name, 2-type, 3-default-value, 4-restart-required, 5-min-value,
// 6-max-value, 7-step, 8-update-to-service-needed, 9-dummy
#define SETTINGS_PROPERTY_TABLE                                                \
    X(stt_use_note_as_prompt, bool, true, false, false, true, 0, false, 0)     \
    X(stt_echo, bool, false, false, false, true, 0, false, 0)                  \
    X(tts_split_into_sentences, bool, true, false, false, true, 0, false, 0)   \
    X(show_repair_text, bool, false, false, false, true, 0, false, 0)          \
    X(tts_use_engine_speed_control, bool, true, false, false, true, 0, false,  \
      0)                                                                       \
    X(tts_normalize_audio, bool, true, false, false, true, 0, false, 0)        \
    X(tts_volume, unsigned int, 90, false, 1, 100, 1, false, 0)                \
    X(stt_insert_stats, bool, false, false, false, true, 0, false, 0)          \
    X(trans_rules_enabled, bool, false, false, false, true, 0, false, 0)       \
    X(mnt_clean_text, bool, false, false, false, true, 0, false, 0)            \
    X(whisper_translate, bool, false, false, false, true, 0, false, 0)         \
    X(use_tray, bool, false, false, false, true, 0, false, 0)                  \
    X(start_in_tray, bool, false, false, false, true, 0, false, 0)             \
    X(clean_ref_voice, bool, true, false, false, true, 0, false, 0)            \
    X(stt_clear_mic_audio_when_decoding, bool, false, false, false, true, 0,   \
      false, 0)                                                                \
    X(stt_play_beep, bool, false, false, false, true, 0, false, 0)             \
    X(translate_when_typing, bool, true, false, false, true, 0, false, 0)      \
    X(translator_mode, bool, false, false, false, true, 0, false, 0)           \
    X(hotkeys_enabled, bool, false, false, false, true, 0, false, 0)           \
    X(mtag, bool, false, false, false, true, 0, false, 0)                      \
    X(use_toggle_for_hotkey, bool, true, false, false, true, 0, false, 0)      \
    X(hotkey_stt_toggle_on_key_release, bool, false, false, false, true, 0,    \
      false, 0)                                                                \
    X(hotkey_tts_toggle_on_key_release, bool, false, false, false, true, 0,    \
      false, 0)                                                                \
    X(window_size_ratio, double, 0.6, false, 0.1, 1.0, 0.1, false, 0)          \
    X(text_to_window_method, settings::text_to_window_method_t,                \
      settings::text_to_window_method_t::TextToWindowMethodTyping, false, 0,   \
      0, 0, false, 0)                                                          \
    X(text_from_window_method, settings::text_from_window_method_t,            \
      settings::text_from_window_method_t::TextFromWindowMethodCtrlC, false,   \
      0, 0, 0, false, 0)                                                       \
    X(translate_ui, bool, true, true, false, true, 0, false, 0)                \
    X(import_extract_readable, bool, true, false, false, true, 0, false, 0)    \
    X(ui_appearance, settings::ui_appearance_t,                                \
      settings::ui_appearance_t::UiAppearanceAuto, true, 0, 0, 0, false, 0)    \
    X(tts_pinyin, bool, true, false, false, true, 0, false, 0)                 \
    X(stt_pinyin, bool, false, false, false, true, 0, false, 0)                \
    X(mnt_pinyin, bool, false, false, false, true, 0, false, 0)                \
    X(tts_trim_trailing_silence, bool, true, false, false, true, 0, false, 0)  \
    X(tts_trailing_silence_dur_msec, int, 200, false, 0, 10000, 100, false, 0) \
    X(inactivity_reset, bool, true, false, false, true, 0, true, 0)            \
    X(inactivity_reset_timeout_sec, int, 600, false, 5, 3600, 1, true, 0)      \
    X(ui_cutout_policy, settings::ui_cutout_policy_t,                          \
      settings::ui_cutout_policy_t::UiCutoutPolicyAuto, false, 0, 0, 0, false, \
      0)                                                                       \
    X(active_tts_ref_voice, QString, QString{}, false, 0, 0, 0, false, 0)      \
    X(active_tts_for_in_mnt_ref_voice, QString, QString{}, false, 0, 0, 0,     \
      false, 0)                                                                \
    X(active_tts_for_out_mnt_ref_voice, QString, QString{}, false, 0, 0, 0,    \
      false, 0)                                                                \
    X(ui_translator_layout, settings::ui_translator_layout_t,                  \
      settings::ui_translator_layout_t::UiTranslatorLayoutInBoth, false, 0, 0, \
      0, false, 0)                                                             \
    X(colors_scheme_dir, QString, QString{"/usr/share/color-schemes"}, true,   \
      0, 0, 0, false, 0)                                                       \
    X(speech_mode, settings::speech_mode_t,                                    \
      settings::speech_mode_t::SpeechSingleSentence, false, 0, 0, 0, false, 0) \
    X(speech_speed, unsigned int, 10U, false, 1U, 20U, 1U, false, 0)           \
    X(fake_keyboard_delay, int, 20, false, 1, 1000, 1, false, 0)               \
    X(fake_keyboard_layout, QString, QString{}, false, 0, 0, 0, false, 0)      \
    X(x11_compose_file, QString, QString{}, false, 0, 0, 0, false, 0)          \
    X(py_path, QString, QString{}, true, 0, 0, 0, false, 0)                    \
    X(mnt_echo, bool, false, false, false, true, 0, false, 0)                  \
    X(logger_log_to_file, bool, false, true, false, true, 0, true, 0)          \
    X(logger_file, QString, settings::default_app_logger_file(), true, 0, 0,   \
      0, false, 0)                                                             \
    X(stt_use_denoiser, bool, true, true, false, true, 0, false, 0)            \
    X(stt_use_denoiser_transcribe_file, bool, false, true, false, true, 0,     \
      false, 0)

// name, default-value
#define GPU_SCAN_TABLE                                          \
    X(cuda, true)                                               \
    X(hip, true)                                                \
    X(opencl, true)                                             \
    X(opencl_legacy, false) /* modern GPUs are not supported */ \
    X(vulkan, true)                                             \
    X(vulkan_igpu, true)                                        \
    X(vulkan_cpu, false) /* will work but extremely slow */

// 1-name, 2-name_str, 3-desc, 4-default-key-combination, 5-type,
// 6-trigger-on-deactivate, 7-name_toggle, 8-dummy
#define HOTKEY_TABLE                                                           \
    X(start_listening, "start-listening",                                      \
      QCoreApplication::translate("SettingsPage", "Start listening"),          \
      "Ctrl+Alt+Shift+L", stt, false, stop_listening, 0)                       \
    X(start_listening_translate, "start-listening-translate",                  \
      QCoreApplication::translate("SettingsPage",                              \
                                  "Start listening, always translate"),        \
      "", stt, false, stop_listening, 0)                                       \
    X(start_listening_active_window, "start-listening-active-window",          \
      QCoreApplication::translate("SettingsPage",                              \
                                  "Start listening, text to active window"),   \
      "Ctrl+Alt+Shift+K", stt, false, stop_listening, 0)                       \
    X(start_listening_translate_active_window,                                 \
      "start-listening-translate-active-window",                               \
      QCoreApplication::translate(                                             \
          "SettingsPage",                                                      \
          "Start listening, always translate, text to active window"),         \
      "", stt, false, stop_listening, 0)                                       \
    X(start_listening_clipboard, "start-listening-clipboard",                  \
      QCoreApplication::translate("SettingsPage",                              \
                                  "Start listening, text to clipboard"),       \
      "Ctrl+Alt+Shift+J", stt, false, stop_listening, 0)                       \
    X(start_listening_translate_clipboard,                                     \
      "start-listening-translate-clipboard",                                   \
      QCoreApplication::translate(                                             \
          "SettingsPage",                                                      \
          "Start listening, always translate, text to clipboard"),             \
      "", stt, false, stop_listening, 0)                                       \
    X(stop_listening, "stop-listening",                                        \
      QCoreApplication::translate("SettingsPage", "Stop listening"),           \
      "Ctrl+Alt+Shift+S", stt, false, none, 0)                                 \
    X(start_reading, "start-reading",                                          \
      QCoreApplication::translate("SettingsPage", "Start reading"),            \
      "Ctrl+Alt+Shift+R", tts, false, cancel, 0)                               \
    X(start_reading_clipboard, "start-reading-clipboard",                      \
      QCoreApplication::translate("SettingsPage",                              \
                                  "Start reading text from clipboard"),        \
      "Ctrl+Alt+Shift+E", tts, false, cancel, 0)                               \
    X(start_reading_active_window, "start-reading-active-window",              \
      QCoreApplication::translate(                                             \
          "SettingsPage", "Start reading text selected in active window"),     \
      "Ctrl+Alt+?", tts, true, none, 0)                                        \
    X(pause_resume_reading, "pause-resume-reading",                            \
      QCoreApplication::translate("SettingsPage", "Pause/Resume reading"),     \
      "Ctrl+Alt+Shift+P", tts, false, pause_resume_reading, 0)                 \
    X(cancel, "cancel", QCoreApplication::translate("SettingsPage", "Cancel"), \
      "Ctrl+Alt+Shift+C", other, false, none, 0)                               \
    X(switch_to_next_stt_model, "switch-to-next-stt-model",                    \
      QCoreApplication::translate("SettingsPage", "Switch to next STT model"), \
      "Ctrl+Alt+Shift+B", other, false, none, 0)                               \
    X(switch_to_next_tts_model, "switch-to-next-tts-model",                    \
      QCoreApplication::translate("SettingsPage", "Switch to next TTS model"), \
      "Ctrl+Alt+Shift+M", other, false, none, 0)                               \
    X(switch_to_prev_stt_model, "switch-to-prev-stt-model",                    \
      QCoreApplication::translate("SettingsPage",                              \
                                  "Switch to previous STT model"),             \
      "Ctrl+Alt+Shift+V", other, false, none, 0)                               \
    X(switch_to_prev_tts_model, "switch-to-prev-tts-model",                    \
      QCoreApplication::translate("SettingsPage",                              \
                                  "Switch to previous TTS model"),             \
      "Ctrl+Alt+Shift+N", other, false, none, 0)

// name, name_str
#define ACTION_TABLE                                                     \
    X(start_listening, "start-listening", 0)                             \
    X(start_listening_translate, "start-listening-translate", 0)         \
    X(start_listening_active_window, "start-listening-active-window", 0) \
    X(start_listening_translate_active_window,                           \
      "start-listening-translate-active-window", 0)                      \
    X(start_listening_clipboard, "start-listening-clipboard", 0)         \
    X(start_listening_translate_clipboard,                               \
      "start-listening-translate-clipboard", 0)                          \
    X(transcribe_file, "transcribe-file", 0)                             \
    X(stop_listening, "stop-listening", 0)                               \
    X(start_reading, "start-reading", 0)                                 \
    X(start_reading_clipboard, "start-reading-clipboard", 0)             \
    X(start_reading_text, "start-reading-text", 0)                       \
    X(start_reading_active_window, "start-reading-active-window", 0)     \
    X(start_reading_file, "start-reading-file", 0)                       \
    X(start_reading_url, "start-reading-url", 0)                         \
    X(pause_resume_reading, "pause-resume-reading", 0)                   \
    X(cancel, "cancel", 0)                                               \
    X(switch_to_next_stt_model, "switch-to-next-stt-model", 0)           \
    X(switch_to_next_tts_model, "switch-to-next-tts-model", 0)           \
    X(switch_to_prev_stt_model, "switch-to-prev-stt-model", 0)           \
    X(switch_to_prev_tts_model, "switch-to-prev-tts-model", 0)           \
    X(set_stt_model, "set-stt-model", 0)                                 \
    X(set_tts_model, "set-tts-model", 0)

// name, name_str
#define ACTION_TEXT_FORMAT_TABLE                                 \
    X(auto, "auto", settings::text_format_t::TextFormatRaw, 0)   \
    X(plain, "plain", settings::text_format_t::TextFormatRaw, 0) \
    X(html, "html", settings::text_format_t::TextFormatHtml, 0)  \
    X(srt, "srt", settings::text_format_t::TextFormatSubRip, 0)

// name, name_str, value
#define ACTION_WHEN_BUSY_POLICY_TABLE                              \
    X(ignore, "ignore", 0)                                         \
    X(cancel_current_and_process, "cancel-current-and-process", 0) \
    X(cancel_current_and_ignore, "cancel-current-and-ignore", 0)   \
    X(add_to_queue, "add-to-queue", 0)

// name, name_str, value
#define SCAN_FLAGS_TABLE                                                     \
    X(ScanFlagNoTorchCudaHip, "none", 1U << 0U, 0)                           \
    X(ScanFlagNoCt2CudaHip, "no-ct2-cuda-hip", 1U << 1U, 0)                  \
    X(ScanFlagParlerTtsEnabledWhenOffAll, "parler-tts-enabled-when-off-all", \
      1U << 2U, 0)

// name, name_str, value
#define SYSTEM_FLAGS_TABLE                        \
    X(SystemHwAccel, "hw-accel", 1U << 0U, 0)     \
    X(SystemNvidiaGpu, "nvidia-gpu", 1U << 1U, 0) \
    X(SystemAmdGpu, "amd-gpu", 1U << 2U, 0)

// name, name_str, value
#define ADDON_FLAGS_TABLE                 \
    X(AddonNvidia, "nvidia", 1U << 0U, 0) \
    X(AddonAmd, "amd", 1U << 1U, 0)

// name, name_str, value
#define ERROR_FLAGS_TABLE                                                \
    X(ErrorCudaUnknown, "cuda-unknown", 1U << 0U, 0)                     \
    X(ErrorMoreThanOneGpuAddons, "more-than-one-gpu-addon", 1U << 1U, 0) \
    X(ErrorIncompatibleNvidiaGpuAddon, "incompatible-nvidia-gpu-addon",  \
      1U << 2U, 0)                                                       \
    X(ErrorIncompatibleAmdGpuAddon, "incompatible-amd-gpu-addon", 1U << 3U, 0)

// name, name_str, value
#define UI_APPEARANCE_TABLE                      \
    X(UiAppearanceAuto, "auto", 0, 0)            \
    X(UiAppearanceDontForce, "dont-force", 1, 0) \
    X(UiAppearanceForceDark, "force-dark", 2, 0) \
    X(UiAppearanceForceLight, "force-light", 3, 0)

// name, name_str, value
#define UI_CUTOUT_POLICY_TABLE          \
    X(UiCutoutPolicyAuto, "auto", 0, 0) \
    X(UiCutoutPolicyNone, "none", 1, 0) \
    X(UiCutoutPolicyAvoid, "avoid", 2, 0)

// name, name_str, value
#define UI_TRANSLATOR_LAYOUT_TABLE             \
    X(UiTranslatorLayoutInTts, "in-tts", 0, 0) \
    X(UiTranslatorLayoutInStt, "in-stt", 1, 0) \
    X(UiTranslatorLayoutInBoth, "in-both", 2, 0)

// name, name_str, value
#define TRANS_RULE_TYPE_TABLE                             \
    X(TransRuleTypeNone, "none", 0, 0)                    \
    X(TransRuleTypeReplaceSimple, "replace-simple", 1, 0) \
    X(TransRuleTypeReplaceRe, "replace-re", 2, 0)         \
    X(TransRuleTypeMatchSimple, "match-simple", 3, 0)     \
    X(TransRuleTypeMatchRe, "match-re", 4, 0)

// name, name_str, value
#define TRANS_RULE_FLAGS_TABLE                                                 \
    X(TransRuleMatched, "matched", 1U << 1U, 0)                                \
    X(TransRuleTargetStt, "target-stt", 1U << 5U, 0)                           \
    X(TransRuleTargetTts, "target-tts", 1U << 6U, 0)                           \
    X(TransRuleActionStop, "action-stop", 1U << 10U, 0)                        \
    X(TransRuleActionStopListening, "action-stop-listening", 1U << 11U, 0)     \
    X(TransRuleActionDeleteLastSentence, "action-delete-last-sentence",        \
      1U << 12U, 0)                                                            \
    X(TransRuleActionReadLastSentence, "action-read-last-sentence", 1U << 13U, \
      0)                                                                       \
    X(TransRuleCaseSensitive, "case-sensitive", 1U << 14U, 0)

class settings : public QSettings, public singleton<settings> {
    Q_OBJECT

    // app
#define X(name, type, dvalue, ...) \
    Q_PROPERTY(type name READ name WRITE set_##name NOTIFY name##_changed)
    SETTINGS_PROPERTY_TABLE
#undef X
    Q_PROPERTY(QString note READ note WRITE set_note NOTIFY note_changed)
    Q_PROPERTY(insert_mode_t insert_mode READ insert_mode WRITE set_insert_mode
                   NOTIFY insert_mode_changed)
    Q_PROPERTY(mode_t mode READ mode WRITE set_mode NOTIFY mode_changed)

    Q_PROPERTY(QString audio_file_save_dir READ audio_file_save_dir WRITE
                   set_audio_file_save_dir NOTIFY audio_file_save_dir_changed)
    Q_PROPERTY(
        QUrl audio_file_save_dir_url READ audio_file_save_dir_url WRITE
            set_audio_file_save_dir_url NOTIFY audio_file_save_dir_changed)
    Q_PROPERTY(QString audio_file_save_dir_name READ audio_file_save_dir_name
                   NOTIFY audio_file_save_dir_changed)
    Q_PROPERTY(QString audio_file_save_filename READ audio_file_save_filename
                   NOTIFY audio_file_save_dir_changed)

    Q_PROPERTY(QString video_file_save_dir READ video_file_save_dir WRITE
                   set_video_file_save_dir NOTIFY video_file_save_dir_changed)
    Q_PROPERTY(
        QUrl video_file_save_dir_url READ video_file_save_dir_url WRITE
            set_audio_file_save_dir_url NOTIFY video_file_save_dir_changed)
    Q_PROPERTY(QString video_file_save_dir_name READ video_file_save_dir_name
                   NOTIFY video_file_save_dir_changed)
    Q_PROPERTY(QString video_file_save_filename READ video_file_save_filename
                   NOTIFY video_file_save_dir_changed)
    Q_PROPERTY(QString text_file_save_dir READ text_file_save_dir WRITE
                   set_text_file_save_dir NOTIFY text_file_save_dir_changed)
    Q_PROPERTY(QUrl text_file_save_dir_url READ text_file_save_dir_url WRITE
                   set_text_file_save_dir_url NOTIFY text_file_save_dir_changed)
    Q_PROPERTY(QString text_file_save_dir_name READ text_file_save_dir_name
                   NOTIFY text_file_save_dir_changed)
    Q_PROPERTY(QString text_file_save_filename READ text_file_save_filename
                   NOTIFY text_file_save_dir_changed)
    Q_PROPERTY(QString file_open_dir READ file_open_dir WRITE set_file_open_dir
                   NOTIFY file_open_dir_changed)
    Q_PROPERTY(QUrl file_open_dir_url READ file_open_dir_url WRITE
                   set_file_open_dir_url NOTIFY file_open_dir_changed)
    Q_PROPERTY(QString file_open_dir_name READ file_open_dir_name NOTIFY
                   file_open_dir_changed)
    Q_PROPERTY(QString prev_app_ver READ prev_app_ver WRITE set_prev_app_ver
                   NOTIFY prev_app_ver_changed)
    Q_PROPERTY(text_format_t mnt_text_format READ mnt_text_format WRITE
                   set_mnt_text_format NOTIFY mnt_text_format_changed)
    Q_PROPERTY(text_format_t stt_tts_text_format READ stt_tts_text_format WRITE
                   set_stt_tts_text_format NOTIFY stt_tts_text_format_changed)
    Q_PROPERTY(QString inline_timestamp_template READ inline_timestamp_template
                   WRITE set_inline_timestamp_template NOTIFY
                       inline_timestamp_template_changed)
    Q_PROPERTY(
        int inline_timestamp_min_interval READ inline_timestamp_min_interval
            WRITE set_inline_timestamp_min_interval NOTIFY
                inline_timestamp_min_interval_changed)
    Q_PROPERTY(int qt_style_idx READ qt_style_idx WRITE set_qt_style_idx NOTIFY
                   qt_style_changed)
    Q_PROPERTY(QString qt_style_name READ qt_style_name WRITE set_qt_style_name
                   NOTIFY qt_style_changed)
    Q_PROPERTY(bool qt_style_auto READ qt_style_auto WRITE set_qt_style_auto
                   NOTIFY qt_style_changed)
    Q_PROPERTY(bool restart_required READ restart_required NOTIFY
                   restart_required_changed)
    Q_PROPERTY(QFont notepad_font READ notepad_font WRITE set_notepad_font
                   NOTIFY notepad_font_changed)
    Q_PROPERTY(text_file_format_t text_file_format READ text_file_format WRITE
                   set_text_file_format NOTIFY text_file_format_changed)
    Q_PROPERTY(video_file_format_t video_file_format READ video_file_format
                   WRITE set_video_file_format NOTIFY video_file_format_changed)
    Q_PROPERTY(audio_format_t audio_format READ audio_format WRITE
                   set_audio_format NOTIFY audio_format_changed)
    Q_PROPERTY(QString audio_format_str READ audio_format_str NOTIFY
                   audio_format_changed)
    Q_PROPERTY(audio_quality_t audio_quality READ audio_quality WRITE
                   set_audio_quality NOTIFY audio_quality_changed)
    Q_PROPERTY(QString mtag_album_name READ mtag_album_name WRITE
                   set_mtag_album_name NOTIFY mtag_album_name_changed)
    Q_PROPERTY(QString mtag_artist_name READ mtag_artist_name WRITE
                   set_mtag_artist_name NOTIFY mtag_artist_name_changed)
    Q_PROPERTY(hotkeys_type_t hotkeys_type READ hotkeys_type WRITE
                   set_hotkeys_type NOTIFY hotkeys_type_changed)
    Q_PROPERTY(QVariantList hotkeys_table READ hotkeys_table NOTIFY
                   hotkeys_table_changed)
#define X(name, ...)                                          \
    Q_PROPERTY(QString hotkey_##name READ hotkey_##name WRITE \
                   set_hotkey_##name NOTIFY hotkeys_changed)
    HOTKEY_TABLE
#undef X

    Q_PROPERTY(
        desktop_notification_policy_t desktop_notification_policy READ
            desktop_notification_policy WRITE set_desktop_notification_policy
                NOTIFY desktop_notification_policy_changed)
    Q_PROPERTY(
        bool desktop_notification_details READ desktop_notification_details
            WRITE set_desktop_notification_details NOTIFY
                desktop_notification_details_changed)
    Q_PROPERTY(bool actions_api_enabled READ actions_api_enabled WRITE
                   set_actions_api_enabled NOTIFY actions_api_enabled_changed)
    Q_PROPERTY(bool diacritizer_enabled READ diacritizer_enabled WRITE
                   set_diacritizer_enabled NOTIFY diacritizer_enabled_changed)

#define X(name, dvalue)                                      \
    Q_PROPERTY(bool hw_scan_##name READ hw_scan_##name WRITE \
                   set_hw_scan_##name NOTIFY hw_scan_##name##_changed)
    GPU_SCAN_TABLE
#undef X

    Q_PROPERTY(
        unsigned int addon_flags READ addon_flags NOTIFY addon_flags_changed)
    Q_PROPERTY(
        unsigned int system_flags READ system_flags NOTIFY system_flags_changed)
    Q_PROPERTY(unsigned int sub_min_segment_dur READ sub_min_segment_dur WRITE
                   set_sub_min_segment_dur NOTIFY sub_config_changed)
    Q_PROPERTY(unsigned int sub_min_line_length READ sub_min_line_length WRITE
                   set_sub_min_line_length NOTIFY sub_config_changed)
    Q_PROPERTY(unsigned int sub_max_line_length READ sub_max_line_length WRITE
                   set_sub_max_line_length NOTIFY sub_config_changed)
    Q_PROPERTY(bool sub_break_lines READ sub_break_lines WRITE
                   set_sub_break_lines NOTIFY sub_config_changed)
    Q_PROPERTY(bool keep_last_note READ keep_last_note WRITE set_keep_last_note
                   NOTIFY keep_last_note_changed)
    Q_PROPERTY(
        default_export_tab_t default_export_tab READ default_export_tab WRITE
            set_default_export_tab NOTIFY default_export_tab_changed)
    Q_PROPERTY(
        unsigned int error_flags READ error_flags NOTIFY error_flags_changed)
    Q_PROPERTY(unsigned int hint_done_flags READ hint_done_flags NOTIFY
                   hint_done_flags_changed)
    Q_PROPERTY(
        int settings_stt_engine_idx READ settings_stt_engine_idx WRITE
            set_settings_stt_engine_idx NOTIFY settings_stt_engine_idx_changed)
    Q_PROPERTY(
        int settings_tts_engine_idx READ settings_tts_engine_idx WRITE
            set_settings_tts_engine_idx NOTIFY settings_tts_engine_idx_changed)
    Q_PROPERTY(
        file_import_action_t file_import_action READ file_import_action WRITE
            set_file_import_action NOTIFY file_import_action_changed)
    Q_PROPERTY(
        tts_subtitles_sync_mode_t tts_subtitles_sync READ tts_subtitles_sync
            WRITE set_tts_subtitles_sync NOTIFY tts_subtitles_sync_changed)
    Q_PROPERTY(int mix_volume_change READ mix_volume_change WRITE
                   set_mix_volume_change NOTIFY mix_volume_change_changed)
    Q_PROPERTY(tts_tag_mode_t tts_tag_mode READ tts_tag_mode WRITE
                   set_tts_tag_mode NOTIFY tts_tag_mode_changed)
    Q_PROPERTY(bool subtitles_support READ subtitles_support WRITE
                   set_subtitles_support NOTIFY subtitles_support_changed)
    Q_PROPERTY(QVariantList trans_rules READ trans_rules WRITE set_trans_rules
                   NOTIFY trans_rules_changed)
    Q_PROPERTY(QVariantList tts_voice_prompts READ tts_voice_prompts WRITE
                   set_tts_voice_prompts NOTIFY tts_voice_prompts_changed)
    Q_PROPERTY(QStringList tts_voice_prompt_names READ tts_voice_prompt_names
                   NOTIFY tts_voice_prompts_changed)
    Q_PROPERTY(
        QString tts_active_voice_prompt READ tts_active_voice_prompt WRITE
            set_tts_active_voice_prompt NOTIFY tts_active_voice_prompt_changed)
    Q_PROPERTY(int tts_active_voice_prompt_idx READ tts_active_voice_prompt_idx
                   WRITE set_tts_active_voice_prompt_idx NOTIFY
                       tts_active_voice_prompt_changed)
    Q_PROPERTY(QString tts_active_voice_prompt_for_in_mnt READ
                   tts_active_voice_prompt_for_in_mnt WRITE
                       set_tts_active_voice_prompt_for_in_mnt NOTIFY
                           tts_active_voice_prompt_for_in_mnt_changed)
    Q_PROPERTY(int tts_active_voice_prompt_for_in_mnt_idx READ
                   tts_active_voice_prompt_for_in_mnt_idx WRITE
                       set_tts_active_voice_prompt_for_in_mnt_idx NOTIFY
                           tts_active_voice_prompt_for_in_mnt_changed)
    Q_PROPERTY(QString tts_active_voice_prompt_for_out_mnt READ
                   tts_active_voice_prompt_for_out_mnt WRITE
                       set_tts_active_voice_prompt_for_out_mnt NOTIFY
                           tts_active_voice_prompt_for_out_mnt_changed)
    Q_PROPERTY(int tts_active_voice_prompt_for_out_mnt_idx READ
                   tts_active_voice_prompt_for_out_mnt_idx WRITE
                       set_tts_active_voice_prompt_for_out_mnt_idx NOTIFY
                           tts_active_voice_prompt_for_out_mnt_changed)
    Q_PROPERTY(voice_profile_type_t active_voice_profile_type READ
                   active_voice_profile_type WRITE set_active_voice_profile_type
                       NOTIFY active_voice_profile_type_changed)
    Q_PROPERTY(
        fake_keyboard_type_t fake_keyboard_type READ fake_keyboard_type WRITE
            set_fake_keyboard_type NOTIFY fake_keyboard_type_changed)
    // service

    Q_PROPERTY(QString models_dir READ models_dir WRITE set_models_dir NOTIFY
                   models_dir_changed)
    Q_PROPERTY(QUrl models_dir_url READ models_dir_url WRITE set_models_dir_url
                   NOTIFY models_dir_changed)
    Q_PROPERTY(
        QString models_dir_name READ models_dir_name NOTIFY models_dir_changed)
    Q_PROPERTY(QString cache_dir READ cache_dir WRITE set_cache_dir NOTIFY
                   cache_dir_changed)
    Q_PROPERTY(QUrl cache_dir_url READ cache_dir_url WRITE set_cache_dir_url
                   NOTIFY cache_dir_changed)
    Q_PROPERTY(bool restore_punctuation READ restore_punctuation WRITE
                   set_restore_punctuation NOTIFY restore_punctuation_changed)
    Q_PROPERTY(QString default_stt_model READ default_stt_model WRITE
                   set_default_stt_model NOTIFY default_stt_model_changed)
    Q_PROPERTY(QString default_tts_model READ default_tts_model WRITE
                   set_default_tts_model NOTIFY default_tts_model_changed)
    Q_PROPERTY(QString default_mnt_lang READ default_mnt_lang WRITE
                   set_default_mnt_lang NOTIFY default_mnt_lang_changed)
    Q_PROPERTY(QString default_mnt_out_lang READ default_mnt_out_lang WRITE
                   set_default_mnt_out_lang NOTIFY default_mnt_out_lang_changed)
    Q_PROPERTY(QString audio_input_device READ audio_input_device WRITE
                   set_audio_input_device NOTIFY audio_input_device_changed)
    Q_PROPERTY(py_scan_mode_t py_scan_mode READ py_scan_mode WRITE
                   set_py_scan_mode NOTIFY py_scan_mode_changed)
    Q_PROPERTY(
        cache_audio_format_t cache_audio_format READ cache_audio_format WRITE
            set_cache_audio_format NOTIFY cache_audio_format_changed)
    Q_PROPERTY(cache_policy_t cache_policy READ cache_policy WRITE
                   set_cache_policy NOTIFY cache_policy_changed)
    Q_PROPERTY(int num_threads READ num_threads WRITE set_num_threads NOTIFY
                   num_threads_changed)
    Q_PROPERTY(bool gpu_override_version READ gpu_override_version WRITE
                   set_gpu_override_version NOTIFY gpu_override_version_changed)
    Q_PROPERTY(
        QString gpu_overrided_version READ gpu_overrided_version WRITE
            set_gpu_overrided_version NOTIFY gpu_overrided_version_changed)
    Q_PROPERTY(unsigned int scan_flags READ scan_flags WRITE set_scan_flags
                   NOTIFY scan_flags_changed)

    // engine options
#define X(name)                                                           \
    Q_PROPERTY(                                                           \
        bool name##_autolang_with_sup READ name##_autolang_with_sup WRITE \
            set_##name##_autolang_with_sup NOTIFY name##_changed)
    X(whisper)
#undef X
#define X(name, ...)                                                         \
    Q_PROPERTY(bool name##_gpu_flash_attn READ name##_gpu_flash_attn WRITE   \
                   set_##name##_gpu_flash_attn NOTIFY name##_changed)        \
    Q_PROPERTY(int name##_cpu_threads READ name##_cpu_threads WRITE          \
                   set_##name##_cpu_threads NOTIFY name##_changed)           \
    Q_PROPERTY(int name##_beam_search READ name##_beam_search WRITE          \
                   set_##name##_beam_search NOTIFY name##_changed)           \
    Q_PROPERTY(option_t name##_audioctx_size READ name##_audioctx_size WRITE \
                   set_##name##_audioctx_size NOTIFY name##_changed)         \
    Q_PROPERTY(                                                              \
        int name##_audioctx_size_value READ name##_audioctx_size_value WRITE \
            set_##name##_audioctx_size_value NOTIFY name##_changed)          \
    Q_PROPERTY(engine_profile_t name##_profile READ name##_profile WRITE     \
                   set_##name##_profile NOTIFY name##_changed)               \
    Q_PROPERTY(int name##_temperature READ name##_temperature WRITE          \
                   set_##name##_temperature NOTIFY name##_changed)           \
    Q_PROPERTY(                                                              \
        int name##_repetition_penalty READ name##_repetition_penalty WRITE   \
            set_##name##_repetition_penalty NOTIFY name##_changed)           \
    Q_PROPERTY(QString name##_compute_type READ name##_compute_type WRITE    \
                   set_##name##_compute_type NOTIFY name##_changed)
    WHISPER_ENGINE_TABLE
#undef X

#define X(_name, _2, _gpu, ...) X##_gpu(_name)
#define Xfalse(name)
#define Xtrue(name)                                                          \
    Q_PROPERTY(bool name##_use_gpu READ name##_use_gpu WRITE                 \
                   set_##name##_use_gpu NOTIFY name##_use_gpu_changed)       \
    Q_PROPERTY(QStringList name##_gpu_devices READ name##_gpu_devices NOTIFY \
                   gpu_devices_changed)                                      \
    Q_PROPERTY(                                                              \
        int name##_gpu_device_idx READ name##_gpu_device_idx WRITE           \
            set_##name##_gpu_device_idx NOTIFY name##_gpu_device_changed)    \
    Q_PROPERTY(QString name##_gpu_device READ name##_gpu_device WRITE        \
                   set_##name##_gpu_device NOTIFY name##_gpu_device_changed) \
    Q_PROPERTY(QString name##_auto_gpu_device READ                           \
                   name##_auto_gpu_device NOTIFY name##_gpu_device_changed)
    STT_ENGINE_TABLE
    TTS_ENGINE_TABLE
#undef X
#undef Xtrue
#undef Xfalse

   public:
    enum class mode_t { Stt = 0, Tts = 1 };
    Q_ENUM(mode_t)
    friend QDebug operator<<(QDebug d, mode_t mode);

    enum class launch_mode_t { app_standalone, app, service };
    friend QDebug operator<<(QDebug d, launch_mode_t launch_mode);

    enum class speech_mode_t {
        SpeechAutomatic = 0,
        SpeechManual = 1,
        SpeechSingleSentence = 2,
    };
    Q_ENUM(speech_mode_t)
    friend QDebug operator<<(QDebug d, speech_mode_t speech_mode);

    enum class insert_mode_t {
        InsertNewLine = 0,
        InsertInLine = 1,
        InsertAfterEmptyLine = 2,
        InsertAtCursor = 3,
        InsertReplace = 4
    };
    Q_ENUM(insert_mode_t)

    enum class tts_subtitles_sync_mode_t {
        TtsSubtitleSyncOff = 0,
        TtsSubtitleSyncOnDontFit = 1,
        TtsSubtitleSyncOnAlwaysFit = 2,
        TtsSubtitleSyncOnFitOnlyIfLonger = 3
    };
    Q_ENUM(tts_subtitles_sync_mode_t)

    enum class file_import_action_t {
        FileImportActionAsk = 0,
        FileImportActionAppend = 1,
        FileImportActionReplace = 2
    };
    Q_ENUM(file_import_action_t)

    enum class audio_format_t {
        AudioFormatAuto = 0,
        AudioFormatWav = 1,
        AudioFormatMp3 = 2,
        AudioFormatOggVorbis = 3,
        AudioFormatOggOpus = 4
    };
    Q_ENUM(audio_format_t)

    enum class text_file_format_t {
        TextFileFormatAuto = 0,
        TextFileFormatRaw = 1,
        TextFileFormatSrt = 2,
        TextFileFormatAss = 3,
        TextFileFormatVtt = 4
    };
    Q_ENUM(text_file_format_t)

    enum class video_file_format_t {
        VideoFileFormatAuto = 0,
        VideoFileFormatMp4 = 1,
        VideoFileFormatMkv = 2,
        VideoFileFormatWebm = 3
    };
    Q_ENUM(video_file_format_t)

    enum class cache_audio_format_t {
        CacheAudioFormatWav = 0,
        CacheAudioFormatMp3 = 1,
        CacheAudioFormatOggVorbis = 2,
        CacheAudioFormatOggOpus = 3,
        CacheAudioFormatFlac = 4
    };
    Q_ENUM(cache_audio_format_t)

    enum class cache_policy_t { CacheRemove = 0, CacheNoRemove = 1 };
    Q_ENUM(cache_policy_t)

    enum class audio_quality_t {
        AudioQualityVbrHigh = 10,
        AudioQualityVbrMedium = 11,
        AudioQualityVbrLow = 12,
    };
    Q_ENUM(audio_quality_t)

    enum class desktop_notification_policy_t {
        DesktopNotificationNever = 0,
        DesktopNotificationWhenInacvtive = 1,
        DesktopNotificationAlways = 2
    };
    Q_ENUM(desktop_notification_policy_t)

    enum class text_format_t {
        TextFormatRaw = 0,
        TextFormatHtml = 1,
        TextFormatMarkdown = 2,
        TextFormatSubRip = 3,
        TextFormatInlineTimestamp = 4,
    };
    Q_ENUM(text_format_t)

    enum class default_export_tab_t {
        DefaultExportTabText = 0,
        DefaultExportTabAudio = 1
    };
    Q_ENUM(default_export_tab_t)

    enum class engine_profile_t {
        EngineProfilePerformance = 0,
        EngineProfileQuality = 1,
        EngineProfileCustom = 2,
    };
    Q_ENUM(engine_profile_t)

    enum class tts_tag_mode_t {
        TtsTagModeDisable = 0,
        TtsTagModeIgnore = 1,
        TtsTagModeSupport = 2,
    };
    Q_ENUM(tts_tag_mode_t)

    enum error_flags_t : unsigned int {
        ErrorNoError = 0U,
#define X(name, name_str, value, ...) name = value,
        ERROR_FLAGS_TABLE
#undef X
    };
    Q_ENUM(error_flags_t)
    friend std::ostream &operator<<(std::ostream &os, error_flags_t flags);

    enum addon_flags_t : unsigned int {
        AddonNone = 0U,
#define X(name, name_str, value, ...) name = value,
        ADDON_FLAGS_TABLE
#undef X
    };
    Q_ENUM(addon_flags_t)
    friend std::ostream &operator<<(std::ostream &os, addon_flags_t flags);

    enum system_flags_t : unsigned int {
        SystemNone = 0U,
#define X(name, name_str, value, ...) name = value,
        SYSTEM_FLAGS_TABLE
#undef X
    };
    Q_ENUM(system_flags_t)
    friend std::ostream &operator<<(std::ostream &os, system_flags_t flags);

    enum hint_done_flags_t : unsigned int {
        HintDoneNone = 0U,
        HintDoneAddon = 1U << 0U,
        HintDoneHwAccel = 1U << 1U,
        HintDoneTranslator = 1U << 2U,
        HintDoneRules = 1U << 3U,
        HintDoneRefVoiceHelp = 1U << 4U,
        HintDoneRefPromptHelp = 1U << 5U,
        HintDoneRefVoiceDefault = 1U << 6U,
        HintDoneTranslatorExpand = 1U << 7U,
        HintDoneModelDownload = 1U << 8U,
    };
    Q_ENUM(hint_done_flags_t)

    // clang-format off
    enum hw_feature_flags_t : unsigned int {
        hw_feature_none = 0U,
#define X(_engine, _role, _ffshift, ...) \
    HW_FEATURE(cuda, _engine, _role) = 1U << _ffshift##U,
        HW_CUDA_ENGINE_TABLE
#undef X
#define X(_engine, _role, _ffshift, ...) \
    HW_FEATURE(hip, _engine, _role) = 1U << _ffshift##U,
        HW_HIP_ENGINE_TABLE
#undef X
#define X(_engine, _role, _ffshift, ...) \
    HW_FEATURE(vulkan, _engine, _role) = 1U << _ffshift##U,
        HW_VULKAN_ENGINE_TABLE
#undef X
#define X(_engine, _role, _ffshift, ...) \
    HW_FEATURE(opencl, _engine, _role) = 1U << _ffshift##U,
        HW_OCL_ENGINE_TABLE
#undef X
        hw_feature_all = 0U
#define X(_engine, _role, _ffshift, ...) | HW_FEATURE(cuda, _engine, _role)
        HW_CUDA_ENGINE_TABLE
#undef X
#define X(_engine, _role, _ffshift, ...) | HW_FEATURE(hip, _engine, _role)
        HW_HIP_ENGINE_TABLE
#undef X
#define X(_engine, _role, _ffshift, ...) | HW_FEATURE(vulkan, _engine, _role)
        HW_VULKAN_ENGINE_TABLE
#undef X
#define X(_engine, _role, _ffshift, ...) | HW_FEATURE(opencl, _engine, _role)
        HW_OCL_ENGINE_TABLE
#undef X
    };
    // clang-format on
    friend QDebug operator<<(QDebug d, hw_feature_flags_t hw_features);
    friend std::ostream &operator<<(std::ostream &os,
                                    hw_feature_flags_t hw_features);

    enum class hw_t {
#define X(_hw, ...) _hw,
        HW_TABLE
#undef X
    };

    enum class option_t { OptionAuto = 0, OptionDefault = 1, OptionCustom = 2 };
    Q_ENUM(option_t)

    enum trans_rule_flags_t : unsigned int {
        TransRuleNone = 0U,
#define X(name, name_str, value, ...) name = value,
        TRANS_RULE_FLAGS_TABLE
#undef X
    };
    Q_ENUM(trans_rule_flags_t)
    friend trans_rule_flags_t operator|(trans_rule_flags_t a,
                                        trans_rule_flags_t b) {
        return static_cast<trans_rule_flags_t>(
            static_cast<std::underlying_type_t<trans_rule_flags_t>>(a) |
            static_cast<std::underlying_type_t<trans_rule_flags_t>>(b));
    }
    friend QDebug operator<<(QDebug d, trans_rule_flags_t flags);

    enum class trans_rule_type_t : uint8_t {
#define X(name, name_str, value, ...) name = value,
        TRANS_RULE_TYPE_TABLE
#undef X
    };
    Q_ENUM(trans_rule_type_t)
    friend QDebug operator<<(QDebug d, trans_rule_type_t type);

    enum class fake_keyboard_type_t {
        FakeKeyboardTypeLegacy = 0,
        FakeKeyboardTypeXdo = 1,
        FakeKeyboardTypeYdo = 2,
    };
    Q_ENUM(fake_keyboard_type_t)

    enum class text_to_window_method_t {
        TextToWindowMethodCtrlV = 0,
        TextToWindowMethodCtrlShiftV = 1,
        TextToWindowMethodTyping = 2,
    };
    Q_ENUM(text_to_window_method_t)

    enum class text_from_window_method_t {
        TextFromWindowMethodCtrlC = 0,
        TextFromWindowMethodCtrlShiftC = 1,
    };
    Q_ENUM(text_from_window_method_t)

    enum class hotkeys_type_t { HotkeysTypeX11 = 0, HotkeysTypePortal = 1 };
    Q_ENUM(hotkeys_type_t)

    enum class voice_profile_type_t {
        VoiceProfileAudioSample = 0,
        VoiceProfilePrompt = 1,
    };
    Q_ENUM(voice_profile_type_t)

    enum class py_scan_mode_t {
        PyScanOn = 0,
        PyScanOffAllDisabled = 1,
        PyScanOffAllEnabled = 2,
    };
    Q_ENUM(py_scan_mode_t)

    enum scan_flags_t : unsigned int {
        ScanFlagNone = 0U,
#define X(name, name_str, value, ...) name = value,
        SCAN_FLAGS_TABLE
#undef X
    };
    Q_ENUM(scan_flags_t)
    friend QDebug operator<<(QDebug d, scan_flags_t flags);
    friend std::ostream &operator<<(std::ostream &os, scan_flags_t flags);

    enum class ui_appearance_t : unsigned int {
#define X(name, name_str, value, ...) name = value,
        UI_APPEARANCE_TABLE
#undef X
    };
    Q_ENUM(ui_appearance_t)
    friend QDebug operator<<(QDebug d, ui_appearance_t appearance);
    friend std::ostream &operator<<(std::ostream &os,
                                    ui_appearance_t appearance);

    enum class ui_cutout_policy_t : unsigned int {
#define X(name, name_str, value, ...) name = value,
        UI_CUTOUT_POLICY_TABLE
#undef X
    };
    Q_ENUM(ui_cutout_policy_t)

    enum class ui_translator_layout_t : unsigned int {
#define X(name, name_str, value, ...) name = value,
        UI_TRANSLATOR_LAYOUT_TABLE
#undef X
    };
    Q_ENUM(ui_translator_layout_t)

    struct voice_profile_prompt_t {
        QString name;
        QString desc;
    };

    struct portal_appearance_t {
        enum class color_scheme_t { no_preference, prefer_dark, prefer_light };
        color_scheme_t color_scheme = color_scheme_t::no_preference;
        QString color_scheme_name;
    };
    friend std::ostream &operator<<(
        std::ostream &os, const portal_appearance_t &portal_appearance);

    struct trans_rule_t {
        trans_rule_flags_t flags = trans_rule_flags_t::TransRuleNone;
        trans_rule_type_t type = trans_rule_type_t::TransRuleTypeNone;
        QString name;
        QString pattern;
        QString replace;
        QString langs;
        QString test_text;
    };
    static const unsigned int TRANS_RULE_V_SIZE = 7;

    settings();

    static launch_mode_t launch_mode;
    static QString logger_file(launch_mode_t launch_mode);
    void update_setting(const QString &name, const QVariant &new_value,
                        bool force);
    bool set_client_setting(const QString &scope, const QString &name,
                            const QVariant &value);
    QVariant get_client_setting(const QString &scope, const QString &name,
                                const QVariant &default_value) const;
    QString module_checksum(const QString &name) const;
    void set_module_checksum(const QString &name, const QString &value);
    void scan_hw_devices(
        std::underlying_type_t<hw_feature_flags_t> hw_feature_flags);
    void update_hw_devices_from_fa(const QVariantMap &features_availability);
    void disable_hw_scan();
    void disable_py_scan();
#ifdef USE_DESKTOP
    void set_qt_style();
    void update_qt_style(QQmlApplicationEngine *engine);
    bool use_default_qt_style();
    void detect_qt_styles();
#endif
    // app
#define X(xname, xtype, ...)                   \
    xtype xname() const;                       \
    void set_##xname(const xtype &value);      \
    void force_##xname(const xtype &value);    \
    Q_INVOKABLE void reset_##xname();          \
    Q_INVOKABLE xtype default_##xname() const; \
    Q_INVOKABLE xtype min_##xname() const;     \
    Q_INVOKABLE xtype max_##xname() const;     \
    Q_INVOKABLE xtype step_##xname() const;
    SETTINGS_PROPERTY_TABLE
#undef X
#define X(name, _)               \
    bool hw_scan_##name() const; \
    void set_hw_scan_##name(bool value);
    GPU_SCAN_TABLE
#undef X
    QString note() const;
    void set_note(const QString &value);
    insert_mode_t insert_mode() const;
    void set_insert_mode(insert_mode_t value);
    mode_t mode() const;
    void set_mode(mode_t value);
    void update_addon_flags_from_fa(const QVariantMap &features_availability);
    void update_system_flags_from_fa(const QVariantMap &features_availability);
    QString audio_file_save_dir() const;
    void set_audio_file_save_dir(const QString &value);
    QUrl audio_file_save_dir_url() const;
    void set_audio_file_save_dir_url(const QUrl &value);
    QString audio_file_save_dir_name() const;
    QString audio_file_save_filename() const;
    Q_INVOKABLE void update_audio_file_save_path(const QString &path);
    QString video_file_save_dir() const;
    void set_video_file_save_dir(const QString &value);
    QUrl video_file_save_dir_url() const;
    void set_video_file_save_dir_url(const QUrl &value);
    QString video_file_save_dir_name() const;
    QString video_file_save_filename() const;
    Q_INVOKABLE void update_video_file_save_path(const QString &path);
    QString text_file_save_dir() const;
    void set_text_file_save_dir(const QString &value);
    QUrl text_file_save_dir_url() const;
    void set_text_file_save_dir_url(const QUrl &value);
    QString text_file_save_dir_name() const;
    QString text_file_save_filename() const;
    Q_INVOKABLE void update_text_file_save_path(const QString &path);
    QString file_open_dir() const;
    void set_file_open_dir(const QString &value);
    QUrl file_open_dir_url() const;
    void set_file_open_dir_url(const QUrl &value);
    QString file_open_dir_name() const;
    QString prev_app_ver() const;
    void set_prev_app_ver(const QString &value);
    void set_mnt_text_format(text_format_t value);
    text_format_t mnt_text_format() const;
    void set_stt_tts_text_format(text_format_t value);
    text_format_t stt_tts_text_format() const;
    QString inline_timestamp_template() const;
    void set_inline_timestamp_template(const QString &value);
    int inline_timestamp_min_interval() const;
    void set_inline_timestamp_min_interval(int value);
    QString default_tts_model_for_mnt_lang(const QString &lang);
    void set_default_tts_model_for_mnt_lang(const QString &lang,
                                            const QString &value);
    QString default_stt_model_for_mnt_lang(const QString &lang);
    void set_default_stt_model_for_mnt_lang(const QString &lang,
                                            const QString &value);
    int qt_style_idx() const;
    void set_qt_style_idx(int value);
    QString qt_style_name() const;
    void set_qt_style_name(const QString &value);
    void set_qt_style_auto(bool value);
    bool qt_style_auto() const;
    bool restart_required() const;
    void set_notepad_font(const QFont &value);
    QFont notepad_font() const;
    void set_text_file_format(text_file_format_t value);
    text_file_format_t text_file_format() const;
    void set_video_file_format(video_file_format_t value);
    video_file_format_t video_file_format() const;
    void set_audio_format(audio_format_t value);
    audio_format_t audio_format() const;
    void set_audio_quality(audio_quality_t value);
    audio_quality_t audio_quality() const;
    QString mtag_album_name() const;
    void set_mtag_album_name(const QString &value);
    QString mtag_artist_name() const;
    void set_mtag_artist_name(const QString &value);
    QString audio_format_str() const;
    hotkeys_type_t hotkeys_type() const;
    void set_hotkeys_type(hotkeys_type_t value);
    QVariantList hotkeys_table() const;
    Q_INVOKABLE void reset_hotkey(const QString &id);
    Q_INVOKABLE void set_hotkey(const QString &id, const QString &value);
#define X(name, ...)                              \
    QString hotkey_##name() const;                \
    void set_hotkey_##name(const QString &value); \
    Q_INVOKABLE void reset_hotkey_##name();
    HOTKEY_TABLE
#undef X
    desktop_notification_policy_t desktop_notification_policy() const;
    void set_desktop_notification_policy(desktop_notification_policy_t value);
    bool desktop_notification_details() const;
    void set_desktop_notification_details(bool value);
    bool actions_api_enabled() const;
    void set_actions_api_enabled(bool value);
    bool diacritizer_enabled() const;
    void set_diacritizer_enabled(bool value);
    std::underlying_type_t<addon_flags_t> addon_flags() const;
    std::underlying_type_t<system_flags_t> system_flags() const;
    std::underlying_type_t<error_flags_t> error_flags() const;
    void set_sub_min_segment_dur(unsigned int value);
    unsigned int sub_min_segment_dur() const;
    void set_sub_min_line_length(unsigned int value);
    unsigned int sub_min_line_length() const;
    void set_sub_max_line_length(unsigned int value);
    unsigned int sub_max_line_length() const;
    bool sub_break_lines() const;
    void set_sub_break_lines(bool value);
    bool keep_last_note() const;
    void set_keep_last_note(bool value);
    file_import_action_t file_import_action() const;
    void set_file_import_action(file_import_action_t value);
    default_export_tab_t default_export_tab() const;
    void set_default_export_tab(default_export_tab_t value);
    int mix_volume_change() const;
    void set_mix_volume_change(int value);
    int settings_stt_engine_idx() const;
    void set_settings_stt_engine_idx(int value);
    int settings_tts_engine_idx() const;
    void set_settings_tts_engine_idx(int value);
    unsigned int hint_done_flags() const;
    Q_INVOKABLE void set_hint_done(settings::hint_done_flags_t value);
    Q_INVOKABLE void reset_hints();
    tts_subtitles_sync_mode_t tts_subtitles_sync() const;
    void set_tts_subtitles_sync(tts_subtitles_sync_mode_t value);
    tts_tag_mode_t tts_tag_mode() const;
    void set_tts_tag_mode(tts_tag_mode_t value);
    bool subtitles_support() const;
    void set_subtitles_support(bool value);
    QVariantList trans_rules();
    std::vector<trans_rule_t> trans_rules_parsed();
    void set_trans_rules(const QVariantList &value);
    QVariantList tts_voice_prompts() const;
    QStringList tts_voice_prompt_names() const;
    void set_tts_voice_prompts(const QVariantList &value);
    QString tts_active_voice_prompt() const;
    void set_tts_active_voice_prompt(const QString &value);
    int tts_active_voice_prompt_idx() const;
    void set_tts_active_voice_prompt_idx(int idx);
    QString tts_active_voice_prompt_for_in_mnt() const;
    void set_tts_active_voice_prompt_for_in_mnt(const QString &value);
    int tts_active_voice_prompt_for_in_mnt_idx() const;
    void set_tts_active_voice_prompt_for_in_mnt_idx(int idx);
    QString tts_active_voice_prompt_for_out_mnt() const;
    void set_tts_active_voice_prompt_for_out_mnt(const QString &value);
    int tts_active_voice_prompt_for_out_mnt_idx() const;
    void set_tts_active_voice_prompt_for_out_mnt_idx(int idx);
    fake_keyboard_type_t fake_keyboard_type() const;
    void set_fake_keyboard_type(fake_keyboard_type_t value);
    QString tts_desc_of_voice_prompt(const QString &name) const;
    std::optional<voice_profile_prompt_t> tts_voice_prompt(
        const QString &name) const;
    void tts_update_voice_prompt(const QString &name,
                                 const voice_profile_prompt_t &voice_prompt);
    void tts_delete_voice_prompt(const QString &name);
    void tts_clone_voice_prompt(const QString &name);
    voice_profile_type_t active_voice_profile_type() const;
    void set_active_voice_profile_type(voice_profile_type_t value);

    Q_INVOKABLE QUrl app_icon() const;
    Q_INVOKABLE bool py_supported() const;
    Q_INVOKABLE bool hw_accel_supported() const;
    Q_INVOKABLE bool is_wayland() const;
    Q_INVOKABLE bool is_xcb() const;
    Q_INVOKABLE bool is_flatpak() const;
    Q_INVOKABLE bool is_flatpak_tiny() const;
    Q_INVOKABLE bool is_kde() const { return m_kde; }
    Q_INVOKABLE bool device_has_cutout() const;
    Q_INVOKABLE QStringList qt_styles() const;
    Q_INVOKABLE bool file_exists(const QString &file_path) const;
    Q_INVOKABLE QString
    add_ext_to_audio_filename(const QString &filename) const;
    Q_INVOKABLE QString
    add_ext_to_audio_file_path(const QString &file_path) const;
    Q_INVOKABLE QString
    base_name_from_file_path(const QString &file_path) const;
    Q_INVOKABLE QString file_path_from_url(const QUrl &file_url) const;
    Q_INVOKABLE QUrl url_from_file_path(const QString &file_path) const;
    Q_INVOKABLE QString dir_of_file(const QString &file_path) const;
    Q_INVOKABLE audio_format_t
    filename_to_audio_format(const QString &filename) const;
    static QString audio_format_str_from_filename(
        settings::audio_format_t audio_format, const QString &filename);
    static QString audio_ext_from_filename(
        settings::audio_format_t audio_format, const QString &filename);
    static audio_format_t audio_format_from_filename(const QString &filename);
    static audio_format_t audio_format_from_filename(
        audio_format_t audio_format, const QString &filename);
    static audio_format_t filename_to_audio_format_static(
        const QString &filename);
    Q_INVOKABLE QString
    add_ext_to_text_file_filename(const QString &filename) const;
    Q_INVOKABLE QString
    add_ext_to_text_file_path(const QString &file_path) const;
    Q_INVOKABLE text_file_format_t
    filename_to_text_file_format(const QString &filename) const;
    static QString text_file_ext_from_filename(const QString &filename);
    static text_file_format_t text_file_format_from_filename(
        const QString &filename);
    static text_file_format_t filename_to_text_file_format_static(
        const QString &filename);
    Q_INVOKABLE QString
    add_ext_to_video_file_filename(const QString &filename) const;
    Q_INVOKABLE QString
    add_ext_to_video_file_path(const QString &file_path) const;
    Q_INVOKABLE video_file_format_t
    filename_to_video_file_format(const QString &filename) const;
    static QString video_file_ext_from_filename(const QString &filename);
    static video_file_format_t video_file_format_from_filename(
        const QString &filename);
    static video_file_format_t filename_to_video_file_format_static(
        const QString &filename);
    Q_INVOKABLE bool is_debug() const;
    Q_INVOKABLE bool is_native_style() const;
    Q_INVOKABLE void trans_rule_set_target_stt(int index, bool enabled);
    Q_INVOKABLE void trans_rule_set_target_tts(int index, bool enabled);
    Q_INVOKABLE void trans_rule_delete(int index);
    Q_INVOKABLE void trans_rule_delete_multiple(const QVariantList &indexes);
    Q_INVOKABLE void trans_rule_move_up(int index);
    Q_INVOKABLE void trans_rule_move_down(int index);
    Q_INVOKABLE void trans_rule_clone(int index);
#ifdef USE_SFOS
    Q_INVOKABLE QUrl url_to_icon(const QString &icon_id) const {
        return m_icon_provider->requestFile(icon_id);
    }
    QQuickImageProvider *get_icon_provider() { return m_icon_provider.get(); }
#endif
    static QVariantList trans_rule_to_vrule(const QJsonObject &jrule);
    static std::optional<settings::trans_rule_t> trans_rule_from_json(
        const QJsonObject &jrule);
    static QJsonObject trans_rule_to_jrule(const QVariantList &vrule);
    static QJsonObject trans_rule_to_json(const trans_rule_t &rule);
    static QVariantList trans_rules_from_json_file(const QString &file_path);
    static /*success=*/bool trans_rules_to_json_file(
        const QString &file_path, const QVariantList &vrules);
    void update_trans_rule(int index, const trans_rule_t &rule);

    // service
    QString models_dir() const;
    void set_models_dir(const QString &value);
    QUrl models_dir_url() const;
    void set_models_dir_url(const QUrl &value);
    QString models_dir_name() const;
    QString cache_dir() const;
    void set_cache_dir(const QString &value);
    QUrl cache_dir_url() const;
    void set_cache_dir_url(const QUrl &value);
    bool restore_punctuation() const;
    void set_restore_punctuation(bool value);
    QStringList enabled_models();
    void set_enabled_models(const QStringList &value);
    QString audio_input_device() const;
    void set_audio_input_device(const QString &value);
    py_scan_mode_t py_scan_mode() const;
    void set_py_scan_mode(py_scan_mode_t value);
    int num_threads() const;
    void set_num_threads(int value);
    void set_cache_audio_format(cache_audio_format_t value);
    cache_audio_format_t cache_audio_format() const;
    void set_cache_policy(cache_policy_t value);
    cache_policy_t cache_policy() const;
    QString default_stt_model() const;
    void set_default_stt_model(const QString &value);
    QString default_stt_model_for_lang(const QString &lang);
    void set_default_stt_model_for_lang(const QString &lang,
                                        const QString &value);
    QString default_tts_model() const;
    void set_default_tts_model(const QString &value);
    QString default_tts_model_for_lang(const QString &lang);
    void set_default_tts_model_for_lang(const QString &lang,
                                        const QString &value);
    QString default_mnt_lang() const;
    void set_default_mnt_lang(const QString &value);
    QString default_mnt_out_lang() const;
    void set_default_mnt_out_lang(const QString &value);
    bool gpu_override_version() const;
    void set_gpu_override_version(bool value);
    QString gpu_overrided_version();
    void set_gpu_overrided_version(QString new_value);
    unsigned int scan_flags() const;
    void set_scan_flags(unsigned int flags);

#define X(name)                            \
    bool name##_autolang_with_sup() const; \
    void set_##name##_autolang_with_sup(bool value);
    X(whisper)
#undef X
#define X(name, ...)                                       \
    bool name##_gpu_flash_attn() const;                    \
    void set_##name##_gpu_flash_attn(bool value);          \
    Q_INVOKABLE void reset_##name##_gpu_flash_attn();      \
    int name##_cpu_threads() const;                        \
    void set_##name##_cpu_threads(int value);              \
    Q_INVOKABLE void reset_##name##_cpu_threads();         \
    int name##_beam_search() const;                        \
    void set_##name##_beam_search(int value);              \
    Q_INVOKABLE void reset_##name##_beam_search();         \
    option_t name##_audioctx_size() const;                 \
    void set_##name##_audioctx_size(option_t value);       \
    Q_INVOKABLE void reset_##name##_audioctx_size();       \
    int name##_audioctx_size_value() const;                \
    void set_##name##_audioctx_size_value(int value);      \
    engine_profile_t name##_profile() const;               \
    void set_##name##_profile(engine_profile_t value);     \
    Q_INVOKABLE void reset_##name##_audioctx_size_value(); \
    Q_INVOKABLE void reset_##name##_options();             \
    int name##_temperature() const;                        \
    void set_##name##_temperature(int value);              \
    Q_INVOKABLE void reset_##name##_temperature();         \
    int name##_repetition_penalty() const;                 \
    void set_##name##_repetition_penalty(int value);       \
    Q_INVOKABLE void reset_##name##_repetition_penalty();  \
    QString name##_compute_type() const;                   \
    void set_##name##_compute_type(const QString &value);  \
    Q_INVOKABLE void reset_##name##_compute_type();
    WHISPER_ENGINE_TABLE
#undef X
#define X(_name, _2, _gpu, ...) X##_gpu(_name)
#define Xfalse(name)
#define Xtrue(name)                                     \
    bool name##_use_gpu() const;                        \
    void set_##name##_use_gpu(bool value);              \
    Q_INVOKABLE bool has_##name##_gpu_device() const;   \
    QStringList name##_gpu_devices() const;             \
    QString name##_gpu_device() const;                  \
    QString name##_auto_gpu_device() const;             \
    void set_##name##_gpu_device(const QString &value); \
    int name##_gpu_device_idx() const;                  \
    void set_##name##_gpu_device_idx(int value);
    STT_ENGINE_TABLE
    TTS_ENGINE_TABLE
#undef X
#undef Xtrue
#undef Xfalse

   signals:
    // app
    void update_setting_requested(const QString &name, const QVariant &value);
#define X(name, ...) void name##_changed();
    SETTINGS_PROPERTY_TABLE
#undef X
#define X(name, _) void hw_scan_##name##_changed();
    GPU_SCAN_TABLE
#undef X
    void note_changed();
    void insert_mode_changed();
    void mode_changed();
    void audio_file_save_dir_changed();
    void video_file_save_dir_changed();
    void text_file_save_dir_changed();
    void file_open_dir_changed();
    void prev_app_ver_changed();
    void default_tts_models_for_mnt_changed(const QString &lang);
    void default_stt_models_for_mnt_changed(const QString &lang);
    void qt_style_changed();
    void restart_required_changed();
    void notepad_font_changed();
    void text_file_format_changed();
    void video_file_format_changed();
    void audio_format_changed();
    void audio_quality_changed();
    void mtag_album_name_changed();
    void mtag_artist_name_changed();
    void hotkeys_changed();
    void hotkeys_type_changed();
    void hotkeys_table_changed();
    void desktop_notification_policy_changed();
    void desktop_notification_details_changed();
    void actions_api_enabled_changed();
    void diacritizer_enabled_changed();
    void mnt_text_format_changed();
    void stt_tts_text_format_changed();
    void inline_timestamp_template_changed();
    void inline_timestamp_min_interval_changed();
    void addon_flags_changed();
    void system_flags_changed();
    void hint_done_flags_changed();
    void sub_config_changed();
    void keep_last_note_changed();
    void file_import_action_changed();
    void default_export_tab_changed();
    void tts_subtitles_sync_changed();
    void mix_volume_change_changed();
    void error_flags_changed();
    void settings_stt_engine_idx_changed();
    void settings_tts_engine_idx_changed();
    void tts_tag_mode_changed();
    void subtitles_support_changed();
    void trans_rules_changed();
    void tts_voice_prompts_changed();
    void tts_active_voice_prompt_changed();
    void tts_active_voice_prompt_for_in_mnt_changed();
    void tts_active_voice_prompt_for_out_mnt_changed();
    void fake_keyboard_type_changed();
    void active_voice_profile_type_changed();

    // service
    void models_dir_changed();
    void cache_dir_changed();
    void restore_punctuation_changed();
    void default_stt_model_changed();
    void default_stt_models_changed(const QString &lang);
    void default_tts_model_changed();
    void default_tts_models_changed(const QString &lang);
    void default_mnt_lang_changed();
    void default_mnt_out_lang_changed();
    void audio_input_device_changed();
    void py_scan_mode_changed();
    void cache_audio_format_changed();
    void cache_policy_changed();
    void num_threads_changed();
    void gpu_override_version_changed();
    void gpu_overrided_version_changed();
    void gpu_devices_changed();
    void scan_flags_changed();

#define X(name, ...) void name##_changed();
    WHISPER_ENGINE_TABLE
#undef X
#define X(_name, _2, _gpu, ...) X##_gpu(_name)
#define Xfalse(name)
#define Xtrue(name)                   \
    void name##_gpu_device_changed(); \
    void name##_use_gpu_changed();
    STT_ENGINE_TABLE
    TTS_ENGINE_TABLE
#undef X
#undef Xtrue
#undef Xfalse

   private:
    static constexpr auto *JSON_OBJECT_TYPE_KEY = "obj_type";
    static constexpr auto *JSON_OBJECT_TYPE_TRANS_RULE = "trans_rule";

    inline static const QString settings_filename =
        QStringLiteral("settings.conf");
    inline static const QString rules_settings_filename =
        QStringLiteral("rules.json");
    inline static const QString default_qt_style =
        QStringLiteral("org.kde.desktop");
    inline static const QString default_qt_style_fallback =
        QStringLiteral("org.kde.breeze");
    bool m_restart_required = false;
#define X(_name, _2, _gpu, ...) X##_gpu(_name)
#define Xfalse(name)
#define Xtrue(name) QStringList m_##name##_gpu_devices;
    STT_ENGINE_TABLE
    TTS_ENGINE_TABLE
#undef X
#undef Xtrue
#undef Xfalse
    std::vector<QString> m_rocm_gpu_versions;
    std::underlying_type_t<addon_flags_t> m_addon_flags =
        addon_flags_t::AddonNone;
    std::underlying_type_t<error_flags_t> m_error_flags =
        error_flags_t::ErrorNoError;
    std::underlying_type_t<system_flags_t> m_system_flags =
        system_flags_t::SystemNone;
    bool m_native_style = false;
    bool m_kde = false;
    QVariantList m_trans_rules;
    QStringList m_available_qt_styles;
#ifdef USE_SFOS
    std::unique_ptr<icon_provider> m_icon_provider;
#endif

#define X(xname, xtype, ...)                             \
    static xtype normalized_##xname(const xtype &value); \
    static xtype cast_num_##xname(double num_value);
    SETTINGS_PROPERTY_TABLE
#undef X

    static QString settings_dir();
    static QString settings_filepath();
    static QString rules_settings_filepath();
    void set_restart_required(bool value);
    void enforce_num_threads() const;
    void add_error_flags(error_flags_t new_flag);
    void update_addon_flags();
    void update_system_flags();
    static QVariantList make_default_trans_rules();
    static QVariantList trans_rule_to_vrule(const trans_rule_t &trans_rule);
    static std::optional<settings::trans_rule_t> trans_rule_from_vrule(
        const QVariantList &vrule);
    void trans_rule_set_flag(int index, unsigned int mask, bool enabled);
    void migrate_trans_rules_to_json_file();
    static QVariantList make_default_tts_voice_prompts();
    int tts_index_of_voice_prompt(const QString &name) const;
    QString tts_name_of_voice_prompt(const QString &name) const;
    static bool hw_engine_disabled(
        hw_t hw_type,
        std::underlying_type_t<hw_feature_flags_t> hw_feature_flags);
    static QString device_id();
    static QString default_app_logger_file();
    static QString default_service_logger_file();
#ifdef USE_DESKTOP
    static portal_appearance_t portal_appearance_info();
#endif
    static bool verify_client_setting(const QString &scope,
                                      const QString &name);

    QString m_note;
};

#endif  // SETTINGS_H
