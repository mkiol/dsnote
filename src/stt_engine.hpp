/* Copyright (C) 2023-2026 Michal Kosciesza <michal@mkiol.net>
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

#ifndef STT_ENGINE_H
#define STT_ENGINE_H

#include <array>
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <cstdint>
#include <functional>
#include <mutex>
#include <optional>
#include <ostream>
#include <string>
#include <thread>
#include <utility>

#ifdef DUMP_AUDIO_TO_FILE
#include <fstream>
#include <memory>
#endif

#include "denoiser.hpp"
#include "vad.hpp"

#ifdef USE_PY
#include "punctuator.hpp"
#endif

using namespace std::chrono_literals;

class stt_engine {
   public:
    enum class speech_mode_t : uint8_t {
        continuous = 0,
        continuous_partial = 1,
        single_sentence = 2,
    };
    friend std::ostream& operator<<(std::ostream& os, speech_mode_t mode);

    enum class speech_detection_status_t : uint8_t {
        no_speech = 0,
        speech_detected = 1,
        decoding = 2,
        initializing = 3,
    };
    friend std::ostream& operator<<(std::ostream& os,
                                    speech_detection_status_t status);

    enum class vad_mode_t : uint8_t {
        aggressiveness0 = 0,
        aggressiveness1 = 1,
        aggressiveness2 = 2,
        aggressiveness3 = 3,
    };
    friend std::ostream& operator<<(std::ostream& os, vad_mode_t mode);

    enum class gpu_api_t : uint8_t { opencl, cuda, rocm, vulkan };
    friend std::ostream& operator<<(std::ostream& os, gpu_api_t api);

    enum class audio_ctx_conf_t : uint8_t { dynamic, no_change, custom };
    friend std::ostream& operator<<(std::ostream& os, audio_ctx_conf_t conf);

    enum class text_format_t : uint8_t { raw, subrip, inline_timestamp };
    friend std::ostream& operator<<(std::ostream& os,
                                    text_format_t text_format);

    struct model_files_t {
        std::string model_file;
        std::string scorer_file;
        std::string ttt_model_file;
        std::string hanzi_to_pinyin_dict_path;

        auto operator<=>(const model_files_t&) const = default;
    };
    friend std::ostream& operator<<(std::ostream& os,
                                    const model_files_t& model_files);

    struct sub_config_t {
        size_t min_segment_dur = 0;
        size_t min_line_length = 0;
        size_t max_line_length = 0;
    };
    friend std::ostream& operator<<(std::ostream& os,
                                    const sub_config_t& sub_config);

    struct callbacks_t {
        std::function<void(const std::string& text, const std::string& lang)>
            text_decoded;
        std::function<void(const std::string& text, const std::string& lang)>
            intermediate_text_decoded;
        std::function<void(speech_detection_status_t status)>
            speech_detection_status_changed;
        std::function<void()> sentence_timeout;
        std::function<void()> eof;
        std::function<void()> error;
        std::function<void()> stopping;
        std::function<void()> stopped;
    };

    struct gpu_device_t {
        int id = -1;
        gpu_api_t api = gpu_api_t::opencl;
        std::string name;
        std::string platform_name;
        bool flash_attn = false;

        auto operator<=>(const gpu_device_t&) const = default;
    };
    friend std::ostream& operator<<(std::ostream& os,
                                    const gpu_device_t& gpu_device);

    struct whisper_config_t {
        bool translate = false;
        unsigned int cpu_threads = 4;
        unsigned int beam_search = 5;
        audio_ctx_conf_t audio_ctx_conf = audio_ctx_conf_t::dynamic;
        int audio_ctx_size = 1500;
        float temperature = 0.0;
        float repetition_penalty = 1.0;
        std::string compute_type;  // used in faster-whisper

        auto operator<=>(const whisper_config_t&) const = default;
    };
    friend std::ostream& operator<<(std::ostream& os,
                                    const whisper_config_t& config);

    struct config_t {
        std::string lang;
        std::string lang_code;
        model_files_t model_files;
        std::string cache_dir;
        std::string lib_dir;
        speech_mode_t speech_mode = speech_mode_t::continuous_partial;
        vad_mode_t vad_mode = vad_mode_t::aggressiveness3;
        bool speech_started = false;
        bool insert_stats = false;
        bool use_gpu = false;
        bool use_denoiser = false;
        text_format_t text_format = text_format_t::raw;
        std::string inline_timestamp_template;
        int inline_timestamp_min_interval = 30;
        std::string options;
        gpu_device_t gpu_device;
        std::vector<int> available_devices;
        sub_config_t sub_config;
        std::string initial_prompt;
        std::optional<whisper_config_t> whisper_config;

        bool has_option(char c) const {
            return options.find(c) != std::string::npos;
        }
    };
    friend std::ostream& operator<<(std::ostream& os, const config_t& config);

    stt_engine(config_t config, callbacks_t call_backs);
    stt_engine(const stt_engine&) = delete;
    stt_engine& operator=(const stt_engine&) = delete;
    stt_engine(stt_engine&&) = delete;
    stt_engine& operator=(stt_engine&&) = delete;
    virtual ~stt_engine();

    std::pair<char*, size_t> borrow_buf();
    void return_buf(const char* c_buf, size_t size, bool sof, bool eof);
    void start();
    void stop();
    void request_stop();
    bool started() const;
    bool stopping() const;
    void restart() { m_restart_requested = true; }
    speech_detection_status_t speech_detection_status() const;
    void set_speech_mode(speech_mode_t mode);
    auto speech_mode() const { return m_config.speech_mode; }
    void set_speech_started(bool value);
    auto speech_status() const { return m_config.speech_started; }
    const model_files_t& model_files() const { return m_config.model_files; }
    const std::string& lang() const { return m_config.lang; }
    const std::string& lang_code() const { return m_config.lang_code; }
    auto use_gpu() const { return m_config.use_gpu; }
    auto gpu_device() const { return m_config.gpu_device; }
    auto text_format() const { return m_config.text_format; }
    void set_text_format(text_format_t value) { m_config.text_format = value; }
    void set_sub_config(sub_config_t value) { m_config.sub_config = value; }
    bool stop_requested() const { return m_thread_exit_requested; }
    void set_insert_stats(bool value) { m_config.insert_stats = value; }
    void set_inline_timestamp_template(std::string value) {
        m_config.inline_timestamp_template = std::move(value);
    }
    void set_inline_timestamp_min_interval(int value) {
        m_config.inline_timestamp_min_interval = value;
    }
    void set_initial_prompt(std::string value) {
        m_config.initial_prompt = std::move(value);
    }
    auto whisper_config() const { return m_config.whisper_config; }
    void set_whisper_config(whisper_config_t whisper_config) {
        m_config.whisper_config.emplace(std::move(whisper_config));
    }

   protected:
    using f32_buf_t = std::vector<float>;
    using s16_buf_t = std::vector<int16_t>;

    enum stt_capa_flags_t : uint8_t {
        stt_capa_none = 0U,
        stt_capa_intermediate_decode = 1U << 0U,
    };

    enum class lock_type_t : uint8_t { free, processed, borrowed };
    friend std::ostream& operator<<(std::ostream& os, lock_type_t lock_type);

    enum class flush_t : uint8_t { regular, eof, exit, restart };
    friend std::ostream& operator<<(std::ostream& os, flush_t flush_type);

    enum class samples_process_result_t : uint8_t {
        wait_for_samples,
        no_samples_needed,
    };
    friend std::ostream& operator<<(std::ostream& os,
                                    samples_process_result_t result);

    enum class state_t : uint8_t { idle, initializing, decoding };
    friend std::ostream& operator<<(std::ostream& os, state_t state);

    inline static const size_t k_sample_rate = 16000;  // 1s
    inline static const size_t k_in_buf_max_size = 24000;
    inline static const size_t k_speech_max_size = k_sample_rate * 60;  // 60s
    inline static const unsigned int k_min_text_size = 4;
    inline static const size_t k_max_raw_buf_size = 1048576;  // 1MB
    inline static const auto k_timeout = 10s;
    inline static const std::string k_file_buf_filename = "stt_buf.pcm";

    struct in_buf_t {
        using buf_t = std::array<s16_buf_t::value_type, k_in_buf_max_size>;
        buf_t buf{};
        buf_t::size_type size = 0;
        bool sof = true;
        bool eof = false;
        std::atomic<lock_type_t> lock = lock_type_t::free;
        [[nodiscard]] bool full() const { return size == buf.size(); }
        void clear() {
            size = 0;
            sof = false;
            eof = false;
        }
    };

    config_t m_config;
    callbacks_t m_call_backs;
    std::thread m_processing_thread;
    std::mutex m_processing_mtx;
    std::condition_variable m_processing_cv;
    bool m_thread_exit_requested = false;
    in_buf_t m_in_buf;
    std::optional<std::string> m_intermediate_text;
    std::string m_intermediate_lang;
    vad m_vad;
    denoiser m_denoiser{{
        .task_flags = denoiser::task_flags_t::task_denoise_hard |
                      denoiser::task_flags_t::task_normalize,
        .sample_rate = 16000,
    }};
    speech_detection_status_t m_speech_detection_status =
        speech_detection_status_t::no_speech;
    bool m_restart_requested = false;
    std::optional<std::chrono::steady_clock::time_point> m_start_time;
    state_t m_state = state_t::idle;
#ifdef USE_PY
    std::optional<punctuator> m_punctuator;
#endif
    unsigned int m_segment_offset = 0;
    size_t m_segment_time_offset = 0;
    size_t m_segment_time_discarded_before = 0;
    size_t m_segment_time_discarded_after = 0;
    std::optional<size_t> m_last_inline_timestamp_t0;
    std::unique_ptr<std::fstream> m_raw_buf_file;
    std::vector<char> m_raw_buf;
    s16_buf_t m_speech_buf;

#ifdef DUMP_AUDIO_TO_FILE
    std::unique_ptr<std::ofstream> m_file_audio_input;
    std::unique_ptr<std::ofstream> m_file_audio_after_denoise;
    std::unique_ptr<std::ofstream> m_file_audio_after_vad;
    std::unique_ptr<std::ofstream> m_file_audio_before_decoding;
#endif

    /* --- engine class should implement the following functions: */
    virtual samples_process_result_t process_audio_impl(bool vad_status,
                                                        bool sof, bool eof);
    virtual void reset_impl();
    virtual void stop_processing_impl();
    virtual void start_processing_impl();
    virtual stt_capa_flags_t engine_capability() const;
    /* --- end */

    static void trim(std::string& s);
    static std::string merge_texts(const std::string& old_text,
                                   std::string&& new_text);
    void flush(flush_t type);
    bool lock_buf(lock_type_t desired_lock);
    bool lock_buf_for_processing();
    void free_buf(lock_type_t lock);
    void free_buf();
    void set_speech_detection_status(speech_detection_status_t status);
    void set_intermediate_text(const std::string& text,
                               const std::string& lang);
    void set_state(state_t new_state);
    void reset_in_processing();
    void process();
    bool sentence_timer_timed_out();
    void restart_sentence_timer();
    void create_punctuator();
    void reset_segment_counters();
    samples_process_result_t process_audio();
    static bool file_exists(const std::string& file_path);
    static void set_env(const char* name, const char* value, bool force);
    static void push_to_f32_buf(const s16_buf_t::value_type* data,
                                s16_buf_t::size_type size, f32_buf_t& f32_buf);
    void push_speech_buf_to_f32_buf(f32_buf_t& f32_buf) const;
    f32_buf_t speech_samples_f32() const;
    void push_s16_buf_to_speech_buf(const s16_buf_t::value_type* data,
                                    s16_buf_t::size_type size);
    void push_raw_buf_to_speech_buf();
    void push_to_raw_buf(const s16_buf_t::value_type* data,
                         s16_buf_t::size_type size);
    void make_raw_buf_file();
    void remove_file_buf();
    std::string report_stats(size_t nb_samples, size_t sample_rate,
                             size_t processing_duration_ms);
};

#endif  // STT_ENGINE_H
