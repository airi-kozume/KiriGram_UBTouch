find_package(Qt5 COMPONENTS Core REQUIRED)

set(SOURCES
    utils.cpp
)

add_library(utils STATIC ${SOURCES} )
target_link_libraries(utils Qt5::Core)
