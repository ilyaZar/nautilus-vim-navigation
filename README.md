# Nautilus Setup

Build and install the official Arch Nautilus package with a small,
focus-aware Vim navigation patch.

## Keys

The plain keys apply only while the main file view has focus. The pane
shortcuts work from the sidebar or file view.

| Key      | Action                    |
|----------|---------------------------|
| `j`      | Move selection down       |
| `k`      | Move selection up         |
| `h`      | Open the parent directory |
| `l`      | Open the selected item    |
| `Ctrl+F` | Focus search              |
| `Ctrl+G` | Focus the location entry  |
| `Ctrl+H` | Focus the sidebar         |
| `Ctrl+L` | Focus the main file view  |

Printable keys no longer start search from the file view. Search, location,
rename, create-folder, and other text fields retain normal typing.

## Install

Run through the workflow catalog:

```bash
workflow run --host "$(hostname)" --install nautilus
```

Or run the setup directly:

```bash
./setup.sh
```

The build uses the exact official Arch source and runs its complete test
suite. Temporary sources stay below `~/.cache/nautilus-setup`, outside
Syncthing.

Close and reopen Nautilus after installation if it was already running.

## Verify

```bash
./setup_installation_management.sh
pacman -Q nautilus
```

The verifier requires both the custom package version and an installed copy
of the exact source patch.

## Restore the official package

```bash
workflow run --host "$(hostname)" --remove nautilus
```

Or run:

```bash
./setup_removal.sh
```

Removal replaces the custom package with the current official Arch package.
Nautilus preferences and user files are not removed.

## Upgrade

When Arch publishes a new Nautilus package:

1. Copy its official `PKGBUILD` into this directory.
2. Set the custom `pkgrel` to the official release plus `.1`.
3. Reapply and adjust `nautilus-vim-navigation.patch` against the new tag.
4. Add the patch to `source`, update both BLAKE2 sums, and retain the marker.
5. Update the expected versions in `PKGBUILD` and the setup scripts.
6. Run `./setup.sh`; do not skip the upstream test suite.

The setup refuses to build when its recorded Arch baseline no longer matches
the repository version. This prevents an old patched package from silently
downgrading a newer system.
