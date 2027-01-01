add_executable(forge_core_tests
    ForgeTests.cpp
)

target_link_libraries(forge_core_tests
    PRIVATE
        Forge::Core
        GTest::gtest_main
)

forge_enable_warnings(forge_core_tests)

include(GoogleTest)
gtest_discover_tests(forge_core_tests)
