/* Copyright (C) 2021-2026 Michal Kosciesza <michal@mkiol.net>
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

#include <fmt/format.h>

#include <QCommandLineParser>
#include <QDebug>
#include <QDir>
#include <QDirIterator>
#include <QGuiApplication>
#include <QIcon>
#include <QLocale>
#include <QObject>
#include <QQmlContext>
#include <QString>
#include <QStringList>
#include <QTranslator>
#include <QUrl>
#include <csignal>
#include <cstdlib>
#include <memory>
#include <utility>

#ifdef USE_SFOS
#ifdef QT_QML_DEBUG
#include <QtQuick>
#endif
#include <sailfishapp.h>

#include <QQmlEngine>
#include <QQuickImageProvider>
#include <QQuickItem>
#include <QQuickView>
#include <QtQml>

#include "dirmodel.h"
#include "icon_provider.hpp"
#else // USE_SFOS
#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#endif // USE_SFOS

#include "app_server.hpp"
#include "avlogger.hpp"
#include "cmd_options.hpp"
#include "config.h"
#include "cpu_tools.hpp"
#include "dsnote_app.h"
#include "logger.hpp"
#include "models_list_model.h"
#include "qtlogger.hpp"
#include "settings.h"
#include "speech_config.h"
#include "speech_service.h"
#include "text_tools.hpp"

static void exit_program() {
    LOGD("exiting");

    speech_service::remove_cached_files_if_needed();

    // workaround for python thread locking
    std::quick_exit(0);
}

static void signal_handler(int sig) {
    LOGD("received signal: " << sig);

    exit_program();
}

static cmd::options check_options(const QCoreApplication& app) {
    QCommandLineParser parser;

    QString action_list_str = [] {
        QStringList list;
#define X(name, str, ...) list << (str);
        ACTION_TABLE
#undef X
        return list.join(", ");
    }();

    QString text_format_list_str = [] {
        QStringList list;
#define X(name, str, ...) list << (str);
        ACTION_TEXT_FORMAT_TABLE
#undef X
        return list.join(", ");
    }();

    QString busy_policy_list_str = [] {
        QStringList list;
#define X(name, str, ...) list << (str);
        ACTION_WHEN_BUSY_POLICY_TABLE
#undef X
        return list.join(", ");
    }();

    parser.addPositionalArgument(
        "files", "Text, Audio or Video files to open, optionally.",
        "[files...]");

    QCommandLineOption appstandalone_opt{
        QStringLiteral("app-standalone"),
        QStringLiteral("Runs in standalone mode (default). App and service "
                       "are not splitted.")};
    parser.addOption(appstandalone_opt);

    QCommandLineOption app_opt{
        QStringLiteral("app"),
        QStringLiteral("Starts app is splitted mode. App will need service "
                       "to function properly.")};
    parser.addOption(app_opt);

    QCommandLineOption sttservice_opt{QStringLiteral("service"),
                                      QStringLiteral("Starts service only.")};
    parser.addOption(sttservice_opt);

    QCommandLineOption verbose_opt{QStringLiteral("verbose"),
                                   QStringLiteral("Enables debug output.")};
    parser.addOption(verbose_opt);

    QCommandLineOption print_state_opt{
        QStringLiteral("print-state"),
        QStringLiteral(
            "Prints the current state in the application for the "
            "specified <scope>. Supported scopes are: general, task."),
        QStringLiteral("scope")};
    parser.addOption(print_state_opt);

    QCommandLineOption print_models_opt{
        QStringLiteral("print-available-models"),
        QStringLiteral("Prints a list of available models for the specified "
                       "<role>. Supported roles are: tts, stt."),
        QStringLiteral("role")};
    parser.addOption(print_models_opt);

    QCommandLineOption print_active_model_opt{
        QStringLiteral("print-active-model"),
        QStringLiteral("Prints the currently active model for the specified "
                       "<role>. Supported roles are: tts, stt."),
        QStringLiteral("role")};
    parser.addOption(print_active_model_opt);

    QCommandLineOption action_opt{
        QStringLiteral("action"),
        QStringLiteral("Invokes an <action>. Supported actions are: %1.")
            .arg(action_list_str),
        QStringLiteral("action")};
    parser.addOption(action_opt);

    QCommandLineOption id_opt{
        QStringLiteral("id"),
        QStringLiteral(
            "Language or model id. Used together with "
            "start-listening-clipboard, transcribe-file, start-reading-text, "
            "start-reading-file, start-reading-url, set-stt-model "
            "or set-tts-model action."),
        QStringLiteral("id")};
    parser.addOption(id_opt);

    QCommandLineOption text_opt{
        QStringLiteral("text"),
        QStringLiteral("Text to read. Used together with "
                       "start-reading-text."),
        QStringLiteral("text")};
    parser.addOption(text_opt);

    QCommandLineOption text_format_opt{
        QStringLiteral("text-format"),
        QStringLiteral(
            "Text format of the text to read. Used together with "
            "start-reading-text, start-reading-file or "
            "start-reading-url. Supported formats are: %1. Defaults to auto.")
            .arg(text_format_list_str),
        QStringLiteral("text-format")};
    parser.addOption(text_format_opt);

    QCommandLineOption output_file_opt{
        QStringLiteral("output-file"),
        QStringLiteral(
            "Save the synthesized speech in an audio file instead "
            "of playing it aloud. Used together with "
            "transcribe-file, start-reading-clipboard, start-reading-text, "
            "start-reading-file or "
            "start-reading-url action."),
        QStringLiteral("output-file")};
    parser.addOption(output_file_opt);

    QCommandLineOption input_file_opt{
        QStringLiteral("input-file"),
        QStringLiteral("A file containing audio to transcribe or text to read. "
                       "Used together with "
                       "transcribe-file or start-reading-file action."),
        QStringLiteral("input-file")};
    parser.addOption(input_file_opt);

    QCommandLineOption input_url_opt{
        QStringLiteral("input-url"),
        QStringLiteral("An URL to a web page to read. Used together with "
                       "start-reading-url action."),
        QStringLiteral("input-url")};
    parser.addOption(input_url_opt);

    QCommandLineOption replace_opt{
        QStringLiteral("replace-text"),
        QStringLiteral("Overwrite existing text instead of adding to it. Used "
                       "together with transcribe-file action.")};
    parser.addOption(replace_opt);

    QCommandLineOption busy_policy_opt{
        QStringLiteral("busy-policy"),
        QStringLiteral("Determines how to handle a new action when the "
                       "previous one is still in progress. Used together with "
                       "transcribe-file, start-reading-clipboard, "
                       "start-reading-text, start-reading-file or "
                       "start-reading-url action. Supported formats are: %1. "
                       "Defaults to add-to-queue.")
            .arg(busy_policy_list_str),
        QStringLiteral("busy-policy")};
    parser.addOption(busy_policy_opt);

    QCommandLineOption gen_checksum_opt{
        QStringLiteral("gen-checksums"),
        QStringLiteral(
            "Generates checksums for models without checksum. Useful "
            "when adding new models to config file manually.")};
    parser.addOption(gen_checksum_opt);

    QCommandLineOption hwscanoff_opt{
        QStringLiteral("hw-scan-off"),
        QStringLiteral("Disables scanning for CUDA, ROCm, Vulkan and OpenCL "
                       "compatible hardware. "
                       "Use this option when you observing problems in "
                       "starting the app.")};
    parser.addOption(hwscanoff_opt);

    QCommandLineOption pyscanoff_opt{
        QStringLiteral("py-scan-off"),
        QStringLiteral("Disables scanning for Python libraries. "
                       "Use this option when you observing problems in "
                       "starting the app.")};
    parser.addOption(pyscanoff_opt);

    QCommandLineOption resetmodels_opt{
        QStringLiteral("reset-models"),
        QStringLiteral(
            "Reset the models configuration file to default settings.")};
    parser.addOption(resetmodels_opt);

#ifdef USE_DESKTOP
    QCommandLineOption start_in_tray_opt{
        QStringLiteral("start-in-tray"),
        QStringLiteral("Starts minimized to the system tray.")};
    parser.addOption(start_in_tray_opt);
#endif

    QCommandLineOption log_file_opt{
        QStringLiteral("log-file"),
        QStringLiteral("Write logs to <log-file> instead of stderr."),
        QStringLiteral("log-file")};
    parser.addOption(log_file_opt);

    parser.addHelpOption();
    parser.addVersionOption();

    parser.process(app);

    cmd::options options;

    if (parser.isSet(appstandalone_opt)) {
        if (!parser.isSet(app_opt) && !parser.isSet(sttservice_opt)) {
            options.launch_mode = settings::launch_mode_t::app_standalone;
        } else {
            options.valid = false;
        }
    } else if (parser.isSet(app_opt)) {
        if (!parser.isSet(appstandalone_opt) && !parser.isSet(sttservice_opt)) {
            options.launch_mode = settings::launch_mode_t::app;
        } else {
            options.valid = false;
        }
    } else if (parser.isSet(sttservice_opt)) {
        if (!parser.isSet(app_opt) && !parser.isSet(appstandalone_opt)) {
            options.launch_mode = settings::launch_mode_t::service;
        } else {
            options.valid = false;
        }
    } else {
        options.launch_mode = settings::launch_mode_t::app_standalone;
    }

    if (!options.valid) {
        fmt::print(stderr,
                   "Use one option from the following: --app-stanalone, --app, "
                   "--service.\n");
        return options;
    }

    // validate busy-policy
    options.busy_policy = parser.value(busy_policy_opt);
    if (!options.busy_policy.isEmpty()) {
        if (!cmd::validate_busy_policy_str(options.busy_policy)) {
            fmt::print(stderr,
                       "Invalid {}. Use one option from the following: {}.\n",
                       busy_policy_opt.valueName().toStdString(),
                       busy_policy_list_str.toStdString());
            options.valid = false;
            return options;
        }
    }

    // validate action
    options.action = parser.value(action_opt);
    if (!options.action.isEmpty()) {
        if (!cmd::validate_action_str(options.action)) {
            fmt::print(stderr,
                       "Invalid {}. Use one option from the following: {}.\n",
                       action_opt.valueName().toStdString(),
                       action_list_str.toStdString());
            options.valid = false;
            return options;
        }
    }

    // validate text-format
    options.text_format = parser.value(text_format_opt);
    if (!options.text_format.isEmpty()) {
        if (!cmd::validate_text_format_str(options.text_format)) {
            fmt::print(stderr,
                       "Invalid {}. Use one option from the following: {}.\n",
                       text_format_opt.valueName().toStdString(),
                       text_format_list_str.toStdString());
            options.valid = false;
            return options;
        }
    }

    // validate id
    options.model_id = parser.value(id_opt);
    if (!options.model_id.isEmpty()) {
        if (!text_tools::valid_model_id(options.model_id.toStdString())) {
            fmt::print(stderr, "Invalid language or model id.\n");
            options.valid = false;
            return options;
        }
    }

    if (!options.action.isEmpty()) {
        options.text = parser.value(text_opt);
        options.input_file = parser.value(input_file_opt);
        options.input_url = parser.value(input_url_opt);
        options.output_file = parser.value(output_file_opt);
        options.replace_text = parser.isSet(replace_opt);

        auto is_action = [&options](const char* action) {
            return action != nullptr &&
                   options.action.compare(QLatin1String(action),
                                          Qt::CaseInsensitive) == 0;
        };

        // model-id is required
        if (is_action("set-stt-model") || is_action("set-tts-model")) {
            if (options.model_id.isEmpty()) {
                fmt::print(stderr,
                           "Missing language or model id (use "
                           "option --{}).\n",
                           id_opt.valueName().toStdString());
                options.valid = false;
                return options;
            }
        }

        // text is required
        if (is_action("start-reading-text")) {
            if (options.text.isEmpty()) {
                fmt::print(stderr, "Missing text to read (use option --{}).\n",
                           text_opt.valueName().toStdString());
                options.valid = false;
                return options;
            }
        } else {  // text is forbidden
            if (!options.text.isEmpty()) {
                fmt::print(stderr,
                           "Option --{} can be used only with "
                           "start-reading-file action.\n",
                           text_opt.valueName().toStdString());
                options.valid = false;
                return options;
            }
        }

        // input-file is required
        if (is_action("start-reading-file") || is_action("transcribe-file")) {
            if (options.input_file.isEmpty()) {
                fmt::print(stderr, "Missing input file (use option --{}).\n",
                           input_file_opt.valueName().toStdString());
                options.valid = false;
                return options;
            }
        } else {  // input-file is forbidden
            if (!options.input_file.isEmpty()) {
                fmt::print(stderr,
                           "Option --{} can be used only with "
                           "start-reading-file action.\n",
                           input_file_opt.valueName().toStdString());
                options.valid = false;
                return options;
            }
        }

        // input-url is required
        if (is_action("start-reading-url")) {
            if (options.input_url.isEmpty()) {
                fmt::print(stderr, "Missing URL to read (use option --{}).\n",
                           input_url_opt.valueName().toStdString());
                options.valid = false;
                return options;
            }
        } else {  // input-url is forbidden
            if (!options.input_url.isEmpty()) {
                fmt::print(stderr,
                           "Option --{} can be used only with "
                           "start-reading-url action.\n",
                           input_url_opt.valueName().toStdString());
                options.valid = false;
                return options;
            }
        }

        // output-file is forbidden
        if (!is_action("start-reading-clipboard") &&
            !is_action("start-reading-text") &&
            !is_action("start-reading-file") &&
            !is_action("start-reading-url") && !is_action("transcribe-file")) {
            if (!options.output_file.isEmpty()) {
                fmt::print(stderr,
                           "Option --{} can be used only with "
                           "start-reading-clipboard, "
                           "start-reading-text, start-reading-file and "
                           "start-reading-url actions.\n",
                           output_file_opt.valueName().toStdString());
                options.valid = false;
                return options;
            }
        }

        // replace-text is forbidden
        if (!is_action("transcribe-file")) {
            if (options.replace_text) {
                fmt::print(stderr,
                           "Option --{} can be used only with transcribe-file "
                           "action.\n",
                           replace_opt.valueName().toStdString());
                options.valid = false;
                return options;
            }
        }
    }

    auto models_role_to_print = parser.value(print_models_opt);
    if (!models_role_to_print.isEmpty()) {
        if (models_role_to_print.contains("stt", Qt::CaseInsensitive)) {
            options.models_to_print_roles |= cmd::role_stt;
        }
        if (models_role_to_print.contains("tts", Qt::CaseInsensitive)) {
            options.models_to_print_roles |= cmd::role_tts;
        }
        if (options.models_to_print_roles == cmd::role_none) {
            auto names = print_models_opt.names();
            fmt::print(stderr, "Invalid model role in --{} option.\n",
                       names.front().toStdString());
            options.valid = false;
            return options;
        }
    }

    auto active_model_role_to_print = parser.value(print_active_model_opt);
    if (!active_model_role_to_print.isEmpty()) {
        if (active_model_role_to_print.contains("stt", Qt::CaseInsensitive)) {
            options.active_model_to_print_role |= cmd::role_stt;
        }
        if (active_model_role_to_print.contains("tts", Qt::CaseInsensitive)) {
            options.active_model_to_print_role |= cmd::role_tts;
        }
        if (options.active_model_to_print_role == cmd::role_none) {
            auto names = print_active_model_opt.names();
            fmt::print(stderr, "Invalid model role in --{} option.\n",
                       names.front().toStdString());
            options.valid = false;
            return options;
        }
    }

    auto state_scope_to_print = parser.value(print_state_opt);
    if (!state_scope_to_print.isEmpty()) {
        if (state_scope_to_print.contains("general", Qt::CaseInsensitive)) {
            options.state_scope_to_print_flag |= cmd::scope_general;
        }
        if (state_scope_to_print.contains("task", Qt::CaseInsensitive)) {
            options.state_scope_to_print_flag |= cmd::scope_task;
        }
        if (options.state_scope_to_print_flag == cmd::scope_none) {
            auto names = print_state_opt.names();
            fmt::print(stderr, "Invalid state scope in --{} option.\n",
                       names.front().toStdString());
            options.valid = false;
            return options;
        }
    }

    options.log_file = parser.value(log_file_opt);
    options.verbose = parser.isSet(verbose_opt);
    options.gen_cheksums = parser.isSet(gen_checksum_opt);
    options.hw_scan_off = parser.isSet(hwscanoff_opt);
    options.py_scan_off = parser.isSet(pyscanoff_opt);
    options.reset_models = parser.isSet(resetmodels_opt);
    options.files = parser.positionalArguments();
#ifdef USE_DESKTOP
    options.start_in_tray = parser.isSet(start_in_tray_opt);
#endif

    return options;
}

void register_types() {
#ifdef USE_SFOS
    qmlRegisterUncreatableType<settings>("harbour.dsnote.Settings", 1, 0,
                                         "Settings",
                                         QStringLiteral("Singleton"));
    qmlRegisterType<dsnote_app>("harbour.dsnote.Dsnote", 1, 0, "DsnoteApp");
    qmlRegisterType<speech_config>("harbour.dsnote.Dsnote", 1, 0,
                                   "SpeechConfig");
    qmlRegisterType<DirModel>("harbour.dsnote.DirModel", 1, 0, "DirModel");
    qmlRegisterType<ModelsListModel>("harbour.dsnote.Dsnote", 1, 0,
                                     "ModelsListModel");
#else
    qmlRegisterUncreatableType<settings>("org.mkiol.dsnote.Settings", 1, 0,
                                         "Settings",
                                         QStringLiteral("Singleton"));
    qmlRegisterType<dsnote_app>("org.mkiol.dsnote.Dsnote", 1, 0, "DsnoteApp");
    qmlRegisterType<speech_config>("org.mkiol.dsnote.Dsnote", 1, 0,
                                   "SpeechConfig");
    qmlRegisterType<ModelsListModel>("org.mkiol.dsnote.Dsnote", 1, 0,
                                     "ModelsListModel");
#endif
}

static void install_translator() {
    auto* translator = new QTranslator{QCoreApplication::instance()};
#ifdef USE_SFOS
    auto trans_dir =
        SailfishApp::pathTo(QStringLiteral("translations")).toLocalFile();
#else
    auto trans_dir = QStringLiteral(":/translations");
#endif
    bool success =
        translator->load(QLocale::system(), QStringLiteral("dsnote"),
                         QStringLiteral("-"), trans_dir, QStringLiteral(".qm"));

    auto name = QLocale::system().name();

    QString lang;
    if (auto l = name.split('_'); l.size() > 1) {
        lang = l.front();
    }

    if (!success && !lang.isEmpty()) {
        LOGD("failed to load translation: " << name);
        // try to load language without region
        name = lang;
        success =
            translator->load(QStringLiteral("dsnote-%1").arg(name), trans_dir);
    }

    if (!success && !lang.isEmpty()) {
        LOGD("failed to load translation: " << name);
        // try to first for the same language but other region
        name.clear();
        QDirIterator qm_it(trans_dir,
                           {QStringLiteral("dsnote-%1_*.qm").arg(lang)},
                           QDir::Files);
        while (qm_it.hasNext()) {
            QFileInfo fi{qm_it.next()};
            name = fi.baseName().remove("dsnote-");
            break;
        }
        if (!name.isEmpty()) {
            success = translator->load(QStringLiteral("dsnote-%1").arg(name),
                                       trans_dir);
        }
    }

    if (!success) {
        if (!name.isEmpty()) {
            LOGD("failed to load translation: " << name);
        }
        // try to load english
        name = "en";
        success =
            translator->load(QStringLiteral("dsnote-%1").arg(name), trans_dir);
    }

    if (!success) {
        LOGE("failed to load translation: " << name << " " << trans_dir);
        delete translator;
        return;
    }

    LOGD("translation loaded: " << name);

    if (!QGuiApplication::installTranslator(translator)) {
        LOGW("failed to install translation");
    }
}

#ifdef USE_DESKTOP
/**
 * @brief Configures icon theme for Qt6 desktop applications.
 *
 * Sets up icon theme search paths and attempts to find and configure a working
 * icon theme for freedesktop icon names used in QML. This is independent of
 * Qt Quick Controls style (Fusion/Universal/Material/etc.) and is required for
 * icon.name properties in QML to work correctly.
 *
 * @note Only active on Qt6 desktop builds (USE_DESKTOP defined)
 */
static void configure_icon_theme() {
#if QT_VERSION >= QT_VERSION_CHECK(6, 0, 0)
  // Set icon theme search paths to common system locations
  QStringList searchPaths = QIcon::themeSearchPaths();
  searchPaths << "/usr/share/icons"
              << "/usr/local/share/icons"
              << "/app/share/icons"  // Flatpak and other sandboxed environments
              << QDir::homePath() + "/.local/share/icons"
              << QDir::homePath() + "/.icons";
  QIcon::setThemeSearchPaths(searchPaths);

  LOGD("icon theme search paths: " << QIcon::themeSearchPaths().join(", "));

  // Always try to set an icon theme, even if one is already set
  // This ensures consistency across different desktop environments
  QString currentTheme = QIcon::themeName();
  if (!currentTheme.isEmpty()) {
    LOGD("system icon theme detected: " << currentTheme);
  }

  // Try to find and set an available icon theme
  // Priority: current theme (if set), breeze, breeze-dark, Adwaita, hicolor
  // (fallback)
  QStringList iconThemes;
  if (!currentTheme.isEmpty() && currentTheme != "hicolor") {
    iconThemes << currentTheme;
  }
  iconThemes << "breeze"
             << "breeze-dark"
             << "Adwaita"
             << "hicolor";

  bool themeSet = false;
  for (const auto& theme : iconThemes) {
    QIcon::setThemeName(theme);
    // Test if theme actually provides symbolic icons
    if (QIcon::hasThemeIcon("document-save-symbolic") ||
        QIcon::hasThemeIcon("document-save")) {
      LOGD("using icon theme: " << theme << " (verified working)");
      themeSet = true;
      break;
    }
  }

  if (!themeSet) {
    // Fallback: set breeze even if not available
    // Icons may still work if the theme is installed but not detected
    QIcon::setThemeName("breeze");
    LOGW("no working icon theme detected, using 'breeze' as fallback");
    LOGW("if icons don't appear, install an icon theme:");
    LOGW("  Ubuntu/Debian: sudo apt install breeze-icon-theme");
    LOGW("  Fedora: sudo dnf install breeze-icon-theme");
    LOGW("  Arch: sudo pacman -S breeze-icons");
  }
#endif
}
#endif  // USE_DESKTOP

static void start_service(const cmd::options& options) {
    auto* s = settings::instance();
    if (s->translate_ui()) {
        install_translator();
    } else {
        LOGD("ui translation is disabled");
    }

    if (options.hw_scan_off) {
        s->disable_hw_scan();
    }
    if (options.py_scan_off) {
        s->disable_py_scan();
    }

    speech_service::instance();

    if (options.gen_cheksums) {
        models_manager::instance()->generate_checksums();
    }

    QGuiApplication::exec();
}

static void start_app(const cmd::options& options,
                      app_server& dbus_app_server) {
    auto* s = settings::instance();
    if (s->translate_ui()) {
        install_translator();
    } else {
        LOGD("ui translation is disabled");
    }

    if (options.hw_scan_off) {
        s->disable_hw_scan();
    }
    if (options.py_scan_off) {
        s->disable_py_scan();
    }

    if (settings::launch_mode == settings::launch_mode_t::app_standalone &&
        options.gen_cheksums) {
        models_manager::instance()->generate_checksums();
    }

#ifdef USE_SFOS
    auto* view = SailfishApp::createView();
    auto* context = view->rootContext();
#else
    QCoreApplication::libraryPaths();

    auto engine = std::make_unique<QQmlApplicationEngine>();
    auto* context = engine->rootContext();

    // Update import paths and detect available styles
    s->update_qt_style(engine.get());

    QGuiApplication::setDesktopFileName(APP_ICON_ID);
    LOGD("desktop file: " << QGuiApplication::desktopFileName());
#endif
    register_types();

    context->setContextProperty(QStringLiteral("APP_NAME"), APP_NAME);
    context->setContextProperty(QStringLiteral("APP_ID"), APP_ID);
    context->setContextProperty(QStringLiteral("APP_VERSION"), APP_VERSION_FULL);
    context->setContextProperty(QStringLiteral("APP_COPYRIGHT_YEAR"),
                                APP_COPYRIGHT_YEAR);
    context->setContextProperty(QStringLiteral("APP_AUTHOR"), APP_AUTHOR);
    context->setContextProperty(QStringLiteral("APP_AUTHOR_EMAIL"),
                                APP_AUTHOR_EMAIL);
    context->setContextProperty(QStringLiteral("APP_SUPPORT_EMAIL"),
                                APP_SUPPORT_EMAIL);
    context->setContextProperty(QStringLiteral("APP_WEBPAGE"), APP_WEBPAGE);
    context->setContextProperty(QStringLiteral("APP_WEBPAGE_ADDITIONAL"),
                                APP_WEBPAGE_ADDITIONAL);
    context->setContextProperty(QStringLiteral("APP_LICENSE"), APP_LICENSE);
    context->setContextProperty(QStringLiteral("APP_LICENSE_URL"),
                                APP_LICENSE_URL);
    context->setContextProperty(QStringLiteral("APP_LICENSE_SPDX"),
                                APP_LICENSE_SPDX);
    context->setContextProperty(QStringLiteral("APP_TRANSLATORS_STR"),
                                APP_TRANSLATORS_STR);
    context->setContextProperty(QStringLiteral("APP_LIBS_STR"), APP_LIBS_STR);
    context->setContextProperty(QStringLiteral("APP_ADDON_VERSION"),
                                APP_ADDON_VERSION);
    context->setContextProperty(QStringLiteral("_settings"),
                                settings::instance());
    context->setContextProperty(QStringLiteral("_start_in_tray"),
                                options.start_in_tray);
    context->setContextProperty(QStringLiteral("_app_server"),
                                &dbus_app_server);

#ifdef USE_SFOS
    view->engine()->addImageProvider(QStringLiteral("icons"),
                                     s->get_icon_provider());

    // add module search path so Opal modules can be found
    view->engine()->addImportPath(
        SailfishApp::pathTo("qml/modules").toString());

    view->setSource(SailfishApp::pathTo("qml/main.qml"));
    view->show();
#else
    const QUrl url{QStringLiteral("qrc:/qml/main.qml")};
    QObject::connect(
        engine.get(), &QQmlApplicationEngine::objectCreated,
        QCoreApplication::instance(),
        [url](const QObject* obj, const QUrl& objUrl) {
            if (!obj && url == objUrl) {
                LOGE("failed to create qml object");
                QCoreApplication::exit(-1);
            }
        },
        Qt::QueuedConnection);
    engine->load(url);
#endif
    QGuiApplication::exec();

    exit_program();
}

int main(int argc, char* argv[]) {
#ifdef USE_SFOS
    const auto& app = *SailfishApp::application(argc, argv);
#else
    // Qt6: High DPI scaling is enabled by default
    // Qt5: Need to enable it explicitly
#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
    QApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
    QApplication::setAttribute(Qt::AA_UseHighDpiPixmaps);
#endif

    QApplication app(argc, argv);
    QGuiApplication::setWindowIcon(QIcon{QStringLiteral(":/app_icon.svg")});

    configure_icon_theme();
#endif
    QGuiApplication::setApplicationName(QStringLiteral(APP_ID));
    QGuiApplication::setOrganizationName(QStringLiteral(APP_ORG));
    QGuiApplication::setOrganizationDomain(QStringLiteral(APP_DOMAIN));
    QGuiApplication::setApplicationDisplayName(QStringLiteral(APP_NAME));
    QGuiApplication::setApplicationVersion(QStringLiteral(APP_VERSION));

    auto cmd_opts = check_options(app);
    if (!cmd_opts.valid) return 0;

    auto logger_log_file = cmd_opts.log_file.isEmpty()
                               ? settings::logger_file(cmd_opts.launch_mode)
                               : cmd_opts.log_file;
    Logger::init(cmd_opts.verbose || !logger_log_file.isEmpty()
                     ? Logger::LogType::Trace
                     : Logger::LogType::Error,
                 logger_log_file.toStdString());
    initQtLogger();
    initAvLogger();

    LOGD("app version: " << APP_VERSION_FULL);
#ifdef USE_FLATPAK
    LOGD("required addon version: " << APP_ADDON_VERSION);
#endif

    cpu_tools::cpuinfo();
    cpu_tools::log_hw_caps();

    signal(SIGINT, signal_handler);

    if (cmd_opts.reset_models) {
        models_manager::reset_models();
    }

    settings::launch_mode = cmd_opts.launch_mode;
    switch (settings::launch_mode) {
        case settings::launch_mode_t::service:
            LOGD("starting service");
            start_service(cmd_opts);
            exit_program();
            break;
        case settings::launch_mode_t::app_standalone:
            LOGD("starting standalone app");
            break;
        case settings::launch_mode_t::app:
            LOGD("starting app");
            break;
    }

    QGuiApplication::setApplicationName(QStringLiteral(APP_DBUS_APP_ID));
    app_server dbus_app_server{cmd_opts};
    QGuiApplication::setApplicationName(QStringLiteral(APP_ID));

    start_app(cmd_opts, dbus_app_server);

    exit_program();
}
