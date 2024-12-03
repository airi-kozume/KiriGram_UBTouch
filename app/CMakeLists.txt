find_package(Qt5 COMPONENTS Core Quick Multimedia REQUIRED)

if(CLICK_MODE)
    find_package(QuickFlux REQUIRED)
endif(CLICK_MODE)
find_package(rlottie REQUIRED)
find_package(rLottieQml REQUIRED)

configure_file(config.h.in ${CMAKE_CURRENT_BINARY_DIR}/config.h @ONLY)

#"qtdclient.cpp" "qtdthread.cpp" "qml.qrc"
add_definitions(-DBUILD_VERSION="${BUILD_VERSION}" -DGIT_HASH="${GIT_HASH}" -DQT_MESSAGELOGCONTEXT)
if(CLICK_MODE)
    add_executable(${APP_HARDCODE} "main.cpp" "messagedelegatemap.cpp" "messagecontentdelegatemap.cpp" "ui-tools/offloadingimageprovider.cpp" "qml/qml.qrc" "qml/icons/icons.qrc" ${CMAKE_CURRENT_BINARY_DIR}/config.h)
    add_definitions(-DDO_QUICKFLUX_REGISTERTYPE)
    target_link_libraries(${APP_HARDCODE} Qt5::Core Qt5::Quick Qt5::QuickControls2 QuickFlux::quickflux QTdlib rLottieQml::rLottieQml)
else(CLICK_MODE)
    add_executable(${APP_HARDCODE} "main.cpp" "messagedelegatemap.cpp" "messagecontentdelegatemap.cpp" "ui-tools/offloadingimageprovider.cpp" "qml/qml.qrc" "qml/icons/icons.qrc" ${CMAKE_CURRENT_BINARY_DIR}/config.h)
    target_link_libraries(${APP_HARDCODE} Qt5::Core Qt5::Quick Qt5::QuickControls2 QTdlib rLottieQml::rLottieQml)
endif(CLICK_MODE)

install(TARGETS ${APP_HARDCODE} RUNTIME DESTINATION ${CMAKE_INSTALL_FULL_BINDIR})

list(APPEND QML_DIRS "plugins")
set(QML_IMPORT_PATH "${QML_DIRS}")
