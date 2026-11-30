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
class_name InputActions

# Central source of truth for default input bindings. Both the gameplay scene and
# the input-rebinding menu pull from here so keyboard and gamepad defaults stay in
# sync and survive a "reset to defaults" without dropping controller navigation.

# Gameplay actions that are created on demand (they are not engine built-ins).
const GAMEPLAY_ACTIONS: Array[String] = ["slice", "pause"]


static func _key(code: Key) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = code
	return event


static func _mouse(button: MouseButton) -> InputEventMouseButton:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = button
	return event


static func _joy_button(button: JoyButton) -> InputEventJoypadButton:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.button_index = button
	return event


static func _joy_axis(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var event: InputEventJoypadMotion = InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	return event


# Returns a fresh array of default events for the given action. Used when seeding a
# missing action and when resetting an action to its factory defaults.
static func default_events(action: String) -> Array:
	match action:
		"slice":
			return [_mouse(MOUSE_BUTTON_LEFT), InputEventScreenTouch.new(), _joy_button(JOY_BUTTON_A)]
		"pause":
			return [_key(KEY_ESCAPE), _joy_button(JOY_BUTTON_START)]
		"ui_up":
			return [_key(KEY_UP), _key(KEY_W), _joy_button(JOY_BUTTON_DPAD_UP), _joy_axis(JOY_AXIS_LEFT_Y, -1.0)]
		"ui_down":
			return [_key(KEY_DOWN), _key(KEY_S), _joy_button(JOY_BUTTON_DPAD_DOWN), _joy_axis(JOY_AXIS_LEFT_Y, 1.0)]
		"ui_left":
			return [_key(KEY_LEFT), _key(KEY_A), _joy_button(JOY_BUTTON_DPAD_LEFT), _joy_axis(JOY_AXIS_LEFT_X, -1.0)]
		"ui_right":
			return [_key(KEY_RIGHT), _key(KEY_D), _joy_button(JOY_BUTTON_DPAD_RIGHT), _joy_axis(JOY_AXIS_LEFT_X, 1.0)]
		"ui_accept":
			return [_key(KEY_ENTER), _key(KEY_KP_ENTER), _key(KEY_SPACE), _joy_button(JOY_BUTTON_A)]
		"ui_cancel":
			return [_key(KEY_ESCAPE), _key(KEY_BACKSPACE), _joy_button(JOY_BUTTON_B)]
		"ui_focus_next":
			return [_key(KEY_TAB), _joy_button(JOY_BUTTON_RIGHT_SHOULDER)]
		"ui_focus_prev":
			return [_key(KEY_TAB).with_shift(true), _joy_button(JOY_BUTTON_LEFT_SHOULDER)]
		"ui_page_up":
			return [_key(KEY_PAGE_UP)]
		"ui_page_down":
			return [_key(KEY_PAGE_DOWN)]
		"ui_home":
			return [_key(KEY_HOME)]
		"ui_end":
			return [_key(KEY_END)]
		"ui_select":
			return [_key(KEY_SPACE), _joy_button(JOY_BUTTON_A)]
	return []


# Creates the custom gameplay actions in the live InputMap if they do not exist and
# seeds their defaults on first run. Safe to call repeatedly.
static func ensure_gameplay_actions() -> void:
	for action: String in GAMEPLAY_ACTIONS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		if InputMap.action_get_events(action).is_empty():
			for event in default_events(action):
				InputMap.action_add_event(action, event)