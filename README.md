# Nautilus Vim Navigation

> Obsolete on Omarchy 4.6+: Folio replaces Nautilus on every install, and the
> workflow routes folders to Yazi (`apps/yazi-setup`). Kept for 4.5 hosts.

Vim-style navigation for GNOME Files. This patched package replaces the
official Arch `nautilus` package without changing preferences or user files.

## Install

Omarchy or `yay`:

```bash
yay -S nautilus-vim-navigation
```

`paru`:

```bash
paru -S nautilus-vim-navigation
```

Build and install with `pacman`:

```bash
git clone https://github.com/ilyaZar/nautilus-vim-navigation.git
cd nautilus-vim-navigation
makepkg -s
sudo pacman -U nautilus-vim-navigation-[0-9]*-x86_64.pkg.tar.zst
```

Close and reopen Nautilus after installation.

The current `omarchy pkg aur add` command cannot confirm replacement of the
official Nautilus package. On Omarchy, use the `yay` command above.

## Keys

| Key      | Action                    |
|----------|---------------------------|
| `j`      | Move selection down       |
| `k`      | Move selection up         |
| `h`      | Open the parent directory |
| `l`      | Open the selected item    |
| `Ctrl+F` | Search                    |
| `Ctrl+G` | Edit the location         |
| `Ctrl+H` | Focus the sidebar         |
| `Ctrl+L` | Focus the file view       |

Typing in rename, search, location, and other text fields works normally.

## Restore official Nautilus

```bash
sudo pacman -S nautilus
```

The packaging and setup metadata is 0BSD. The Nautilus patch follows Nautilus
under GPL-3.0-or-later.
