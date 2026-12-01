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

extends Control

# Finite beat-synced rhythm arena for NebulaBeat. An optional child AudioStreamPlayer
# named MusicTrack provides the authoritative clock when a music stream is assigned.

class Note extends RefCounted:
	var position: Vector2 = Vector2.ZERO
	var speed: float = 100.0
	var is_long: bool = false
	var is_bomb: bool = false
	var pattern: String = "straight"
	var hits_remaining: int = 1
	var last_sliced_stroke: int = -1
	var hue: float = 0.55
	var phase: float = 0.0
	var spawn_beat: int = 0
	var base_angle: float = 0.0
	var trail: Array[Vector2] = []


class NoteTrail extends RefCounted:
	var positions: PackedVector2Array = PackedVector2Array()
	var color: Color = Color.WHITE
	var life: float = 0.12
	var maximum_life: float = 0.12


class SlashTrail extends RefCounted:
	var start: Vector2 = Vector2.ZERO
	var finish: Vector2 = Vector2.ZERO
	var life: float = 0.16


class Telegraph extends RefCounted:
	var position: Vector2 = Vector2.ZERO
	var is_long: bool = false
	var is_bomb: bool = false
	var hue: float = 0.55
	var life: float = 0.45
	var maximum_life: float = 0.45


class Spark extends RefCounted:
	var position: Vector2 = Vector2.ZERO
	var velocity: Vector2 = Vector2.ZERO
	var color: Color = Color.WHITE
	var life: float = 0.24
	var maximum_life: float = 0.24


class ReplayFrame extends RefCounted:
	var time: float = 0.0
	var slashes: Array[Dictionary] = []
	var hits: Array[Dictionary] = []


const CORE_RADIUS: float = 58.0
const NOTE_RADIUS: float = 30.0
const OUTER_MARGIN: float = 95.0
const MAX_CORE_HEALTH: int = 100
const LONG_NOTE_HITS: int = 3
const PERFECT_WINDOW: float = 0.075
const GOOD_WINDOW: float = 0.18
const TELEGRAPH_LEAD: float = 0.45
const LEVELS_MENU_PATH: String = "res://scenes/levels_menu.tscn"

const ACHIEVEMENTS: Dictionary = {
	"first_slice": {"key": "first_slice", "name": "First Slice", "desc": "Clear your first level.", "type": "level_complete", "threshold": 1},
	"perfect_run": {"key": "perfect_run", "name": "Perfect Run", "desc": "Complete a level with no misses.", "type": "perfect_level", "threshold": 1},
	"combo_master": {"key": "combo_master", "name": "Combo Master", "desc": "Reach a 100x combo.", "type": "max_combo", "threshold": 100},
	"three_star_all": {"key": "three_star_all", "name": "Three-Star All", "desc": "Earn 3 stars on every built-in level.", "type": "three_star_all", "threshold": 1},
	"centurion": {"key": "centurion", "name": "Centurion", "desc": "Score 100,000 points in a single level.", "type": "score", "threshold": 100000},
	"zen_500": {"key": "zen_500", "name": "Zen Master", "desc": "Reach a 500x combo in Zen mode.", "type": "zen_combo", "threshold": 500},
	"rush_90k": {"key": "rush_90k", "name": "Rush Hour", "desc": "Score 90,000 points in Time Attack Rush.", "type": "rush_score", "threshold": 90000},
	"precision_flawless": {"key": "precision_flawless", "name": "Flawless", "desc": "Clear Precision mode with no misses.", "type": "precision_flawless", "threshold": 1}
}

var _notes: Array[Note] = []
var _slashes: Array[SlashTrail] = []
var _telegraphs: Array[Telegraph] = []
var _sparks: Array[Spark] = []
var _note_trails: Array[NoteTrail] = []

var _achievements: Dictionary = {}
var _achievement_notifications: Array[Dictionary] = []
var _elapsed: float = 0.0
var _beat_clock: float = 0.0
var _next_spawn_beat: int = 0
var _spawn_index: int = 0
var _score: int = 0
var _combo: int = 0
var _max_combo: int = 0
var _core_health: int = MAX_CORE_HEALTH
var _dragging: bool = false
var _active_touch_index: int = -1
var _last_drag_position: Vector2 = Vector2.ZERO
var _drag_stroke_id: int = 0
var _hit_flash: float = 0.0
var _screen_shake: float = 0.0
var _game_over: bool = false
var _level_complete: bool = false
var _level_data: Dictionary = {}
var _target_notes: int = 12
var _beat_interval: float = 0.75
var _mode: String = ""
var _rush_duration: float = 75.0
var _gamemode_hint: String = ""
var _spawn_countdown: float = 0.0
var _perfect_count: int = 0
var _good_count: int = 0
var _miss_count: int = 0
var _last_grade: String = ""
var _last_grade_life: float = 0.0
var _combo_pulse: float = 0.0
var _combo_pop_life: float = 0.0
var _combo_pop_value: int = 0
var _score_pop_value: int = 0
var _score_pop_position: Vector2 = Vector2.ZERO
var _score_pop_life: float = 0.0
var _score_pop_max_life: float = 0.0
var _score_pop_color: Color = Color.WHITE
var _reduced_motion: bool = false
var _haptics: bool = true
var _color_safe: bool = false
var _timing_offset_seconds: float = 0.0
var _beat_guides: bool = true
var _practice_mode: bool = false
var _note_speed: float = 1.0
var _touch_sensitivity: float = 1.0
var _precision_leniency: float = 0.0
var _screen_shake_intensity: float = 1.0
var _hit_flash_intensity: float = 1.0
var _gamepad_cursor: Vector2 = Vector2.ZERO
var _gamepad_dragging: bool = false
var _game_over_retry_rect: Rect2 = Rect2()
var _game_over_quit_rect: Rect2 = Rect2()
var _gamepad_last_position: Vector2 = Vector2.ZERO
@onready var _music_track: AudioStreamPlayer = get_node_or_null("MusicTrack")
@export var music_stream: AudioStream
@onready var _sfx_slice: AudioStreamPlayer2D = get_node_or_null("SfxSlice")
@onready var _sfx_hit: AudioStreamPlayer2D = get_node_or_null("SfxHit")
@onready var _sfx_miss: AudioStreamPlayer2D = get_node_or_null("SfxMiss")
# â”€â”€ Replay / ghost system â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

var _is_replaying: bool = false
var _replay_frames: Array[ReplayFrame] = []
var _replay_frame_index: int = 0
var _replay_start_time: float = 0.0
var _replay_recording: bool = false
var _replay_record_frames: Array[ReplayFrame] = []


func _ready() -> void:
	InputActions.ensure_gameplay_actions()
	Localization.apply_saved_locale()
	_level_data = LevelState.get_level_data()
	_target_notes = int(_level_data.get("target_notes", 12))
	_beat_interval = maxf(float(_level_data.get("spawn_interval", 0.78)), 0.35)
	_mode = String(_level_data.get("mode", ""))
	_rush_duration = maxf(float(_level_data.get("rush_duration", 75.0)), 10.0)
	if not _mode.is_empty():
		_gamemode_hint = String(_level_data.get("subtitle", ""))
	_spawn_countdown = _beat_interval
	_reduced_motion = bool(_profile_value("reduced_motion", false))
	_haptics = bool(_profile_value("haptics", true))
	_color_safe = bool(_profile_value("color_safe", false))
	_timing_offset_seconds = float(_profile_value("timing_offset_ms", 0.0)) / 1000.0
	_beat_guides = bool(_profile_value("beat_guides", true))
	_practice_mode = bool(_profile_value("practice_mode", false))
	if _mode == "zen" and bool(_level_data.get("practice", false)):
		_practice_mode = true
	_note_speed = clampf(float(_profile_value("note_speed", 1.0)), 0.5, 2.0)
	_touch_sensitivity = clampf(float(_profile_value("touch_sensitivity", 1.0)), 0.5, 3.0)
	_precision_leniency = clampf(float(_profile_value("precision_leniency", 0.0)), 0.0, 2.0)
	_screen_shake_intensity = clampf(float(_profile_value("screen_shake", 1.0)), 0.0, 1.0)
	_hit_flash_intensity = clampf(float(_profile_value("hit_flash", 1.0)), 0.0, 1.0)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_gamepad_cursor = _core_position()
	add_to_group("localizable_menu")
	queue_redraw()

	if music_stream != null and _music_track != null:
		_music_track.stream = music_stream
		_music_track.autoplay = true

	# Load saved achievement state.
	var profile: Node = get_tree().root.get_node_or_null("SaveManager")
	if profile != null:
		var saved: Variant = profile.call("get_value", "nebula_achievements", {})
		if saved is Dictionary:
			_achievements = saved

	# Auto-start a queued replay from the replay gallery.
	var replay_level: int = int(_profile_value("nebula_play_replay_level", -1))
	if replay_level >= 0 and profile != null:
		profile.call("erase_key", "nebula_play_replay_level")
		profile.call("save")
		_start_replay_playback()
	else:
		_start_replay_recording()


func _save_achievements() -> void:
	var profile: Node = get_tree().root.get_node_or_null("SaveManager")
	if profile != null:
		profile.call("set_value", "nebula_achievements", _achievements)
		profile.call("save")


func _profile_value(key: String, fallback: Variant) -> Variant:
	var profile: Node = get_tree().root.get_node_or_null("SaveManager")
	if profile == null:
		return fallback
	return profile.call("get_value", key, fallback)


func _process(delta: float) -> void:
	if _is_replaying:
		_elapsed += delta
		_update_replay_playback(delta)
		_update_feedback(delta)
		queue_redraw()
		return
	if _game_over or _level_complete:
		_update_feedback(delta)
		queue_redraw()
		return

	_elapsed += delta
	_beat_clock = _music_track.get_playback_position() if _music_track != null and _music_track.playing else _elapsed
	_update_telegraphs(delta)
	_schedule_beats(delta)
	_update_notes(delta)
	_update_feedback(delta)
	if _replay_recording:
		_record_replay_frame()
	if _mode == "rush":
		if _elapsed >= _rush_duration:
			_finish_level()
	elif _target_notes >= 0 and _spawn_index >= _target_notes and _notes.is_empty() and _telegraphs.is_empty():
		_finish_level()
	queue_redraw()


func _schedule_beats(delta: float) -> void:
	if _target_notes < 0:
		# Endless modes (Zen / Time Attack) spawn on a rolling countdown.
		_spawn_countdown -= delta
		if _spawn_countdown <= 0.0:
			_spawn_note(_spawn_index)
			_spawn_countdown = _current_spawn_interval()
		return
	while _next_spawn_beat < _target_notes and _beat_clock + TELEGRAPH_LEAD >= _event_time(_next_spawn_beat):
		_create_telegraph(_next_spawn_beat)
		_next_spawn_beat += 1
	while _spawn_index < _target_notes and _beat_clock >= _event_time(_spawn_index):
		_spawn_note(_spawn_index)


func _current_spawn_interval() -> float:
	if _mode == "rush":
		var progress: float = clampf(_elapsed / _rush_duration, 0.0, 1.0)
		return maxf(_beat_interval * lerpf(1.0, 0.55, progress), 0.22)
	return maxf(_beat_interval, 0.22)


func _event_time(note_index: int) -> float:
	if LevelState.selected_level_id == 0:
		return LevelState.custom_event_time(note_index)
	return float(note_index) * _beat_interval


func _create_telegraph(beat_index: int) -> void:
	var telegraph: Telegraph = Telegraph.new()
	var angle: float = fmod(float(beat_index) * 2.399963 + float(beat_index) * _beat_interval * 0.23, TAU)
	telegraph.position = _core_position() + Vector2(cos(angle), sin(angle)) * _spawn_radius()
	telegraph.is_long = _is_long_note(beat_index)
	telegraph.is_bomb = _is_bomb_note(beat_index)
	telegraph.hue = fmod(0.52 + float(beat_index % 4) * 0.095, 1.0)
	telegraph.life = TELEGRAPH_LEAD
	telegraph.maximum_life = TELEGRAPH_LEAD
	_telegraphs.append(telegraph)


func _spawn_note(beat_index: int) -> void:
	var speed_multiplier: float = float(_level_data.get("speed_multiplier", 1.0))
	if _mode == "rush":
		var progress: float = clampf(_elapsed / _rush_duration, 0.0, 1.0)
		speed_multiplier *= lerpf(1.0, 1.5, progress)
	var base_speed: float = (98.0 + minf(_elapsed * 3.8, 100.0)) * speed_multiplier * _note_speed
	var is_double: bool = _is_double_note(beat_index)
	var count: int = 2 if is_double else 1
	for offset: int in range(count):
		var note: Note = Note.new()
		var angle: float = fmod(float(beat_index) * 2.399963 + float(beat_index) * _beat_interval * 0.23 + float(offset) * PI, TAU)
		note.position = _core_position() + Vector2(cos(angle), sin(angle)) * _spawn_radius()
		note.speed = base_speed
		note.is_long = _is_long_note(beat_index) and offset == 0
		note.is_bomb = _is_bomb_note(beat_index)
		note.pattern = _pattern_for(beat_index)
		note.base_angle = angle
		note.hits_remaining = LONG_NOTE_HITS if note.is_long else 1
		note.hue = fmod(0.52 + float(beat_index % 4) * 0.095, 1.0)
		note.spawn_beat = beat_index
		_notes.append(note)
	_spawn_index += 1


func _is_double_note(note_index: int) -> bool:
	if LevelState.selected_level_id == 0:
		return false
	var double_every: int = int(_level_data.get("double_every", 0))
	return double_every > 0 and note_index > 0 and note_index % double_every == 0


func _is_bomb_note(note_index: int) -> bool:
	if LevelState.selected_level_id == 0:
		return false
	var bomb_every: int = int(_level_data.get("bomb_every", 0))
	return bomb_every > 0 and note_index > 0 and note_index % bomb_every == 0


func _pattern_for(note_index: int) -> String:
	if LevelState.selected_level_id == 0:
		return "straight"
	var pattern: String = String(_level_data.get("note_pattern", "straight"))
	if pattern == "random" and note_index > 0:
		var options: Array[String] = ["straight", "zigzag", "spiral"]
		return options[note_index % options.size()]
	return pattern


func _is_long_note(note_index: int) -> bool:
	if LevelState.selected_level_id == 0:
		return LevelState.is_custom_long_note(note_index)
	var long_every: int = int(_level_data.get("long_every", 0))
	return long_every > 0 and note_index > 0 and note_index % long_every == 0


func _update_telegraphs(delta: float) -> void:
	for index: int in range(_telegraphs.size() - 1, -1, -1):
		var telegraph: Telegraph = _telegraphs[index]
		telegraph.life -= delta
		if telegraph.life <= 0.0:
			_telegraphs.remove_at(index)


func _update_notes(delta: float) -> void:
	var core_position: Vector2 = _core_position()
	var start_distance: float = _spawn_radius()
	for index: int in range(_notes.size() - 1, -1, -1):
		var note: Note = _notes[index]
		var distance_to_core: float = note.position.distance_to(core_position)
		var proximity: float = clampf(1.0 - distance_to_core / start_distance, 0.0, 1.0)
		var travel_speed: float = note.speed * (1.0 + proximity * 1.9)
		if note.pattern == "zigzag":
			var wobble: float = sin(note.phase * 3.0) * 40.0 * proximity
			var side: Vector2 = Vector2(-(core_position - note.position).normalized().y, (core_position - note.position).normalized().x)
			note.position = note.position.move_toward(core_position, travel_speed * delta) + side * wobble * delta
		elif note.pattern == "spiral":
			var spiral_angle: float = note.phase * 2.0
			var tangent: Vector2 = Vector2(cos(spiral_angle), sin(spiral_angle))
			note.position = note.position.move_toward(core_position, travel_speed * delta) + tangent * travel_speed * 0.6 * delta
		else:
			note.position = note.position.move_toward(core_position, travel_speed * delta)
		note.phase += delta * (2.0 + proximity * 5.0)
		if proximity > 0.5:
			note.trail.append(note.position)
			if note.trail.size() > 6:
				note.trail.remove_at(0)
			var trail: NoteTrail = NoteTrail.new()
			trail.positions = note.trail.duplicate()
			trail.color = Color.from_hsv(note.hue, 0.72, 1.0)
			trail.life = 0.12
			trail.maximum_life = 0.12
			_note_trails.append(trail)
		if note.position.distance_to(core_position) <= CORE_RADIUS + 8.0:
			var damage: int = 30 if note.is_bomb else (12 if note.is_long else 7)
			if not _practice_mode:
				_core_health = maxi(_core_health - damage, 0)
			_combo = 0
			_combo_pulse = 0.0
			_miss_count += 1
			_show_score_pop(0, note.position, Color(1.0, 0.32, 0.48), "COMBO BREAK")
			_show_grade(Localization.text("miss"), Color(1.0, 0.32, 0.48))
			_core_impact(note.position)
			_notes.remove_at(index)
			if not _practice_mode and _core_health <= 0:
				_game_over = true


func _update_feedback(delta: float) -> void:
	for index: int in range(_slashes.size() - 1, -1, -1):
		var slash: SlashTrail = _slashes[index]
		slash.life -= delta
		if slash.life <= 0.0:
			_slashes.remove_at(index)
	for index: int in range(_sparks.size() - 1, -1, -1):
		var spark: Spark = _sparks[index]
		spark.position += spark.velocity * delta
		spark.velocity *= maxf(1.0 - delta * 5.0, 0.0)
		spark.life -= delta
		if spark.life <= 0.0:
			_sparks.remove_at(index)
	_hit_flash = maxf(_hit_flash - delta, 0.0)
	_screen_shake = maxf(_screen_shake - delta, 0.0)
	_last_grade_life = maxf(_last_grade_life - delta, 0.0)
	_combo_pulse = maxf(_combo_pulse - delta * 2.6, 0.0)
	_combo_pop_life = maxf(_combo_pop_life - delta, 0.0)
	_score_pop_life = maxf(_score_pop_life - delta, 0.0)
	for index: int in range(_note_trails.size() - 1, -1, -1):
		var trail: NoteTrail = _note_trails[index]
		trail.life -= delta
		if trail.life <= 0.0:
			_note_trails.remove_at(index)
	_update_achievements(delta)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		if _level_complete or _game_over:
			ScreenTransition.transition_to(LEVELS_MENU_PATH)
		else:
			var pause_menu: Node = get_tree().get_first_node_in_group("pause_menu")
			if pause_menu != null and pause_menu.has_method("_set_paused"):
				pause_menu.call("_set_paused", not get_tree().paused)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		var mouse_button: InputEventMouseButton = event
		if not mouse_button.is_action(&"slice"):
			return
		if mouse_button.pressed:
			if _game_over:
				var click_pos: Vector2 = mouse_button.position
				if _game_over_retry_rect.has_point(click_pos):
					get_tree().paused = false
					get_tree().reload_current_scene()
					get_viewport().set_input_as_handled()
					return
				if _game_over_quit_rect.has_point(click_pos):
					ScreenTransition.transition_to(LEVELS_MENU_PATH)
					get_viewport().set_input_as_handled()
					return
			_handle_press(mouse_button.position)
		else:
			_dragging = false
	elif event is InputEventMouseMotion and _dragging and not _game_over and not _level_complete:
		var mouse_motion: InputEventMouseMotion = event
		_handle_drag(mouse_motion.position)
	elif event is InputEventScreenTouch:
		var screen_touch: InputEventScreenTouch = event
		if screen_touch.pressed:
			if not _dragging:
				_active_touch_index = screen_touch.index
				_handle_press(screen_touch.position)
		elif screen_touch.index == _active_touch_index:
			_dragging = false
			_active_touch_index = -1
	elif event is InputEventScreenDrag and _dragging and not _game_over and not _level_complete:
		var screen_drag: InputEventScreenDrag = event
		if screen_drag.index == _active_touch_index:
			_handle_drag(screen_drag.position)
	elif event is InputEventJoypadMotion and not _game_over and not _level_complete:
		var joy_motion: InputEventJoypadMotion = event
		if joy_motion.axis == 0:
			_gamepad_cursor.x += joy_motion.axis_value * 12.0
		elif joy_motion.axis == 1:
			_gamepad_cursor.y += joy_motion.axis_value * 12.0
		_gamepad_cursor = _gamepad_cursor.clamp(Vector2.ZERO, size)
		if _gamepad_dragging:
			_handle_drag(_gamepad_cursor)
	elif event is InputEventJoypadButton and not _game_over and not _level_complete:
		var joy_button: InputEventJoypadButton = event
		if joy_button.is_action(&"slice"):
			if joy_button.pressed and not _gamepad_dragging:
				_gamepad_dragging = true
				_drag_stroke_id += 1
				_gamepad_last_position = _gamepad_cursor
				_handle_press(_gamepad_cursor)
			elif not joy_button.pressed and _gamepad_dragging:
				_gamepad_dragging = false


func _handle_press(position: Vector2) -> void:
	if _game_over:
		if _game_over_retry_rect.has_point(position):
			get_tree().paused = false
			get_tree().reload_current_scene()
			return
		if _game_over_quit_rect.has_point(position):
			ScreenTransition.transition_to(LEVELS_MENU_PATH)
			return
		ScreenTransition.transition_to(LEVELS_MENU_PATH)
		return
	if _level_complete:
		ScreenTransition.transition_to(LEVELS_MENU_PATH)
		return
	_dragging = true
	_drag_stroke_id += 1
	_last_drag_position = position


func _handle_drag(position: Vector2) -> void:
	var threshold: float = 4.0 / _touch_sensitivity
	if position.distance_to(_last_drag_position) >= threshold:
		_slice_between(_last_drag_position, position)
		_last_drag_position = position


func _slice_between(start: Vector2, finish: Vector2) -> void:
	var trail: SlashTrail = SlashTrail.new()
	trail.start = start
	trail.finish = finish
	_slashes.append(trail)
	if _sfx_slice != null:
		_sfx_slice.play()
	for index: int in range(_notes.size() - 1, -1, -1):
		var note: Note = _notes[index]
		if not _slice_hits_note(note, start, finish):
			continue
		if note.is_long and note.last_sliced_stroke == _drag_stroke_id:
			continue
		if note.is_bomb:
			# Slicing a bomb detonates it: heavy core damage, no score.
			if not _practice_mode:
				_core_health = maxi(_core_health - 30, 0)
			_combo = 0
			_combo_pulse = 0.0
			_miss_count += 1
			_show_grade(Localization.text("miss"), Color(1.0, 0.32, 0.48))
			_show_score_pop(0, note.position, Color(1.0, 0.32, 0.48), "BOMB!")
			_core_impact(note.position)
			_slice_burst(note.position, Color(1.0, 0.4, 0.2), 24)
			_notes.remove_at(index)
			if not _practice_mode and _core_health <= 0:
				_game_over = true
			continue
		if note.is_long:
			note.last_sliced_stroke = _drag_stroke_id
		note.hits_remaining -= 1
		var grade: String = _grade_current_slice()
		# Precision mode: only PERFECT slices count. A Good slice is a failure.
		if _mode == "precision" and grade != Localization.text("perfect"):
			if not _practice_mode:
				_core_health = maxi(_core_health - 7, 0)
			_combo = 0
			_combo_pulse = 0.0
			_miss_count += 1
			_show_grade(Localization.text("miss"), Color(1.0, 0.32, 0.48))
			_core_impact(note.position)
			_notes.remove_at(index)
			if not _practice_mode and _core_health <= 0:
				_game_over = true
			continue
		var hit_score: int = 175 if grade == Localization.text("perfect") else 100
		# Grade-based screen shake: Perfect subtle, Good medium
		var shake_amount: float = 0.08 if grade == Localization.text("perfect") else 0.14
		_screen_shake = maxf(_screen_shake, shake_amount * _screen_shake_intensity)
		if note.hits_remaining <= 0:
			var combo_bonus: int = _combo * 10
			var total_score: int = hit_score + combo_bonus
			_score += total_score
			_combo += 1
			_max_combo = maxi(_max_combo, _combo)
			_combo_pulse = 1.0
			_show_score_pop(total_score, note.position, Color(0.95, 0.98, 1.0), "")
			# Grade-colored burst: Perfect = cyan/white, Good = blue
			var burst_color: Color = Color(0.95, 1.0, 1.0) if grade == Localization.text("perfect") else Color(0.62, 0.82, 1.0)
			_slice_burst(note.position, burst_color, 16)
			if _sfx_hit != null:
				_pan_sfx(note.position)
				_sfx_hit.play()
			_notes.remove_at(index)
			_check_combo_pop()
		else:
			_score += 35
			_combo += 1
			_max_combo = maxi(_max_combo, _combo)
			_combo_pulse = 1.0
			_show_score_pop(35, note.position, Color(0.78, 0.9, 1.0), "CHAIN")
			_slice_burst(note.position, Color(0.62, 0.82, 1.0), 8)
			_check_combo_pop()
		_hit_flash = 0.10 * _hit_flash_intensity
		_vibrate(18)


func _slice_hits_note(note: Note, start: Vector2, finish: Vector2) -> bool:
	if not note.is_long:
		return _distance_to_segment(note.position, start, finish) <= NOTE_RADIUS + 7.0
	var approach_direction: Vector2 = (_core_position() - note.position).normalized()
	if approach_direction.length_squared() <= 0.001:
		approach_direction = Vector2.RIGHT
	var side_direction: Vector2 = Vector2(-approach_direction.y, approach_direction.x)
	var bar_start: Vector2 = note.position - side_direction * 58.0
	var bar_finish: Vector2 = note.position + side_direction * 58.0
	var intersection: Variant = Geometry2D.segment_intersects_segment(start, finish, bar_start, bar_finish)
	if intersection != null:
		return true
	var nearest_distance: float = minf(
		minf(_distance_to_segment(bar_start, start, finish), _distance_to_segment(bar_finish, start, finish)),
		minf(_distance_to_segment(start, bar_start, bar_finish), _distance_to_segment(finish, bar_start, bar_finish))
	)
	return nearest_distance <= 22.0


func _grade_current_slice() -> String:
	var beat_phase: float = fmod(_beat_clock + _timing_offset_seconds, _beat_interval)
	var timing_error: float = minf(beat_phase, _beat_interval - beat_phase)
	var perfect_window: float = PERFECT_WINDOW + _precision_leniency * 0.03
	if timing_error <= perfect_window:
		_perfect_count += 1
		_show_grade(Localization.text("perfect"), Color(0.82, 1.0, 0.96))
		return Localization.text("perfect")
	_good_count += 1
	_show_grade(Localization.text("good"), Color(0.62, 0.82, 1.0))
	return Localization.text("good")


func _show_grade(grade: String, color: Color) -> void:
	_last_grade = grade
	_last_grade_life = 0.62
	_hit_flash = maxf(_hit_flash, 0.08)


func _show_score_pop(value: int, position: Vector2, color: Color, caption: String) -> void:
	_score_pop_value = value
	_score_pop_position = position
	_score_pop_life = 0.72
	_score_pop_max_life = 0.72
	_score_pop_color = color
	if not caption.is_empty():
		_last_grade = caption
		_last_grade_life = 0.52


func _check_combo_pop() -> void:
	var thresholds: Array[int] = [10, 25, 50, 100]
	for threshold: int in thresholds:
		if _combo == threshold:
			_combo_pop_value = threshold
			_combo_pop_life = 0.8
			_screen_shake = maxf(_screen_shake, 0.3 * _screen_shake_intensity)
			_hit_flash = maxf(_hit_flash, 0.15 * _hit_flash_intensity)
			break


func _slice_burst(origin: Vector2, color: Color, amount: int) -> void:
	for spark_index: int in range(amount):
		var spark: Spark = Spark.new()
		var angle: float = TAU * float(spark_index) / float(amount) + _elapsed * 3.0
		spark.position = origin
		spark.velocity = Vector2(cos(angle), sin(angle)) * (70.0 + float(spark_index % 3) * 32.0)
		spark.color = color
		spark.life = 0.24
		spark.maximum_life = 0.24
		_sparks.append(spark)


func _core_impact(origin: Vector2) -> void:
	_screen_shake = 0.22 * _screen_shake_intensity if not _reduced_motion else 0.06
	_hit_flash = 0.42 * _hit_flash_intensity
	_slice_burst(origin, Color(1.0, 0.28, 0.40), 18)
	_vibrate(60)
	if _sfx_miss != null:
		_pan_sfx(origin)
		_sfx_miss.play()


func _vibrate(duration_ms: int) -> void:
	if _haptics and _is_mobile_platform():
		Input.vibrate_handheld(duration_ms)


func _pan_sfx(position: Vector2) -> void:
	var center: Vector2 = _core_position()
	var dx: float = position.x - center.x
	var half_width: float = size.x * 0.5
	var pan: float = clampf(dx / half_width, -1.0, 1.0)
	var left: float = clampf(1.0 - pan, 0.0, 1.0)
	var right: float = clampf(1.0 + pan, 0.0, 1.0)
	if _sfx_hit != null and _sfx_hit is AudioStreamPlayer2D:
		_sfx_hit.position = position
	if _sfx_miss != null and _sfx_miss is AudioStreamPlayer2D:
		_sfx_miss.position = position


# â”€â”€ Replay / ghost system â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

func _record_replay_frame() -> void:
	var frame: ReplayFrame = ReplayFrame.new()
	frame.time = _elapsed
	for slash: SlashTrail in _slashes:
		frame.slashes.append({"start": slash.start, "finish": slash.finish, "life": slash.life})
	_replay_record_frames.append(frame)


func _start_replay_recording() -> void:
	_replay_recording = true
	_replay_record_frames = []


func _stop_replay_recording() -> void:
	_replay_recording = false


func _save_replay() -> void:
	if _replay_record_frames.is_empty():
		return
	var profile: Node = get_tree().root.get_node_or_null("SaveManager")
	if profile == null:
		return
	var key: String = "nebula_replay_level_%d" % LevelState.selected_level_id
	var data: Array[Dictionary] = []
	for frame: ReplayFrame in _replay_record_frames:
		data.append({"time": frame.time, "slashes": frame.slashes})
	var meta: Dictionary = {
		"score": _score,
		"stars": _calculate_stars(),
		"perfect": _perfect_count,
		"good": _good_count,
		"miss": _miss_count,
		"combo": _max_combo,
		"level_id": LevelState.selected_level_id
	}
	profile.call("set_value", key, data)
	profile.call("set_value", key + "_meta", meta)
	profile.call("save")


func _load_replay() -> Array[ReplayFrame]:
	var profile: Node = get_tree().root.get_node_or_null("SaveManager")
	if profile == null:
		return []
	var key: String = "nebula_replay_level_%d" % LevelState.selected_level_id
	var raw: Variant = profile.call("get_value", key, [])
	var frames: Array[ReplayFrame] = []
	if raw is Array:
		for entry: Dictionary in raw:
			var frame: ReplayFrame = ReplayFrame.new()
			frame.time = float(entry.get("time", 0.0))
			frame.slashes = entry.get("slashes", [])
			frames.append(frame)
	return frames


func _start_replay_playback() -> void:
	_replay_frames = _load_replay()
	if _replay_frames.is_empty():
		return
	_is_replaying = true
	_replay_frame_index = 0
	_replay_start_time = _elapsed
	_notes.clear()
	_telegraphs.clear()
	_slashes.clear()
	_sparks.clear()
	_combo = 0
	_score = 0


func _stop_replay_playback() -> void:
	_is_replaying = false
	_replay_frames = []
	_replay_frame_index = 0
	ScreenTransition.transition_to(LEVELS_MENU_PATH)


func _update_replay_playback(delta: float) -> void:
	if _replay_frame_index >= _replay_frames.size():
		_stop_replay_playback()
		return
	var target_time: float = _elapsed - _replay_start_time
	while _replay_frame_index < _replay_frames.size() and _replay_frames[_replay_frame_index].time <= target_time:
		var frame: ReplayFrame = _replay_frames[_replay_frame_index]
		for slash_data: Dictionary in frame.slashes:
			var ghost: SlashTrail = SlashTrail.new()
			ghost.start = slash_data.get("start", Vector2.ZERO)
			ghost.finish = slash_data.get("finish", Vector2.ZERO)
			ghost.life = 1.0
			_slashes.append(ghost)
		_replay_frame_index += 1
	for index: int in range(_slashes.size() - 1, -1, -1):
		_slashes[index].life -= delta * 0.5
		if _slashes[index].life <= 0.0:
			_slashes.remove_at(index)


func _finish_level() -> void:
	if _level_complete or _game_over:
		return
	_level_complete = true
	var stars: int = _calculate_stars()
	if _mode == "":
		# Standard levels persist records and replays; gamemodes are standalone.
		LevelState.record_completion(LevelState.selected_level_id, _score, stars)
		_start_replay_recording() # ensure recorder state is consistent if never started
		_stop_replay_recording()
		_save_replay()
	else:
		# Gamemodes persist only their best score/combo, not replays or stars.
		var profile: Node = get_tree().root.get_node_or_null("SaveManager")
		if profile != null:
			profile.call("record_gamemode", _mode, _score, _max_combo)
	_check_achievements()
	_vibrate(42)


func _unlock_achievement(key: String) -> void:
	if _achievements.has(key) and bool(_achievements[key].get("unlocked", false)):
		return
	var def: Dictionary = ACHIEVEMENTS.get(key, {})
	var entry: Dictionary = {"unlocked": true, "name": String(def.get("name", key)), "desc": String(def.get("desc", ""))}
	_achievements[key] = entry
	_achievement_notifications.append(entry)
	_save_achievements()


func _check_achievements() -> void:
	# First slice: complete any level.
	_unlock_achievement("first_slice")

	# Perfect run: no misses on this level.
	if _miss_count == 0:
		_unlock_achievement("perfect_run")

	# Combo master: max combo reached threshold.
	if _max_combo >= 100:
		_unlock_achievement("combo_master")

	# Centurion: score threshold.
	if _score >= 100000:
		_unlock_achievement("centurion")

	# Three-star all: all built-in levels have 3 stars.
	var all_three_star: bool = true
	for level_id: int in range(1, LevelState.BUILT_IN_LEVELS.size() + 1):
		if LevelState.best_stars(level_id) < 3:
			all_three_star = false
			break
	if all_three_star:
		_unlock_achievement("three_star_all")

	# Mode-specific achievements.
	if _mode == "zen" and _max_combo >= 500:
		_unlock_achievement("zen_500")
	if _mode == "rush" and _score >= 90000:
		_unlock_achievement("rush_90k")
	if _mode == "precision" and _miss_count == 0 and _spawn_index > 0:
		_unlock_achievement("precision_flawless")


func _soft_restart() -> void:
	# Reset all gameplay state without reloading the scene.
	_game_over = false
	_level_complete = false
	_core_health = MAX_CORE_HEALTH
	_score = 0
	_combo = 0
	_max_combo = 0
	_elapsed = 0.0
	_beat_clock = 0.0
	_next_spawn_beat = 0
	_spawn_index = 0
	_spawn_countdown = _beat_interval
	_perfect_count = 0
	_good_count = 0
	_miss_count = 0
	_last_grade = ""
	_last_grade_life = 0.0
	_combo_pulse = 0.0
	_hit_flash = 0.0
	_screen_shake = 0.0
	_combo_pop_life = 0.0
	_combo_pop_value = 0
	_score_pop_life = 0.0
	_dragging = false
	_active_touch_index = -1
	_notes.clear()
	_slashes.clear()
	_telegraphs.clear()
	_sparks.clear()
	_note_trails.clear()
	_start_replay_recording()
	queue_redraw()


func _calculate_stars() -> int:
	var health_ratio: float = float(_core_health) / float(MAX_CORE_HEALTH)
	if health_ratio >= 0.80 and _miss_count <= 2:
		return 3
	if health_ratio >= 0.45:
		return 2
	return 1


func _calculate_grade() -> String:
	var total_attempts: int = _perfect_count + _good_count + _miss_count
	if total_attempts <= 0:
		return "N/A"
	var accuracy: float = float(_perfect_count + _good_count) / float(total_attempts) * 100.0
	if accuracy >= 95.0 and _miss_count == 0:
		return "S"
	if accuracy >= 90.0:
		return "A"
	if accuracy >= 80.0:
		return "B"
	if accuracy >= 70.0:
		return "C"
	if accuracy >= 60.0:
		return "D"
	return "F"


func _distance_to_segment(point: Vector2, start: Vector2, finish: Vector2) -> float:
	var segment: Vector2 = finish - start
	var length_squared: float = segment.length_squared()
	if length_squared <= 0.001:
		return point.distance_to(start)
	var interpolation: float = clampf((point - start).dot(segment) / length_squared, 0.0, 1.0)
	return point.distance_to(start + segment * interpolation)


func _is_mobile_platform() -> bool:
	return OS.has_feature("mobile")


func refresh_localization() -> void:
	queue_redraw()


func _core_position() -> Vector2:
	return size * 0.5


func _spawn_radius() -> float:
	var short_side: float = minf(size.x, size.y)
	return maxf(short_side * 0.42, CORE_RADIUS + NOTE_RADIUS + 54.0)


func _draw() -> void:
	var viewport_size: Vector2 = size
	var center: Vector2 = _core_position()
	var arena_radius: float = minf(viewport_size.x, viewport_size.y) * 0.45
	draw_rect(Rect2(Vector2.ZERO, viewport_size), Color("091225"))
	if _beat_guides:
		for ring_index: int in range(4, 0, -1):
			var ring_radius: float = arena_radius * float(ring_index) / 4.0
			var ring_color: Color = Color(0.13, 0.45, 0.72, 0.05 + float(ring_index) * 0.018)
			draw_arc(center, ring_radius, 0.0, TAU, 96, ring_color, 1.5, true)
		for spoke_index: int in range(8):
			var rotation_speed: float = 0.0 if _reduced_motion else _elapsed * 0.05
			var angle: float = TAU * float(spoke_index) / 8.0 + rotation_speed
			draw_line(center, center + Vector2(cos(angle), sin(angle)) * arena_radius, Color(0.18, 0.5, 0.78, 0.10), 1.0, true)
	_draw_telegraphs()
	_draw_notes(center)
	_draw_sparks()
	_draw_note_trails()
	_draw_waveform(center)
	_draw_core(center + _shake_offset())
	_draw_slashes()
	_draw_gamepad_cursor()
	_draw_hud(viewport_size)
	_draw_achievements(viewport_size)


func _shake_offset() -> Vector2:
	if _screen_shake <= 0.0 or _reduced_motion:
		return Vector2.ZERO
	return Vector2(sin(_elapsed * 83.0), cos(_elapsed * 109.0)) * _screen_shake * 18.0


func _update_achievements(delta: float) -> void:
	for index: int in range(_achievement_notifications.size() - 1, -1, -1):
		var notif: Dictionary = _achievement_notifications[index]
		notif["life"] = float(notif.get("life", 2.0)) - delta
		if float(notif.get("life", 0.0)) <= 0.0:
			_achievement_notifications.remove_at(index)


func _draw_achievements(viewport_size: Vector2) -> void:
	var font: Font = ThemeDB.fallback_font
	var y_offset: float = viewport_size.y * 0.15
	for notif: Dictionary in _achievement_notifications:
		var life: float = float(notif.get("life", 0.0))
		var alpha: float = clampf(life / 2.0, 0.0, 1.0)
		var name: String = String(notif.get("name", "Achievement"))
		var desc: String = String(notif.get("desc", ""))
		var title_text: String = "ACHIEVEMENT UNLOCKED: " + name
		var title_width: float = font.get_string_size(title_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 24).x
		var desc_width: float = font.get_string_size(desc, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 16).x
		var box_width: float = max(title_width, desc_width) + 40.0
		var box_rect: Rect2 = Rect2((viewport_size.x - box_width) * 0.5, y_offset, box_width, 60.0)
		draw_rect(box_rect, Color(0.05, 0.08, 0.16, 0.9 * alpha))
		draw_rect(box_rect, Color(1.0, 0.82, 0.30, 0.8 * alpha), false, 2.0)
		draw_string(font, Vector2(box_rect.position.x + 20.0, box_rect.position.y + 18.0), title_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 20, Color(1.0, 0.82, 0.30, alpha))
		draw_string(font, Vector2(box_rect.position.x + 20.0, box_rect.position.y + 40.0), desc, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 14, Color(0.9, 0.95, 1.0, alpha))
		y_offset += 70.0


func _draw_telegraphs() -> void:
	var telegraph_glow_intensity: float = 2.0
	for telegraph: Telegraph in _telegraphs:
		var alpha: float = clampf(1.0 - telegraph.life / telegraph.maximum_life, 0.0, 1.0) * 0.62
		var color: Color = Color.from_hsv(telegraph.hue, 0.48, 1.0, alpha)
		var hdr_color: Color = Color(color.r * telegraph_glow_intensity, color.g * telegraph_glow_intensity, color.b * telegraph_glow_intensity, alpha)
		if telegraph.is_bomb:
			var bomb_alpha: float = alpha
			draw_arc(telegraph.position, NOTE_RADIUS + 12.0, 0.0, TAU, 24, Color(1.0, 0.3, 0.15, bomb_alpha), 3.0, true)
			draw_circle(telegraph.position, 6.0, Color(1.0, 0.4, 0.2, bomb_alpha))
		elif telegraph.is_long:
			draw_rect(Rect2(telegraph.position - Vector2(45.0, 11.0), Vector2(90.0, 22.0)), hdr_color, false, 2.0)
		else:
			draw_arc(telegraph.position, NOTE_RADIUS + 12.0, 0.0, TAU, 24, hdr_color, 2.0, true)


func _draw_notes(center: Vector2) -> void:
	var note_glow_intensity: float = 2.5
	for note: Note in _notes:
		var approach_direction: Vector2 = (center - note.position).normalized()
		var side_direction: Vector2 = Vector2(-approach_direction.y, approach_direction.x)
		var pulse: float = 1.0 if _reduced_motion else 1.0 + sin(note.phase * 5.0) * 0.08
		var note_color: Color = Color.from_hsv(note.hue, 0.72, 1.0)
		var outline_color: Color = Color.from_hsv(note.hue, 0.35, 1.0, 0.45)
		var hdr_note_color: Color = Color(note_color.r * note_glow_intensity, note_color.g * note_glow_intensity, note_color.b * note_glow_intensity, note_color.a)
		if note.is_bomb:
			var radius: float = NOTE_RADIUS * pulse
			var bomb_color: Color = Color(1.0, 0.35, 0.15)
			var hdr_bomb: Color = Color(bomb_color.r * note_glow_intensity, bomb_color.g * note_glow_intensity, bomb_color.b * note_glow_intensity, 1.0)
			var spikes: PackedVector2Array = PackedVector2Array()
			for spike_index: int in range(12):
				var spike_angle: float = TAU * float(spike_index) / 12.0 + note.phase
				var spike_r: float = radius * (1.3 if spike_index % 2 == 0 else 0.7)
				spikes.append(note.position + Vector2(cos(spike_angle), sin(spike_angle)) * spike_r)
			draw_colored_polygon(spikes, hdr_bomb)
			draw_polyline(spikes + PackedVector2Array([spikes[0]]), Color.WHITE, 2.5, true)
			draw_circle(note.position, radius * 0.45, Color(0.03, 0.08, 0.16, 0.9))
			draw_circle(note.position, radius * 0.2, Color(1.0, 0.8, 0.2))
		elif note.is_long:
			var half_length: float = 58.0
			var half_width: float = 15.0
			var long_points: PackedVector2Array = PackedVector2Array([note.position - side_direction * half_length - approach_direction * half_width, note.position + side_direction * half_length - approach_direction * half_width, note.position + side_direction * half_length + approach_direction * half_width, note.position - side_direction * half_length + approach_direction * half_width])
			draw_colored_polygon(long_points, Color(hdr_note_color, 0.78))
			draw_polyline(long_points + PackedVector2Array([long_points[0]]), outline_color, 3.0, true)
			var progress_ratio: float = 1.0 - float(note.hits_remaining) / float(LONG_NOTE_HITS)
			draw_rect(Rect2(note.position - side_direction * 42.0 - approach_direction * 4.0, side_direction * 84.0 + approach_direction * 8.0), Color(0.03, 0.08, 0.16, 0.8))
			draw_rect(Rect2(note.position - side_direction * 42.0 - approach_direction * 4.0, side_direction * (84.0 * progress_ratio) + approach_direction * 8.0), Color.WHITE)
			for segment_index: int in range(LONG_NOTE_HITS):
				var marker_t: float = (float(segment_index) + 0.5) / float(LONG_NOTE_HITS) - 0.5
				var marker: Vector2 = note.position + side_direction * marker_t * half_length * 2.0
				var marker_color: Color = Color.WHITE if segment_index < note.hits_remaining else Color(note_color, 0.22)
				draw_circle(marker, 4.0, marker_color)
		else:
			var radius: float = NOTE_RADIUS * pulse
			if _color_safe:
				var triangle: PackedVector2Array = PackedVector2Array([note.position + Vector2(0.0, -radius), note.position + Vector2(radius * 0.86, radius * 0.72), note.position + Vector2(-radius * 0.86, radius * 0.72)])
				draw_colored_polygon(triangle, hdr_note_color)
				draw_polyline(triangle + PackedVector2Array([triangle[0]]), Color.WHITE, 2.5, true)
			else:
				var diamond: PackedVector2Array = PackedVector2Array([note.position + Vector2(0.0, -radius), note.position + Vector2(radius, 0.0), note.position + Vector2(0.0, radius), note.position + Vector2(-radius, 0.0)])
				draw_colored_polygon(diamond, hdr_note_color)
				draw_polyline(diamond + PackedVector2Array([diamond[0]]), Color.WHITE, 2.0, true)
			draw_circle(note.position, 5.0, Color(0.03, 0.08, 0.16, 0.78))


func _draw_sparks() -> void:
	var spark_glow_intensity: float = 3.0
	for spark: Spark in _sparks:
		var alpha: float = clampf(spark.life / spark.maximum_life, 0.0, 1.0)
		var hdr_color: Color = Color(spark.color.r * spark_glow_intensity, spark.color.g * spark_glow_intensity, spark.color.b * spark_glow_intensity, alpha)
		draw_circle(spark.position, 2.5 + alpha * 2.5, hdr_color)


func _draw_note_trails() -> void:
	var trail_glow_intensity: float = 2.0
	for trail: NoteTrail in _note_trails:
		var alpha: float = clampf(trail.life / trail.maximum_life, 0.0, 1.0)
		var hdr_color: Color = Color(trail.color.r * trail_glow_intensity, trail.color.g * trail_glow_intensity, trail.color.b * trail_glow_intensity, alpha * 0.6)
		if trail.positions.size() >= 2:
			draw_polyline(trail.positions, hdr_color, 2.0 * alpha + 1.0, false)


func _draw_waveform(center: Vector2) -> void:
	if _music_track == null or not _music_track.playing:
		return
	var beat_phase: float = fmod(_beat_clock, _beat_interval) / _beat_interval
	var waveform_radius: float = CORE_RADIUS + 40.0 + sin(_elapsed * 6.0) * 4.0
	var waveform_color: Color = Color(0.3, 0.6, 1.0, 0.35)
	var waveform_glow_intensity: float = 2.0
	var hdr_waveform_color: Color = Color(waveform_color.r * waveform_glow_intensity, waveform_color.g * waveform_glow_intensity, waveform_color.b * waveform_glow_intensity, waveform_color.a)
	var segment_count: int = 64
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in range(segment_count + 1):
		var angle: float = TAU * float(i) / float(segment_count)
		var sample: float = sin(angle * 8.0 + _elapsed * 10.0) * 0.5 + 0.5
		var beat_boost: float = pow(1.0 - abs(beat_phase - 0.5) * 2.0, 2.0) * 6.0
		var r: float = waveform_radius + sample * 12.0 + beat_boost
		points.append(center + Vector2(cos(angle), sin(angle)) * r)
	draw_polyline(points, hdr_waveform_color, 2.0, true)


func _draw_core(center: Vector2) -> void:
	var damage_ratio: float = 1.0 - float(_core_health) / float(MAX_CORE_HEALTH)
	var beat_phase: float = fmod(_beat_clock, _beat_interval) / _beat_interval
	var beat_pulse: float = pow(1.0 - beat_phase, 3.2)
	var ambient_pulse: float = 0.0 if _reduced_motion else (sin(_elapsed * 3.0) + 1.0) * 0.5
	var pulse_amount: float = beat_pulse * 7.0 + ambient_pulse * 2.5 + _hit_flash * 12.0
	var core_color: Color = Color(0.12 + damage_ratio * 0.72, 0.82 - damage_ratio * 0.48, 1.0)
	var hot_color: Color = Color(0.94 + damage_ratio * 0.06, 0.99 - damage_ratio * 0.38, 1.0 - damage_ratio * 0.42)
	var rotation: float = 0.0 if _reduced_motion else _elapsed * 1.75

	# HDR glow intensity for bloom effect (values > 1.0 will bloom with WorldEnvironment)
	var glow_intensity: float = 3.0

	# Soft stacked halos create bloom glow using HDR colors.
	for glow_index: int in range(5, 0, -1):
		var glow_progress: float = float(glow_index) / 5.0
		var glow_radius: float = CORE_RADIUS + 18.0 + glow_progress * 48.0 + pulse_amount * glow_progress
		var glow_alpha: float = (0.018 + beat_pulse * 0.026 + _hit_flash * 0.05) * (1.0 - glow_progress * 0.72)
		var hdr_color: Color = Color(core_color.r * glow_intensity, core_color.g * glow_intensity, core_color.b * glow_intensity, glow_alpha)
		draw_circle(center, glow_radius, hdr_color)

	# Orbiting segmented rings with HDR glow.
	for ring_index: int in range(3):
		var ring_radius: float = CORE_RADIUS + 10.0 + float(ring_index) * 12.0 + pulse_amount * 0.24
		var ring_rotation: float = rotation * (1.0 if ring_index % 2 == 0 else -0.72) + float(ring_index) * 1.35
		var ring_span: float = TAU * (0.42 + beat_pulse * 0.12)
		var ring_color: Color = Color(core_color, 0.42 - float(ring_index) * 0.08 + _hit_flash * 0.22)
		var hdr_ring_color: Color = Color(ring_color.r * glow_intensity, ring_color.g * glow_intensity, ring_color.b * glow_intensity, ring_color.a)
		draw_arc(center, ring_radius, ring_rotation, ring_rotation + ring_span, 48, hdr_ring_color, 3.5 - float(ring_index) * 0.55, true)
		draw_arc(center, ring_radius, ring_rotation + PI, ring_rotation + PI + ring_span * 0.48, 32, Color(hot_color, 0.48), 2.0, true)

	draw_circle(center, CORE_RADIUS + 7.0 + pulse_amount * 0.14, Color(0.025, 0.10, 0.24, 0.96))
	var hdr_core_color: Color = Color(core_color.r * glow_intensity, core_color.g * glow_intensity, core_color.b * glow_intensity, 0.94)
	draw_circle(center, CORE_RADIUS + 1.0 + pulse_amount * 0.12, hdr_core_color)

	# Hit zone rings: narrowing visual cue for the perfect/good timing windows.
	if _beat_guides:
		var timing_error: float = minf(beat_phase, 1.0 - beat_phase)
		var perfect_ratio: float = PERFECT_WINDOW / _beat_interval
		var good_ratio: float = GOOD_WINDOW / _beat_interval
		var perfect_alpha: float = clampf(1.0 - timing_error / perfect_ratio, 0.0, 1.0)
		var good_alpha: float = clampf(1.0 - timing_error / good_ratio, 0.0, 1.0)
		var ring_pulse: float = 0.0 if _reduced_motion else sin(_elapsed * 8.0) * 0.5 + 0.5
		var perfect_radius: float = CORE_RADIUS + 10.0 + ring_pulse * 2.0
		var good_radius: float = CORE_RADIUS + 18.0 + ring_pulse * 3.0
		if perfect_alpha > 0.0:
			var hdr_perfect: Color = Color(0.82 * glow_intensity, 1.0 * glow_intensity, 0.96 * glow_intensity, perfect_alpha * 0.7)
			draw_arc(center, perfect_radius, 0.0, TAU, 64, hdr_perfect, 2.5, true)
		if good_alpha > 0.0:
			var hdr_good: Color = Color(0.62 * glow_intensity, 0.82 * glow_intensity, 1.0 * glow_intensity, good_alpha * 0.5)
			draw_arc(center, good_radius, 0.0, TAU, 64, hdr_good, 2.0, true)

	var shard_points: PackedVector2Array = PackedVector2Array()
	for shard_index: int in range(12):
		var shard_angle: float = TAU * float(shard_index) / 12.0 + rotation * 0.72
		var shard_radius: float = CORE_RADIUS * (0.56 + 0.12 * sin(rotation * 1.6 + float(shard_index)))
		shard_points.append(center + Vector2(cos(shard_angle), sin(shard_angle)) * shard_radius)
	draw_colored_polygon(shard_points, Color(0.20 + damage_ratio * 0.45, 0.88 - damage_ratio * 0.28, 1.0, 0.92))

	var inner_radius: float = CORE_RADIUS * (0.34 + beat_pulse * 0.055)
	var hdr_hot_color: Color = Color(hot_color.r * glow_intensity, hot_color.g * glow_intensity, hot_color.b * glow_intensity, 0.98)
	draw_circle(center, inner_radius, hdr_hot_color)
	draw_circle(center - Vector2(8.0, 10.0), inner_radius * 0.34, Color.WHITE)
	if _hit_flash > 0.0:
		draw_circle(center, CORE_RADIUS + 10.0 + _hit_flash * 18.0, Color(1.0, 0.24, 0.38, _hit_flash * 0.22), false, 2.5, true)


func _draw_slashes() -> void:
	var slash_glow_intensity: float = 2.5
	for slash: SlashTrail in _slashes:
		var alpha: float = clampf(slash.life / 0.16, 0.0, 1.0)
		var hdr_color: Color = Color(0.88 * slash_glow_intensity, 0.98 * slash_glow_intensity, 1.0 * slash_glow_intensity, alpha)
		draw_line(slash.start, slash.finish, hdr_color, 7.0 * alpha + 1.0, true)


func _draw_gamepad_cursor() -> void:
	var joy_count: int = Input.get_connected_joypads().size()
	if joy_count <= 0:
		return
	var alpha: float = 1.0 if _gamepad_dragging else 0.6
	var cursor_glow_intensity: float = 2.0
	var cursor_color: Color = Color(0.88 * cursor_glow_intensity, 0.98 * cursor_glow_intensity, 1.0 * cursor_glow_intensity, alpha)
	draw_circle(_gamepad_cursor, 14.0, cursor_color)
	draw_circle(_gamepad_cursor, 10.0, Color(0.03, 0.08, 0.16, 0.9), false, 2.0, true)
	draw_line(_gamepad_cursor + Vector2(-6.0, 0.0), _gamepad_cursor + Vector2(6.0, 0.0), cursor_color, 2.0, true)
	draw_line(_gamepad_cursor + Vector2(0.0, -6.0), _gamepad_cursor + Vector2(0.0, 6.0), cursor_color, 2.0, true)


func _draw_hud(viewport_size: Vector2) -> void:
	var font: Font = ThemeDB.fallback_font
	var health_ratio: float = float(_core_health) / float(MAX_CORE_HEALTH)
	var level_title: String = String(_level_data.get("title", "Tutorial 01 â€” First Slice"))
	draw_string(font, Vector2(32.0, 44.0), Localization.text("game_title"), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 26, Color(0.63, 0.9, 1.0))
	draw_string(font, Vector2(32.0, 68.0), level_title.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 14, Color(0.55, 0.72, 0.96))
	if _practice_mode:
		draw_string(font, Vector2(32.0, 82.0), Localization.text("practice_mode"), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 14, Color(1.0, 0.82, 0.30))
	draw_string(font, Vector2(32.0, 94.0), "%s  %06d" % [Localization.text("score"), _score], HORIZONTAL_ALIGNMENT_LEFT, -1.0, 19, Color(0.91, 0.96, 1.0))
	if _mode == "rush":
		var time_left: float = maxf(_rush_duration - _elapsed, 0.0)
		draw_string(font, Vector2(32.0, 119.0), "%s  %02ds" % [Localization.text("time_left"), int(ceil(time_left))], HORIZONTAL_ALIGNMENT_LEFT, -1.0, 16, Color(1.0, 0.82, 0.30))
	elif _target_notes >= 0:
		draw_string(font, Vector2(32.0, 119.0), "%s %02d / %02d" % [Localization.text("beat"), mini(_spawn_index, _target_notes), _target_notes], HORIZONTAL_ALIGNMENT_LEFT, -1.0, 16, Color(0.6, 0.76, 0.96))
	else:
		draw_string(font, Vector2(32.0, 119.0), "%s %02d" % [Localization.text("beat"), _spawn_index], HORIZONTAL_ALIGNMENT_LEFT, -1.0, 16, Color(0.6, 0.76, 0.96))
	if _combo > 1:
		var multiplier: int = 1 + _combo / 10
		var combo_scale: float = 1.0 + minf(float(_combo) * 0.015, 0.28) + _combo_pulse * 0.16
		var combo_color: Color = Color(1.0, 0.56, 0.94)
		if multiplier >= 3:
			combo_color = Color(1.0, 0.82, 0.30)
		elif multiplier == 2:
			combo_color = Color(0.54, 0.88, 1.0)
		draw_string(font, Vector2(32.0, 148.0), "%d %s" % [_combo, Localization.text("combo")], HORIZONTAL_ALIGNMENT_LEFT, -1.0, int(19.0 * combo_scale), combo_color)
		draw_string(font, Vector2(32.0, 171.0), "x%d %s" % [multiplier, Localization.text("multiplier")], HORIZONTAL_ALIGNMENT_LEFT, -1.0, int(14.0 + _combo_pulse * 3.0), Color(combo_color, 0.92))
	if _combo_pop_life > 0.0:
		var pop_ratio: float = _combo_pop_life / 0.8
		var pop_size: int = int(40.0 + (1.0 - pop_ratio) * 20.0)
		var pop_text: String = "COMBO x%d!" % _combo_pop_value
		var pop_width: float = font.get_string_size(pop_text, HORIZONTAL_ALIGNMENT_CENTER, -1.0, pop_size).x
		draw_string(font, Vector2((viewport_size.x - pop_width) * 0.5, viewport_size.y * 0.30), pop_text, HORIZONTAL_ALIGNMENT_CENTER, -1.0, pop_size, Color(1.0, 0.82, 0.30, pop_ratio))
	if _score_pop_life > 0.0:
		var pop_ratio: float = _score_pop_life / _score_pop_max_life
		var pop_text: String = "+%d" % _score_pop_value if _score_pop_value > 0 else "COMBO BREAK"
		var pop_size: int = int(18.0 + (1.0 - pop_ratio) * 8.0)
		var pop_width: float = font.get_string_size(pop_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, pop_size).x
		var pop_position: Vector2 = _score_pop_position + Vector2(-pop_width * 0.5, -36.0 - (1.0 - pop_ratio) * 42.0)
		draw_string(font, pop_position, pop_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, pop_size, Color(_score_pop_color, pop_ratio))
	var health_rect: Rect2 = Rect2(viewport_size.x - 252.0, 30.0, 220.0, 16.0)
	draw_string(font, Vector2(health_rect.position.x, 24.0), Localization.text("core_integrity"), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 16, Color(0.7, 0.84, 0.98))
	draw_rect(health_rect, Color(0.05, 0.08, 0.16, 0.9))
	draw_rect(Rect2(health_rect.position, Vector2(health_rect.size.x * health_ratio, health_rect.size.y)), Color(0.18 + (1.0 - health_ratio) * 0.72, 0.92 * health_ratio, 1.0, 0.95))
	draw_rect(health_rect, Color(0.48, 0.78, 1.0, 0.8), false, 1.0)
	if _last_grade_life > 0.0:
		var grade_width: float = font.get_string_size(_last_grade, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 32).x
		draw_string(font, Vector2((viewport_size.x - grade_width) * 0.5, viewport_size.y * 0.26), _last_grade, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 32, Color(0.92, 1.0, 1.0, _last_grade_life / 0.62))
	var hint_duration: float = 10.0 if bool(_level_data.get("tutorial", false)) else 7.0
	if _elapsed < hint_duration and not _game_over and not _level_complete:
		var prompt_key: String = "swipe_prompt" if _is_mobile_platform() else "drag_prompt"
		var prompt: String = Localization.text(prompt_key) % LONG_NOTE_HITS
		if bool(_level_data.get("tutorial", false)):
			prompt = String(_level_data.get("tutorial_hint", prompt))
		elif not _gamemode_hint.is_empty():
			prompt = _gamemode_hint
		var prompt_width: float = font.get_string_size(prompt, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 17).x
		draw_string(font, Vector2((viewport_size.x - prompt_width) * 0.5, viewport_size.y - 32.0), prompt, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 17, Color(0.68, 0.84, 1.0, 0.88))
	if _game_over:
		var title: String = Localization.text("core_lost")
		var title_width: float = font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 36).x
		var detail: String = Localization.text("tap_return")
		var detail_width: float = font.get_string_size(detail, HORIZONTAL_ALIGNMENT_CENTER, viewport_size.x - 64.0, 17).x
		draw_rect(Rect2(Vector2.ZERO, viewport_size), Color(0.02, 0.03, 0.10, 0.78))
		draw_string(font, Vector2((viewport_size.x - title_width) * 0.5, viewport_size.y * 0.42), title, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 36, Color(1.0, 0.37, 0.63))
		var retry_text: String = Localization.text("retry")
		var retry_width: float = font.get_string_size(retry_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 24).x
		_game_over_retry_rect = Rect2((viewport_size.x - retry_width) * 0.5 - 20.0, viewport_size.y * 0.52, retry_width + 40.0, 36.0)
		draw_string(font, Vector2((viewport_size.x - retry_width) * 0.5, viewport_size.y * 0.52), retry_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 24, Color(1.0, 0.82, 0.30))
		var quit_text: String = Localization.text("quit_to_menu")
		var quit_width: float = font.get_string_size(quit_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 24).x
		_game_over_quit_rect = Rect2((viewport_size.x - quit_width) * 0.5 - 20.0, viewport_size.y * 0.59, quit_width + 40.0, 36.0)
		draw_string(font, Vector2((viewport_size.x - quit_width) * 0.5, viewport_size.y * 0.59), quit_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 24, Color(0.8, 0.8, 0.8))
		draw_string(font, Vector2((viewport_size.x - detail_width) * 0.5, viewport_size.y * 0.68), detail, HORIZONTAL_ALIGNMENT_CENTER, viewport_size.x - 64.0, 17, Color(0.68, 0.84, 1.0, 0.88))
	elif _level_complete:
		var stars: int = _calculate_stars()
		var grade: String = _calculate_grade()
		var total_attempts: int = _perfect_count + _good_count + _miss_count
		var accuracy: int = 0 if total_attempts <= 0 else int(float(_perfect_count + _good_count) / float(total_attempts) * 100.0)
		var result_detail: String
		var clear_title: String
		if _mode == "zen":
			clear_title = Localization.text("level_clear")
			result_detail = "%s %06d  â€¢  %s x%d  â€¢  %s %d%%  â€¢  %s %d  %s %d  %s %d\n%s" % [Localization.text("score"), _score, Localization.text("max_combo"), _max_combo, Localization.text("accuracy"), accuracy, Localization.text("perfect"), _perfect_count, Localization.text("good"), _good_count, Localization.text("miss"), _miss_count, Localization.text("tap_return")]
		elif _mode == "rush":
			clear_title = Localization.text("time_up")
			result_detail = "%s %06d  â€¢  %s %ds  â€¢  %s x%d  â€¢  %s %d%%\n%s" % [Localization.text("score"), _score, Localization.text("time_survived"), int(_elapsed), Localization.text("max_combo"), _max_combo, Localization.text("accuracy"), accuracy, Localization.text("tap_return")]
		elif _mode == "precision":
			clear_title = Localization.text("level_clear")
			result_detail = "%s %06d  â€¢  %s %d%%  â€¢  %s %d  %s %d\n%s" % [Localization.text("score"), _score, Localization.text("accuracy"), accuracy, Localization.text("perfect"), _perfect_count, Localization.text("miss"), _miss_count, Localization.text("tap_return")]
		else:
			clear_title = Localization.text("level_clear")
			result_detail = "%s %06d  â€¢  %s %s  â€¢  %s %d%%  â€¢  %s %d  %s %d  %s %d\n%s" % [Localization.text("score"), _score, Localization.text("grade"), grade, Localization.text("accuracy"), accuracy, Localization.text("perfect"), _perfect_count, Localization.text("good"), _good_count, Localization.text("miss"), _miss_count, Localization.text("tap_return")]
		var star_str: String = "" if not _mode.is_empty() else "  " + "â˜…".repeat(stars) + "â˜†".repeat(3 - stars)
		_draw_result_overlay(viewport_size, font, clear_title + star_str + "  GRADE: " + grade, Color(0.72, 1.0, 0.9), result_detail)


func _draw_result_overlay(viewport_size: Vector2, font: Font, title: String, title_color: Color, detail: String) -> void:
	draw_rect(Rect2(Vector2.ZERO, viewport_size), Color(0.02, 0.03, 0.10, 0.78))
	var title_width: float = font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 36).x
	var detail_width: float = font.get_string_size(detail, HORIZONTAL_ALIGNMENT_CENTER, viewport_size.x - 64.0, 17).x
	draw_string(font, Vector2((viewport_size.x - title_width) * 0.5, viewport_size.y * 0.48), title, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 36, title_color)
	draw_multiline_string(font, Vector2(32.0, viewport_size.y * 0.53), detail, HORIZONTAL_ALIGNMENT_CENTER, viewport_size.x - 64.0, 17, -1, Color(0.86, 0.94, 1.0))
