if(CLICK_MODE)
    find_package(QuickFlux REQUIRED)
endif(CLICK_MODE)
find_package(rlottie REQUIRED)
find_package(rLottieQml REQUIRED)

configure_file(config.h.in ${CMAKE_CURRENT_BINARY_DIR}/config.h @ONLY)

#"qtdclient.cpp" "qtdthread.cpp" "qml.qrc"
add_executable(${APP_HARDCODE} "main.cpp" "messagedelegatemap.cpp" "messagecontentdelegatemap.cpp" "signalnotifier.cpp" "ui-tools/offloadingimageprovider.cpp" "qml/qml.qrc" "qml/icons/icons.qrc" ${CMAKE_CURRENT_BINARY_DIR}/config.h)
target_include_directories(${APP_HARDCODE} PRIVATE ${CMAKE_CURRENT_BINARY_DIR})
target_compile_definitions(${APP_HARDCODE} PUBLIC BUILD_VERSION="${BUILD_VERSION}" GIT_HASH="${GIT_HASH}" QT_MESSAGELOGCONTEXT)
target_link_libraries(${APP_HARDCODE} Qt5::Core Qt5::Quick Qt5::QuickControls2 QTdlib rLottieQml::rLottieQml utils)
if(CLICK_MODE)
    target_link_libraries(${APP_HARDCODE} QuickFlux::quickflux)
endif(CLICK_MODE)

install(TARGETS ${APP_HARDCODE} RUNTIME DESTINATION ${CMAKE_INSTALL_FULL_BINDIR})
