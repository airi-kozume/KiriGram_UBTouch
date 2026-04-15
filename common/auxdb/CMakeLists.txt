set(SOURCES
    auxdb.cpp
    avatarmaptable.cpp
    postal-client.cpp
)

add_library(auxdb STATIC ${SOURCES} )
target_link_libraries(auxdb Qt5::Core Qt5::Sql Qt5::DBus)
