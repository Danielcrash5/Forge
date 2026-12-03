
qt_add_executable(forge_gui WIN32
    main.cpp
)

target_link_libraries(forge_gui
    PRIVATE
        Forge::Core
        Qt6::Widgets
)

forge_enable_warnings(forge_gui)
