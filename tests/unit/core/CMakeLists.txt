add_executable(forge_core_tests
    ForgeTests.cpp
)

target_link_libraries(forge_core_tests
    PRIVATE
        Forge::Core
        GTest::gmock_main
)

target_compile_definitions(forge_core_tests
    PRIVATE
        FORGE_EXPECTED_VERSION="${PROJECT_VERSION}"
)

forge_enable_warnings(forge_core_tests)

include(GoogleTest)
gtest_discover_tests(forge_core_tests)
