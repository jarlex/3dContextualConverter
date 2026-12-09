# 3dContextualConverter

Convert `.3mf`, `.3ds`, and `.obj` files to STL from the Windows Explorer context menu.

## Windows installation

Download `3DConverter-Setup-<version>-x64.exe` from the project's [GitHub Releases](https://github.com/jarlex/3dContextualConverter/releases) and run it on Windows 11 x64 (build 22000 or newer). The per-user installer places the application and its Assimp CLI dependency under `%LOCALAPPDATA%\Programs\3DConverter`; Go, CMake, and a separate Assimp installation are not required. It registers a signed sparse identity package that adds an app-attributed `3DConverter` flyout with `Convert to STL` for `.3mf`, `.3ds`, and `.obj`. Conversion runs in the separate `3DConverter.exe` process, not in Explorer. It does not change default file associations or require administrator access.

The package and application binaries use a personal self-signed code-signing certificate. Installation asks before adding its public certificate to the current Windows user's Trusted People store. This trust is local to that user and PC; it is not a public publisher trust, and SmartScreen may still warn because the installer is self-signed. Uninstall removes the registered package, legacy context-menu keys from older versions, and this app's matching certificate from that user's store.

The Explorer integration requires Windows 11 x64, build 22000 or newer. Third-party license information is installed beside the application.

## Releases

Pushing a `v*` tag builds the Windows x64 installer and publishes it as a GitHub Release with generated notes. Running the `Windows release` workflow manually builds and uploads the installer as a workflow artifact, without publishing a release. Assimp 6.0.6 is built from its pinned source revision in CI; the installer bundles the resulting CLI and its license.
