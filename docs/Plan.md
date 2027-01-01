# Forge – Development Plan

## 1. Vision

Forge is a modular, cross-platform C++ development toolkit that combines project generation, dependency management, build orchestration, Git integration and scripting.

The application consists of three major parts:

1. Core library containing the actual functionality.
2. CLI providing command-line access.
3. GUI providing graphical access to the same functionality.

The CLI and GUI must never implement business logic independently.

## 2. Supported Platforms

| Platform | Priority | Status |
|---|---:|---|
| Windows x64 | P0 | Primary development platform |
| Linux x64 | P1 | Planned |
| macOS | – | Not supported |

Platform-specific implementations must be isolated behind interfaces in `forge_platform`.

## 3. Architecture

### 3.1 Core Modules

| Module | Responsibility |
|---|---|
| `forge_core` | Common types, errors, logging and shared infrastructure |
| `forge_project` | Project creation, templates and project configuration |
| `forge_package` | Dependency and package manager orchestration |
| `forge_scripting` | Lua runtime and scripting interfaces |
| `forge_git` | Git operations and GitHub integration |
| `forge_build` | CMake configuration and build execution |
| `forge_platform` | Operating-system-specific implementations |
| `forge_cli` | Command-line application |
| `forge_gui` | Qt graphical application |

### 3.2 Architectural Rules

- Business logic belongs in the core modules.
- GUI and CLI are presentation and interaction layers.
- Platform-specific APIs must not leak into business logic.
- Modules communicate through explicit interfaces.
- Dependencies must be injected where practical.
- Avoid unnecessary global state.
- Error handling must be explicit and consistent.
- Long-running operations must support cancellation where practical.

### 3.3 Process Execution

A shared process execution abstraction is required.

Responsibilities:

- Start external processes.
- Pass arguments without shell-string concatenation.
- Capture stdout and stderr.
- Return process exit codes.
- Support timeouts.
- Support cancellation.
- Handle platform-specific process behavior.

On Windows, the implementation will use native process APIs. Linux will use its corresponding process APIs.

`std::system()` must not be used for application process execution.

## 4. Dependency Management

Forge will support multiple package management strategies.

### 4.1 Planned Package Managers

| Manager | Ecosystem |
|---|---|
| Forge Vendor Manager | Git-based C/C++ dependencies |
| vcpkg | C/C++ |
| Conan | C/C++ |
| pip | Python |
| npm | JavaScript / Node.js |
| Composer | PHP |

### 4.2 Package Strategy Architecture

Each package manager must implement a common strategy interface.

The package orchestration layer is responsible for:

- Selecting the appropriate strategy.
- Resolving package requests.
- Managing installation scopes.
- Reporting installation results.
- Handling errors consistently.

Manager-specific behavior must remain inside its strategy implementation.

### 4.3 Forge Vendor Manager

The custom vendor manager will support:

- Git repository integration.
- Version and commit selection.
- Local dependency storage.
- Dependency metadata.
- Version tracking.
- Reproducible dependency resolution.

Every vendored dependency must include a `VERSION.md` with:

- Name
- Version
- Source URL
- Git commit or release identifier
- License
- Import date

### 4.4 Lockfiles

A `forge.lock` file is planned.

It should contain resolved dependency versions, source locations and immutable revision identifiers wherever available.

The goal is reproducible project setup and dependency installation.

## 5. Git Integration

The local Git integration will use libgit2.

Planned functionality:

- Repository initialization.
- Status inspection.
- Commit creation.
- Branch management.
- Checkout operations.
- Remote management.
- Repository inspection.

GitHub integration will be implemented separately through a hosting-provider abstraction and the GitHub REST API.

Credentials must be stored securely using platform-specific credential storage.

Tokens must never be written into logs, scripts or project configuration files.

## 6. Scripting

Lua will provide an extensibility and automation layer.

sol2 will be used for Lua/C++ integration.

Planned functionality:

- Project generation recipes.
- Package recipes.
- Build automation.
- Templates.
- Custom workflow scripts.
- Plugin extensions.

Security requirements:

- No unrestricted shell execution by default.
- Explicit permissions for filesystem operations.
- Controlled access to Forge APIs.
- No exposure of credentials to scripts.

## 7. Build System

CMake is the only supported project build system for Forge itself.

Ninja is the preferred build generator.

Planned features:

- CMake project configuration.
- Build profile management.
- Debug and Release configurations.
- Build target selection.
- Build output reporting.
- Compiler and toolchain detection.

## 8. GUI and CLI

### GUI

Qt 6 Widgets will be used for the initial graphical interface.

Planned areas:

- Dashboard.
- Project management.
- Dependency management.
- Build configuration.
- Git integration.
- Settings.
- Logs and task output.

### CLI

CLI11 will provide command-line argument parsing.

The CLI must expose the same core functionality as the GUI wherever appropriate.

## 9. Development Roadmap

### Phase 0 – Project Foundation

- [x] Create repository.
- [x] Establish initial directory structure.
- [x] Install Qt and MinGW toolchain.
- [x] Define C++ coding conventions.
- [x] Add `.clang-format`.
- [x] Add `.clang-tidy`.
- [x] Create README.
- [x] Create development plan.
- [x] Establish working CMake configuration.
- [x] Verify CLI and GUI builds.

### Phase 1 – Build and Test Infrastructure

- [ ] Finalize CMake targets.
- [x] Add Windows Debug and Release presets.
- [ ] Add reproducible Windows developer bootstrap script.
- [ ] Add Linux build configuration.
- [x] Integrate CTest.
- [x] Integrate GoogleTest and GoogleMock.
- [ ] Establish compiler warning policies.
- [ ] Add clang-tidy CI job.
- [ ] Add clang-format CI validation.
- [ ] Configure GitHub Actions.
- [ ] Add Doxygen configuration.

### Phase 2 – Core Infrastructure

- [ ] Logging abstraction.
- [ ] Error handling system.
- [ ] Configuration management.
- [ ] Filesystem abstraction.
- [ ] ProcessRunner.
- [ ] Platform abstraction.
- [ ] Unit tests for core infrastructure.

### Phase 3 – Project Management

- [ ] Project model.
- [ ] Project configuration format.
- [ ] Template engine.
- [ ] Project generation.
- [ ] Project validation.
- [ ] Project initialization workflows.

### Phase 4 – Build Management

- [ ] CMake integration.
- [ ] Toolchain detection.
- [ ] Build profiles.
- [ ] Build execution.
- [ ] Build output handling.
- [ ] Build tests.

### Phase 5 – Dependency Management

- [ ] Package strategy interface.
- [ ] Forge Vendor Manager.
- [ ] Dependency metadata.
- [ ] Lockfile format.
- [ ] vcpkg integration.
- [ ] Conan integration.
- [ ] pip integration.
- [ ] npm integration.
- [ ] Composer integration.

### Phase 6 – Git Integration

- [ ] libgit2 integration.
- [ ] Repository management.
- [ ] Commit and branch operations.
- [ ] Remote management.
- [ ] GitHub API integration.
- [ ] Secure credential storage.

### Phase 7 – Scripting

- [ ] Lua integration.
- [ ] sol2 integration.
- [ ] Script API.
- [ ] Project recipes.
- [ ] Package recipes.
- [ ] Plugin architecture.
- [ ] Script permission model.

### Phase 8 – User Interfaces

- [ ] CLI command architecture.
- [ ] Initial CLI commands.
- [ ] Qt application structure.
- [ ] Dashboard.
- [ ] Project management interface.
- [ ] Dependency management interface.
- [ ] Build interface.
- [ ] Git interface.

### Phase 9 – Stabilization

- [ ] Integration testing.
- [ ] Cross-platform validation.
- [ ] Performance profiling.
- [ ] Security review.
- [ ] Documentation completion.
- [ ] Release packaging.
- [ ] First stable release.

## 10. Quality Standards

Every module should have:

- Clear public interfaces.
- Documented responsibilities.
- Appropriate unit tests.
- Defined error behavior.
- Minimal platform coupling.

CI should validate:

- GCC builds.
- Clang builds.
- Windows builds.
- Linux builds.
- Unit and integration tests.
- clang-tidy.
- clang-format.

AddressSanitizer and UndefinedBehaviorSanitizer should be used where supported.

## 11. Development Principles

1. Correctness before features.
2. Explicit interfaces over hidden dependencies.
3. Reproducibility over convenience.
4. Security by default.
5. Platform independence in business logic.
6. Small, testable modules.
7. No unnecessary abstractions.
8. No premature optimization.
9. Every external dependency must have documented provenance.
10. CLI and GUI must share the same application logic.

## 12. Current Milestone

Phase 0 is complete: the Windows CLI and GUI build has been verified.

The current focus is Phase 1 – Build and Test Infrastructure. CTest, GoogleTest and GoogleMock are integrated, and the first unit test covers the public Forge version API. A Windows bootstrap script is under development to provision the toolchain on clean machines. Remaining Phase 1 work includes validating that bootstrap on a clean Windows system, Linux build configuration, CI validation, formatting and static-analysis checks, and Doxygen documentation.