# Fastris — 2D Mobile Arcade-Puzzle Game (Flutter + Flame)

A portrait 9:16 arcade conveyor-puzzle game built with **Flutter** and **Flame**.

## Quick Start

```bash
# Run Web preview server
flutter run -d web-server --web-port 8080

# Run unit & gameplay physics tests
flutter test

# Run on iOS / Android simulator or device
flutter run
```

## Project Structure

- `lib/game/game_config.dart` — Tunable game feel constants (`unitSize = 1.0`, `playerHitboxScale = 0.92`, `slotFillMode`, `slotLockDwellSeconds = 0.15`, Fake Gap bounds, speeds, palette).
- `lib/game/fastris_game.dart` — Flame 2D engine, continuous sub-tile conveyor updates, slot ride-along & lock-in, `0.78x` Fake Gap detection, and **Inside-Out Wall Trap** soft-lock detector.
- `lib/components/` — `ArenaBackgroundComponent`, `ConveyorTrackComponent`, `PlayerBlockComponent`, and `FxParticlesComponent`.
- `lib/levels/` — `LevelDefinition` schema and `LevelsCatalog` (Levels 1–5: *Fundamentals*, *Expanding Tracks*, *Cross-Traffic*, *Deception*, and *Mastery*).
- `lib/ui/` — Responsive 9:16 mobile frame, `FastrisHudBar`, switchable `FastrisControlPad` (**D-Pad / Swipe** vs **1:1 Relative Drag Zone**), and Win / Game Over overlays.
