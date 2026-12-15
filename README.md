<p align="center">
  <img src="docs/images/logo.svg" width="160" alt="RustyAuto logo">
</p>

<h1 align="center">RustyAuto</h1>

<p align="center">
  Turn a spare Android phone into a dedicated Android Auto screen for your car.
</p>

<p align="center">
  <a href="LICENSE"><img alt="License: AGPL-3.0" src="https://img.shields.io/badge/license-AGPL--3.0-blue"></a>
  <img alt="Android 4.1+" src="https://img.shields.io/badge/android-4.1%2B-3DDC84">
  <img alt="Rust arm64" src="https://img.shields.io/badge/rust-arm64-B7410E">
</p>

RustyAuto is a fork of [Open Headunit](https://github.com/andreknieriem/open-headunit) (4.2.0) with two additions:

1. **Rust in the hot path.** Android Auto message framing checks run in a small Rust library on arm64 devices. Other ABIs, or a library that fails to load, fall back to the original Kotlin code.
2. **An Android Auto-only OS.** Scripts in [`os/`](os/) rebuild a LineageOS 20 system image so the phone boots straight into the head unit, with nothing else in the way.

The reference device is a **Redmi Note 9 (merlinx)** paired wirelessly with a Galaxy S24.

For everything the app itself can do (wired and wireless modes, CarPlay, settings, troubleshooting), see the [Open Headunit README](https://github.com/andreknieriem/open-headunit#readme) and [website docs](https://headunit.andrerinas.com/).

## Screenshots

<p align="center">
  <img src="docs/images/android-auto.png" width="80%" alt="Android Auto running on the Redmi Note 9"><br>
  <em>Android Auto with music and navigation, wireless from a Galaxy S24 (map blurred for privacy)</em>
</p>

<p align="center">
  <img src="docs/images/home.png" width="49%" alt="Home screen waiting for the phone">
  <img src="docs/images/quick-settings.png" width="49%" alt="Quick settings over the head unit">
</p>
<p align="center"><em>Home screen waiting for the phone over 5 GHz Wi-Fi Direct · Quick settings still reachable</em></p>

## What's different from Open Headunit

| Change | Why |
|---|---|
| AAP message framing checks in Rust (`rust-framing/`) | Built by Gradle through cargo, so the APK never ships a library older than its source |
| Home screen stops redrawing after a session ends | The connecting animation kept the home at 60 fps (75–80% of a core); now under 1% while waiting |
| Renaming the Wi-Fi Direct network restarts wireless | Before, the new name never went on the air until a reboot |
| Debug builds use the `.rusttest` app id | Installs beside the release app |
| OS image scripts (`os/`) | Boot straight into Android Auto on a dedicated phone |

## Performance (Redmi Note 9, wireless Android Auto, 1920x1080)

Measured on the device while projecting:

| | Map idle | Map panning |
|---|---|---|
| Whole-phone CPU | ~7% of 8 cores | ~15% of 8 cores |
| App CPU | ~25% of one core | ~50% of one core |
| Frames dropped by the decoder | 0 | 0 |
| Decode time (95th percentile) | 25 ms | 23–29 ms |
| Frame draw time | 9 ms median, 13 ms worst | |
| App memory | ~234 MB | |
| Temperature | CPU 48 °C, body 34 °C, no throttling | |

Peak frame rate was about 47 fps with the default 60 fps request. The reference setup caps Android Auto at **30 fps** to save power.

## The Android Auto-only OS

What the image does:

- Installs the app as a system app and makes it the home screen on every boot
- Grants its permissions up front, disables the lock screen, skips setup
- Removes unneeded apps (list in `os/remove.txt`); Settings stays reachable, Files is hidden from the app list
- Keeps the quick-settings panel working (swipe down twice while projecting)
- Keeps USB debugging on, since there is no setup wizard

Recommended app settings (applied by `os/prefs.sh`):

- **Disconnect when the charger is removed** after 300 s, so the phone can sleep when the car is off. Android Auto reconnects about 20 s after power returns.
- **FPS limit 30.**

### Build it

You need a Linux shell with root (a VM or WSL works), e2fsprogs, and a full backup of your phone's `super` partition.

1. Build the app (see below) and copy the APK to `src/OpenHeadunit.apk` and its arm64 native libraries to `src/lib/`.
2. Add your own `src/adb_keys` (your computer's ADB public key) so you can still reach the phone over USB.
3. Put your backup at `backup/super.img` inside a work folder, and these scripts in its `src/` folder.
4. Run `W=/path/to/work sh src/build.sh` as root. It writes `system.img`, `product.img` and `system_ext.img` to `out/` with checksums. `W=/path/to/work sh src/verify.sh` lists every file and SELinux label that changed against stock.
5. Flash the three images to their logical partitions from fastbootd. The first install needs a data wipe; later updates of these partitions keep your data.

`setup.sh` sets the time zone to `Asia/Kolkata`; change it for your region.

To apply the app settings afterwards, stop the app first or it overwrites the change:

```sh
adb shell am force-stop com.andrerinas.headunitrevived.rusttest
adb shell run-as com.andrerinas.headunitrevived.rusttest sh < os/prefs.sh
```

Then press Home on the phone.

## Build the app

Requirements: JDK 17, Android SDK, NDK **27.1.12297006**, and Rust with the arm64 Android target:

```sh
rustup target add aarch64-linux-android
./gradlew assembleGithubDebug
```

The APK lands in `app/build/outputs/apk/github/debug/`.

## CarPlay

The CarPlay code from Open Headunit is included but not set up on the reference device. Native wired and wireless CarPlay need your own Apple MFi signer (certificate files, a LIVI Link, or a hardware chip); none is bundled. See [Open Headunit's CarPlay guide](https://github.com/andreknieriem/open-headunit/wiki/CarPlay).

## Credits and license

Built on [Open Headunit](https://github.com/andreknieriem/open-headunit) by [andreknieriem](https://github.com/andreknieriem) and contributors, itself a revival of Michael Reid's [headunit](https://github.com/mikereidis/headunit).

Licensed under the [GNU AGPL-3.0](LICENSE), like the project it is based on. If you change it and share or host it, you must publish your changes under the same license.
