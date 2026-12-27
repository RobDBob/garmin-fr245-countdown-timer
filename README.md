# Countdown Timer

A Connect IQ watch app for the Garmin Forerunner 245 (`fr245`).

## Features

- Starts at 1:00 by default and displays the remaining time as `M:SS`.
- Press START to start, pause, or resume the countdown.
- While running, hold START for about 800 ms to reset to the selected duration and continue.
- While stopped or paused, UP and DOWN adjust the selected duration by 10 seconds, from 10 seconds to 10 minutes.
- Gives short vibrations at 2 and 1 seconds, then a longer vibration at zero.
- Automatically restarts at the selected duration after reaching zero.

## Build

Install the Connect IQ SDK and make `monkeyc` available on your `PATH`. Use a valid developer private key in DER format to sign the build. Create the output directory if needed:

```sh
mkdir -p bin
monkeyc -f monkey.jungle -d fr245 -o bin/CountdownTimer.prg \
  -y /path/to/developer_key.der -w
monkeyc -f monkey.jungle -d fr245 -e -o bin/CountdownTimer.iq \
  -y /path/to/developer_key.der -w
```

The `.prg` is for local USB sideloading. The `.iq` is the packaged app; publishing through the Connect IQ Store may require the signing key associated with your Garmin developer account.

## Install on a Forerunner 245

1. Connect the watch to your computer over USB.
2. Copy `bin/CountdownTimer.prg` into the watch's `GARMIN/APPS` folder.
3. Safely eject the watch and open Countdown Timer from the watch's app list.

Keep the private signing key outside the repository. Use the same key for future builds that update this app.
