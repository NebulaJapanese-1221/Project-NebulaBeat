# Project NebulaBeat — Devlog

A development log for **Project NebulaBeat**, a fast-paced rhythm-action game where players defend a spinning energy core by dragging to slice incoming explosive notes before they collide with it.

Built with the [Godot Engine](https://godotengine.org/) 4.x. Current version: **v0.0.1 Development Build 6**.

---

## Release Timeline

| Build | Tag | Date | Summary |
| --- | --- | --- | --- |
| Development Build 1 | `0.0.1-Dev1` | 2026-10-21 | Initial development build |
| Development Build 2 | `0.0.1-Dev2` | 2026-10-28 | Replay gallery, Music bus, levels 8–10, unlock progression |
| Development Build 3 | `0.0.1-dev3` | 2026-11-23 | Input rebinding, calibration screen, HDR bloom lighting |
| Development Build 4 | `0.0.1-dev4` | 2026-11-30 | Rebinding wired into gameplay, gamepad defaults, calibration UX, SFX, cleanup |
| Development Build 5 | `0.0.1-dev5` | 2026-11-30 | Splash text fix, build fix, version bump |
| Development Build 6 | `0.0.1-dev6` | 2026-11-30 | Three gamemodes: Zen (endless), Time Attack Rush, Precision One-Hit |

Each build ships Windows (`Project.NebulaBeat.exe`) and Linux (`Project.NebulaBeat.x86_64`) binaries as GitHub release assets.

---

## Development Build 1 — `0.0.1-Dev1`

**Released:** 2026-10-21

The first playable development build of Project NebulaBeat.

- Core rhythm-defense gameplay loop: drag to slice incoming notes, long notes requiring multiple strokes.
- Beat-synced spawning, scoring, combo, and core-health systems.
- Settings menu with audio, display, accessibility, and gameplay options.
- Localization framework covering English, French, Japanese, Korean, Chinese, Spanish, German, Italian, and Portuguese.

---

## Development Build 2 — `0.0.1-Dev2`

**Released:** 2026-10-28

- **Replay gallery** — New `scenes/replay_gallery.tscn` + `scripts/replay_gallery.gd`: lists saved ghost replays per level with score / stars / accuracy / combo stats. A "Replays" button was added to the levels menu; `_finish_level()` now saves replay data plus metadata, and `nebula_beat.gd` auto-starts a queued replay on gameplay load.
- **Music bus** — `nebula_beat.tscn`: added a `MusicTrack` `AudioStreamPlayer` assigned to the Music bus so the music volume slider takes effect.
- **Unlock progression** — `level_state.gd`: `is_level_unlocked()` now gates levels 2+ behind earning ≥1 star on the previous level (level 1 is always unlocked).

---

## Development Build 3 — `0.0.1-dev3`

**Released:** 2026-11-23

- **Input rebinding** — Full input rebinding menu (`scenes/input_rebinding.tscn` + `scripts/input_rebinding.gd`): lists rebindable actions with their current bindings, lets the player click **REBIND** and press a key to assign it, and supports per-action and global reset to defaults. Bindings persist through `ProjectSettings`.
- **Calibration screen** — `scenes/calibration_screen.tscn` + `scripts/calibration_screen.gd`: a metronome-based timing calibration that measures the player's average tap offset over 8 taps and saves it as `timing_offset_ms`.
- **HDR bloom lighting** — A proper 2D lighting/bloom system tuned for the Mobile renderer:
  - Enabled HDR 2D (`viewport/hdr_2d=true`) in `project.godot`.
  - Added `environments/nebula_beat_env.tres` with glow/bloom configured for the Mobile renderer's lower dynamic range (`glow_hdr_threshold=0.9`, layered glow levels, color adjustments).
  - Added a `WorldEnvironment` node to the gameplay scene.
  - Updated all core drawing routines (core, notes, telegraphs, sparks, trails, waveform, slashes, cursor) to emit HDR colors (intensity > 1.0) so bright elements bloom.

---

## Development Build 4 — `0.0.1-dev4`

**Released:** 2026-11-30

This build finishes wiring the features that shipped in dev3 and clears the remaining rough edges.

- **Rebinding now affects gameplay** — Added `slice` and `pause` gameplay actions to the InputMap (via a new `scripts/input_actions.gd` `InputActions` helper) and switched `nebula_beat.gd` to read them with `is_action`/`is_action_pressed` instead of hard-coded mouse/keyboard checks. Rebinding a key now changes in-game slicing and pausing, not just menu navigation.
- **Gamepad defaults everywhere** — `InputActions` is the single source of truth for default bindings and now includes gamepad (D-pad, left stick, A/B, shoulder) defaults for every `ui_*` action, so "reset to defaults" no longer strips controller navigation.
- **Input rebinding cleanup** — Removed the dead `_process` body (unused `Input.get_joypad_events()` local and empty branches); the rebind flow runs entirely through `_unhandled_input`.
- **Calibration UX** — The calibration screen now shows the currently saved offset on the idle screen and switches the start button to **RECALIBRATE** when an offset already exists.
- **SFX wired up** — Assigned streams to the previously silent `SfxSlice` (scratch), `SfxHit` (confirmation), and `SfxMiss` (error) `AudioStreamPlayer2D` nodes.
- **Zero-warning load** — Fixed the invalid `uid://splash_script` reference in `splash_screen.tscn` (now uses the real script UID), so the project loads with no UID warnings.
- **Menu base fix** — Added the missing `pass` to the empty `_apply_localized_text()` stub in `scripts/menu_base.gd`, and fixed pre-existing `nebula_beat.gd` errors (`append_back` → `append`, SFX node typing).
- **Version bump** — Version string raised to `v0.0.1 Development Build 4`.

---

## Development Build 6 — `0.0.1-dev6 (skipped 0.0.1-dev5)`

**Status:** Will Release on 2026-12-14 — source complete; binaries pending export.

Adds three new ways to play on top of the existing note/beat-clock/core-health engine. Each gamemode is selectable from the level-select screen and reuses the same slicing, scoring, and health systems.

- **Zen — Endless Flow** — No fail state (`practice_mode` forced on) and an infinite note stream. Notes keep spawning on the beat clock forever; the run only ends when you quit. The HUD shows a running beat count instead of a target, so you can chase your max combo.
- **Time Attack — Rush** — A fixed 75-second timer with a rising speed ramp as time elapses. Spawning is endless until the clock hits zero, then the chart clears with a **TIME UP** title. The HUD shows time remaining instead of a beat target.
- **Precision — One-Hit** — Only `PERFECT` slices count. Any `GOOD` or `MISS` is treated as a miss and drains core health, so a single mistake is punishing.
- **Gamemode plumbing** — `LevelState` gains a `GAMEMODES` table plus `selected_gamemode` / `select_gamemode()` / `gamemode_data_for()`; `get_level_data()` returns the active gamemode's data, and `select_builtin` / `select_custom` clear it. `nebula_beat.gd` reads `mode` / `rush_duration`, branches spawning, scoring, and completion per mode, and skips record/replay persistence for gamemode runs.
- **Level-select UI** — New **GAMEMODES** row with Zen / Rush / Precision buttons wired to `LevelState.select_gamemode()`. Buttons now show each mode's best score and max combo.
- **Localization** — Added gamemode titles/subtitles and `time_up` strings (English).
- **Gamemode records** — Per-mode best score/combo persisted via `SaveManager.record_gamemode()`; gamemode runs no longer save replays or stars.
- **Per-mode results screen** — Zen shows max combo, Rush shows time survived + score, Precision shows perfect-only accuracy.
- **Per-mode how-to-play hint** — Each gamemode's subtitle appears as an intro overlay for the first 7 seconds.
- **Note variety** — Added double-notes (`double_every`), zig-zag / spiral / random movement patterns (`note_pattern`), and bomb notes (`bomb_every`) that deal 30 core damage if sliced or if they reach the core. Enabled on levels 8–12 (Hard/Normal) and Precision mode.
- **Tutorials** — Added Tutorial 04 (Double Notes) and Tutorial 05 (Bomb Notes) to teach the new mechanics; expanded the roster to 12 levels (5 tutorials + 7 main). Tutorial hints now display for 10s (vs 7s) for more reading time. Added EN/FR/JA localization.
- **Mode-specific achievements** — `Zen Master` (500x combo in Zen), `Rush Hour` (90k in Rush), `Flawless` (no misses in Precision).
- **Settings tuning** — New sliders: Rush Duration (30–180s), Precision Leniency (0–2, widens the PERFECT window), Touch Sensitivity (0.5–3, adjusts drag threshold).
- **Accessibility** — Colorblind-safe note palette and screen-shake toggle confirmed wired across notes, bombs, and telegraphs.
- **Bug fixes** — Removed broken `MenuBack.ogg` ext_resource (invalid `uid://wswnh`) from `levels_menu.tscn`; fixed the settings menu being off-center (enabled horizontal scroll AUTO so the panel stays centered) and made tall content scroll vertically; added a dedicated `KenneyLabel` so the Kenney.nl credit shows in the about/credits menu (it was being overwritten by the `about_body` localization string).
- **Version bump** — Version string raised to `v0.0.1 Development Build 6`.

---

## Looking Ahead

- Per-gamemode leaderboards and ghost replays (gamemode runs save best score/combo but not full replays).
- More gamemodes (e.g., a dedicated boss endurance chart, mirror/no-telegraph variants).
- Expand note variety further (e.g., moving zig-zag emitters, multi-hit chains).
- Local/global online leaderboards (still a placeholder).
- Expand the level roster and replay features.
- Further gamepad polish (e.g., rebinding `pause` consistently across the pause overlay).

---

## Links

- **Repository:** https://github.com/NebulaJapanese-1221/Project-NebulaBeat
- **Releases:** https://github.com/NebulaJapanese-1221/Project-NebulaBeat/releases
- **License:** GNU GPL v3.0 — see [LICENCE](LICENCE).