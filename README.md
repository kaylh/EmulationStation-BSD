# EmulationStation-BSD

A portability effort based on [Batocera EmulationStation](https://github.com/batocera-linux/batocera-emulationstation).

The project aims to make EmulationStation buildable and maintainable across BSD and other platforms, with FreeBSD ARM64 as the initial development target.

## Project goals

- Bring native FreeBSD support to EmulationStation.
- Preserve compatibility with Linux, Windows and future macOS targets.
- Keep SDL2 as the primary abstraction for graphics, input and audio.
- Avoid mandatory desktop environments such as X11 or Wayland.
- Isolate platform-specific functionality behind explicit capabilities.
- Keep the porting process reproducible and independent of the development machine.

## Current status

The initial port has been successfully compiled on:

- FreeBSD 15.1-RELEASE
- ARM64 / AArch64
- Clang 19
- CMake and Ninja
- UTM virtual machine on Apple Silicon

Runtime graphics, input and audio validation is still in progress.

## Upstream source

This project currently targets the following upstream revision:

`239ce1e311a9c7786729c96fd3fd960078170f24`

Upstream repository:

https://github.com/batocera-linux/batocera-emulationstation

The pinned revision is stored in `config/upstream-commit`.

## Repository layout

```text
EmulationStation-BSD/
├── config/
│   └── upstream-commit
├── docs/
│   └── freebsd-porting.md
├── patches/
│   └── freebsd/
│       └── 0001-freebsd-port.patch
├── scripts/
│   ├── apply-patches.sh
│   └── check-patches.sh
├── CONTRIBUTING.md
└── README.md
```

## Requirements

The build environment requires:

- Git and Git submodules
- CMake
- Ninja
- A C++17-compatible compiler
- SDL2
- SDL2_mixer
- FreeType
- FreeImage
- cURL
- libVLC
- RapidJSON

Additional optional dependencies may enable further features.

## Quick start

Clone this repository and prepare an upstream source tree:

```sh
./scripts/apply-patches.sh ../emulationstation
```

Check the applied patches:

```sh
./scripts/check-patches.sh ../emulationstation
```

Configure the FreeBSD build:

```sh
cd ../emulationstation

cmake -S . -B build/build-freebsd -G Ninja \
    -DBATOCERA=OFF \
    -DRETROBAT=OFF \
    -DCEC=OFF \
    -DGL=ON
```

Build:

```sh
cmake --build build/build-freebsd --parallel 1
```

See [docs/freebsd-porting.md](docs/freebsd-porting.md) for the detailed procedure.

## Development principles

All source code, comments, scripts, logs and developer documentation must be written in English.

Portability fixes should be preferred over platform-specific workarounds whenever possible.

Platform-specific implementations should be introduced only when an actual operating system difference requires them.

## License

This project is based on Batocera EmulationStation.

See the upstream repository and its `LICENSE.md` for the applicable licensing terms. This repository's own licensing and redistribution terms must be reviewed before publication.
