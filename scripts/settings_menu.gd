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

extends MenuBase

const MAIN_MENU_PATH: String = "res://scenes/main_menu.tscn"
const INPUT_REBINDING_PATH: String = "res://scenes/input_rebinding.tscn"
const CALIBRATION_PATH: String = "res://scenes/calibration_screen.tscn"
const BACK_BUTTON_TEXTURE: Texture2D = preload("res://assets/sprites/ui-pack/PNG/Blue/Default/button_rectangle_depth_gloss.png")
const CONTENT_PATH: String = "CenterContainer/SettingsPanel/ScrollContainer/SettingsContent"

@onready var _content: VBoxContainer = get_node_or_null(CONTENT_PATH)
@onready var _master_volume_slider: HSlider = get_node_or_null(CONTENT_PATH + "/AudioGroup/MasterVolumeSlider")
@onready var _music_volume_slider: HSlider = get_node_or_null(CONTENT_PATH + "/AudioGroup/MusicVolumeSlider")
@onready var _sfx_volume_slider: HSlider = get_node_or_null(CONTENT_PATH + "/AudioGroup/SfxVolumeSlider")
@onready var _fullscreen_toggle: CheckButton = get_node_or_null(CONTENT_PATH + "/DisplayGroup/FullscreenToggle")
@onready var _reduced_motion_toggle: CheckButton = get_node_or_null(CONTENT_PATH + "/AccessibilityGroup/ReducedMotionToggle")
@onready var _haptics_toggle: CheckButton = get_node_or_null(CONTENT_PATH + "/AccessibilityGroup/HapticsToggle")
@onready var _color_safe_toggle: CheckButton = get_node_or_null(CONTENT_PATH + "/AccessibilityGroup/ColorSafeToggle")
@onready var _timing_offset_slider: HSlider = get_node_or_null(CONTENT_PATH + "/GameplayGroup/TimingOffsetSlider")
@onready var _note_speed_slider: HSlider = get_node_or_null(CONTENT_PATH + "/GameplayGroup/NoteSpeedSlider")
@onready var _screen_shake_slider: HSlider = get_node_or_null(CONTENT_PATH + "/GameplayGroup/ScreenShakeSlider")
@onready var _hit_flash_slider: HSlider = get_node_or_null(CONTENT_PATH + "/GameplayGroup/HitFlashSlider")
@onready var _beat_guide_toggle: CheckButton = get_node_or_null(CONTENT_PATH + "/GameplayGroup/BeatGuideToggle")
@onready var _practice_mode_toggle: CheckButton = get_node_or_null(CONTENT_PATH + "/GameplayGroup/PracticeModeToggle")
@onready var _calibration_button: Button = get_node_or_null(CONTENT_PATH + "/GameplayGroup/CalibrationButton")
@onready var _input_rebinding_button: Button = get_node_or_null(CONTENT_PATH + "/GameplayGroup/InputRebindingButton")
@onready var _rush_duration_slider: HSlider = get_node_or_null(CONTENT_PATH + "/GameplayGroup/RushDurationSlider")
@onready var _precision_leniency_slider: HSlider = get_node_or_null(CONTENT_PATH + "/GameplayGroup/PrecisionLeniencySlider")
@onready var _touch_sensitivity_slider: HSlider = get_node_or_null(CONTENT_PATH + "/GameplayGroup/TouchSensitivitySlider")
@onready var _reset_settings_button: Button = get_node_or_null(CONTENT_PATH + "/ResetSettingsButton")
@onready var _language_label: Label = get_node_or_null(CONTENT_PATH + "/LanguageLabel")
@onready var _language_option: OptionButton = get_node_or_null(CONTENT_PATH + "/LanguageOption")
@onready var _back_button: Button = get_node_or_null(CONTENT_PATH + "/BackButton")
@onready var _back_skin: TextureRect = get_node_or_null(CONTENT_PATH + "/BackButton/KenneySkin")
@onready var _menu_back: AudioStreamPlayer = get_node_or_null("MenuBack")


func _ready() -> void:
	_order_content()
	_apply_mobile_presentation()
	_apply_localized_text()
	_setup_language_option()
	if _back_skin != null:
		_back_skin.texture = BACK_BUTTON_TEXTURE
	_setup_slider(_master_volume_slider, "master_volume", _on_master_volume_changed)
	_setup_slider(_music_volume_slider, "music_volume", _on_music_volume_changed)
	_setup_slider(_sfx_volume_slider, "sfx_volume", _on_sfx_volume_changed)
	_setup_toggle(_fullscreen_toggle, "fullscreen", _on_fullscreen_toggled, DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN)
	_setup_toggle(_reduced_motion_toggle, "reduced_motion", _on_reduced_motion_toggled, false)
	_setup_toggle(_haptics_toggle, "haptics", _on_haptics_toggled, true)
	_setup_toggle(_color_safe_toggle, "color_safe", _on_color_safe_toggled, false)
	_setup_slider(_timing_offset_slider, "timing_offset_ms", _on_timing_offset_changed)
	_setup_slider(_note_speed_slider, "note_speed", _on_note_speed_changed)
	_setup_slider(_screen_shake_slider, "screen_shake", _on_screen_shake_changed)
	_setup_slider(_hit_flash_slider, "hit_flash", _on_hit_flash_changed)
	_setup_slider(_rush_duration_slider, "rush_duration", _on_rush_duration_changed)
	_setup_slider(_precision_leniency_slider, "precision_leniency", _on_precision_leniency_changed)
	_setup_slider(_touch_sensitivity_slider, "touch_sensitivity", _on_touch_sensitivity_changed)
	_update_timing_offset_label()
	_setup_toggle(_beat_guide_toggle, "beat_guides", _on_beat_guides_toggled, true)
	_setup_toggle(_practice_mode_toggle, "practice_mode", _on_practice_mode_toggled, false)
	if _calibration_button != null:
		_calibration_button.pressed.connect(_open_calibration)
	if _input_rebinding_button != null:
		_input_rebinding_button.pressed.connect(_open_input_rebinding)
	if _reset_settings_button != null:
		_reset_settings_button.pressed.connect(_reset_settings)
	if _back_button != null:
		_back_button.pressed.connect(_return_to_main_menu)
		_back_button.grab_focus()
	_apply_saved_audio()


func _order_content() -> void:
	if _content == null:
		return
	var order: Array[String] = [
		"SettingsTitle", "AudioSection", "AudioGroup", "DisplaySection", "DisplayGroup",
		"GameplaySection", "GameplayGroup", "AccessibilitySection", "AccessibilityGroup",
		"LanguageLabel", "LanguageOption", "CalibrationButton", "InputRebindingButton", "NoteSpeedSlider", "ScreenShakeSlider", "HitFlashSlider", "RushDurationSlider", "PrecisionLeniencySlider", "TouchSensitivitySlider", "ResetSettingsButton", "BackButton"
	]
	for child_name: String in order:
		var child: Node = _content.get_node_or_null(child_name)
		if child != null:
			_content.move_child(child, -1)


func _apply_mobile_presentation() -> void:
	var panel: PanelContainer = get_node_or_null("CenterContainer/SettingsPanel")
	if panel != null:
		var viewport_size: Vector2 = get_viewport_rect().size
		panel.custom_minimum_size = Vector2(minf(maxf(viewport_size.x - 48.0, 320.0), 760.0), minf(maxf(viewport_size.y - 44.0, 440.0), 760.0))
		panel.custom_maximum_size = Vector2(760.0, 760.0)
	for heading_name: String in ["SettingsTitle", "AudioSection", "DisplaySection", "GameplaySection", "AccessibilitySection"]:
		var heading: Label = get_node_or_null(CONTENT_PATH + "/" + heading_name)
		if heading != null:
			heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			heading.add_theme_font_size_override("font_size", 32 if heading_name == "SettingsTitle" else 20)
			heading.add_theme_color_override("font_color", Color("8fdcff"))
	for group_name: String in ["AudioGroup", "DisplayGroup", "GameplayGroup", "AccessibilityGroup"]:
		var group: VBoxContainer = get_node_or_null(CONTENT_PATH + "/" + group_name)
		if group != null:
			group.add_theme_constant_override("separation", 12)
	if _content != null:
		_content.add_theme_constant_override("separation", 18)
	for control: Control in [_master_volume_slider, _music_volume_slider, _sfx_volume_slider, _fullscreen_toggle, _reduced_motion_toggle, _haptics_toggle, _color_safe_toggle, _timing_offset_slider, _beat_guide_toggle, _language_option, _reset_settings_button, _back_button]:
		if control != null:
			control.custom_minimum_size = Vector2(0.0, 52.0)


func _apply_localized_text() -> void:
	_set_label_text(CONTENT_PATH + "/SettingsTitle", "settings")
	_set_label_text(CONTENT_PATH + "/AudioSection", "audio")
	_set_label_text(CONTENT_PATH + "/DisplaySection", "display")
	_set_label_text(CONTENT_PATH + "/GameplaySection", "gameplay")
	_set_label_text(CONTENT_PATH + "/AccessibilitySection", "accessibility")
	_set_label_text(CONTENT_PATH + "/AudioGroup/VolumeLabel", "master_volume")
	_set_label_text(CONTENT_PATH + "/AudioGroup/MusicVolumeLabel", "music_volume")
	_set_label_text(CONTENT_PATH + "/AudioGroup/SfxVolumeLabel", "sfx_volume")
	_set_button_text(CONTENT_PATH + "/DisplayGroup/FullscreenToggle", "fullscreen")
	_set_button_text(CONTENT_PATH + "/AccessibilityGroup/ReducedMotionToggle", "reduced_motion")
	_set_button_text(CONTENT_PATH + "/AccessibilityGroup/HapticsToggle", "haptics")
	_set_button_text(CONTENT_PATH + "/AccessibilityGroup/ColorSafeToggle", "color_safe")
	_set_button_text(CONTENT_PATH + "/GameplayGroup/BeatGuideToggle", "beat_guides")
	_set_button_text(CONTENT_PATH + "/GameplayGroup/PracticeModeToggle", "practice_mode")
	_set_button_text(CONTENT_PATH + "/GameplayGroup/CalibrationButton", "calibration_start")
	_set_button_text(CONTENT_PATH + "/GameplayGroup/InputRebindingButton", "input_rebinding")
	_set_label_text(CONTENT_PATH + "/GameplayGroup/NoteSpeedLabel", "note_speed")
	_set_label_text(CONTENT_PATH + "/GameplayGroup/ScreenShakeLabel", "screen_shake")
	_set_label_text(CONTENT_PATH + "/GameplayGroup/HitFlashLabel", "hit_flash")
	_set_label_text(CONTENT_PATH + "/GameplayGroup/RushDurationLabel", "rush_duration")
	_set_label_text(CONTENT_PATH + "/GameplayGroup/PrecisionLeniencyLabel", "precision_leniency")
	_set_label_text(CONTENT_PATH + "/GameplayGroup/TouchSensitivityLabel", "touch_sensitivity")
	_set_button_text(CONTENT_PATH + "/ResetSettingsButton", "reset_settings")
	_set_button_text(CONTENT_PATH + "/BackButton", "back")
	_update_timing_offset_label()
	if _language_label != null:
		_language_label.text = Localization.text("language")


func _setup_language_option() -> void:
	if _language_option == null:
		return
	_language_option.clear()
	for locale: String in Localization.SUPPORTED_LOCALES:
		_language_option.add_item(Localization.locale_name(locale))
	_language_option.select(Localization.locale_index(Localization.current_locale()))
	if not _language_option.item_selected.is_connected(_on_language_selected):
		_language_option.item_selected.connect(_on_language_selected)


func _on_language_selected(index: int) -> void:
	Localization.set_locale(Localization.locale_from_index(index))


func refresh_localization() -> void:
	_apply_localized_text()
	_setup_language_option()


func _profile() -> Node:
	return get_tree().root.get_node_or_null("SaveManager")


func _saved_value(key: String, fallback: Variant) -> Variant:
	var profile: Node = _profile()
	if profile == null:
		return fallback
	return profile.call("get_value", key, fallback)


func _setup_slider(slider: HSlider, key: String, callback: Callable) -> void:
	if slider == null:
		return
	slider.value = float(_saved_value(key, slider.value))
	slider.value_changed.connect(callback)


func _setup_toggle(toggle: CheckButton, key: String, callback: Callable, fallback: bool) -> void:
	if toggle == null:
		return
	toggle.button_pressed = bool(_saved_value(key, fallback))
	toggle.toggled.connect(callback)


func _set_saved(key: String, value: Variant) -> void:
	var profile: Node = _profile()
	if profile == null:
		return
	profile.call("set_value", key, value)
	profile.call("save")


func _apply_saved_audio() -> void:
	_set_bus_volume(&"Master", float(_saved_value("master_volume", 100.0)))
	_set_bus_volume(&"Music", float(_saved_value("music_volume", 80.0)))
	_set_bus_volume(&"SFX", float(_saved_value("sfx_volume", 90.0)))


func _set_bus_volume(bus_name: StringName, percentage: float) -> void:
	var bus_index: int = AudioServer.get_bus_index(bus_name)
	if bus_index >= 0:
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(percentage / 100.0, 0.0001)))


func _on_master_volume_changed(value: float) -> void:
	_set_bus_volume(&"Master", value)
	_set_saved("master_volume", value)


func _on_music_volume_changed(value: float) -> void:
	_set_bus_volume(&"Music", value)
	_set_saved("music_volume", value)


func _on_sfx_volume_changed(value: float) -> void:
	_set_bus_volume(&"SFX", value)
	_set_saved("sfx_volume", value)


func _on_fullscreen_toggled(enabled: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED)
	_set_saved("fullscreen", enabled)


func _on_reduced_motion_toggled(enabled: bool) -> void:
	_set_saved("reduced_motion", enabled)


func _on_haptics_toggled(enabled: bool) -> void:
	_set_saved("haptics", enabled)


func _on_color_safe_toggled(enabled: bool) -> void:
	_set_saved("color_safe", enabled)


func _on_timing_offset_changed(value: float) -> void:
	_set_saved("timing_offset_ms", value)
	_update_timing_offset_label()


func _on_beat_guides_toggled(enabled: bool) -> void:
	_set_saved("beat_guides", enabled)


func _on_practice_mode_toggled(enabled: bool) -> void:
	_set_saved("practice_mode", enabled)


func _on_note_speed_changed(value: float) -> void:
	_set_saved("note_speed", value)


func _on_screen_shake_changed(value: float) -> void:
	_set_saved("screen_shake", value)


func _on_hit_flash_changed(value: float) -> void:
	_set_saved("hit_flash", value)


func _on_rush_duration_changed(value: float) -> void:
	_set_saved("rush_duration", value)


func _on_precision_leniency_changed(value: float) -> void:
	_set_saved("precision_leniency", value)


func _on_touch_sensitivity_changed(value: float) -> void:
	_set_saved("touch_sensitivity", value)


func _open_calibration() -> void:
	ScreenTransition.transition_to(CALIBRATION_PATH)


func _open_input_rebinding() -> void:
	ScreenTransition.transition_to(INPUT_REBINDING_PATH)


func _reset_settings() -> void:
	if _master_volume_slider != null:
		_master_volume_slider.value = 100.0
	if _music_volume_slider != null:
		_music_volume_slider.value = 80.0
	if _sfx_volume_slider != null:
		_sfx_volume_slider.value = 90.0
	if _fullscreen_toggle != null:
		_fullscreen_toggle.button_pressed = false
	if _reduced_motion_toggle != null:
		_reduced_motion_toggle.button_pressed = false
	if _haptics_toggle != null:
		_haptics_toggle.button_pressed = true
	if _color_safe_toggle != null:
		_color_safe_toggle.button_pressed = false
	if _timing_offset_slider != null:
		_timing_offset_slider.value = 0.0
	if _note_speed_slider != null:
		_note_speed_slider.value = 1.0
	if _screen_shake_slider != null:
		_screen_shake_slider.value = 1.0
	if _hit_flash_slider != null:
		_hit_flash_slider.value = 1.0
	if _rush_duration_slider != null:
		_rush_duration_slider.value = 75.0
	if _precision_leniency_slider != null:
		_precision_leniency_slider.value = 0.0
	if _touch_sensitivity_slider != null:
		_touch_sensitivity_slider.value = 1.0
	if _beat_guide_toggle != null:
		_beat_guide_toggle.button_pressed = true
	if _practice_mode_toggle != null:
		_practice_mode_toggle.button_pressed = false
	_on_master_volume_changed(100.0)
	_on_music_volume_changed(80.0)
	_on_sfx_volume_changed(90.0)
	_on_fullscreen_toggled(false)
	_on_reduced_motion_toggled(false)
	_on_haptics_toggled(true)
	_on_color_safe_toggled(false)
	_on_timing_offset_changed(0.0)
	_on_note_speed_changed(1.0)
	_on_screen_shake_changed(1.0)
	_on_hit_flash_changed(1.0)
	_on_rush_duration_changed(75.0)
	_on_precision_leniency_changed(0.0)
	_on_touch_sensitivity_changed(1.0)
	_on_beat_guides_toggled(true)
	_on_practice_mode_toggled(false)


func _update_timing_offset_label() -> void:
	var label: Label = get_node_or_null(CONTENT_PATH + "/GameplayGroup/TimingOffsetLabel")
	if label == null:
		return
	var offset_ms: int = int(roundi(_timing_offset_slider.value)) if _timing_offset_slider != null else 0
	label.text = "%s: %+d ms" % [Localization.text("timing_offset"), offset_ms]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		_return_to_main_menu()
		get_viewport().set_input_as_handled()


func _return_to_main_menu() -> void:
	if _menu_back != null:
		_menu_back.play()
	ScreenTransition.transition_to(MAIN_MENU_PATH)
