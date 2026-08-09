extends Node
## Registers every input action used by the game at startup.
## Actions are defined in code (instead of project.godot) so the project
## opens cleanly on any Godot 4.x version.


func _ready() -> void:
	_add_key("move_forward", KEY_W)
	_add_key("move_back", KEY_S)
	_add_key("move_left", KEY_A)
	_add_key("move_right", KEY_D)
	_add_key("jump", KEY_SPACE)
	_add_key("sprint", KEY_SHIFT)
	_add_key("crouch", KEY_CTRL)
	_add_key("reload", KEY_R)
	_add_key("flashlight", KEY_F)
	_add_key("interact", KEY_E)
	_add_key("melee", KEY_V)
	_add_key("pause", KEY_ESCAPE)
	_add_key("slot_1", KEY_1)
	_add_key("slot_2", KEY_2)
	_add_mouse_button("fire", MOUSE_BUTTON_LEFT)
	_add_mouse_button("aim", MOUSE_BUTTON_RIGHT)


static func _add_key(action: StringName, keycode: Key) -> void:
	_clear_action(action)
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode
	InputMap.action_add_event(action, ev)


static func _add_mouse_button(action: StringName, button: MouseButton) -> void:
	_clear_action(action)
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	ev.pressed = true
	InputMap.action_add_event(action, ev)


static func _clear_action(action: StringName) -> void:
	if InputMap.has_action(action):
		InputMap.erase_action(action)
	InputMap.add_action(action)
	InputMap.action_set_deadzone(action, 0.2)
