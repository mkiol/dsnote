/* Copyright (C) 2023-2026 Michal Kosciesza <michal@mkiol.net>
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

#ifndef FASTERWHISPER_ENGINE_H
#define FASTERWHISPER_ENGINE_H

#undef slots
#include <pybind11/embed.h>
#include <pybind11/pytypes.h>
#define slots Q_SLOTS

#include <optional>

#include "stt_engine.hpp"

namespace py = pybind11;

class fasterwhisper_engine : public stt_engine {
   public:
    fasterwhisper_engine(config_t config, callbacks_t call_backs);
    ~fasterwhisper_engine() override;

   private:
    inline static const size_t m_speech_max_size = k_sample_rate * 60;  // 60s
    inline static const int m_threads = 8;

    std::optional<py::object> m_model;
    bool m_auto_lang = false;

    void create_model();
    samples_process_result_t process_audio_impl(bool vad_status, bool sof,
                                                bool eof) override;
    void decode_speech(const f32_buf_t& buf);
    void stop_processing_impl() override;
    void start_processing_impl() override;
    void stop();
    static bool compute_type_valid(const std::string& compute_type);
};

#endif  // FASTERWHISPER_ENGINE_H
