<div align="center">

# Pulse

**Лаконичный и функциональный системный монитор для бара [Omarchy](https://omarchy.org) — графики пульса, компактные столбцы или цифровые значения с поддержкой GPU, произвольным порядком компонентов и подробной панелью управления.**

[English version](README.md)

<br>

<p align="center">
  <img src="assets/preview-hero.png" alt="Вид Pulse на баре с открытой панелью" width="520">
</p>

</div>

<br>

## Три стиля на баре

Переключайте стиль на лету **правым кликом** по виджету или в панели. Полная поддержка горизонтальных и вертикальных баров:

| Стиль | Превью | Описание |
|---|---|---|
| **Пульс (Pulse)** | <img src="assets/preview-pulse.png" alt="Стиль Пульс" width="440"> | Плавные графики слева направо. Автомасштабирование (даже в покое график «дышит», а не лежит плоской линией). При превышении порога тревоги точка пульсирует кольцами. |
| **Столбцы (Bars)** | <img src="assets/preview-bars.png" alt="Стиль Столбцы" width="440"> | Чёткие иконки и аккуратные пропорциональные индикаторы для каждой метрики. |
| **Число (Number)** | <img src="assets/preview-number.png" alt="Стиль Число" width="440"> | Компактные иконки с точными процентными и температурными значениями. |

<br>

## Главные возможности

- **Мульти-метрики**: Выбирайте любую комбинацию или все метрики одновременно (`CPU`, `RAM`, `GPU`, `температура CPU`, `температура GPU` (если её сообщает NVIDIA)) во всех трёх стилях.
- **Единый блок порядка и выбора**: Клик по чипу включает или отключает метрику, а стрелки `‹` / `›` меняют их очерёдность. Изменения мгновенно применяются на баре и сохраняются в `shell.json`.
- **Подписи метрик**: Каждая метрика называет себя — `CPU`, `RAM`, `GPU`, `ЦП°`, `ГП°`, `SSD°` перед иконкой, во всех трёх видах (в «Столбцах» название заменяет иконку). Включается кнопкой **Подписи** в панели.
- **Переключаемые палитры**: Семь палитр — `theme` (цвета темы), `mono`, `mint`, `amber`, `ice`, `rose`, `violet`. Каждая красит ЦП, память, ГП, температуру и SSD отдельно в спарклайнах, индикаторах, графике и легенде, так что метрику видно и по цвету, и по иконке. Выбор — в блоке **ЦВЕТА** панели.
- **Поддержка GPU**: Автоматическое определение видеокарты (NVIDIA через `nvidia-smi`, AMD через `sysfs DRM`), мониторинг загрузки, видеопамяти (VRAM) и температуры с векторной иконкой Lucide GPU.
- **Горизонтальное течение везде**: На вертикальных барах графики пульса идут слева направо (а не сверху вниз), сохраняя читаемость.
- **Подробная панель системы**:
  - Индикатор загрузки ЦП со статусом нагрузки и количеством активных потоков.
  - Двухминутный график истории ЦП, памяти и ГП.
  - Тепловая карта загрузки каждого ядра процессора.
  - Индикаторы в реальном времени: Память, Swap, ГП, VRAM, Температура, Диск `/`.
  - Скорость приёма и отдачи сети, Load Average, аптайм и топ-5 самых занятых процессов.
  - Быстрый запуск `btop`.

<br>

## Установка

### Через Omarchy CLI

```bash
omarchy plugin add https://github.com/AmirAdelevich/omarchy-pulse --enable
```

### Ручная установка

Склонируйте репозиторий в папку плагинов Omarchy и перезапустите шелл:

```bash
git clone https://github.com/AmirAdelevich/omarchy-pulse.git ~/.config/omarchy/plugins/io.github.sanchokusika.pulse
omarchy restart shell
```

Добавьте Pulse в `~/.config/omarchy/shell.json` в массив `bar.layout`:

```json
{
  "id": "io.github.sanchokusika.pulse"
}
```

<br>

## Мощность в реальном времени

Панель показывает текущее потребление CPU (Intel RAPL) и GPU (`nvidia-smi` или AMD hwmon) в ваттах.

Счётчики RAPL ядро отдаёт только root, поэтому ваттам CPU нужно узкое правило sudo. Поставить всё нужное одной командой:

```bash
bash setup.sh            # smartmontools и /etc/sudoers.d/pulse-rapl
bash setup.sh status     # что готово — без пароля
bash setup.sh --remove   # убрать правило, smartmontools останется
```

Правило открывает только чтение двух файлов:

```sudoers
<username> ALL=(root) NOPASSWD: /usr/bin/cat /sys/class/powercap/intel-rapl\:0/energy_uj, /usr/bin/cat /sys/class/powercap/intel-rapl\:0\:0/energy_uj
```

Без правила ватты CPU показываются как «—», а в разделе «Питание» появляется кнопка «Настроить»: она запускает `setup.sh` через pkexec (один запрос пароля) и через пару секунд ватты появляются. Ватты GPU работают и без него.

## Здоровье SSD

Кнопка «Прочитать SMART» показывает износ и ошибки носителя. Нужны `smartmontools` (ставит `setup.sh`) и `pkexec`: при чтении Omarchy спрашивает пароль. Читаются NVMe-диски (`/dev/nvme0`, `/dev/nvme1`, …). Если прочитать не удалось, панель пишет причину и предлагает кнопку «Настроить» — она ставит недостающее тем же `setup.sh`.

<br>

## Удаление

Безопасное удаление плагина:

```bash
omarchy plugin remove io.github.sanchokusika.pulse
```

Или вручную:

```bash
rm -rf ~/.config/omarchy/plugins/io.github.sanchokusika.pulse
omarchy restart shell
```

<br>

## Управление

| Действие | Жест / Клавиша |
|---|---|
| **Открыть / Закрыть панель** | `Левый клик` |
| **Сменить стиль бара** | `Правый клик` (или `←` / `→` в панели) |
| **Открыть `btop`** | `Средний клик` (или клавиша `b` / `Enter` в панели) |
| **Переключить пресеты метрик** | `Колесо мыши` над виджетом |
| **Закрыть панель** | `Escape` или клик вне панели |
| **Перейти к соседней панели бара** | `Tab` / `Shift+Tab` |

<br>

## Конфигурация

Параметры сохраняются в `~/.config/omarchy/shell.json`:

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

| Параметр | Описание | По умолчанию |
|---|---|---|
| `style` | Стиль отображения: `"pulse"`, `"bars"` или `"text"` | `"pulse"` |
| `metrics` | Список активных метрик на баре: `["cpu", "mem", "gpu", "temp", "gpuTemp", "ssdTemp"]` | `["cpu"]` |
| `metricOrder` | Пользовательский порядок компонентов | `["cpu", "mem", "gpu", "temp", "gpuTemp", "ssdTemp"]` |
| `interval` | Интервал обновления в секундах (1–10) | `2` |
| `alert` | Порог тревоги в % для срочного цвета и пульсации (50–100) | `90` |
| `palette` | Цветовая палитра метрик: `"theme"`, `"mono"`, `"mint"`, `"amber"`, `"ice"`, `"rose"`, `"violet"` | `"theme"` |
| `labels` | Подписывать метрики на баре (`CPU`, `RAM`, `GPU`, `ЦП°`, `ГП°`, `SSD°`) | `true` |

<br>

## CLI / IPC

Управление через командную строку с помощью `omarchy-shell`:

```bash
omarchy-shell io.github.sanchokusika.pulse toggle
omarchy-shell io.github.sanchokusika.pulse style bars
omarchy-shell io.github.sanchokusika.pulse metrics mem,cpu,gpu
omarchy-shell io.github.sanchokusika.pulse move 0 1
omarchy-shell io.github.sanchokusika.pulse palette ice
omarchy-shell io.github.sanchokusika.pulse labels
```

<br>

## Лицензия

MIT © [Aleksandr (SanchoKusika)](https://github.com/SanchoKusika)
