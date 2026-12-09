# 3dContextualConverter

Convert `.3mf`, `.3ds`, and `.obj` files to STL from the Windows Explorer context menu.

## Windows installation

Download `3DConverter-Setup-<version>-x64.exe` from the project's [GitHub Releases](https://github.com/jarlex/3dContextualConverter/releases) and run it. The per-user installer places the application and its Assimp CLI dependency under `%LOCALAPPDATA%\Programs\3DConverter`; Go, CMake, and a separate Assimp installation are not required. The installer adds a context-menu cascade for `.3mf`, `.3ds`, and `.obj` files and registers a standard uninstall entry. It does not change default file associations or require administrator access.

The initial release supports Windows x64 only. Third-party license information is installed beside the application.

## Releases

Pushing a `v*` tag builds the Windows x64 installer and publishes it as a GitHub Release with generated notes. Running the `Windows release` workflow manually builds and uploads the installer as a workflow artifact, without publishing a release. Assimp 6.0.6 is built from its pinned source revision in CI; the installer bundles the resulting CLI and its license.
