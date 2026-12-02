# Contributing

Thank you for contributing to EmulationStation-BSD.

## Language

All repository content must be written in English:

- Source code
- Comments and documentation
- Variable, function and file names
- Shell scripts
- Error messages and logs

## General principles

- Prefer portable solutions over operating-system-specific workarounds.
- Preserve upstream compatibility whenever possible.
- Keep platform-specific functionality isolated.
- Detect capabilities explicitly instead of assuming them from the operating system.
- Avoid unrelated changes in portability patches.
- Document the reason for every platform-specific adaptation.

## Patch workflow

The project uses Git patches against a pinned upstream revision.

Before submitting changes:

1. Start from the pinned upstream commit.
2. Apply the existing FreeBSD patch.
3. Make the required source changes.
4. Build the affected configuration.
5. Review the complete diff.
6. Update the consolidated patch.
7. Verify that the patch applies to a clean upstream checkout.

## Validation

At minimum, run:

```sh
git diff --check
```

Check patch applicability against a clean upstream tree:

```sh
git apply --check patches/freebsd/0001-freebsd-port.patch
```

When possible, test the resulting build on the target platform.

Do not claim runtime support based on a successful compilation alone.

## Commit messages

Use concise English commit messages.

Prefer descriptive subjects such as:

- `Fix FreeBSD thread identifier handling`
- `Separate udev and evdev capability detection`
- `Add explicit IPv4 network headers`

## Scope

Keep each change focused on one issue whenever possible.

Explain the portability problem, the chosen solution and any known limitations.
