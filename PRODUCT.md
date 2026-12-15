# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Users

Developers and remote knowledge workers on macOS and Windows who need their display to stay awake without moving the mouse—during code reviews, long builds, documentation reading, video calls, and multi-monitor desk sessions.

## Product Purpose

Screen Activa prevents automatic screen sleep and screen lock on demand or on a schedule, with zero friction from the menu bar, system tray, global shortcut, or a compact desktop window. Success means the user can verify at a glance whether the screen is held awake, see how long remains, and switch modes in one click.

## Positioning

A focused, calm, local-first desktop keep-awake utility combining instant indefinite toggle, quick/custom countdown timers, until-time sessions, recurring work-hours schedules, and automatic battery/unplug protection in one compact window plus tray menu.

## Operating Context

- Compact desktop utility window (`420x640` default, `380x560` minimum) on macOS and Windows, used alongside IDEs, browsers, terminals, and meeting apps across both bright daytime desks and dim late-night setups.
- Accessed either briefly (1-click toggle or preset) or kept open on a secondary monitor as a live status companion.
- Lives in the macOS menu bar and Windows system tray, with global shortcut `Alt + Shift + A`.

## Capabilities and Constraints

- Built with Flutter + Riverpod (`lib/features/awake_session`, `lib/features/schedule`, `lib/features/settings`).
- Core screens: Session (indefinite toggle, elapsed/remaining readout, quick presets 15m/30m/1h/2h/4h, custom duration, until-time), Schedule (recurring work hours + weekday picker), Settings (theme mode, battery guard threshold 5%–50%, pause on unplug, launch at startup, global shortcut, legal/version).
- Local-only persistence via `shared_preferences`; no accounts, no network telemetry.
- Bundle ID: `com.manishsubah.screenactiva`. Version: `1.0.0`.

## Brand Commitments

- Name: **Screen Activa**.
- Open to completely new themes and visual worlds; the existing `assets/icons/app_icon.svg` is an incumbent asset rather than a binding palette lock.

## Evidence on Hand

- Working Flutter implementation under `lib/` with unit and widget tests (`test/`).
- Existing SVG icons at `assets/icons/app_icon.svg` and `assets/icons/tray_icon.svg`.
- No user testimonials, commercial claims, or external analytics; do not fabricate any.

## Product Principles

- Glanceable state first: active vs. inactive and remaining/elapsed time must read in under a second.
- One-click control: starting an indefinite session or a timer preset never requires nested menus.
- Safe by default: battery guard and clear mode labels prevent accidental battery drain.
- Quiet companion: stays out of the way until needed, without noisy chrome or marketing clutter.
