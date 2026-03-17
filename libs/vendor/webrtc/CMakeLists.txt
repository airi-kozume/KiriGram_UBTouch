cmake_minimum_required(VERSION 3.10)
project(webrtc C CXX)

list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")

include(cmake/validate_special_target.cmake)
include(cmake/version.cmake)

include(cmake/variables.cmake)
include(cmake/nice_target_sources.cmake)
include(cmake/target_compile_options_if_exists.cmake)
include(cmake/target_link_frameworks.cmake)
include(cmake/target_link_options_if_exists.cmake)
include(cmake/init_target.cmake)
include(cmake/generate_target.cmake)
include(cmake/nuget.cmake)
include(cmake/validate_d3d_compiler.cmake)
include(cmake/target_prepare_qrc.cmake)

include(cmake/options.cmake)
include(cmake/external/qt/package.cmake)

get_filename_component(cmake_helpers_loc "cmake" REALPATH)
get_filename_component(third_party_loc "." REALPATH)

set(desktop_app_skip_libs
    glibmm
    variant
)

add_subdirectory("${CMAKE_CURRENT_LIST_DIR}/cmake")
add_subdirectory("${CMAKE_CURRENT_LIST_DIR}/lib_rpl")
add_subdirectory("${CMAKE_CURRENT_LIST_DIR}/lib_crl")
add_subdirectory("${CMAKE_CURRENT_LIST_DIR}/lib_base")
add_subdirectory("${CMAKE_CURRENT_LIST_DIR}/lib_webrtc")
