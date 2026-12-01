# Project NebulaBeat - A low-poly rhythm action game where players slice incoming notes
# Copyright (C) 2026  NebulaJapanese-1221

# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

extends RefCounted
class_name LevelState

# Built-in content is deliberately limited to onboarding. Community/authored
# packages are kept separate and can supply any number of difficulty charts.
const BUILT_IN_LEVELS: Array[Dictionary] = [
	{"id": 1, "title_key": "tutorial_1_title", "subtitle_key": "tutorial_1_subtitle", "tutorial_key": "tutorial_1_hint", "spawn_interval": 1.00, "speed_multiplier": 0.55, "long_every": 0, "target_notes": 8, "tutorial": true},
	{"id": 2, "title_key": "tutorial_2_title", "subtitle_key": "tutorial_2_subtitle", "tutorial_key": "tutorial_2_hint", "spawn_interval": 0.92, "speed_multiplier": 0.66, "long_every": 0, "target_notes": 12, "tutorial": true},
	{"id": 3, "title_key": "tutorial_3_title", "subtitle_key": "tutorial_3_subtitle", "tutorial_key": "tutorial_3_hint", "spawn_interval": 0.86, "speed_multiplier": 0.74, "long_every": 4, "target_notes": 14, "tutorial": true},
	{"id": 4, "title_key": "tutorial_4_title", "subtitle_key": "tutorial_4_subtitle", "tutorial_key": "tutorial_4_hint", "spawn_interval": 0.82, "speed_multiplier": 0.78, "long_every": 0, "double_every": 4, "target_notes": 12, "tutorial": true},
	{"id": 5, "title_key": "tutorial_5_title", "subtitle_key": "tutorial_5_subtitle", "tutorial_key": "tutorial_5_hint", "spawn_interval": 0.80, "speed_multiplier": 0.80, "long_every": 0, "bomb_every": 5, "target_notes": 12, "tutorial": true},
	{"id": 6, "title_key": "level_4_title", "subtitle_key": "level_4_subtitle", "spawn_interval": 0.78, "speed_multiplier": 0.85, "long_every": 3, "target_notes": 16, "variants": {
		"Easy": {"spawn_interval": 0.90, "speed_multiplier": 0.70, "long_every": 4, "target_notes": 14},
		"Normal": {"spawn_interval": 0.78, "speed_multiplier": 0.85, "long_every": 3, "target_notes": 16},
		"Hard": {"spawn_interval": 0.66, "speed_multiplier": 1.00, "long_every": 2, "target_notes": 18}
	}},
	{"id": 7, "title_key": "level_5_title", "subtitle_key": "level_5_subtitle", "spawn_interval": 0.70, "speed_multiplier": 0.95, "long_every": 2, "target_notes": 18, "variants": {
		"Easy": {"spawn_interval": 0.80, "speed_multiplier": 0.80, "long_every": 3, "target_notes": 16},
		"Normal": {"spawn_interval": 0.70, "speed_multiplier": 0.95, "long_every": 2, "target_notes": 18},
		"Hard": {"spawn_interval": 0.60, "speed_multiplier": 1.10, "long_every": 1, "target_notes": 20}
	}},
	{"id": 8, "title_key": "level_6_title", "subtitle_key": "level_6_subtitle", "spawn_interval": 0.62, "speed_multiplier": 1.10, "long_every": 2, "double_every": 5, "bomb_every": 7, "note_pattern": "zigzag", "target_notes": 20, "variants": {
		"Easy": {"spawn_interval": 0.72, "speed_multiplier": 0.95, "long_every": 3, "double_every": 0, "bomb_every": 0, "note_pattern": "straight", "target_notes": 18},
		"Normal": {"spawn_interval": 0.62, "speed_multiplier": 1.10, "long_every": 2, "double_every": 5, "bomb_every": 7, "note_pattern": "zigzag", "target_notes": 20},
		"Hard": {"spawn_interval": 0.52, "speed_multiplier": 1.25, "long_every": 1, "double_every": 4, "bomb_every": 5, "note_pattern": "random", "target_notes": 22}
	}},
	{"id": 9, "title_key": "level_7_title", "subtitle_key": "level_7_subtitle", "spawn_interval": 0.55, "speed_multiplier": 1.25, "long_every": 1, "double_every": 4, "bomb_every": 6, "note_pattern": "spiral", "target_notes": 24, "variants": {
		"Easy": {"spawn_interval": 0.65, "speed_multiplier": 1.05, "long_every": 2, "double_every": 0, "bomb_every": 0, "note_pattern": "straight", "target_notes": 22},
		"Normal": {"spawn_interval": 0.55, "speed_multiplier": 1.25, "long_every": 1, "double_every": 4, "bomb_every": 6, "note_pattern": "spiral", "target_notes": 24},
		"Hard": {"spawn_interval": 0.45, "speed_multiplier": 1.45, "long_every": 1, "double_every": 3, "bomb_every": 4, "note_pattern": "random", "target_notes": 26}
	}},
	{"id": 10, "title_key": "level_8_title", "subtitle_key": "level_8_subtitle", "spawn_interval": 0.50, "speed_multiplier": 1.40, "long_every": 1, "double_every": 4, "bomb_every": 5, "note_pattern": "random", "target_notes": 28, "variants": {
		"Easy": {"spawn_interval": 0.60, "speed_multiplier": 1.20, "long_every": 2, "double_every": 0, "bomb_every": 0, "note_pattern": "straight", "target_notes": 26},
		"Normal": {"spawn_interval": 0.50, "speed_multiplier": 1.40, "long_every": 1, "double_every": 4, "bomb_every": 5, "note_pattern": "random", "target_notes": 28},
		"Hard": {"spawn_interval": 0.42, "speed_multiplier": 1.60, "long_every": 1, "double_every": 3, "bomb_every": 4, "note_pattern": "random", "target_notes": 30}
	}},
	{"id": 11, "title_key": "level_9_title", "subtitle_key": "level_9_subtitle", "spawn_interval": 0.44, "speed_multiplier": 1.55, "long_every": 1, "double_every": 3, "bomb_every": 5, "note_pattern": "random", "target_notes": 32, "variants": {
		"Easy": {"spawn_interval": 0.54, "speed_multiplier": 1.35, "long_every": 2, "double_every": 0, "bomb_every": 0, "note_pattern": "straight", "target_notes": 30},
		"Normal": {"spawn_interval": 0.44, "speed_multiplier": 1.55, "long_every": 1, "double_every": 3, "bomb_every": 5, "note_pattern": "random", "target_notes": 32},
		"Hard": {"spawn_interval": 0.36, "speed_multiplier": 1.75, "long_every": 1, "double_every": 3, "bomb_every": 4, "note_pattern": "random", "target_notes": 34}
	}},
	{"id": 12, "title_key": "level_10_title", "subtitle_key": "level_10_subtitle", "spawn_interval": 0.40, "speed_multiplier": 1.70, "long_every": 1, "double_every": 3, "bomb_every": 4, "note_pattern": "random", "target_notes": 36, "variants": {
		"Easy": {"spawn_interval": 0.50, "speed_multiplier": 1.50, "long_every": 2, "double_every": 0, "bomb_every": 0, "note_pattern": "straight", "target_notes": 34},
		"Normal": {"spawn_interval": 0.40, "speed_multiplier": 1.70, "long_every": 1, "double_every": 3, "bomb_every": 4, "note_pattern": "random", "target_notes": 36},
		"Hard": {"spawn_interval": 0.32, "speed_multiplier": 1.90, "long_every": 1, "double_every": 2, "bomb_every": 3, "note_pattern": "random", "target_notes": 38}
	}}
]
const DIFFICULTIES: Array[String] = ["Easy", "Normal", "Hard"]

# Alternate game modes. These reuse the standard Note / beat-clock / core-health
# engine but tweak the rules. `target_notes` of -1 means "endless" spawning.
const GAMEMODES: Array[Dictionary] = [
	{"id": "zen", "title_key": "gamemode_zen_title", "subtitle_key": "gamemode_zen_subtitle", "mode": "zen", "spawn_interval": 0.80, "speed_multiplier": 0.90, "long_every": 4, "target_notes": -1, "practice": true},
	{"id": "rush", "title_key": "gamemode_rush_title", "subtitle_key": "gamemode_rush_subtitle", "mode": "rush", "spawn_interval": 0.70, "speed_multiplier": 1.00, "long_every": 3, "target_notes": -1, "rush_duration": 75.0},
	{"id": "precision", "title_key": "gamemode_precision_title", "subtitle_key": "gamemode_precision_subtitle", "mode": "precision", "spawn_interval": 0.62, "speed_multiplier": 1.10, "long_every": 2, "double_every": 6, "bomb_every": 8, "note_pattern": "straight", "target_notes": 24},
]
const CHART_STEP_COUNT: int = 64
const NBEAT_FORMAT: String = "nebula_beat_chart"
const NBEAT_VERSION: int = 1

static var selected_level_id: int = 1
static var selected_level_title: String = "Tutorial 01 — First Slice"
static var selected_gamemode: String = ""
static var custom_level_name: String = "Untitled Nebula Chart"
static var custom_audio_path: String = ""
static var custom_bpm: float = 120.0
static var custom_speed_multiplier: float = 1.0
static var custom_difficulty: String = "Normal"
static var custom_charts: Dictionary = {"Easy": [], "Normal": [], "Hard": []}


static func level_data_for(level_id: int, difficulty: String = "") -> Dictionary:
	var index: int = clampi(level_id, 1, BUILT_IN_LEVELS.size()) - 1
	var level: Dictionary = BUILT_IN_LEVELS[index].duplicate()
	level["title"] = Localization.text(String(level["title_key"]))
	level["subtitle"] = Localization.text(String(level["subtitle_key"]))
	if level.has("tutorial_key"):
		level["tutorial_hint"] = Localization.text(String(level["tutorial_key"]))
	var selected_difficulty: String = difficulty if difficulty in DIFFICULTIES else "Normal"
	if level.has("variants") and level["variants"].has(selected_difficulty):
		var variant: Dictionary = level["variants"][selected_difficulty]
		for key: String in variant.keys():
			level[key] = variant[key]
	level["difficulty"] = selected_difficulty
	return level


static func select_builtin(level_id: int, difficulty: String = "") -> void:
	selected_gamemode = ""
	selected_level_id = clampi(level_id, 1, BUILT_IN_LEVELS.size())
	var level: Dictionary = level_data_for(selected_level_id, difficulty)
	selected_level_title = String(level["title"])


static func select_custom(difficulty: String = "") -> void:
	selected_gamemode = ""
	if not difficulty.is_empty() and difficulty in DIFFICULTIES:
		custom_difficulty = difficulty
	selected_level_id = 0
	selected_level_title = "%s — %s" % [custom_level_name, custom_difficulty]


static func gamemode_data_for(mode_id: String) -> Dictionary:
	for gamemode: Dictionary in GAMEMODES:
		if String(gamemode["id"]) == mode_id:
			var data: Dictionary = gamemode.duplicate()
			data["title"] = Localization.text(String(data["title_key"]))
			data["subtitle"] = Localization.text(String(data["subtitle_key"]))
			data["id"] = 0
			data["tutorial"] = false
			data["difficulty"] = ""
			# Apply saved tuning overrides.
			var profile: Node = Engine.get_main_loop().root.get_node_or_null("SaveManager") if Engine.get_main_loop() is SceneTree else null
			if profile != null:
				if data.has("rush_duration"):
					data["rush_duration"] = float(profile.call("get_value", "rush_duration", data["rush_duration"]))
				if mode_id == "precision":
					data["precision_leniency"] = float(profile.call("get_value", "precision_leniency", 0.0))
			return data
	return {}


static func select_gamemode(mode_id: String) -> void:
	var data: Dictionary = gamemode_data_for(mode_id)
	if data.is_empty():
		return
	selected_gamemode = mode_id
	selected_level_id = 0
	selected_level_title = String(data["title"])


static func get_chart_events(difficulty: String = "") -> Array[Dictionary]:
	var selected_difficulty: String = difficulty if difficulty in DIFFICULTIES else custom_difficulty
	var stored: Variant = custom_charts.get(selected_difficulty, [])
	var events: Array[Dictionary] = []
	if stored is Array:
		for raw_event: Variant in stored:
			if raw_event is Dictionary:
				events.append((raw_event as Dictionary).duplicate())
	return events


static func set_chart_events(events: Array, difficulty: String = "") -> void:
	var selected_difficulty: String = difficulty if difficulty in DIFFICULTIES else custom_difficulty
	var normalised: Array[Dictionary] = []
	var seen_steps: Dictionary = {}
	for raw_event: Variant in events:
		if not raw_event is Dictionary:
			continue
		var source: Dictionary = raw_event
		var step: int = clampi(int(source.get("step", 0)), 0, CHART_STEP_COUNT - 1)
		if seen_steps.has(step):
			continue
		seen_steps[step] = true
		normalised.append({"step": step, "long": bool(source.get("long", false))})
	normalised.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["step"]) < int(b["step"]))
	custom_charts[selected_difficulty] = normalised


static func event_at_step(step: int, difficulty: String = "") -> Dictionary:
	for event: Dictionary in get_chart_events(difficulty):
		if int(event.get("step", -1)) == step:
			return event
	return {}


static func set_step_event(step: int, enabled: bool, is_long: bool, difficulty: String = "") -> void:
	var events: Array[Dictionary] = get_chart_events(difficulty)
	var found_index: int = -1
	for index: int in range(events.size()):
		if int(events[index].get("step", -1)) == step:
			found_index = index
			break
	if enabled:
		var event: Dictionary = {"step": clampi(step, 0, CHART_STEP_COUNT - 1), "long": is_long}
		if found_index >= 0:
			events[found_index] = event
		else:
			events.append(event)
	elif found_index >= 0:
		events.remove_at(found_index)
	set_chart_events(events, difficulty)


static func get_level_data() -> Dictionary:
	if selected_gamemode != "":
		var gamemode: Dictionary = gamemode_data_for(selected_gamemode)
		if not gamemode.is_empty():
			return gamemode
	if selected_level_id == 0:
		var events: Array[Dictionary] = get_chart_events()
		if events.is_empty():
			events.append({"step": 0, "long": false})
		return {
			"id": 0,
			"title": "%s — %s" % [custom_level_name, custom_difficulty],
			"subtitle": "Authored .nbeat chart",
			"spawn_interval": 60.0 / maxf(custom_bpm, 1.0),
			"speed_multiplier": custom_speed_multiplier,
			"target_notes": events.size(),
			"chart_events": events,
			"audio_path": custom_audio_path,
			"tutorial": false
		}
	return level_data_for(selected_level_id)


static func is_custom_long_note(note_index: int) -> bool:
	var events: Array[Dictionary] = get_chart_events()
	return note_index >= 0 and note_index < events.size() and bool(events[note_index].get("long", false))


static func custom_event_time(note_index: int) -> float:
	var events: Array[Dictionary] = get_chart_events()
	if note_index < 0 or note_index >= events.size():
		return float(note_index) * 60.0 / maxf(custom_bpm, 1.0)
	return float(int(events[note_index].get("step", 0))) * (60.0 / maxf(custom_bpm, 1.0)) * 0.25


static func make_nbeat_payload(difficulty: String = "") -> Dictionary:
	var selected_difficulty: String = difficulty if difficulty in DIFFICULTIES else custom_difficulty
	return {
		"format": NBEAT_FORMAT,
		"version": NBEAT_VERSION,
		"level_name": custom_level_name,
		"difficulty": selected_difficulty,
		"bpm": custom_bpm,
		"speed_multiplier": custom_speed_multiplier,
		"audio_filename": custom_audio_path.get_file(),
		"events": get_chart_events(selected_difficulty)
	}


static func load_nbeat_payload(payload: Dictionary) -> bool:
	if String(payload.get("format", "")) != NBEAT_FORMAT:
		return false
	var difficulty: String = String(payload.get("difficulty", "Normal"))
	if not difficulty in DIFFICULTIES:
		difficulty = "Normal"
	custom_level_name = String(payload.get("level_name", custom_level_name)).strip_edges()
	if custom_level_name.is_empty():
		custom_level_name = "Untitled Nebula Chart"
	custom_bpm = clampf(float(payload.get("bpm", custom_bpm)), 40.0, 260.0)
	custom_speed_multiplier = clampf(float(payload.get("speed_multiplier", custom_speed_multiplier)), 0.4, 2.5)
	set_chart_events(Array(payload.get("events", [])), difficulty)
	custom_difficulty = difficulty
	return true


static func reset_custom_chart() -> void:
	custom_level_name = "Untitled Nebula Chart"
	custom_audio_path = ""
	custom_bpm = 120.0
	custom_speed_multiplier = 1.0
	custom_difficulty = "Normal"
	custom_charts = {"Easy": [], "Normal": [], "Hard": []}


static func _profile() -> Node:
	var scene_tree: SceneTree = Engine.get_main_loop() as SceneTree
	if scene_tree == null:
		return null
	if scene_tree.root.has_node("SaveManager"):
		return scene_tree.root.get_node("SaveManager")
	return null


static func _profile_value(key: String, fallback: Variant) -> Variant:
	var profile: Node = _profile()
	if profile == null:
		return fallback
	return profile.call("get_value", key, fallback)


static func _set_profile_value(key: String, value: Variant) -> void:
	var profile: Node = _profile()
	if profile != null:
		profile.call("set_value", key, value)


static func is_level_unlocked(level_id: int) -> bool:
	if level_id < 1 or level_id > BUILT_IN_LEVELS.size():
		return false
	if level_id == 1:
		return true
	var previous_stars: int = best_stars(level_id - 1)
	return previous_stars >= 1


static func best_score(level_id: int) -> int:
	return int(_profile_value("nebula_best_score_%d" % level_id, 0))


static func best_stars(level_id: int) -> int:
	return int(_profile_value("nebula_best_stars_%d" % level_id, 0))


static func record_completion(level_id: int, score: int, stars: int) -> void:
	if level_id <= 0:
		return
	var score_key: String = "nebula_best_score_%d" % level_id
	var stars_key: String = "nebula_best_stars_%d" % level_id
	_set_profile_value(score_key, maxi(best_score(level_id), score))
	_set_profile_value(stars_key, maxi(best_stars(level_id), stars))
	SaveManager.add_leaderboard_score(level_id, score, stars)
	var profile: Node = _profile()
	if profile != null:
		profile.call("save")


static func leaderboard(level_id: int) -> Array[Dictionary]:
	return SaveManager.get_leaderboard(level_id)
