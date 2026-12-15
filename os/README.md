# RustyAuto OS (Redmi Note 9 / merlinx, LineageOS 20)

Scripts that turn a stock LineageOS 20 system image into a car display that runs only this app.

- `extract.sh` – unpack the system image
- `setup.sh`, `aa_setup.rc` – first-boot setup (launcher, hidden apps, quick settings)
- `default-permissions-androidauto.xml` – permissions granted to the app
- `remove.txt` – packages removed from the image
- `build.sh` – rebuild the system image with the app and libraries
- `verify.sh` – checks after flashing
- `prefs.sh` – app settings (unplugged disconnect 300 s, 30 fps cap). Stop the app before running it.

Not included: the built APK and native libraries (build them from this repo), `adb_keys`, device backups.
