# Remote Play (chiaki-ng fork for macOS)

Play your PlayStation 5 or PlayStation 4 on a Mac, over your home network or the internet, in an app that looks at home on macOS.

![Main window: a PS5 found on the local network, with quick stream settings below](docs-fork/main.png)

This is a personal, unofficial fork of [chiaki-ng](https://github.com/chiaki-ng/chiaki-ng), the open source Remote Play client. chiaki-ng is built to be driven from a couch or a Steam Deck, with large controls and a full-screen window. This fork keeps its streaming code unchanged, reworks the interface for a desktop and adds smooth motion. All credit for the streaming goes to the chiaki and chiaki-ng authors.

Not affiliated with or endorsed by Sony Interactive Entertainment or the chiaki-ng project. Please don't report problems with this fork to chiaki-ng.

## What is different

Modified in December 2026, based on chiaki-ng commit [`43728af`](https://github.com/chiaki-ng/chiaki-ng/commit/43728af2e639fecb8a7af1cd68c29820a40de973):

- redesigned main screen and a compact window with a unified title bar on macOS;
- quick switches for PS5 resolution and codec on the main screen;
- smaller, desktop-sized dialogs and toolbar, and a new dark blue theme;
- **smooth motion**: games that run at 30 fps are shown at 60 fps, with the missing frames drawn on the Mac (see below);
- a new stream bar with smooth motion, volume, microphone, picture options and full screen;
- new app icon, and the app is shown as "Remote Play";
- the build works when Homebrew has several OpenSSL versions installed.

The interface is available in English, Russian and Simplified Chinese. It follows the system language; to change it, open Settings → General → Language. Translations are in `gui/i18n`.

![Settings window](docs-fork/settings.png)

### Smooth motion

![Stream bar with smooth motion turned on](docs-fork/stream-bar.jpg)

The PS5 always streams at the frame rate you choose, usually 60 fps. When a game runs at 30 fps, every frame arrives twice. Smooth motion replaces the repeat with a frame drawn halfway between two real ones, using the low-latency frame interpolation built into macOS.

- Turn it on in the stream bar: Smooth motion → 60. It is off by default.
- It adds roughly 25–40 ms of delay, so leave it off for shooters and fighting games.
- It works with SDR streams at 60 fps, up to 1080p. HDR streams are shown as they are.
- A game that already runs at 60 fps gains nothing from it.

## Download

Get the disk image from [Releases](https://github.com/whiterabbit74/remote-play-mac/releases/latest), open it and drag Remote Play to Applications. It needs a Mac with Apple silicon and macOS 27 or later. Since 1.10.2 the app checks for a new version once a day and offers to install it; you can also check from the Remote Play menu. Earlier versions have to be replaced by hand once.

## Build on macOS (Apple silicon, Homebrew)

```bash
git clone --recurse-submodules https://github.com/whiterabbit74/remote-play-mac.git
cd remote-play-mac
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCHIAKI_ENABLE_CLI=OFF -DCHIAKI_ENABLE_TESTS=OFF \
  -DOPENSSL_ROOT_DIR=/opt/homebrew/opt/openssl@3 \
  "-DCMAKE_PREFIX_PATH=/opt/homebrew/opt/openssl@3;/opt/homebrew/opt/qt@6;/opt/homebrew"
cmake --build build
```

Run it with the Homebrew Vulkan loader (`brew install vulkan-loader molten-vk`), otherwise it falls back to OpenGL:

```bash
QT_VULKAN_LIB=/opt/homebrew/lib/libvulkan.dylib build/gui/chiaki.app/Contents/MacOS/chiaki
```

Such a build has no updater. The published one is built with `-DSPARKLE_FRAMEWORK=/path/to/Sparkle.framework` and packaged with `scripts/macos-package.sh`.

An app built this way uses the Homebrew libraries on your Mac and is not a standalone bundle. For the list of dependencies see the [chiaki-ng documentation](https://chiaki-ng.github.io/chiaki-ng/).

## License

GNU AGPL v3 (only) with the OpenSSL exception, same as chiaki-ng. See [COPYING](COPYING) and [LICENSES](LICENSES).

---

The original chiaki-ng README follows. Its downloads and links are for chiaki-ng, not for this fork.

![chiaki-ng Logo](gui/res/chiaking-logo.svg)

# [chiaki-ng](https://chiaki-ng.github.io/chiaki-ng/)

An open source PlayStation remote play project serving as the next-generation of Chiaki with improvements and ongoing support now that the original Chiaki project is in maintenance mode only. [Click here to see the accompanying site for documentation, updates and more](https://chiaki-ng.github.io/chiaki-ng/).

## Discord
[chiaki-ng community Discord](https://discord.gg/tAMbRuwXDH)

## Official downloads
Only download chiaki-ng from these sources:

- [GitHub Releases](https://github.com/chiaki-ng/chiaki-ng/releases)
- [Flathub](https://flathub.org/apps/io.github.streetpea.Chiaki4deck)
- winget: `winget install --id=StreetPea.chiaki-ng -e`
- Homebrew: `brew install --cask streetpea/streetpea/chiaki-ng`

Other websites offering chiaki-ng downloads, such as chiaki-ng.com, are not run by this project, and we can't vouch for the files they serve.

## Disclaimer
This project is not endorsed or certified by Sony Interactive Entertainment LLC.

Chiaki is a Free and Open Source Software Client for PlayStation 4 and PlayStation 5 Remote Play
for Linux, FreeBSD, OpenBSD, Android, macOS, Windows, Nintendo Switch and potentially even more platforms.
