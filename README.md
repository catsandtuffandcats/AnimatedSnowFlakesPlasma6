# Falling Snow

Beautiful animated falling snow wallpaper for **KDE Plasma 6**.

Soft, natural snowflakes drift and fall over your own wallpaper image or a solid color background. Fully configurable from the wallpaper settings dialog.

## Features

- Pure QML – no external binaries required (helper script is a no-op placeholder)
- Smooth continuous falling snow with wind sway
- Choose solid color **or** any image as background
- Image positioning: stretch, crop, fit, tile, pad
- Configurable snow density, size, fall speed, wind, opacity
- Optional soft glow on flakes
- Plasma 6 ready (`X-Plasma-API-Minimum-Version: 6.0`)

## Install

```bash
chmod +x install.sh
./install.sh
```

Or manually:

```bash
mkdir -p ~/.local/share/plasma/wallpapers
cp -a FallingSnow ~/.local/share/plasma/wallpapers/com.local.fallingsnow
```

Then:

1. Right-click the desktop → **Configure Desktop and Wallpaper…**
2. Select wallpaper type **Falling Snow**

If it does not appear:

```bash
kbuildsycoca6 --noincremental
systemctl --user restart plasma-plasmashell.service
```

## Uninstall

```bash
rm -rf ~/.local/share/plasma/wallpapers/com.local.fallingsnow
```

## Configuration

Open the wallpaper settings and adjust:

- **Background** – Solid color or Image
- **Color** – Background color (when in color mode)
- **Image** – Path to any image file (Browse… button)
- **Positioning** – How the image fills the screen
- **Snowflakes** – Number of flakes (10–250)
- **Snowflake size** – Scale multiplier
- **Fall speed** – Animation speed
- **Wind** – Horizontal drift strength
- **Opacity** – Overall snow visibility
- **Soft glow** – Gentle bloom around flakes

## License

GPL-2.0-or-later
