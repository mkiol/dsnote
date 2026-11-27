install(TARGETS ${info_binary_id} RUNTIME DESTINATION bin)

configure_file("${sfos_dir}/${info_id}.desktop.in" "${PROJECT_BINARY_DIR}/${info_app_icon_id}.desktop")
install(FILES "${PROJECT_BINARY_DIR}/${info_app_icon_id}.desktop" DESTINATION share/applications)

install(FILES "${sfos_dir}/icons/86x86/${info_binary_id}.png" DESTINATION share/icons/hicolor/86x86/apps)
install(FILES "${sfos_dir}/icons/108x108/${info_binary_id}.png" DESTINATION share/icons/hicolor/108x108/apps)
install(FILES "${sfos_dir}/icons/128x128/${info_binary_id}.png" DESTINATION share/icons/hicolor/128x128/apps)
install(FILES "${sfos_dir}/icons/172x172/${info_binary_id}.png" DESTINATION share/icons/hicolor/172x172/apps)
install(DIRECTORY "${sfos_dir}/images" DESTINATION ${install_dir})
install(DIRECTORY "${sfos_dir}/qml" DESTINATION ${install_dir})
install(FILES ${qm_files} DESTINATION ${install_dir}/translations)

if(NOT WITH_SFOS_HARBOUR)
    configure_file("${sfos_dir}/dbus_app.service.in" "${PROJECT_BINARY_DIR}/dbus_app.service")
    install(FILES "${PROJECT_BINARY_DIR}/dbus_app.service" DESTINATION share/dbus-1/services RENAME ${info_dbus_app_service}.service)
endif()

# beep tones
install(FILES "${resources_dir}/beep-start-listen.wav" DESTINATION ${resources_install_dir})
install(FILES "${resources_dir}/beep-end-listen.wav" DESTINATION ${resources_install_dir})

function(check_patchelf)
    if(${patchelf_bin} MATCHES "-NOTFOUND$")
        message(FATAL_ERROR "patchelf not found but it is required to install files")
    endif()
endfunction()

function(strip_all file)
    install(CODE "execute_process(COMMAND ${CMAKE_STRIP} --strip-all ${file})")
endfunction()

function(set_runpath file)
    check_patchelf()
    install(CODE "execute_process(COMMAND ${patchelf_bin} --remove-rpath ${file})")
    install(CODE "execute_process(COMMAND ${patchelf_bin} --set-rpath ${rpath_install_dir} ${file})")
endfunction()

function(install_rhvoice_library lib_name)
    check_patchelf()
    install(CODE "
        file(GLOB versioned_libs \"${external_lib_dir}/${lib_name}.so.*.*.*\")
        list(LENGTH versioned_libs versioned_libs_count)
        if(NOT versioned_libs_count EQUAL 1)
            message(FATAL_ERROR \"Expected one ${lib_name} versioned shared library in ${external_lib_dir}, found \${versioned_libs_count}: \${versioned_libs}\")
        endif()
        list(GET versioned_libs 0 versioned_lib)

        file(INSTALL DESTINATION \"\${CMAKE_INSTALL_PREFIX}/${lib_install_dir}\" TYPE PROGRAM FILES
            \${versioned_lib}
            \"${external_lib_dir}/${lib_name}.so.1\"
            \"${external_lib_dir}/${lib_name}.so\")
    ")
endfunction()

# sfos harbour validator doesn't allow linking to system libgomp.so, so coping it to the package
install(PROGRAMS "/usr/lib64/libgomp.so.1" DESTINATION ${lib_install_dir})
install(PROGRAMS "/usr/lib64/libgomp.so.1.0.0" DESTINATION ${lib_install_dir})

if(BUILD_WHISPERCPP)
    set(ggml_ver "0.15.1")
    install(PROGRAMS "${external_lib_dir}/libggml.so.${ggml_ver}" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libggml.so.0" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libggml.so" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libggml-base.so.${ggml_ver}" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libggml-base.so.0" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libggml-base.so" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libggml-blas.so" DESTINATION ${lib_install_dir})
    install(CODE "
        file(GLOB ggml_backend_libs \"${external_lib_dir}/libggml-cpu-*.so\")
        file(INSTALL DESTINATION \"\${CMAKE_INSTALL_PREFIX}/${lib_install_dir}\" TYPE PROGRAM FILES \${ggml_backend_libs})
    ")
    if(BUILD_WHISPERCPP_VULKAN)
        install(PROGRAMS "${external_lib_dir}/libggml-vulkan.so" DESTINATION ${lib_install_dir})
    endif()

    set(whispercpp_ver "1.9.1")
    install(PROGRAMS "${external_lib_dir}/libwhisper.so.${whispercpp_ver}" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libwhisper.so.1" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libwhisper.so" DESTINATION ${lib_install_dir})

    set(parakeetcpp_ver "1.9.1")
    install(PROGRAMS "${external_lib_dir}/libparakeet.so.${parakeetcpp_ver}" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libparakeet.so.1" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libparakeet.so" DESTINATION ${lib_install_dir})
endif()

if(DOWNLOAD_LIBSTT)
    set_runpath("${external_lib_dir}/libstt.so")
    strip_all("${external_lib_dir}/libstt.so")
    strip_all("${external_lib_dir}/libkenlm.so")
    strip_all("${external_lib_dir}/libtensorflowlite.so")
    strip_all("${external_lib_dir}/libtflitedelegates.so")
    install(PROGRAMS "${external_lib_dir}/libstt.so" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libkenlm.so" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libtensorflowlite.so" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libtflitedelegates.so" DESTINATION ${lib_install_dir})
endif()

if(BUILD_OPENBLAS)
    set(openblas_ver "0.3")
    strip_all("${external_lib_dir}/libopenblas.so.${openblas_ver}")
    install(PROGRAMS "${external_lib_dir}/libopenblas.so.${openblas_ver}" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libopenblas.so.0" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libopenblas.so" DESTINATION ${lib_install_dir})
endif()

if(BUILD_ESPEAK AND WITH_MBROLA)
    strip_all("${external_bin_dir}/mbrola")
    install(PROGRAMS "${external_bin_dir}/mbrola" DESTINATION ${bin_install_dir})
endif()
if(BUILD_ESPEAK_MODULE)
    install(FILES "${PROJECT_BINARY_DIR}/espeakdata.tar.xz" DESTINATION ${module_install_dir})
endif()

if(BUILD_RHVOICE)
    install_rhvoice_library("libRHVoice_core")
    install_rhvoice_library("libRHVoice")
endif()

if(BUILD_RHVOICE_MODULE)
    install(FILES "${PROJECT_BINARY_DIR}/rhvoicedata.tar.xz" DESTINATION ${module_install_dir})
    install(FILES "${PROJECT_BINARY_DIR}/rhvoiceconfig.tar.xz" DESTINATION ${module_install_dir})
endif()

if(BUILD_PIPER)
    if(arch_arm32)
        set(onnx_ver "1.14.1")
    else()
        set(onnx_ver "1.16.1")
    endif()
    strip_all("${external_lib_dir}/libonnxruntime.so.${onnx_ver}")
    install(PROGRAMS "${external_lib_dir}/libonnxruntime.so.${onnx_ver}" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libonnxruntime.so" DESTINATION ${lib_install_dir})
endif()

if(${BUILD_VOSK} OR ${DOWNLOAD_VOSK})
    strip_all("${external_lib_dir}/libvosk.so")
    install(PROGRAMS "${external_lib_dir}/libvosk.so" DESTINATION ${lib_install_dir})
endif()

if(BUILD_BERGAMOT)
    strip_all("${external_lib_dir}/libbergamot_api.so")
    install(PROGRAMS "${external_lib_dir}/libbergamot_api.so" DESTINATION ${lib_install_dir})
endif()

if(BUILD_LIBNUMBERTEXT)
    install(DIRECTORY "${external_share_dir}/libnumbertext" DESTINATION ${share_install_dir})
endif()

if(BUILD_APRILASR)
    strip_all("${external_lib_dir}/libaprilasr.so.2023.5.12")
    install(PROGRAMS "${external_lib_dir}/libaprilasr.so.2023.5.12" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libaprilasr.so.2023" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libaprilasr.so" DESTINATION ${lib_install_dir})
endif()

if(BUILD_ESPEAK)
    strip_all("${external_lib_dir}/libespeak-ng.so.${espeak_so_version}")
    install(PROGRAMS "${external_lib_dir}/libespeak-ng.so.${espeak_so_version}" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libespeak-ng.so.1" DESTINATION ${lib_install_dir})
    install(PROGRAMS "${external_lib_dir}/libespeak-ng.so" DESTINATION ${lib_install_dir})
endif()

if(BUILD_PYTHON_MODULE)
    install(FILES ${PROJECT_BINARY_DIR}/python.tar.xz DESTINATION share/${info_binary_id})
endif()

if(WITH_SYSTEMD_SERVICE)
    configure_file("${systemd_dir}/speech.service.in" "${PROJECT_BINARY_DIR}/speech.service")
    install(FILES "${PROJECT_BINARY_DIR}/speech.service" DESTINATION lib/systemd/user RENAME ${info_binary_id}.service)

    configure_file("${dbus_dir}/dbus_speech.service.in" "${PROJECT_BINARY_DIR}/dbus_speech.service")
    install(FILES "${PROJECT_BINARY_DIR}/dbus_speech.service" DESTINATION share/dbus-1/services RENAME ${info_dbus_speech_service}.service)
endif()

if(BUILD_LIBPINYIN)
    install(DIRECTORY "${external_lib_dir}/libpinyin/data" DESTINATION "${share_install_dir}/libpinyin")
endif()

if(BUILD_CPPPINYIN)
    install(DIRECTORY "${external_share_dir}/cpp-pinyin" DESTINATION ${share_install_dir})
endif()
