<div align="center">

<img src="assets/icons/app_icon.svg" width="96" alt="Screen Activa icon">

# Screen Activa

**Keep your screen awake for as long as you need, on macOS and Windows.**

![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/State-Riverpod-D97706)
![Platforms](https://img.shields.io/badge/Platforms-macOS%20%7C%20Windows-059669)
[![Last commit](https://img.shields.io/github/last-commit/manishsubah/screen-activa)](https://github.com/manishsubah/screen-activa/commits/main)

</div>

Screen Activa is a small desktop app that stops your screen from sleeping or locking while you read, present, or wait for long work to finish. Start it with one click, set a timer, or let it follow your work hours.

I design and build this project in Flutter, and I am actively improving it. The [commit history](https://github.com/manishsubah/screen-activa/commits/main) shows the latest work.

## Screenshots

| Session | Schedule | Settings |
| :---: | :---: | :---: |
| <img src="screenshots/session-active-dark.png" width="260" alt="Session screen in the dark theme with a one-hour timer running"> | <img src="screenshots/schedule-dark.png" width="260" alt="Schedule screen in the dark theme with weekdays selected"> | <img src="screenshots/settings-dark.png" width="260" alt="Settings screen in the dark theme"> |
| <img src="screenshots/session-active-light.png" width="260" alt="Session screen in the light theme with a one-hour timer running"> | <img src="screenshots/schedule-light.png" width="260" alt="Schedule screen in the light theme with weekdays selected"> | <img src="screenshots/settings-light.png" width="260" alt="Settings screen in the light theme"> |

## Features

### Keep Awake Session

- **Indefinite:** keeps the screen awake until you turn it off.
- **Quick timers:** 15 minutes, 30 minutes, 1 hour, 2 hours, or 4 hours.
- **Custom timer:** choose any duration up to 12 hours 55 minutes.
- **Until time:** pick a clock time, such as 6:00 PM. If that time has already passed today, it uses tomorrow.

The card at the top of the main screen shows the current state: the time left for a timer, or the elapsed time for an indefinite session. Use its button to start or stop.

### Recurring Schedule

- Turn on the schedule to keep the screen awake automatically during set hours.
- Choose the start time, end time, and the days of the week.
- The default is 9:00 AM to 6:00 PM, Monday to Friday. The schedule is off until you turn it on.
- A schedule only starts or stops sessions it started itself. It does not interrupt a session you started manually.
- If you stop a session during scheduled hours, the schedule stays off until its next start time. Turn the schedule off and on to restart it sooner.
- A schedule that runs past midnight belongs to the day it starts on.

### Menu Bar and System Tray

- On macOS, Screen Activa lives in the menu bar. On Windows, it lives in the system tray.
- Click the icon to open a menu where you can start or stop a session, start a quick timer, open the main window, or quit.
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

## How It Is Built

| Area | Choice |
| --- | --- |
| App | Flutter and Dart, one codebase for macOS and Windows |
| State management | Riverpod |
| Structure | Feature-first, with separate `domain`, `application`, and `presentation` layers |
| System features | Wake lock, tray, shortcut, battery, and startup each sit behind a small interface |
| Design system | Colors, spacing, text styles, and shared widgets live in one place |
| Testing | Unit and widget tests that use fake system services |

Some details I focused on:

- **Light on redraws:** while a timer runs, only the timer text redraws each second, not the whole screen.
- **Clean startup:** the window appears only after the first frame is drawn, with your saved theme already applied.
- **Safe behavior:** if the system refuses to release the wake lock, the app keeps showing the session as active and reports the error.

## Getting Started

### What You Need

- A Mac running macOS 12 or later, or a PC running Windows
- Flutter 3.47 or later installed on your computer. See the [Flutter install guide](https://docs.flutter.dev/get-started/install).

### Run the App

1. Get the project:

   ```bash
   git clone https://github.com/manishsubah/screen-activa.git
   cd screen-activa
   ```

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
2. Click **Keep Awake Indefinitely** to start.
3. To use a timer, click a quick timer (for example, **1h**), **Until Time**, or **Custom Duration...**.
4. To stop, click **Deactivate**. You can also use the tray menu or the shortcut.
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

## How This Project Can Help You

**If you use the app**

- **No interruptions:** your screen stays on during presentations, video calls, and long reading.
- **Long tasks stay visible:** keep an eye on downloads, builds, or dashboards without moving the mouse.
- **Nothing to remember:** timers stop by themselves, and a schedule can follow your work hours.
- **Battery protection:** the app pauses when your laptop battery runs low.
- **Quick control:** start or stop from the menu bar, the system tray, or a keyboard shortcut.
- **Private:** there is no account and no tracking. Your settings stay on your computer.

**If you are a developer**

- **A real example to learn from:** see how a Flutter desktop app handles the tray, global shortcuts, battery status, and launch at startup.
- **A structure you can reuse:** follow the feature-first layers, Riverpod state, and small design system in your own apps.
- **Testing ideas:** see how to test system features with fake services, without a real battery or tray.

If you find Screen Activa useful, consider giving it a star. Ideas and bug reports are welcome in [Issues](https://github.com/manishsubah/screen-activa/issues).
