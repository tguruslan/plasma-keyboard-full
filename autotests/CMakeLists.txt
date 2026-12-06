# SPDX-FileCopyrightText: 2026 Aleix Pol <aleixpol@kde.org>
# SPDX-License-Identifier: BSD-2-Clause

find_package(Qt6 ${QT_MIN_VERSION} REQUIRED COMPONENTS Test WaylandCompositor)
include(ECMAddTests)

ecm_add_test(inputenginetest.cpp ../src/vkbdwaylandinputbackend.cpp ../src/vkbdwaylandinputbackend.h
    TEST_NAME inputenginetest
    LINK_LIBRARIES
        plasma-keyboard-virtualkeyboard
        Qt::Gui
        Qt::Qml
        Qt::Test
)
target_include_directories(inputenginetest PRIVATE ${CMAKE_SOURCE_DIR}/src)

add_subdirectory(textcomposers)

file(GENERATE
    OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/mockinputmethodcompositor_config.h
    CONTENT "#pragma once\n#define PLASMA_KEYBOARD_BINARY_PATH \"$<TARGET_FILE:plasma-keyboard>\"\n#define PLASMA_KEYBOARD_LAYOUT_PATH \"${CMAKE_SOURCE_DIR}/layouts\"\n#define PLASMA_KEYBOARD_EN_LAYOUT_PATH \"${CMAKE_SOURCE_DIR}/layouts/en\"\n#define PLASMA_KEYBOARD_UK_LAYOUT_PATH \"${CMAKE_SOURCE_DIR}/layouts/uk_UA\"\n"
)

ecm_add_test(mockinputmethodcompositor.cpp LINK_LIBRARIES
    KF6::ConfigCore
    PkgConfig::XKBCommon
    Qt::Core
    Qt::Gui
    Qt::GuiPrivate
    Qt::Test
    Qt::WaylandCompositor
    Wayland::Server
)

add_test(NAME fullDesktopKeys COMMAND $<TARGET_FILE:mockinputmethodcompositor> testFullDesktopKeys)
set_tests_properties(fullDesktopKeys PROPERTIES
    ENVIRONMENT "QT_PLUGIN_PATH=${CMAKE_BINARY_DIR}/bin;QML_IMPORT_PATH=${CMAKE_BINARY_DIR}/bin;PLASMA_KEYBOARD_TEST_FULL_LAYOUT=1"
)
add_test(NAME fullDesktopUltrawideKeys COMMAND $<TARGET_FILE:mockinputmethodcompositor> testFullDesktopKeys)
set_tests_properties(fullDesktopUltrawideKeys PROPERTIES
    ENVIRONMENT "QT_PLUGIN_PATH=${CMAKE_BINARY_DIR}/bin;QML_IMPORT_PATH=${CMAKE_BINARY_DIR}/bin;PLASMA_KEYBOARD_TEST_FULL_LAYOUT=1;PLASMA_KEYBOARD_TEST_ULTRAWIDE=1"
)
add_test(NAME fullUkrainianKeys COMMAND $<TARGET_FILE:mockinputmethodcompositor> testFullUkrainianKeys)
set_tests_properties(fullUkrainianKeys PROPERTIES
    ENVIRONMENT "QT_PLUGIN_PATH=${CMAKE_BINARY_DIR}/bin;QML_IMPORT_PATH=${CMAKE_BINARY_DIR}/bin;PLASMA_KEYBOARD_TEST_FULL_LAYOUT=1;PLASMA_KEYBOARD_TEST_UKRAINIAN=1"
)
foreach(layout IN ITEMS "fr_FR/desktop-full-azerty" "ar/desktop-full-arabic" "am_ET/desktop-full-ethiopic")
    string(REPLACE "/" "_" test_name "${layout}")
    add_test(NAME "extendedLayout_${test_name}" COMMAND $<TARGET_FILE:mockinputmethodcompositor> testExtendedLayout)
    set_tests_properties("extendedLayout_${test_name}" PROPERTIES
        ENVIRONMENT "QT_PLUGIN_PATH=${CMAKE_BINARY_DIR}/bin;QML_IMPORT_PATH=${CMAKE_BINARY_DIR}/bin;PLASMA_KEYBOARD_TEST_FULL_LAYOUT=1;PLASMA_KEYBOARD_TEST_EXTENSION_LAYOUT=${layout}"
    )
endforeach()

foreach(layout IN ITEMS "fr_FR/desktop-full-azerty" "en/desktop-full-qwerty")
    string(REPLACE "/" "_" test_name "${layout}")
    add_test(NAME "extendedInputAndModeSwitching_${test_name}" COMMAND $<TARGET_FILE:mockinputmethodcompositor> testExtendedLatinInputAndModeSwitching)
    set_tests_properties("extendedInputAndModeSwitching_${test_name}" PROPERTIES
        ENVIRONMENT "QT_PLUGIN_PATH=${CMAKE_BINARY_DIR}/bin;QML_IMPORT_PATH=${CMAKE_BINARY_DIR}/bin;PLASMA_KEYBOARD_TEST_FULL_LAYOUT=1;PLASMA_KEYBOARD_TEST_EXTENSION_LAYOUT=${layout}"
    )
endforeach()
add_test(NAME extendedAmharicComposer COMMAND $<TARGET_FILE:mockinputmethodcompositor> testExtendedAmharicComposer)
set_tests_properties(extendedAmharicComposer PROPERTIES
    ENVIRONMENT "QT_PLUGIN_PATH=${CMAKE_BINARY_DIR}/bin;QML_IMPORT_PATH=${CMAKE_BINARY_DIR}/bin;PLASMA_KEYBOARD_TEST_FULL_LAYOUT=1;PLASMA_KEYBOARD_TEST_EXTENSION_LAYOUT=am_ET/desktop-full-ethiopic"
)

qt6_generate_wayland_protocol_server_sources(mockinputmethodcompositor
    FILES
        ${WaylandProtocols_DATADIR}/unstable/input-method/input-method-unstable-v1.xml
        ${Wayland_DATADIR}/wayland.xml
)
