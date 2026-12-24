# SysGlance

A KDE Plasma 6 panel widget that shows CPU, RAM, GPU, network and storage use at a glance.

![Panel styles and popup](test/preview.png)

## Features

- One panel cell each for CPU %, RAM %, GPU %, download speed and storage used (%).
- Three panel styles: a graph behind the value, a bar under the value, or text only. Middle-click the widget to change the style.
- A value of 90% or more turns red.
- Click the widget to open a popup with larger graphs and more data: CPU frequency and temperature, used and total RAM, GPU temperature, power and VRAM, upload and download speed, disk read and write speed, and used, total and available storage across the filesystems reported by KDE.
- The data comes from `ksystemstats`, the same service that System Monitor uses.

## Requirements

- KDE Plasma 6
- `ksystemstats` (installed with Plasma)

## Install

```bash
git clone https://github.com/juanakajuan/sysglance-plasmoid.git
cd sysglance-plasmoid
kpackagetool6 -t Plasma/Applet -i package
```

Then right-click the panel, select **Add Widgets**, and search for "SysGlance".

## Update

After you change the files, upgrade the installed copy and restart Plasma:

```bash
kpackagetool6 -t Plasma/Applet -u package
systemctl --user restart plasma-plasmashell
```

## Uninstall

```bash
kpackagetool6 -t Plasma/Applet -r com.juanix.sysglance
```

## Settings

Right-click the widget and select **Configure SysGlance**. You can set the panel style and select which stats to show.

## Test window

`test/Harness.qml` shows all panel styles and the popup in a normal window, with live data. You do not need to restart Plasma to use it.

```bash
qml6 test/Harness.qml
```

To save a screenshot after 12 seconds, add a `.png` path:

```bash
env QT_QPA_PLATFORMTHEME=kde qml6 test/Harness.qml -- test/preview.png
```

## Known limits

- The GPU details read the `gpu0` sensors, and GPU power reads `gpu/gpu0/power1`. This works on AMD cards. Other GPUs can use different sensor names. To see the sensors on your system, run `kstatsviewer --list`.

## License

GPL-2.0-or-later. See [LICENSE](LICENSE).
