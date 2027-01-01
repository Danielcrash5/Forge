# Forge's Windows toolchain is installed locally by scripts/bootstrap.ps1.
# CMakeUserPresets.json supplies FORGE_MINGW_ROOT for each developer machine.

if(NOT DEFINED FORGE_MINGW_ROOT OR FORGE_MINGW_ROOT STREQUAL "")
    if(DEFINED ENV{FORGE_MINGW_ROOT})
        file(TO_CMAKE_PATH "$ENV{FORGE_MINGW_ROOT}" FORGE_MINGW_ROOT)
    else()
        message(FATAL_ERROR
            "FORGE_MINGW_ROOT is missing. Run .\\scripts\\bootstrap.ps1 "
            "or provide -DFORGE_MINGW_ROOT=<MinGW root>."
        )
    endif()
endif()

file(TO_CMAKE_PATH "${FORGE_MINGW_ROOT}" FORGE_MINGW_ROOT)

set(_forge_gcc "${FORGE_MINGW_ROOT}/bin/g++.exe")
set(_forge_gcc_c "${FORGE_MINGW_ROOT}/bin/gcc.exe")
set(_forge_windres "${FORGE_MINGW_ROOT}/bin/windres.exe")
set(_forge_ar "${FORGE_MINGW_ROOT}/bin/ar.exe")

foreach(_tool IN ITEMS "${_forge_gcc}" "${_forge_gcc_c}" "${_forge_windres}" "${_forge_ar}")
    if(NOT EXISTS "${_tool}")
        message(FATAL_ERROR "Required MinGW tool not found: ${_tool}")
    endif()
endforeach()

set(CMAKE_CXX_COMPILER "${_forge_gcc}" CACHE FILEPATH "MinGW C++ compiler")
set(CMAKE_C_COMPILER "${_forge_gcc_c}" CACHE FILEPATH "MinGW C compiler")
set(CMAKE_RC_COMPILER "${_forge_windres}" CACHE FILEPATH "MinGW resource compiler")
set(CMAKE_AR "${_forge_ar}" CACHE FILEPATH "MinGW archiver")
