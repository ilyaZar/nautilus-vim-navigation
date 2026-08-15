# Nautilus Setup Rules

- Keep the package based on the matching official Arch `PKGBUILD`.
- Keep the source patch limited to focus-aware navigation behaviour.
- Build outside Syncthing and never commit package or source artifacts.
- Bump the custom package release whenever the patch changes.
- Run the full upstream test suite before installing a rebuilt package.
- Keep removal non-destructive by restoring the official Arch package.
