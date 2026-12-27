# Daylight

Garmin widget for the Instinct 3 AMOLED 45 mm. The glance shows today's daylight, the change since yesterday, and the sun's position. Open it for sunrise and sunset times, a rotating solar compass, and the year at a glance.

On the AMOLED dial, a translucent golden cone extends to the center to show the daylight sweep and directions, and blue marks the sun below the horizon. The season dial pairs the year curve with Beach and Zen season icons, amber months for Beach season, and blue months for Zen season. The bar below the dials shows today's daylight between the shortest and longest days of the year.

## Build

With the Connect IQ SDK on your path and the matching device profile installed:

```sh
device=instinct3amoled45mm
mkdir -p "dist/$device"
monkeyc -f monkey.jungle -d "$device" -r -w -l 1 \
  -y /path/to/developer_key.der -o "dist/$device/Daylight.prg"
```

Copy the signed `Daylight.prg` to `GARMIN/APPS` and add Daylight to the glance list.

### Simulator

Build with `"${device}_sim"` instead of `"$device"` and run with `monkeydo "dist/$device/Daylight.prg" "$device"`. In the simulator, set a location under **Settings → Set Position**. Choose **Settings → Glance Launch Mode → Launch in Glance Mode** or **Launch in Normal Mode**, then run `monkeydo` again to see that view.
