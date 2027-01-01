# Forge

**Forge** is a cross-platform C++ development toolkit designed to simplify project creation, dependency management, build configuration and Git workflows.

The project provides a shared C++ core with a command-line interface (CLI) and a graphical user interface (GUI).

## Goals

- Generate and manage software projects.
- Configure and orchestrate CMake-based builds.
- Manage dependencies through multiple package managers.
- Provide a dedicated Git vendor management system.
- Automate development workflows through Lua scripting.
- Integrate local Git operations and GitHub functionality.
- Provide a consistent experience through CLI and GUI.

## Supported Platforms

| Platform | Status |
|---|---|
| Windows x64 | Primary development platform |
| Linux x64 | Planned |
| macOS | Not planned |

## Technology Stack

| Technology | Purpose |
|---|---|
| C++20 | Main programming language |
| CMake | Build system |
| Ninja | Build generator |
| Qt 6 Widgets | Graphical interface |
| CLI11 | Command-line interface |
| Lua | Scripting |
| sol2 | Lua/C++ integration |
| libgit2 | Git operations |
| GoogleTest | Unit and integration testing |
| clang-format | Code formatting |
| clang-tidy | Static code analysis |
| Doxygen | API documentation |

## Architecture

Forge follows a modular architecture.

```text
Forge
├── forge_core
├── forge_project
├── forge_package
├── forge_scripting
├── forge_git
├── forge_build
├── forge_platform
├── forge_cli
└── forge_gui
```

The CLI and GUI share the same core functionality.

Platform-specific implementations are isolated in the platform layer. Business logic must not depend directly on Windows or Linux APIs.

## Dependency Management

Forge is designed to support multiple dependency management systems:

- Custom Git-based vendor manager
- vcpkg
- Conan
- pip
- npm
- Composer

Third-party C/C++ dependencies are intended to be stored in `third_party/`.

Each vendored dependency must include a `VERSION.md` containing its version, source, license and relevant provenance information.

Qt is an external development dependency and is not vendored.

## Development Requirements

- C++20 compatible compiler
- CMake
- Ninja
- Git
- Qt 6 for GUI development
- clang-format
- clang-tidy

The primary Windows development toolchain is MinGW-w64.

## Building

### Windows: first-time setup

On a clean Windows x64 machine, install the development prerequisites and build Forge with:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\bootstrap.ps1
```

The bootstrap script installs Git, CMake, Ninja and Python through WinGet, then installs the Qt 6.12.1 MinGW SDK and its matching MinGW 15.1 compiler into the repository-local `.forge/toolchain/windows/` directory. It generates an ignored `CMakeUserPresets.json`, configures Forge, builds CLI and GUI, and runs CTest.

Requirements: Windows x64, WinGet (App Installer), internet access and enough free disk space for the Qt SDK. No administrator-wide PATH changes are made by the script.

For a CLI-only setup without Qt:

```powershell
.\scripts\bootstrap.ps1 -SkipGui
```

To install prerequisites and configure paths without building:

```powershell
.\scripts\bootstrap.ps1 -SkipBuild
```

The script is safe to rerun. Use `-Force` to reinstall the local Qt/MinGW components.

### Manual CMake build

The Windows development configuration uses CMake Presets.

```powershell
cmake --list-presets
cmake --preset windows-debug-local
cmake --build --preset windows-debug-local
```

Run the CLI:

```powershell
.\out\build\windows-debug-local\forge_cli.exe
```

Run the GUI:

```powershell
.\out\build\windows-debug-local\forge_gui.exe
```

## Code Quality

Forge uses:

- `.clang-format` for consistent formatting.
- `.clang-tidy` for static analysis.
- GoogleTest for automated tests.
- Doxygen for API documentation.

Code changes should be covered by appropriate tests.

## Project Status

**Early development – initial build system and project infrastructure.**

Features and APIs are subject to change.

See [`docs/Plan.md`](docs/Plan.md) for the development roadmap and architectural decisions.

## License

MIT License. See [`LICENSE`](LICENSE) for more information.
