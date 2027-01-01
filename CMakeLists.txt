cmake_minimum_required(VERSION 3.25)

project(Forge
    VERSION 0.1.0
    DESCRIPTION "Cross-platform C++ development toolkit"
    LANGUAGES CXX
)

include(GNUInstallDirs)
include(CTest)

# --------------------------------------------------
# C++ configuration
# --------------------------------------------------

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Generate compile_commands.json for clang-tidy
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# --------------------------------------------------
# Build options
# --------------------------------------------------

option(FORGE_BUILD_GUI "Build the Qt GUI application" ON)

# --------------------------------------------------
# Platform configuration
# --------------------------------------------------

if(WIN32)
    enable_language(RC)
endif()

# --------------------------------------------------
# Compiler warnings
# --------------------------------------------------

function(forge_enable_warnings target)
    if(MSVC)
        target_compile_options(${target} PRIVATE
            /W4
            /permissive-
        )
    elseif(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
        target_compile_options(${target} PRIVATE
            -Wall
            -Wextra
            -Wpedantic
            -Wconversion
            -Wsign-conversion
            -Wshadow
        )
    endif()
endfunction()

# --------------------------------------------------
# Qt configuration
# --------------------------------------------------

if(FORGE_BUILD_GUI)
    find_package(Qt6 6.12 REQUIRED COMPONENTS Core Widgets)

    qt_standard_project_setup()
endif()

# --------------------------------------------------
# Project modules
# --------------------------------------------------

add_subdirectory(src/core)
add_subdirectory(apps/cli)

if(FORGE_BUILD_GUI)
    add_subdirectory(apps/gui)
endif()

# --------------------------------------------------
# Tests
# --------------------------------------------------

if(BUILD_TESTING)
    include(FetchContent)

    # Keep the test framework version explicit for reproducible configuration.
    FetchContent_Declare(
        googletest
        GIT_REPOSITORY https://github.com/google/googletest.git
        GIT_TAG v1.15.2
        GIT_SHALLOW TRUE
    )

    set(INSTALL_GTEST OFF CACHE BOOL "" FORCE)
    FetchContent_MakeAvailable(googletest)

    add_subdirectory(tests)
endif()
