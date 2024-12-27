find_package(Qt5Gui REQUIRED)
find_package(Qt5Sql REQUIRED)
find_package(Qt5DBus REQUIRED)
find_package(Qt5Widgets REQUIRED)

set(SOURCES
    push.cpp
    pushhelper.cpp)

add_executable(push ${SOURCES} )

target_link_libraries(push Qt5::Core Qt5::Widgets Qt5::Network Qt5::DBus Qt5::Sql auxdb utils)

if(CLICK_MODE)
    install(FILES push-apparmor.json DESTINATION ${PUSH_DIR})
    install(FILES ${CMAKE_CURRENT_SOURCE_DIR}/push-helper.json DESTINATION ${PUSH_DIR})
endif(CLICK_MODE)
install(PROGRAMS ${CMAKE_CURRENT_BINARY_DIR}/push
        DESTINATION ${PUSH_DIR}
        RENAME ${PUSH_EXEC})
