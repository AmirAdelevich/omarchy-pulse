<div align="center">

# Pulse

**A quiet, versatile system monitor for the [Omarchy](https://omarchy.org) bar — live sparklines, slim meters, or numbers with GPU support, reorderable multi-metric layout, and an in-depth system panel.**

[Русская версия](README.ru.md)

<br>

<p align="center">
  <img src="assets/preview-hero.png" alt="Pulse on the Omarchy bar with open panel" width="520">
</p>

</div>

<br>

## Three looks on the bar

Pick your preferred style on the fly with **Right click** or inside the panel. Works cleanly on both horizontal and vertical bars:

| Look | Preview | Description |
|---|---|---|
| **Pulse** | <img src="assets/preview-pulse.png" alt="Pulse sparkline look" width="440"> | Smooth left-to-right waveforms. Auto-scales so an idle machine still breathes gently instead of lying flat. Sends out ripples when alerting. |
| **Bars** | <img src="assets/preview-bars.png" alt="Bars meter look" width="440"> | Crisp icons and slim proportional meters for each metric. |
| **Number** | <img src="assets/preview-number.png" alt="Number look" width="440"> | Compact icons with exact numerical percentages and temperatures. |

<br>

## Highlights

- **Multi-Metric Everywhere**: Follow any combination or all metrics (`CPU`, `RAM`, `GPU`, `CPU temperature`, `GPU temperature` (when reported by NVIDIA)) simultaneously across all three visual styles.
- **Unified Reordering & Selection**: Toggle components active/inactive with a click, and rearrange their order using `‹` / `›` buttons. Changes reflect instantly on the bar and save automatically.
- **Labelled Metrics**: Each metric says what it is — `CPU`, `RAM`, `GPU`, `CPU°`, `GPU°`, `SSD°` before its icon, in the pulse, number and bars looks (the bars look trades the glyph for the name). Toggle it with the **Подписи / Labels** button in the panel.
- **Switchable Colour Palettes**: Seven palettes — `theme` (the bar's own colours), `mono`, `mint`, `amber`, `ice`, `rose`, `violet`. Each tints CPU, memory, GPU, temperature and SSD separately in the sparklines, meters, graph and legends, so a metric is recognised by hue as well as by icon. Pick one in the panel's **COLOURS** row.
- **Full GPU Support**: Automatic vendor detection (NVIDIA via `nvidia-smi`, AMD via `sysfs DRM`), monitoring load %, VRAM usage, and temperatures with a custom Lucide GPU vector icon.
- **Horizontal Flow Everywhere**: On vertical bars, pulse sparklines flow left-to-right rather than vertically, maintaining visual clarity.
- **Deep System Panel**:
  - Live CPU hero status with workload mood and thread count.
  - 2-minute rolling graph of CPU, RAM, and GPU.
  - Per-thread core activity heatmap.
  - Real-time meters: Memory, Swap, GPU, VRAM, CPU Temp, Root Disk.
  - Network download/upload rates, load averages, uptime, and top 5 busiest processes.
  - Quick launcher for `btop`.

<br>

## Installation

### Via Omarchy CLI

```bash
omarchy plugin add https://github.com/AmirAdelevich/omarchy-pulse --enable
```

### Manual Installation

Clone the repository into your Omarchy plugins directory and restart the shell:

```bash
git clone https://github.com/AmirAdelevich/omarchy-pulse.git ~/.config/omarchy/plugins/io.github.sanchokusika.pulse
omarchy restart shell
```

Add Pulse to your bar in `~/.config/omarchy/shell.json` under `bar.layout`:

```json
{
  "id": "io.github.sanchokusika.pulse"
}
```

<br>

## Live power draw

The panel shows current CPU (Intel RAPL) and GPU (`nvidia-smi` or AMD hwmon) power in watts.

The kernel exposes the RAPL counters to root only, so live CPU watts need a narrowly scoped sudoers rule. One command installs everything the panel needs:

```bash
bash setup.sh            # smartmontools and /etc/sudoers.d/pulse-rapl
bash setup.sh status     # what is ready, no password needed
bash setup.sh --remove   # drop the rule, keep smartmontools
```

The rule opens exactly two files:

```sudoers
<username> ALL=(root) NOPASSWD: /usr/bin/cat /sys/class/powercap/intel-rapl\:0/energy_uj, /usr/bin/cat /sys/class/powercap/intel-rapl\:0\:0/energy_uj
```

Without the rule CPU watts read “—” and the Power section shows a “Set up” button: it runs `setup.sh` through pkexec (one password prompt) and the watts appear a couple of seconds later. GPU watts work either way.

## SSD health

“Read SMART” shows wear and media errors. It needs `smartmontools` (installed by `setup.sh`) and `pkexec`: Omarchy asks for your password on each read. NVMe devices are read (`/dev/nvme0`, `/dev/nvme1`, …). When a read fails the panel says why and offers the same “Set up” button, which installs what is missing through `setup.sh`.

<br>

## Removal

To remove the plugin safely:

```bash
omarchy plugin remove io.github.sanchokusika.pulse
```

Or manually remove the directory and reload the shell:

```bash
rm -rf ~/.config/omarchy/plugins/io.github.sanchokusika.pulse
omarchy restart shell
```

<br>

## Controls

| Action | Shortcut / Gesture |
|---|---|
| **Open / Close Panel** | `Left Click` |
| **Next Bar Look** | `Right Click` (or `←` / `→` inside panel) |
| **Open `btop`** | `Middle Click` (or press `b` / `Enter` in panel) |
| **Cycle Metric Presets** | `Mouse Wheel` over widget |
| **Dismiss Panel** | `Escape` or click outside |
| **Switch Neighbor Panel** | `Tab` / `Shift+Tab` |

<br>

## Configuration

Settings are saved in `~/.config/omarchy/shell.json`:

```json
{
  "id": "io.github.sanchokusika.pulse",
  "style": "bars",
  "metrics": ["mem", "cpu", "temp", "gpu"],
  "metricOrder": ["mem", "cpu", "temp", "gpu"],
  "interval": 2,
  "alert": 90,
  "palette": "ice",
  "labels": true
}
```

| Key | Description | Default |
|---|---|---|
| `style` | Bar look: `"pulse"`, `"bars"`, or `"text"` | `"pulse"` |
| `metrics` | Active metrics displayed on the bar: `["cpu", "mem", "gpu", "temp", "gpuTemp", "ssdTemp"]` | `["cpu"]` |
| `metricOrder` | User's preferred sequence of components | `["cpu", "mem", "gpu", "temp", "gpuTemp", "ssdTemp"]` |
| `interval` | Sampling frequency in seconds (1–10) | `2` |
| `alert` | Load % threshold for urgent color and ripple alerts (50–100) | `90` |
| `palette` | Metric colours: `"theme"`, `"mono"`, `"mint"`, `"amber"`, `"ice"`, `"rose"`, `"violet"` | `"theme"` |
| `labels` | Name each metric in the bar (`CPU`, `RAM`, `GPU`, `CPU°`, `GPU°`, `SSD°`) | `true` |

<br>

## CLI / IPC

Pulse provides instant CLI controls via `omarchy-shell`:

```bash
omarchy-shell io.github.sanchokusika.pulse toggle
omarchy-shell io.github.sanchokusika.pulse style bars
omarchy-shell io.github.sanchokusika.pulse metrics mem,cpu,gpu
omarchy-shell io.github.sanchokusika.pulse move 0 1
omarchy-shell io.github.sanchokusika.pulse palette ice
omarchy-shell io.github.sanchokusika.pulse labels
```

<br>

## License

MIT © [Aleksandr (SanchoKusika)](https://github.com/SanchoKusika)
