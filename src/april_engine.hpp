/* Copyright (C) 2023-2026 Michal Kosciesza <michal@mkiol.net>
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

#ifndef APRIL_ENGINE_H
#define APRIL_ENGINE_H

#include <april-asr/april_api.h>

#include <optional>
#include <string>
#include <vector>

#include "stt_engine.hpp"
#include "text_tools.hpp"

struct VoskModel;
struct VoskRecognizer;

class april_engine : public stt_engine {
   public:
    april_engine(config_t config, callbacks_t call_backs);
    ~april_engine() override;

   private:
    inline static const size_t m_speech_max_size = k_sample_rate * 60;  // 60s

    AprilASRModel m_model = nullptr;
    AprilASRSession m_session = nullptr;
    std::string m_result;
    std::string m_result_prev_segment;
    size_t m_result_size_consumed = 0;
    std::optional<size_t> m_prev_segment_start_time;
    std::optional<size_t> m_prev_segment_end_time;
    size_t m_prev_segment_dur_per_token = 0;
    std::vector<text_tools::segment_t> m_segments;

    samples_process_result_t process_audio_impl(bool vad_status, bool sof,
                                                bool eof) override;
    void reset_impl() override;
    void start_processing_impl() override;
    stt_capa_flags_t engine_capability() const override;

    void create_model();
    void restart_session(bool force);
    void decode_speech(s16_buf_t& buf, bool eof);
    static void decode_handler(void* user_data, AprilResultType result_type,
                               size_t size, const AprilToken* token);
};

#endif  // APRIL_ENGINE_H
