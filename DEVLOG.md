# Project NebulaBeat — Devlog

A development log for **Project NebulaBeat**, a fast-paced rhythm-action game where players defend a spinning energy core by dragging to slice incoming explosive notes before they collide with it.

Built with the [Godot Engine](https://godotengine.org/) 4.x. Current version: **v0.0.1 Development Build 3**.

---

## Release Timeline

| Build | Tag | Date | Summary |
| --- | --- | --- | --- |
| Development Build 1 | `0.0.1-Dev1` | 2026-10-21 | Initial development build |
| Development Build 2 | `0.0.1-Dev2` | 2026-10-28 | Replay gallery, Music bus, levels 8–10, unlock progression |
| Development Build 3 | `0.0.1-dev3` | 2026-11-23 | Input rebinding, calibration screen, HDR bloom lighting |
| _Unreleased_ | `main` (post-dev3) | — | Menu base cleanup |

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
- **Levels 8–10** — `level_state.gd`: added Quasar Burst, Black Hole, and Heat Death with escalating speed / intervals (0.50→0.40s, 1.40→1.70x multiplier, `long_every=1`).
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

## Unreleased (post-dev3, `main`)

- **Menu base cleanup** — Added the missing `pass` to the empty `_apply_localized_text()` stub in `scripts/menu_base.gd` so the `MenuBase` class parses cleanly.
- Fixed pre-existing script errors in `nebula_beat.gd` (`append_back` → `append`, SFX node typing to `AudioStreamPlayer2D`).

---

## Looking Ahead

- Wire the calibration offset and rebinding settings fully into the gameplay input path.
- Continue expanding the level roster and replay features.
- Address the remaining `splash_screen.tscn` UID warning.

---

## Links

- **Repository:** https://github.com/NebulaJapanese-1221/Project-NebulaBeat
- **Releases:** https://github.com/NebulaJapanese-1221/Project-NebulaBeat/releases
- **License:** GNU GPL v3.0 — see [LICENCE](LICENCE).