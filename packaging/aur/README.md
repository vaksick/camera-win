# AUR packages

- `camera-win/` — release package, built from the `v$pkgver` tag tarball.
- `camera-win-git/` — tracks the `main` branch.

Publishing a new release:

1. Bump `project(... VERSION x.y.z)` in `CMakeLists.txt`, commit, tag `vx.y.z`, push the tag.
2. In `camera-win/PKGBUILD` set `pkgver=x.y.z`, `pkgrel=1`, then run `updpkgsums`.
3. `makepkg --printsrcinfo > .SRCINFO`, test with `makepkg -f` and `namcap`.
4. Copy `PKGBUILD` and `.SRCINFO` into the AUR clone
   (`git clone ssh://aur@aur.archlinux.org/camera-win.git`), commit and push.
