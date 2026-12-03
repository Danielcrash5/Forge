
if(NOT DEFINED ENV{FORGE_MINGW_ROOT})
    message(FATAL_ERROR
        "FORGE_MINGW_ROOT environment variable is not set."
    )
endif()

file(TO_CMAKE_PATH
    "$ENV{FORGE_MINGW_ROOT}"
    FORGE_MINGW_ROOT
)

set(_forge_gcc
    "${FORGE_MINGW_ROOT}/bin/g++.exe"
)

set(_forge_windres
    "${FORGE_MINGW_ROOT}/bin/windres.exe"
)

if(NOT EXISTS "${_forge_gcc}")
    message(FATAL_ERROR
        "MinGW compiler not found: ${_forge_gcc}"
    )
endif()

if(NOT EXISTS "${_forge_windres}")
    message(FATAL_ERROR
        "MinGW resource compiler not found: ${_forge_windres}"
    )
endif()

set(CMAKE_CXX_COMPILER
    "${_forge_gcc}"
    CACHE FILEPATH "MinGW C++ compiler"
)

set(CMAKE_RC_COMPILER
    "${_forge_windres}"
    CACHE FILEPATH "MinGW resource compiler"
)
