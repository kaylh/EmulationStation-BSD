# FreeBSD Porting Notes

## 1. Scope

FreeBSD ARM64 is the initial porting and validation target.

The objective is not to create a permanently divergent FreeBSD fork. The objective is to improve the portability of the shared codebase while isolating genuine operating system differences.

Linux remains a permanent compatibility target. Windows compatibility must be preserved, and macOS support is a future objective.

## 2. Reference environment

The initial successful build was performed with:

| Component | Version or configuration |
|---|---|
| Operating system | FreeBSD 15.1-RELEASE |
| Architecture | ARM64 / AArch64 |
| Compiler | Clang 19.1.7 |
| CMake | 3.31.12 |
| Ninja | 1.13.2 |
| SDL2 | 2.32.10 |
| SDL2_mixer | 2.8.2 |
| FreeType | 2.14.3 |
| FreeImage | 3.18.0 |
| libVLC | 3.0.23 |
| cURL | 8.23.0 |
| RapidJSON | 1.1.0 |

The build was performed in a UTM virtual machine on Apple Silicon.

This environment is a reference configuration, not a complete hardware compatibility statement.

## 3. Upstream revision

The initial port targets the upstream commit recorded in:

`config/upstream-commit`

The patch series must be validated against this exact revision.

Changing the upstream revision requires reviewing and validating the porting patches again.

## 4. Build configuration

The initial configuration uses:

```sh
cmake -S . -B build/build-freebsd -G Ninja \
    -DBATOCERA=OFF \
    -DRETROBAT=OFF \
    -DCEC=OFF \
    -DGL=ON
```

Build with:

```sh
cmake --build build/build-freebsd --parallel 1
```

The initial successful build confirms compilation and linking. It does not confirm runtime functionality.

## 5. Portability changes

The initial patch addresses several portability issues.

### Physical CD-ROM support

The physical CD-ROM implementation in libcheevos relies on Linux or Windows-specific interfaces.

The unsupported physical CD-ROM backend is excluded on other platforms. CHD image support remains enabled.

### Locale header guard

The original `LocaleES.h` header guard collided with the system `locale.h` guard on FreeBSD.

The project header now uses a project-specific guard.

### Linux evdev detection

The original code treated libudev availability as equivalent to Linux evdev availability.

These capabilities are now detected separately:

- `HAVE_UDEV` represents libudev support.
- `HAVE_EVDEV` represents the Linux evdev backend.

The evdev backend is enabled only on supported Linux configurations.

### Thread identifiers

FreeBSD uses a different representation for `pthread_t` from Linux.

The FreeBSD implementation uses `pthread_getthreadid_np()` instead of assuming that `pthread_t` can be converted directly to an integer.

### File status compatibility

The source uses `stat64` interfaces that are not exposed in the same way on FreeBSD.

A compatibility mapping is used for the FreeBSD implementation.

### Network headers

Explicit system headers were added where network structures and functions are used.

These include:

- `sys/socket.h`
- `netinet/in.h`
- `sys/wait.h`

### RomM pagination constant

The generic `PAGE_SIZE` identifier collided with a FreeBSD system macro.

It was renamed to `ROMM_PAGE_SIZE`.

### Dependent template types

Dependent type declarations in `ImageGridComponent` and `TextListComponent` were made explicit using `typename`.

This improves conformance with the C++ language rules.

## 6. Portability policy

Every new build failure should be investigated before introducing a platform-specific workaround.

Recommended order:

1. Identify the exact source of the failure.
2. Determine whether it is a shared-code portability issue.
3. Prefer standard C++ and portable system interfaces.
4. Introduce platform-specific code only when necessary.
5. Keep independent capabilities independently detectable.
6. Rebuild and validate the affected configuration.

Avoid broad operating-system conditionals when a feature-level capability check is more accurate.

## 7. Runtime validation

Runtime validation is a separate phase from compilation.

The following areas still require testing:

- SDL2 initialization
- OpenGL context creation
- Rendering
- Input devices
- Audio output
- Filesystem access
- Network functionality
- Shutdown and cleanup

The UTM virtual GPU may impose limitations on graphics acceleration. Such limitations must not be used to define the architecture of the native FreeBSD port.

## 8. Updating the upstream revision

When updating the upstream source:

1. Select and record the new upstream commit.
2. Create a clean source tree at that commit.
3. Apply the current patches.
4. Resolve conflicts individually.
5. Review the resulting changes.
6. Build on FreeBSD.
7. Check Linux and Windows compatibility where possible.
8. Update the patch and reference commit together.

Never update `config/upstream-commit` without validating the corresponding patch.
