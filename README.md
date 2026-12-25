# Remote Play (chiaki-ng fork for macOS)

A personal, unofficial fork of [chiaki-ng](https://github.com/chiaki-ng/chiaki-ng), the open source PlayStation 4 / PlayStation 5 Remote Play client, with a reworked interface for the Mac. The streaming code is unchanged. All credit for it goes to the chiaki and chiaki-ng authors.

Not affiliated with or endorsed by Sony Interactive Entertainment or the chiaki-ng project. Please don't report problems with this fork to chiaki-ng.

## What is different

Modified in December 2026, based on chiaki-ng commit [`43728af`](https://github.com/chiaki-ng/chiaki-ng/commit/43728af2e639fecb8a7af1cd68c29820a40de973):

- redesigned main screen and a compact window with a unified title bar on macOS;
- quick switches for PS5 resolution and codec on the main screen;
- smaller, desktop-sized dialogs, toolbar and stream menu, and a new dark blue theme;
- new app icon, and the app is shown as "Remote Play";
- the build works when Homebrew has several OpenSSL versions installed.

Some labels on the main screen are in Russian only.

## Build on macOS (Apple silicon, Homebrew)

```bash
git clone --recurse-submodules <this repository>
cd <the cloned folder>
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCHIAKI_ENABLE_CLI=OFF -DCHIAKI_ENABLE_TESTS=OFF \
  -DOPENSSL_ROOT_DIR=/opt/homebrew/opt/openssl@3 \
  "-DCMAKE_PREFIX_PATH=/opt/homebrew/opt/openssl@3;/opt/homebrew/opt/qt@6;/opt/homebrew"
cmake --build build
```

The result is `build/gui/chiaki.app`. It uses the Homebrew libraries on your Mac and is not a standalone bundle. For the list of dependencies see the [chiaki-ng documentation](https://chiaki-ng.github.io/chiaki-ng/).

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
