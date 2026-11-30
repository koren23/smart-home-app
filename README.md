# Smart Home Hub

One Android dashboard for all my smart-home apps, grouped by room. Each tile names the **device** and opens the app that controls it.

| Room | Devices |
|---|---|
| My Room | AC (SmartLife + IR remote), TV, Streamer (SmartLife), RGB lights (TechLife Pro) |
| Living Room | Fire TV, Yes box (שלט ליס) |
| Home | Gate (PalGate), Water heater (Switcher), Vacuum (Roborock) |
| Personal | Anker (Soundcore), Sony (Sound Connect), PC (Link to Windows) |

- **Tap** a tile to open its app
- **Long-press** to link it to a different installed app (saved)
- Tiles with no matching app show "Tap to link"

## Home-screen widget
Long-press your home screen → **Widgets** → **Smart Home Room**. It shows one room at a time; use **‹ ›** to switch rooms and tap a device to open its app. (Open the app once first so the widget knows which apps are linked.)

## Install
Download the latest APK from [`apk/`](apk/) or the Releases page.

Edit rooms/devices in `lib/devices.dart`.
