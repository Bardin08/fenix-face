# Fenix Face

A monochrome watch face for the Garmin fēnix 8 AMOLED, 47 and 51 mm. It shows the time, the date and eight metrics.

<img src="docs/face.png" width="320" alt="The face showing 10:24, heart rate, steps, Body Battery, sleep score, recovery time, calories, temperature and battery">

- Touch and hold a metric to open Garmin's own view of it.
- When rain or snow is at least 50% likely in the current hour or the next three, the chance appears beside the temperature: `4° RAIN 70%`.
- The sleep score shows from 04:00 to noon, and stress takes its place for the rest of the day.
- When the recovery time reaches zero, the training status takes its place under a short name, such as `TRAIN PROD` for productive or `TRAIN MAINT` for maintaining. This needs the watch language set to English.
- A metric the watch has no value for shows `--`.
- Always-on mode shows the time alone in grey and moves it every minute, so no pixel stays lit for more than two minutes. The simulator's 24-hour burn-in test passes with a peak luminance of 3.28%.

## Build

You need the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) with the `fenix847mm` device installed, and a developer key. The scripts are written for macOS.

```bash
mkdir -p ~/.garmin
openssl genrsa -out ~/.garmin/developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER -in ~/.garmin/developer_key.pem -out ~/.garmin/developer_key.der -nocrypt
./verify
```

`./verify` builds `bin/fenix-face.prg` with strict type checks and runs the unit tests in the simulator. Set `GARMIN_DEVELOPER_KEY` if your key is somewhere else.

## Install

1. On the watch, set the USB mode to MTP.
2. Connect the cable and copy `bin/fenix-face.prg` into `GARMIN/Apps`. On macOS this needs an MTP client such as [OpenMTP](https://openmtp.ganeshrvel.com/).
3. Unplug the cable and pick Fenix Face in the watch face list.

If OpenMTP is in `/Applications` but loses the watch, quit it, reconnect the cable and run `python3 tools/send.py`. The script copies the file through OpenMTP's library and checks the copy against the build. It has only been tested on an Apple silicon Mac. The watch leaves MTP mode after each session, so reconnect the cable before every run.

## Other watches

The layout is fixed to a 454x454 round screen, and the sleep score needs Connect IQ API 6.0.2. A watch that meets both should only need its product id added to `manifest.xml`, but nothing except the fēnix 8 has been tried.

## Fonts

The typeface is [Saira](https://github.com/Omnibus-Type/Saira). `tools/make_fonts.py` turns it into the bitmap fonts Connect IQ loads:

```bash
uv run --no-project --with pillow --with fonttools python tools/make_fonts.py fonts/Saira.ttf resources/fonts
```

## License

The code is under the [MIT License](LICENSE). Saira and the bitmap fonts made from it, in `fonts/` and `resources/fonts/`, are under the [SIL Open Font License 1.1](fonts/OFL.txt).

This project is not affiliated with or endorsed by Garmin.
