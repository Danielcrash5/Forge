
add_executable(forge_cli
    main.cpp
)

target_link_libraries(forge_cli
    PRIVATE
        Forge::Core
)

forge_enable_warnings(forge_cli)
