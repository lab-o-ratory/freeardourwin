# Ardour for Windows

This repository builds the official [Ardour](https://ardour.org/) source release on a Blacksmith 8-vCPU Windows runner with the MSYS2 UCRT64 MinGW-w64 toolchain.

The workflow clones the release tag from the [official Ardour GitHub repository](https://github.com/Ardour/ardour), builds Ardour with the JACK, PortAudio (including ASIO and WASAPI), and Dummy audio backends, bundles its required MinGW-w64/UCRT64 runtime DLLs, and publishes both the standalone Windows bundle and a 64-bit Inno Setup installer. The installer installs Ardour to `Program Files\Ardour<major>`, registers the `.ardour` session file association (optional, enabled by default), and creates Start Menu (and optional Desktop) shortcuts.

Pushes to `main` and pull requests build version 9.11 with GCC by default. Publishing a GitHub release runs the build for its tag version (with an optional leading `v`) and attaches the installer to that release. The build uses all available runner vCPUs and saves ccache between runs for the same toolchain and source release. To build another release tag or select Clang, run **Build Ardour for Windows** from the Actions tab and choose the release version and toolchain. The standalone bundle and installer are available under the run's **Artifacts** section.
