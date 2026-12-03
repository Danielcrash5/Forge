
add_library(forge_core STATIC
    Forge.cpp
    "${PROJECT_SOURCE_DIR}/include/forge/core/Forge.h"
)

add_library(Forge::Core ALIAS forge_core)

target_include_directories(forge_core
    PUBLIC
        "$<BUILD_INTERFACE:${PROJECT_SOURCE_DIR}/include>"
        "$<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>"
)

target_compile_features(forge_core
    PUBLIC
        cxx_std_20
)

target_compile_definitions(forge_core
    PRIVATE
        FORGE_VERSION="${PROJECT_VERSION}"
)

forge_enable_warnings(forge_core)
