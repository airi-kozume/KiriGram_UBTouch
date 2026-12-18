cmake_minimum_required(VERSION 3.10)
project(teleports VERSION 1.20 LANGUAGES C CXX)
option(KOUSAKA_PERSONAL "Use a local Telegram app identity" OFF)
if(KOUSAKA_PERSONAL)
    add_definitions(-DKOUSAKA_PERSONAL)
endif()
include(FindPkgConfig)

option(CLICK_MODE "Installs to a contained location" ON)

# Use CCache speed up build process
find_program(CCACHE_FOUND ccache)
if(CCACHE_FOUND)
    set_property(GLOBAL PROPERTY RULE_LAUNCH_COMPILE ccache)
    set_property(GLOBAL PROPERTY RULE_LAUNCH_LINK ccache)
endif(CCACHE_FOUND)

set(CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")

set(CMAKE_CXX_STANDARD 14)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

include(GNUInstallDirs)

find_package(Qt5 COMPONENTS
    Concurrent
    Core
    DBus
    Gui
    Multimedia
    Qml
    Quick
    QuickControls2
    Sql
    Widgets
    REQUIRED
)

# Automatically create moc files
set(CMAKE_INCLUDE_CURRENT_DIR ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

# Components PATH
execute_process(
    COMMAND dpkg-architecture -qDEB_HOST_MULTIARCH
    OUTPUT_VARIABLE ARCH_TRIPLET
    OUTPUT_STRIP_TRAILING_WHITESPACE
)

set(QT_IMPORTS_DIR "lib/${ARCH_TRIPLET}")

set(PROJECT_NAME "teleports")
set(APP_PRETTYNAME "TELEports Kousaka Test")
set(FULL_PROJECT_NAME "sis.kousaka.teleports")
set(ICON_FILE         "icon.svg")
set(SPLASH_FILE       "splash.svg")

if(CLICK_MODE)
    set(CLICK_MODE_ENABLED   1)
    set(APP_NAME             "${FULL_PROJECT_NAME}")
    set(APP_HARDCODE         "${PROJECT_NAME}")
    set(DATA_DIR             "${CMAKE_INSTALL_PREFIX}")
    set(ICON                 "assets/${ICON_FILE}") # relative path for click
    set(SPLASH               "assets/${SPLASH_FILE}") # relative path for click
    set(DESKTOP_DIR          "${DATA_DIR}")
    set(URLS_DIR             "${DATA_DIR}")
    set(CONTENTHUB_DIR       "${DATA_DIR}")
    set(CONTENTHUB_NAME      "${APP_HARDCODE}.content-hub")
    set(LOCALE_DIR           "${DATA_DIR}/share/locale")
    set(PUSH_DIR             "${DATA_DIR}/push")
    set(PUSH_EXEC            "push")
else(CLICK_MODE)
    set(CLICK_MODE_ENABLED   0)
    set(APP_NAME             "lomiri-teleports-app")
    set(APP_HARDCODE         "lomiri-teleports-app")
    set(DATA_DIR             "${CMAKE_INSTALL_FULL_DATADIR}/${APP_HARDCODE}")
    set(ICON                 "${DATA_DIR}/assets/${ICON_FILE}")
    set(SPLASH               "${DATA_DIR}/assets/${SPLASH_FILE}")
    set(DESKTOP_DIR          "${CMAKE_INSTALL_FULL_DATADIR}/applications")
    set(URLS_DIR             "${CMAKE_INSTALL_FULL_DATADIR}/lomiri-url-dispatcher/urls")
    set(CONTENTHUB_DIR       "${CMAKE_INSTALL_FULL_DATADIR}/lomiri-content-hub/peers/")
    set(CONTENTHUB_NAME      "${APP_HARDCODE}")
    set(LOCALE_DIR           "${CMAKE_INSTALL_FULL_LOCALEDIR}")
    set(PUSH_DIR             "${CMAKE_INSTALL_LIBDIR}/lomiri-push-service/legacy-helpers")
    set(PUSH_EXEC            "${APP_HARDCODE}")
endif(CLICK_MODE)

set(EXEC "${APP_HARDCODE} %U")
set(DESKTOP_FILE_NAME ${PROJECT_NAME}.desktop)
set(CURRENT_LIBRARY_DIR ${CMAKE_CURRENT_BINARY_DIR}/libs)

# config file

configure_file("${CMAKE_CURRENT_SOURCE_DIR}/config.h.in"
               "${CMAKE_CURRENT_BINARY_DIR}/config.h"
               @ONLY)

# Sets BUILD_VERSION: Either tag of the current git HEAD or devel build version with git hash
execute_process(
  COMMAND git describe --tags --abbrev=0 --exact-match
  OUTPUT_VARIABLE BUILD_VERSION_RAW
  OUTPUT_STRIP_TRAILING_WHITESPACE
  ERROR_QUIET
  )
if(NOT BUILD_VERSION_RAW)
  execute_process(
    COMMAND git describe --tags --abbrev=0
    OUTPUT_VARIABLE LAST_VERSION_RAW
    OUTPUT_STRIP_TRAILING_WHITESPACE
    ERROR_QUIET
    )
  execute_process(
    COMMAND git rev-parse --short HEAD
    OUTPUT_VARIABLE GIT_HASH
    OUTPUT_STRIP_TRAILING_WHITESPACE
    ERROR_QUIET
    )
  string(TIMESTAMP BUILD_VERSION_RAW "${LAST_VERSION_RAW}.%y%m%d%H%M%S" UTC)
  message(STATUS "Development build. Git hash is: ${GIT_HASH}")
endif(NOT BUILD_VERSION_RAW)
string(SUBSTRING ${BUILD_VERSION_RAW} 1 -1 BUILD_VERSION)
message(STATUS "Build version is: ${BUILD_VERSION}")

if(CLICK_MODE)
    #Version for the app is set in app/CMakeLists.txt
    configure_file(manifest.json.in ${CMAKE_CURRENT_BINARY_DIR}/manifest.json)
    install(FILES ${CMAKE_CURRENT_BINARY_DIR}/manifest.json DESTINATION ${DATA_DIR})
    install(FILES ${PROJECT_NAME}.apparmor DESTINATION ${DATA_DIR})
endif(CLICK_MODE)
install(FILES ${PROJECT_NAME}.content-hub
        RENAME ${CONTENTHUB_NAME}
        DESTINATION ${CONTENTHUB_DIR})
install(FILES ${PROJECT_NAME}.url-dispatcher
        RENAME ${APP_HARDCODE}.url-dispatcher
        DESTINATION ${URLS_DIR})
install(DIRECTORY assets DESTINATION ${DATA_DIR})

# Replace CMake variables in .desktop.in.in file with proper values.
configure_file(${DESKTOP_FILE_NAME}.in.in ${CMAKE_CURRENT_BINARY_DIR}/${DESKTOP_FILE_NAME}.in)

# Translations
file(GLOB_RECURSE I18N_SRC_FILES RELATIVE ${CMAKE_CURRENT_SOURCE_DIR}/po push/*.cpp libs/qtdlib/*.cpp app/qml/*.qml app/qml/*.js)
list(APPEND I18N_SRC_FILES ${DESKTOP_FILE_NAME}.in.h)

find_program(INTLTOOL_MERGE intltool-merge)
if(NOT INTLTOOL_MERGE)
    message(FATAL_ERROR "Could not find intltool-merge, please install the intltool package")
endif()
find_program(INTLTOOL_EXTRACT intltool-extract)
if(NOT INTLTOOL_EXTRACT)
    message(FATAL_ERROR "Could not find intltool-extract, please install the intltool package")
endif()

add_custom_target(${DESKTOP_FILE_NAME}.in ALL
    COMMENT "Merging translations into ${DESKTOP_FILE_NAME}..."
    COMMAND LC_ALL=C ${INTLTOOL_MERGE} -d -u ${CMAKE_SOURCE_DIR}/po ${CMAKE_CURRENT_BINARY_DIR}/${DESKTOP_FILE_NAME}.in ${CMAKE_CURRENT_BINARY_DIR}/${DESKTOP_FILE_NAME}
)

install(FILES ${CMAKE_CURRENT_BINARY_DIR}/${DESKTOP_FILE_NAME}
        DESTINATION ${DESKTOP_DIR}
        RENAME ${APP_HARDCODE}.desktop)

add_subdirectory(po)
add_subdirectory(libs)
add_subdirectory(app)
add_subdirectory(push)
add_subdirectory(common)

# Make source files visible in qtcreator
# We don't need to add plugin sources here as they get exposed
# via the library target.
file(GLOB_RECURSE PROJECT_SRC_FILES
    RELATIVE ${CMAKE_CURRENT_SOURCE_DIR}
    qml/*.qml
    qml/*.js
    *.json
    *.json.in
    *.apparmor
    *.desktop.in
)

add_custom_target(${PROJECT_NAME}_FILES ALL SOURCES ${PROJECT_SRC_FILES})
