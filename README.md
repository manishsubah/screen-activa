# Screen Activa

Screen Activa keeps your computer screen on while you are reading, presenting, or away from your desk. It stops the screen from locking or going to sleep, so you do not have to move the mouse to stay active.

It runs on **macOS** and **Windows**.

## Features

### Keep Awake Session

- **Indefinite:** keeps the screen awake until you turn it off.
- **Quick timers:** 15 minutes, 30 minutes, 1 hour, 2 hours, or 4 hours.
- **Custom timer:** choose any duration up to 12 hours 55 minutes.
- **Until time:** pick a clock time, such as 6:00 PM. If that time has already passed today, it uses tomorrow.

The big circle on the main screen shows the current state. It shows the time left for a timer, or the elapsed time for an indefinite session. Tap it to start or stop.

### Recurring Schedule

- Turn on the schedule to keep the screen awake automatically during set hours.
- Choose the start time, end time, and the days of the week.
- The default is 9:00 AM to 6:00 PM, Monday to Friday. The schedule is off until you turn it on.
- A schedule only starts or stops sessions it started itself. It does not interrupt a session you started manually.
- If you stop a session during scheduled hours, the schedule stays off until its next start time. Turn the schedule off and on to restart it sooner.
- A schedule that runs past midnight belongs to the day it starts on.

### Menu Bar and System Tray

- On macOS, Screen Activa lives in the menu bar. On Windows, it lives in the system tray.
- Click the icon to start or stop a session, start a quick timer, open the main window, or quit.
- The tooltip shows the current status, such as the time left.

### Global Shortcut

- Press **Alt + Shift + A** from any app to start or stop an indefinite session.
- You can turn the shortcut off in Settings.

### Battery Guard

- When the battery drops to 20% or lower, Screen Activa pauses the keep awake session to protect your battery.
- You can change the threshold between 5% and 50%, or turn the guard off.
- **Pause When Unplugged:** when on, the session pauses as soon as the computer runs on battery. This is off by default.
- A paused session resumes by itself when power recovers, unless its timer has run out.

### Settings

- **Appearance:** System, Light, or Dark theme. The default follows your computer.
- **Battery Guard:** threshold and unplugged behavior, as described above.
- **Launch at Startup:** start Screen Activa when you log in. This is off by default. On a Mac, it needs macOS 13 or later.
- **Global Shortcut:** turn the Alt + Shift + A shortcut on or off.

## Getting Started

### What You Need

- A Mac running macOS or a PC running Windows
- Flutter installed on your computer. See the [Flutter install guide](https://docs.flutter.dev/get-started/install).

### Run the App

1. Open a terminal in the project folder.
2. Download the project packages:

   ```bash
   flutter pub get
   ```

3. Start the app on your system:

   ```bash
   flutter run -d macos
   ```

   On Windows, use:

   ```bash
   flutter run -d windows
   ```

## How to Use

1. Open Screen Activa. The **Session** tab is the home screen.
2. Tap the circle or **Keep Awake Indefinitely** to start.
3. To use a timer, tap a quick timer (for example, **1h**), or tap **Custom** or **Until Time**.
4. To stop, tap the circle again or press **Deactivate**. You can also use the tray menu or the shortcut.
5. To set up a regular schedule, open the **Schedule** tab, turn on **Recurring Schedule**, and set your hours and days.
6. To change how the app behaves, open the **Settings** tab.

## Running the Tests

```bash
flutter test
```

## Project Layout

```text
lib/
├── app/            App shell and navigation
├── core/           Shared services, constants, and helpers
├── design_system/  Colors, spacing, text styles, theme, and shared widgets
└── features/       Session, schedule, and settings screens
test/               Automated tests
```
