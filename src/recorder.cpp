/* Copyright (C) 2023-2026 Michal Kosciesza <michal@mkiol.net>
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

#include "recorder.hpp"

#include <qglobal.h>

#if QT_VERSION >= QT_VERSION_CHECK(6, 0, 0)
#include <QAudioDevice>
#include <QMediaDevices>
#endif
#include <QAudioFormat>
#include <QDebug>
#include <QFileInfo>
#include <chrono>

#include "denoiser.hpp"
#include "media_compressor.hpp"
#include "settings.h"

static bool has_audio_input(const QString& name) {
#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
    auto devices = QAudioDeviceInfo::availableDevices(QAudio::AudioInput);
    return std::find_if(devices.cbegin(), devices.cend(),
                        [&name](const auto& device) {
                            return device.deviceName() == name;
                        }) != devices.cend();
#else
    auto devices = QMediaDevices::audioInputs();
    return std::find_if(devices.cbegin(), devices.cend(),
                        [&name](const auto& device) {
                            return device.description() == name;
                        }) != devices.cend();
#endif
}

#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
static QAudioDeviceInfo audio_input_device(const QString& name) {
    auto devices = QAudioDeviceInfo::availableDevices(QAudio::AudioInput);
    auto it = std::find_if(
        devices.cbegin(), devices.cend(),
        [&name](const auto& device) { return device.deviceName() == name; });
    return it != devices.cend() ? *it : QAudioDeviceInfo{};
}
#else
static QAudioDevice audio_input_device(const QString& name) {
    auto devices = QMediaDevices::audioInputs();
    auto it = std::find_if(
        devices.cbegin(), devices.cend(),
        [&name](const auto& device) { return device.description() == name; });
    return it != devices.cend() ? *it : QAudioDevice{};
}
#endif

recorder::recorder(QString wav_file_path, QObject* parent)
    : QObject{parent}, m_wav_file_path{std::move(wav_file_path)} {
    init();
}

recorder::recorder(QString input_file_path, QString wav_file_path,
                   QObject* parent)
    : QObject{parent},
      m_input_file_path{std::move(input_file_path)},
      m_wav_file_path{std::move(wav_file_path)} {
    init();
}

recorder::~recorder() {
    cancel();
    if (m_processing_thread.joinable()) m_processing_thread.join();

    if (m_audio_source) m_audio_source->stop();
}

void recorder::cancel() {
    qDebug() << "recorder cancel requested";
    m_cancel_requested = true;
}

void recorder::init() {
#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
    using DeviceInfoType = QAudioDeviceInfo;
    DeviceInfoType defaultDevice = QAudioDeviceInfo::defaultInputDevice();
    auto get_device_name = [](DeviceInfoType device) {
        return device.deviceName();
    };
#else
    using DeviceInfoType = QAudioDevice;
    DeviceInfoType defaultDevice = QMediaDevices::defaultAudioInput();
    auto get_device_name = [](DeviceInfoType device) {
        return device.description();
    };
#endif

    if (!m_input_file_path.isEmpty()) {
        if (!QFileInfo::exists(m_input_file_path)) {
            qCritical() << "cannot open file:" << m_input_file_path;
            throw std::runtime_error{"cannot open file: " +
                                     m_input_file_path.toStdString()};
        }

        qDebug() << "using existing file for recording";
    } else {
        qDebug() << "using mic for recording";

        auto format = make_audio_format();

        DeviceInfoType device;
        auto input_name = settings::instance()->audio_input_device();
        if (input_name.isEmpty() || !has_audio_input(input_name)) {
            device = defaultDevice;
            if (device.isNull()) {
                qWarning() << "no audio input";
                throw std::runtime_error("no audio input");
            }

            input_name = get_device_name(device);
        } else {
            device = audio_input_device(input_name);
        }

        if (!device.isFormatSupported(format)) {
            qWarning() << "format not supported for audio input:"
                       << get_device_name(device);
            throw std::runtime_error("audio format is not supported");
        }

        qDebug() << "using audio input:" << get_device_name(device);
        m_audio_source = std::make_unique<AudioSourceType>(device, format);
#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
        connect(m_audio_source.get(), &QAudioInput::stateChanged, this,
                [this](QAudio::State new_state) {
                    qDebug() << "recorder state:" << new_state;
                    emit recording_changed();
                });
        connect(m_audio_source.get(), &QAudioInput::notify, this, [this]() {
            m_duration = m_audio_source->elapsedUSecs() / 1000000;
            emit duration_changed();
        });
#else
        connect(m_audio_source.get(), &QAudioSource::stateChanged, this,
                [this](QAudio::State new_state) {
                    qDebug() << "recorder state:" << new_state;
                    if (new_state == QtAudio::ActiveState) {
                        m_timer.start();
                    } else {
                        m_timer.stop();
                    }
                    emit recording_changed();
                });

        m_timer.setInterval(1000);
        m_timer.setSingleShot(false);
        connect(&m_timer, &QTimer::timeout, this, [this]() {
            m_duration = m_audio_source->elapsedUSecs() / 1000000;
            emit duration_changed();
        });
#endif
    }
}

QAudioFormat recorder::make_audio_format() {
    QAudioFormat format;
    format.setSampleRate(m_sample_rate);
    format.setChannelCount(m_num_channels);
#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
    format.setSampleSize(16);
    format.setCodec(QStringLiteral("audio/pcm"));
    format.setByteOrder(QAudioFormat::LittleEndian);
    format.setSampleType(QAudioFormat::SignedInt);
#else
    format.setSampleFormat(QAudioFormat::Int16);
#endif

    return format;
}

long long recorder::duration() const { return m_duration; }

struct wav_header {
    uint8_t RIFF[4] = {'R', 'I', 'F', 'F'};
    uint32_t chunk_size = 0;
    uint8_t WAVE[4] = {'W', 'A', 'V', 'E'};
    uint8_t fmt[4] = {'f', 'm', 't', ' '};
    uint32_t fmt_size = 16;
    uint16_t audio_format = 1;
    uint16_t num_channels = 0;
    uint32_t sample_rate = 0;
    uint32_t bytes_per_sec = 0;
    uint16_t block_align = 2;
    uint16_t bits_per_sample = 16;
    uint8_t data[4] = {'d', 'a', 't', 'a'};
    uint32_t data_size = 0;
};

static void write_wav_header(int sample_rate, int sample_width, int channels,
                             uint32_t num_samples, QFile& wav_file) {
    wav_header header;
    header.data_size = num_samples * sample_width * channels;
    header.chunk_size = header.data_size + sizeof(wav_header) - 8;
    header.sample_rate = sample_rate;
    header.num_channels = channels;
    header.bytes_per_sec = sample_rate * sample_width * channels;
    header.block_align = sample_width * channels;

    wav_file.write(reinterpret_cast<const char*>(&header), sizeof(wav_header));
}

void recorder::start() {
    if (!m_audio_source) return;

    qDebug() << "recorder start";

    m_audio_device.close();

    m_duration = 0;
    emit duration_changed();

    m_audio_device.setFileName(m_wav_file_path);
    if (m_audio_device.exists()) m_audio_device.remove();
    if (!m_audio_device.open(QIODevice::OpenModeFlag::ReadWrite)) {
        qWarning() << "failed to open audio dev";
        return;
    }
    m_audio_device.seek(sizeof(wav_header));
    m_audio_source->start(&m_audio_device);
}

void recorder::denoise(int sample_rate) {
    auto clean_ref_voice = settings::instance()->clean_ref_voice();

    denoiser::config_t config = {
        .task_flags = denoiser::task_flags_t::task_probs,
        .sample_rate = sample_rate,
        .full_size =
            static_cast<uint64_t>(m_audio_device.size() - sizeof(wav_header)),
    };
    if (clean_ref_voice) {
        config.task_flags |= (denoiser::task_flags_t::task_normalize_two_pass |
                              denoiser::task_flags_t::task_denoise);
    }

    auto start = std::chrono::steady_clock::now();

    denoiser dn{config};

    std::array<char, denoiser::frame_size * 100> buf;

    m_audio_device.seek(sizeof(wav_header));

    while (!m_cancel_requested) {
        auto size = m_audio_device.read(buf.data(), buf.size());
        if (size <= 0) break;

        dn.process_char(buf.data(), size);

        if (clean_ref_voice) {
            m_audio_device.seek(m_audio_device.pos() - size);
            m_audio_device.write(buf.data(), size);
        }

        if (static_cast<size_t>(size) < buf.size()) break;
    }

    if (clean_ref_voice) {
        m_audio_device.seek(sizeof(wav_header));

        while (!m_cancel_requested) {
            auto size = m_audio_device.read(buf.data(), buf.size());
            if (size <= 0) break;

            dn.normalize_second_pass_char(buf.data(), size);

            m_audio_device.seek(m_audio_device.pos() - size);
            m_audio_device.write(buf.data(), size);

            if (static_cast<size_t>(size) < buf.size()) break;
        }
    }

    auto dur = std::chrono::duration_cast<std::chrono::milliseconds>(
                   std::chrono::steady_clock::now() - start)
                   .count();

    qDebug() << "processing dur:" << dur;

    m_probs = dn.speech_probs();

    m_audio_device.seek(sizeof(wav_header));
}

void recorder::stop() {
    if (!m_audio_source) return;

    qDebug() << "recorder stop";

    m_audio_source->stop();

    unsigned long pos = m_audio_device.pos();

    if (pos <= sizeof(wav_header)) {
        qWarning() << "invalid size in recorded file";
        m_audio_device.close();
        return;
    }

    process();
}

void recorder::process_from_mic() {
    denoise(m_sample_rate);

    m_audio_device.seek(0);

    write_wav_header(m_sample_rate, 2, m_num_channels,
                     (m_audio_device.size() - sizeof(wav_header)) / 2,
                     m_audio_device);
}

void recorder::process_from_input_file() {
    try {
        media_compressor::stream_t stream;
        stream.media_type = media_compressor::media_type_t::audio;

        media_compressor::options_t opts{
            media_compressor::quality_t::vbr_medium,
            media_compressor::flag_force_mono_output,
            1.0,
            std::move(stream),
            {}};

        media_compressor{}.decompress_to_file({m_input_file_path.toStdString()},
                                              m_wav_file_path.toStdString(),
                                              opts);
    } catch (const std::runtime_error& error) {
        qCritical() << "cannot decompress file:" << error.what();
        return;
    }

    m_audio_device.setFileName(m_wav_file_path);

    if (!m_audio_device.open(QIODevice::OpenModeFlag::ReadWrite)) {
        qCritical() << "cannot open file:" << m_wav_file_path;
        return;
    }

    wav_header header{};

    if (static_cast<unsigned long>(m_audio_device.read(
            reinterpret_cast<char*>(&header), sizeof(wav_header))) <
        sizeof(wav_header)) {
        qCritical() << "invalid wav header size";
        return;
    }

    denoise(header.sample_rate);
}

void recorder::process() {
    if (m_processing_thread.joinable()) m_processing_thread.join();

    if (m_audio_source) m_audio_source->reset();

    m_cancel_requested = false;

    m_processing_thread = std::thread{[this] {
        qDebug() << "recorder processing started";

        if (m_input_file_path.isEmpty())
            process_from_mic();
        else
            process_from_input_file();

        m_audio_device.close();

        m_duration = 0;
        emit duration_changed();

        m_processing = false;
        emit processing_changed();

        qDebug() << "recorder processing ended";
    }};

    m_processing = true;
    emit processing_changed();
}

bool recorder::recording() const {
    return m_audio_source &&
           m_audio_source->state() == QAudio::State::ActiveState;
}

bool recorder::processing() const { return m_processing; }
