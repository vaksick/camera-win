# camera-win

A webcam app for Arch Linux built with Qt 6 / QML and CMake. The UI is
modelled on the Windows 11 *Camera* app (Fluent design): a full-bleed live
preview, a translucent control rail on the right with a large shutter button,
Photo / Video mode switcher and a round thumbnail of the last capture, plus a
slide-in settings flyout.

All icons are drawn from scratch (`resources/icons/*.svg`); no Microsoft assets
or fonts are used. The UI font is Inter or Noto Sans, whichever is installed.

## Install

### Prebuilt package (x86_64)

Download the package from the
[latest release](https://github.com/vaksick/camera-win/releases/latest) and
install it with pacman (dependencies are pulled in automatically):

```sh
sudo pacman -U https://github.com/vaksick/camera-win/releases/download/v1.0.0/camera-win-1.0.0-1-x86_64.pkg.tar.zst
```

Each release also lists the package's SHA-256 checksum.

### Build the package yourself

```sh
git clone https://github.com/vaksick/camera-win.git
cd camera-win/packaging/aur/camera-win
makepkg -si
```

`packaging/aur/camera-win-git` builds the latest `main` instead. An AUR
submission is prepared but pending: AUR account registration is temporarily
closed.

## Features

- Live preview (fit/letterbox or fill/crop; double-click the preview to toggle)
- Photo capture to JPEG with a shutter flash; video recording to MP4 (H.264 + AAC)
- Self-timer (off / 2 / 5 / 10 s) with a big centred countdown
- Framing grid: rule of thirds, square, crosshair
- Brightness (exposure compensation) slider, when the camera supports it
- Camera switching when more than one camera is present
- Settings: camera, photo resolution & quality, video resolution & frame rate,
  grid, self-timer, output folder
- Files saved to `~/Pictures/Camera Roll` as `WIN_YYYYMMDD_HH_MM_SS_Pro.jpg` / `.mp4`
- "No camera found" placeholder and Fluent InfoBar for camera / capture errors
- Settings persisted in `~/.config/camera-win/camera-win.conf`

### Keyboard

| Key            | Action                                   |
|----------------|------------------------------------------|
| Space / Enter  | Take photo, start/stop recording, cancel countdown |
| Ctrl+,         | Open / close settings                    |
| Esc            | Close flyout, stop recording, cancel countdown |

## Requirements (Arch Linux)

```sh
sudo pacman -S --needed cmake ninja qt6-base qt6-declarative qt6-multimedia \
    qt6-multimedia-ffmpeg qt6-svg qt6-tools
```

`qt6-tools` is needed at build time only (Qt Linguist: `lupdate`/`lrelease`).

`qt6-multimedia-ffmpeg` is the Qt Multimedia backend that talks to V4L2
cameras (`/dev/video*`). `v4l-utils` (`v4l2-ctl --list-devices`) is handy for
checking which cameras exist.

## Build and run

```sh
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo
cmake --build build
./build/camera-win
```

Install system-wide (optional):

```sh
sudo cmake --install build --prefix /usr
```

### Arch package

```sh
cd packaging/arch
makepkg -si
```

## Notes

- Video is encoded in software (libx264) by default, because VAAPI/VDPAU H.264
  encoders are often present but unusable and abort recordings. To try hardware
  encoding, start the app with e.g. `QT_FFMPEG_ENCODING_HW_DEVICE_TYPES=vaapi`.
- Qt logs go to the systemd journal when stderr is not a terminal; set
  `QT_FORCE_STDERR_LOGGING=1` to see them in a pipe.

## Languages

The UI is available in English, Ukrainian, German, Polish, French and Spanish.
By default it follows the system locale (`LANG`/`LC_MESSAGES`); a different
language can be picked in Settings → General → Language and is applied
immediately, without a restart.

Translations live in `i18n/camera-win_<lang>.ts` and are compiled into the
binary. After changing UI strings, refresh them with

```sh
cmake --build build --target update_translations
```

then translate the new entries (e.g. with `linguist6`). To add a language, add
its code to `I18N_TRANSLATED_LANGUAGES` in `CMakeLists.txt` and to
`kLanguages` in `src/camerabackend.cpp`.

## Layout

```
CMakeLists.txt         build definition (QML module URI "CameraApp")
src/main.cpp           application entry point, style and font setup
src/camerabackend.*    QML singleton: settings, file naming, folders, formats
qml/                   Main.qml and Fluent-style components
i18n/                  Qt Linguist translations (.ts)
resources/icons/       self-drawn SVG icons
resources/*.desktop    desktop entry + app icon
packaging/arch/        PKGBUILD for local packaging
```

## License

GPL-3.0-or-later, see [LICENSE](LICENSE).
