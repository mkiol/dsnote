/* Copyright (C) 2023-2026 Michal Kosciesza <michal@mkiol.net>
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

#ifndef VOSK_ENGINE_H
#define VOSK_ENGINE_H

#include <string>
#include <vector>

#include "stt_engine.hpp"
#include "text_tools.hpp"

struct VoskModel;
struct VoskRecognizer;

class vosk_engine : public stt_engine {
   public:
    vosk_engine(config_t config, callbacks_t call_backs);
    ~vosk_engine() override;
    static bool available();

   private:
    struct vosk_api {
        VoskModel* (*vosk_model_new)(const char* model_path) = nullptr;
        void (*vosk_model_free)(VoskModel* model) = nullptr;
        VoskRecognizer* (*vosk_recognizer_new)(VoskModel* model,
                                               float sample_rate) = nullptr;
        void (*vosk_recognizer_reset)(VoskRecognizer* recognizer) = nullptr;
        void (*vosk_recognizer_free)(VoskRecognizer* recognizer) = nullptr;
        int (*vosk_recognizer_accept_waveform_s)(VoskRecognizer* recognizer,
                                                 const short* data,
                                                 int length) = nullptr;
        const char* (*vosk_recognizer_partial_result)(
            VoskRecognizer* recognizer) = nullptr;
        const char* (*vosk_recognizer_final_result)(
            VoskRecognizer* recognizer) = nullptr;
        void (*vosk_recognizer_set_words)(VoskRecognizer* recognizer,
                                          int words) = nullptr;

        auto ok() const {
            return vosk_model_new && vosk_model_free && vosk_recognizer_new &&
                   vosk_recognizer_reset && vosk_recognizer_free &&
                   vosk_recognizer_accept_waveform_s &&
                   vosk_recognizer_partial_result &&
                   vosk_recognizer_final_result && vosk_recognizer_set_words;
        }
    };

    inline static const size_t m_speech_max_size = k_sample_rate * 60;  // 60s

    vosk_api m_vosk_api;
    void* m_lib_handle = nullptr;
    VoskModel* m_vosk_model = nullptr;
    VoskRecognizer* m_vosk_recognizer = nullptr;

    samples_process_result_t process_audio_impl(bool vad_status, bool sof,
                                                bool eof) override;
    void reset_impl() override;
    void start_processing_impl() override;
    stt_capa_flags_t engine_capability() const override;

    void open_lib();
    void create_model();
    void restart_recognizer(bool force);
    void decode_speech(const s16_buf_t& buf, bool eof);
    void push_inbuf_to_samples();
    std::pair<std::string, std::vector<text_tools::segment_t>>
    segments_from_json(const char* str);
};

#endif  // VOSK_ENGINE_H
