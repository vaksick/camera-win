cmake_minimum_required(VERSION 3.21)

project(camera-win VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Quick QuickControls2 Multimedia LinguistTools)

qt_standard_project_setup(REQUIRES 6.5
    I18N_SOURCE_LANGUAGE en
    I18N_TRANSLATED_LANGUAGES uk de pl fr es
)

qt_add_executable(camera-win
    src/main.cpp
)

# Theme.qml is a QML singleton
set_source_files_properties(qml/Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

# Expose all QML files at the module root so they can reference each other by type name
file(GLOB QML_SOURCES RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} CONFIGURE_DEPENDS qml/*.qml)
foreach(qml_file IN LISTS QML_SOURCES)
    get_filename_component(qml_name ${qml_file} NAME)
    set_source_files_properties(${qml_file} PROPERTIES QT_RESOURCE_ALIAS ${qml_name})
endforeach()

file(GLOB ICON_SOURCES RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} CONFIGURE_DEPENDS resources/icons/*.svg)
list(APPEND ICON_SOURCES resources/camera-win.svg)
foreach(icon_file IN LISTS ICON_SOURCES)
    get_filename_component(icon_name ${icon_file} NAME)
    set_source_files_properties(${icon_file} PROPERTIES QT_RESOURCE_ALIAS icons/${icon_name})
endforeach()

qt_add_qml_module(camera-win
    URI CameraApp
    VERSION 1.0
    QML_FILES ${QML_SOURCES}
    RESOURCES ${ICON_SOURCES}
    SOURCES
        src/camerabackend.h
        src/camerabackend.cpp
)

# Translations: i18n/camera-win_<lang>.ts -> :/i18n/camera-win_<lang>.qm
# Refresh the .ts files after changing UI strings: cmake --build build --target update_translations
qt_add_translations(camera-win
    TS_FILE_DIR i18n
    TS_FILE_BASE camera-win
    RESOURCE_PREFIX /i18n
    LUPDATE_OPTIONS -no-obsolete -locations none
)

target_include_directories(camera-win PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src)
target_compile_definitions(camera-win PRIVATE APP_VERSION="${PROJECT_VERSION}")

if(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
    target_compile_options(camera-win PRIVATE -Wall -Wextra -Wpedantic)
endif()

target_link_libraries(camera-win PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Multimedia
)

include(GNUInstallDirs)
install(TARGETS camera-win
    BUNDLE DESTINATION .
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
install(FILES resources/camera-win.desktop
    DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
install(FILES resources/camera-win.svg
    DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps)
