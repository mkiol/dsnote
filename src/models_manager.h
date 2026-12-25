/* Copyright (C) 2021-2026 Michal Kosciesza <michal@mkiol.net>
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

#ifndef MODELS_MANAGER_H
#define MODELS_MANAGER_H

#include <QJsonArray>
#include <QJsonObject>
#include <QNetworkAccessManager>
#include <QObject>
#include <QString>
#include <QUrl>
#include <atomic>
#include <functional>
#include <optional>
#include <set>
#include <thread>
#include <unordered_map>
#include <vector>

#include "engine_table.hxx"
#include "singleton.h"

#ifndef QT_SPECIALIZE_STD_HASH_TO_CALL_QHASH
#define QT_SPECIALIZE_STD_HASH_TO_CALL_QHASH
namespace std {
template <>
struct hash<QString> {
    std::size_t operator()(const QString& s) const noexcept {
        return static_cast<size_t>(qHash(s));
    }
};
}  // namespace std
#endif

#define ASTRUNC_LANG_TABLE \
    X(bn, 0)               \
    X(bo, 0)               \
    X(hi, 0)               \
    X(hy, 0)               \
    X(ja, 0)               \
    X(ka, 0)               \
    X(ko, 0)               \
    X(kn, 0)               \
    X(mr, 0)               \
    X(ml, 0)               \
    X(ne, 0)               \
    X(pa, 0)               \
    X(sa, 0)               \
    X(ta, 0)               \
    X(te, 0)               \
    X(th, 0)               \
    X(tw, 0)               \
    X(zh, 0)

class models_manager : public QObject, public singleton<models_manager> {
    Q_OBJECT
    Q_PROPERTY(bool busy READ busy NOTIFY busy_changed)
   public:
    enum class model_role_t { stt = 0, tts = 1, mnt = 2, ttt = 3 };
    friend QDebug operator<<(QDebug d, model_role_t role);

    enum class model_engine_t {
#define X(_name, _role, ...) ENGINE_TYPE(_name, _role),
        ENGINE_TABLE
#undef X
    };

    friend QDebug operator<<(QDebug d, model_engine_t engine);

    // must be the same as ModelFeatureFilterFlags
    enum feature_flags : unsigned int {
        no_flags = 0U,
        generic_start = 1U << 0U,
        fast_processing = generic_start,
        medium_processing = 1U << 1U,
        slow_processing = 1U << 2U,
        high_quality = 1U << 3U,
        medium_quality = 1U << 4U,
        low_quality = 1U << 5U,
    /* engine start */
#define X(_name, _role, _1, _2, _3, _4, _ffshift, ...) \
    ENGINE_FEATURE(_name, _role) = 1U << _ffshift##U,
        STT_ENGINE_TABLE TTS_ENGINE_TABLE MNT_ENGINE_TABLE
#undef X
                engine_other = 1U
            << 25U,
        /* engine end */
        generic_end = engine_other,
        stt_start = 1U << 26U,
        stt_intermediate_results = stt_start,
        stt_punctuation = 1U << 27U,
        stt_end = stt_punctuation,
        tts_start = 1U << 28U,
        tts_voice_cloning = tts_start,
        tts_prompt = 1U << 29U,
        tts_end = tts_prompt
    };
    friend feature_flags operator|(feature_flags a, feature_flags b) {
        return static_cast<feature_flags>(static_cast<unsigned int>(a) |
                                          static_cast<unsigned int>(b));
    }
    friend QDebug operator<<(QDebug d, feature_flags flags);

    enum class sup_model_role_t { scorer, vocoder, diacritizer, hub, pkuseg };
    friend QDebug operator<<(QDebug d, sup_model_role_t role);

    struct lang_t {
        QString id;
        QString name;
        QString name_en;
        bool available = false;
        bool downloading = false;
    };

    struct lang_basic_t {
        QString id;
        QString name;
        QString name_en;
    };

    struct sup_model_file_t {
        sup_model_role_t role = sup_model_role_t::scorer;
        QString file;
    };

    struct license_t {
        QString id;
        QString name;
        QUrl url;
        bool accept_required = false;
    };

    struct download_info_t {
        std::vector<QUrl> urls;
        size_t total_size = 0;
    };

    struct model_t {
        QString id;
        model_engine_t engine = model_engine_t::stt_ds;
        QString lang_id;
        QString lang_code;
        QString name;
        QString model_file;
        std::vector<sup_model_file_t> sup_files;
        QString pack_id;
        unsigned int pack_count = 0;
        unsigned int pack_available_count = 0;
        QString info;
        QString speaker;
        QString trg_lang_id;
        int score = 2;
        QString options;
        license_t license;
        download_info_t download_info;
        bool default_for_lang = false;
        bool available = false;
        bool dl_multi = false;
        bool dl_off = false;
        feature_flags features = feature_flags::no_flags;
        bool downloading = false;
        double download_progress = 0.0;
    };

    struct models_availability_t {
#define X(_name, _role, ...) bool ENGINE_TYPE(_name, _role) = false;
        ENGINE_TABLE
#undef X
        bool ENGINE_TYPE_LANG(mimic3, tts, de) = false;
        bool ENGINE_TYPE_LANG(mimic3, tts, es) = false;
        bool ENGINE_TYPE_LANG(mimic3, tts, fr) = false;
        bool ENGINE_TYPE_LANG(mimic3, tts, it) = false;
        bool ENGINE_TYPE_LANG(mimic3, tts, ru) = false;
        bool ENGINE_TYPE_LANG(mimic3, tts, sw) = false;
        bool ENGINE_TYPE_LANG(mimic3, tts, fa) = false;
        bool ENGINE_TYPE_LANG(mimic3, tts, nl) = false;

        bool ENGINE_TYPE_LANG(kokoro, tts, ja) = false;
        bool ENGINE_TYPE_LANG(kokoro, tts, zh) = false;

        bool tts_espeak_mbrola = false;
        bool option_r = false;
    };
    friend QDebug operator<<(QDebug d,
                             models_availability_t models_availability);

    static model_role_t role_of_engine(model_engine_t engine);
    static std::optional<std::reference_wrapper<const sup_model_file_t>>
    sup_model_file_of_role(sup_model_role_t role,
                           const std::vector<sup_model_file_t>& sub_models);

    explicit models_manager(QObject* parent = nullptr);
    models_manager(const models_manager&) = delete;
    models_manager& operator=(const models_manager&) = delete;
    models_manager(models_manager&&) = delete;
    models_manager& operator=(models_manager&&) = delete;
    ~models_manager() override;
    [[nodiscard]] bool ok() const;
    std::vector<model_t> available_models() const;
    std::vector<model_t> models(const QString& lang_id,
                                const QString& pack_id) const;
    std::vector<model_t> missing_models() const;
    std::vector<lang_t> langs() const;
    std::unordered_map<QString, lang_basic_t> langs_map() const;
    std::unordered_map<QString, lang_basic_t> available_langs_map() const;
    std::unordered_map<QString, lang_basic_t> available_langs_of_role_map(
        model_role_t role) const;
    unsigned int count(const QString& lang, model_role_t role) const;
    [[nodiscard]] bool model_exists(const QString& id) const;
    [[nodiscard]] bool has_model_of_role(model_role_t role) const;
    void download_model(const QString& id);
    void cancel_model_download(const QString& id);
    void delete_model(const QString& id);
    [[nodiscard]] bool busy() const { return m_busy_value; }
    void reload();
    double model_download_progress(const QString& id) const;
    void set_default_model_for_lang(const QString& model_id);
    void generate_checksums();
    void update_models_using_availability(
        const models_availability_t& availability);
    static void reset_models();

   signals:
    void download_progress(const QString& id, double progress);
    void download_finished(const QString& id, bool download_not_needed);
    void download_started(const QString& id);
    void download_error(const QString& id);
    void models_changed();
    void missing_models_found();
    void busy_changed();
    void generate_next_checksum_request();

   private:
    enum class download_type { none, all, model, sup, model_sup };
    friend QDebug operator<<(QDebug d, download_type download_type);

    enum class comp_type {
        none,
        xz,
        gz,
        tar,
        tarxz,
        targz,
        zip,
        zipall,
        dir,
        dirgz,
    };
    friend QDebug operator<<(QDebug d, comp_type comp_type);

    struct checksum_check_t {
        bool ok = false;
        QString real_checksum;
        QString real_checksum_quick;
        long long size = 0;
    };

    struct sup_model_t {
        sup_model_role_t role = sup_model_role_t::scorer;
        QString file_name;
        QString checksum;
        QString checksum_quick;
        comp_type comp = comp_type::none;
        std::vector<QUrl> urls;
        long long size = 0;
        size_t urls_hash = 0;
    };

    struct pack_t {
        model_engine_t engine = model_engine_t::stt_ds;
        QString lang_id;
        QString name;
        int score = 2;
        feature_flags features = feature_flags::no_flags;
        bool disabled = false;
        bool hidden = false;
    };

    struct priv_model_t {
        model_engine_t engine = model_engine_t::stt_ds;
        QString lang_id;
        QString lang_code;
        QString name;
        QString file_name;
        QString checksum;
        QString checksum_quick;
        comp_type comp = comp_type::none;
        std::vector<QUrl> urls;
        long long size = 0;
        std::vector<sup_model_t> sup_models;
        QString pack_id;
        QString info;
        QString speaker;
        QString trg_lang_id;
        QString alias_of;
        int score = -1; /* 0-5 */
        /* options:
         * d - tts, restore diacritics
         * a - tts, use astrunc sentence segmenter
         * n - tts, convert numbers to words
         * r - tts, use romanizer
         * l - tts, convert to lower case
         * p - tts, add extra pause at the end
         * x - tts, voice cloning required
         * c - tts, convert quote to standard one
         * s - tts, avoid "punto" issue
         * 0 - tts, add extra silence
         * q - tts, do not split into sentences
         * v - tts, propmt required
         * w - tts, split by words
         * i - stt, punctuation supported
         * t - stt, translate to english supported
         * o - tts, fix tacotron model
         */
        QString options;
        license_t license;
        bool disabled = false;
        bool hidden = false;
        bool default_for_lang = false;
        bool exists = false;
        bool available = false;
        bool dl_multi = false;
        bool dl_off = false;
        feature_flags features = feature_flags::no_flags;
        size_t urls_hash = 0;
        QString recommended_model;
        bool downloading = false;
        double download_progress = 0.0;
        qint64 downloaded_part_data = 0;
    };

    inline static const QString models_file{QStringLiteral("models.json")};
    inline static const int default_score = 2;
    inline static const int default_score_tts_espeak = 1;
    inline static const int default_score_tts_sam = 1;
    using langs_t = std::unordered_map<QString, std::pair<QString, QString>>;
    using models_t = std::unordered_map<QString, priv_model_t>;
    using packs_t = std::unordered_map<QString, pack_t>;
    using langs_of_role_t = std::unordered_map<model_role_t, std::set<QString>>;

    struct extract_models_result_t {
        models_t models;

        // models enabled but weights are missing
        std::vector<QString> missing_model_ids;
        // models that were enabled but doesn't exist any more
        std::vector<QString> removed_model_ids;
    };

    models_t m_models;
    langs_t m_langs;
    packs_t m_packs;
    langs_of_role_t m_langs_of_role;
    QNetworkAccessManager m_nam;
    std::atomic_bool m_busy_value = false;
    std::thread m_thread;
    std::set<QString> models_to_cancel;
    bool m_pending_reload = false;
    models_t m_models_for_gen_checksum;
    models_t::iterator m_it_for_gen_checksum;
    bool m_delayed_gen_checksum = false;
    std::optional<models_availability_t> m_models_availability;
    std::unordered_map<QString, std::unordered_map<model_role_t, unsigned int>>
        m_counts;  // lang => role => count

    static QLatin1String download_type_str(download_type type);
    static QLatin1String comp_type_str(comp_type type);
    bool parse_models_file_might_reset();
    static void parse_models_file(
        bool reset, langs_t* langs, packs_t* packs,
        extract_models_result_t* extract_models_result,
        std::optional<models_availability_t> models_availability);
    static QString file_name_from_id(const QString& id, model_engine_t engine);
    static QString sup_file_name_from_id(const QString& id,
                                         sup_model_role_t role);
    void download(const QString& id, download_type type, int part,
                  size_t sup_idx);
    void handle_download_progress(qint64 received, qint64 real_total);
    void handle_download_finished();
    void handle_download_ready_read();
    void handle_ssl_errors(const QList<QSslError>& errors);
    static QString model_path(const QString& file_name);
    static void init_config();
    static void backup_config(const QString& lang_models_file);
    static bool join_part_files(const QString& file_out, int parts);
    bool handle_download(const QString& path, const QString& checksum,
                         const QString& path_in_archive, const QString& path_2,
                         const QString& checksum_2,
                         const QString& path_in_archive_2, comp_type comp,
                         int parts);
    static extract_models_result_t extract_models(
        const QJsonArray& models_jarray, const packs_t& packs,
        std::optional<models_availability_t> models_availability);
    static langs_t extract_langs(const QJsonArray& langs_jarray);
    static packs_t extract_packs(const QJsonArray& packs_jarray);
    static comp_type str2comp(const QString& str);
    static QString download_filename(QString filename, comp_type comp,
                                     int part = -1, const QUrl& url = {});
    static bool model_sup_same_url(const priv_model_t& id, size_t sup_idx);
    [[nodiscard]] bool lang_available(const QString& id) const;
    [[nodiscard]] bool lang_downloading(const QString& id) const;
    bool check_model_download_cancel(QNetworkReply* reply);
    static bool checksum_ok(const QString& checksum,
                            const QString& checksum_quick,
                            const QString& file_name);
    static bool model_checksum_ok(const priv_model_t& model);
    static bool sup_model_checksum_ok(const sup_model_t& model);
    static bool sup_models_checksum_ok(const std::vector<sup_model_t>& models);
    static std::optional<size_t> sup_models_checksum_last_nok(
        const std::vector<sup_model_t>& models, size_t idx);
    static bool sup_models_exist(const std::vector<sup_model_t>& models);
    static std::optional<model_engine_t> engine_from_name(const QString& name);
    static feature_flags feature_from_name(const QString& name);
    static sup_model_role_t sup_model_role_from_name(const QString& name);
    void update_default_model_for_lang(const QString& lang_id);
    checksum_check_t extract_from_archive(
        const QString& archive_path, comp_type comp, const QString& out_path,
        const QString& checksum, const QString& path_in_archive,
        const QString& out_path_2, const QString& checksum_2,
        const QString& path_in_archive_2);
    static checksum_check_t check_checksum(const QString& path,
                                           const QString& checksum);
    static void remove_empty_langs(langs_t& langs, const models_t& models);
    static langs_of_role_t make_langs_of_role(const models_t& models);
    static void remove_downloaded_files_on_error(const QString& path,
                                                 models_manager::comp_type comp,
                                                 int part);
    static qint64 total_size(const QString& path);
    void generate_next_checksum();
    void handle_generate_checksum(const checksum_check_t& check);
    static void print_priv_model(const QString& id, const priv_model_t& model);
    static std::vector<sup_model_file_t> sup_model_files(
        const std::vector<sup_model_t>& sub_models);
    static long long sup_models_total_size(
        const std::vector<sup_model_t>& sub_models);
    static void extract_sup_models(const QString& model_id,
                                   const QJsonObject& model_obj,
                                   std::vector<sup_model_t>& sup_models);
    /*has missing models=*/bool update_models_using_availability_internal();
    static void update_dl_multi(models_t& models);
    static void update_dl_off(models_t& models);
    static void update_url_hash(priv_model_t& model);
    static download_info_t make_download_info(const priv_model_t& model);
    static feature_flags add_implicit_feature_flags(
        const QString& model_id, model_engine_t engine, int score,
        feature_flags existing_features);
    static feature_flags add_new_feature(feature_flags existing_features,
                                         feature_flags new_feature);
    void handle_download_model_finished(const QString& id,
                                        bool download_not_needed);
    void update_counts();
    static bool is_modelless_engine(model_engine_t engine);
    static bool is_ignore_on_sfos(model_engine_t engine,
                                  const QString& model_id);
    static void add_implicit_model_options(priv_model_t& model);
    static void add_astrunc_model_options(priv_model_t& model);
};

#endif  // MODELS_MANAGER_H
