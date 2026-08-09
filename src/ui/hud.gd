class_name Hud
extends CanvasLayer
## Heads-up display: crosshair, health, ammo, kills, time-of-day, damage
## flash, death overlay and the pause menu. Built procedurally.

var crosshair: Control
var health_label: Label
var ammo_label: Label
var phase_label: Label
var kills_label: Label
var objective_label: Label
var reload_label: Label
var message_label: Label
var subtitle_label: Label
var interact_label: Label
var death_label: Label
var damage_vignette: ColorRect
var pause_overlay: Control
var complete_overlay: Control
var message_timer: Timer
var subtitle_timer: Timer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	_build_crosshair(root)
	_build_labels(root)
	_build_vignette(root)
	_build_pause_menu(root)
	_build_complete_overlay(root)
	message_timer = Timer.new()
	message_timer.one_shot = true
	message_timer.wait_time = 4.0
	message_timer.timeout.connect(func() -> void: message_label.visible = false)
	add_child(message_timer)

	subtitle_timer = Timer.new()
	subtitle_timer.one_shot = true
	subtitle_timer.timeout.connect(func() -> void: subtitle_label.visible = false)
	add_child(subtitle_timer)


func _build_crosshair(root: Control) -> void:
	crosshair = Control.new()
	crosshair.set_anchors_preset(Control.PRESET_CENTER)
	crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(crosshair)
	var color := Color(0.9, 1.0, 0.9, 0.9)
	var v := ColorRect.new()
	v.color = color
	v.anchor_left = 0.5
	v.anchor_right = 0.5
	v.anchor_top = 0.5
	v.anchor_bottom = 0.5
	v.offset_left = -1.5
	v.offset_right = 1.5
	v.offset_top = -11.0
	v.offset_bottom = 11.0
	crosshair.add_child(v)
	var h := ColorRect.new()
	h.color = color
	h.anchor_left = 0.5
	h.anchor_right = 0.5
	h.anchor_top = 0.5
	h.anchor_bottom = 0.5
	h.offset_left = -11.0
	h.offset_right = 11.0
	h.offset_top = -1.5
	h.offset_bottom = 1.5
	crosshair.add_child(h)
	var dot := ColorRect.new()
	dot.color = Color(0.9, 1.0, 0.9, 0.85)
	dot.anchor_left = 0.5
	dot.anchor_right = 0.5
	dot.anchor_top = 0.5
	dot.anchor_bottom = 0.5
	dot.offset_left = -1.5
	dot.offset_right = 1.5
	dot.offset_top = -1.5
	dot.offset_bottom = 1.5
	crosshair.add_child(dot)


func _build_labels(root: Control) -> void:
	health_label = Label.new()
	health_label.text = "HP  100"
	health_label.add_theme_font_size_override("font_size", 26)
	health_label.position = Vector2(20, 16)
	root.add_child(health_label)

	kills_label = Label.new()
	kills_label.text = "KILLS  0"
	kills_label.add_theme_font_size_override("font_size", 20)
	kills_label.position = Vector2(20, 52)
	root.add_child(kills_label)

	phase_label = Label.new()
	phase_label.text = "DAY"
	phase_label.add_theme_font_size_override("font_size", 22)
	phase_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	phase_label.anchor_left = 0.5
	phase_label.anchor_right = 0.5
	phase_label.offset_left = -140.0
	phase_label.offset_right = 140.0
	phase_label.offset_top = 16.0
	phase_label.offset_bottom = 48.0
	phase_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))
	root.add_child(phase_label)

	objective_label = Label.new()
	objective_label.text = ""
	objective_label.add_theme_font_size_override("font_size", 20)
	objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	objective_label.anchor_left = 0.5
	objective_label.anchor_right = 0.5
	objective_label.offset_left = -420.0
	objective_label.offset_right = 420.0
	objective_label.offset_top = 58.0
	objective_label.offset_bottom = 92.0
	objective_label.add_theme_color_override("font_color", Color(0.9, 0.92, 1.0))
	root.add_child(objective_label)

	ammo_label = Label.new()
	ammo_label.text = "30 / 90"
	ammo_label.add_theme_font_size_override("font_size", 30)
	ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ammo_label.anchor_left = 1.0
	ammo_label.anchor_right = 1.0
	ammo_label.anchor_top = 1.0
	ammo_label.anchor_bottom = 1.0
	ammo_label.offset_left = -320.0
	ammo_label.offset_right = -20.0
	ammo_label.offset_top = -76.0
	ammo_label.offset_bottom = -36.0
	root.add_child(ammo_label)

	reload_label = Label.new()
	reload_label.text = "RELOADING..."
	reload_label.add_theme_font_size_override("font_size", 24)
	reload_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reload_label.anchor_left = 0.5
	reload_label.anchor_right = 0.5
	reload_label.offset_left = -160.0
	reload_label.offset_right = 160.0
	reload_label.offset_top = 90.0
	reload_label.offset_bottom = 130.0
	reload_label.visible = false
	root.add_child(reload_label)

	subtitle_label = Label.new()
	subtitle_label.text = ""
	subtitle_label.add_theme_font_size_override("font_size", 22)
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_label.anchor_left = 0.5
	subtitle_label.anchor_right = 0.5
	subtitle_label.anchor_top = 1.0
	subtitle_label.anchor_bottom = 1.0
	subtitle_label.offset_left = -520.0
	subtitle_label.offset_right = 520.0
	subtitle_label.offset_top = -230.0
	subtitle_label.offset_bottom = -190.0
	subtitle_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.55))
	subtitle_label.visible = false
	root.add_child(subtitle_label)

	interact_label = Label.new()
	interact_label.text = ""
	interact_label.add_theme_font_size_override("font_size", 20)
	interact_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interact_label.anchor_left = 0.5
	interact_label.anchor_right = 0.5
	interact_label.anchor_top = 0.5
	interact_label.anchor_bottom = 0.5
	interact_label.offset_left = -360.0
	interact_label.offset_right = 360.0
	interact_label.offset_top = 130.0
	interact_label.offset_bottom = 168.0
	interact_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	interact_label.visible = false
	root.add_child(interact_label)

	message_label = Label.new()
	message_label.text = ""
	message_label.add_theme_font_size_override("font_size", 26)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.anchor_left = 0.5
	message_label.anchor_right = 0.5
	message_label.offset_left = -320.0
	message_label.offset_right = 320.0
	message_label.offset_top = 150.0
	message_label.offset_bottom = 190.0
	message_label.add_theme_color_override("font_color", Color(1.0, 0.6, 0.3))
	message_label.visible = false
	root.add_child(message_label)

	death_label = Label.new()
	death_label.text = "YOU DIED"
	death_label.add_theme_font_size_override("font_size", 72)
	death_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	death_label.anchor_left = 0.5
	death_label.anchor_right = 0.5
	death_label.offset_left = -300.0
	death_label.offset_right = 300.0
	death_label.offset_top = 300.0
	death_label.offset_bottom = 400.0
	death_label.add_theme_color_override("font_color", Color(0.9, 0.15, 0.1))
	death_label.visible = false
	root.add_child(death_label)

	var help := Label.new()
	help.text = "WASD move · Shift sprint · Ctrl crouch · Space jump\n" \
		+ "LMB fire · R reload · F flashlight · V melee · E interact · ESC pause"
	help.add_theme_font_size_override("font_size", 15)
	help.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	help.anchor_left = 0.0
	help.anchor_right = 0.0
	help.anchor_top = 1.0
	help.anchor_bottom = 1.0
	help.offset_left = 16.0
	help.offset_top = -56.0
	help.offset_right = 700.0
	help.offset_bottom = -16.0
	root.add_child(help)


func _build_vignette(root: Control) -> void:
	damage_vignette = ColorRect.new()
	damage_vignette.color = Color(1, 0, 0, 0)
	damage_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	damage_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(damage_vignette)


func _build_pause_menu(root: Control) -> void:
	pause_overlay = Control.new()
	pause_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_overlay.visible = false
	root.add_child(pause_overlay)

	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.65)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_overlay.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_overlay.add_child(center)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	center.add_child(vbox)

	var title := Label.new()
	title.text = "PAUSED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	vbox.add_child(title)

	var resume := Button.new()
	resume.text = "RESUME"
	resume.custom_minimum_size = Vector2(260, 52)
	resume.add_theme_font_size_override("font_size", 24)
	resume.pressed.connect(_toggle_pause)
	vbox.add_child(resume)

	var menu := Button.new()
	menu.text = "BACK TO MAIN MENU"
	menu.custom_minimum_size = Vector2(260, 52)
	menu.add_theme_font_size_override("font_size", 20)
	menu.pressed.connect(_back_to_menu)
	vbox.add_child(menu)


func _build_complete_overlay(root: Control) -> void:
	complete_overlay = Control.new()
	complete_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	complete_overlay.visible = false
	root.add_child(complete_overlay)

	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.8)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	complete_overlay.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	complete_overlay.add_child(center)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	center.add_child(vbox)

	var title := Label.new()
	title.name = "Title"
	title.text = "MISSION COMPLETE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.name = "CompleteSubtitle"
	subtitle.text = ""
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_font_size_override("font_size", 20)
	vbox.add_child(subtitle)

	var continue_btn := Button.new()
	continue_btn.text = "BACK TO MAIN MENU"
	continue_btn.custom_minimum_size = Vector2(280, 52)
	continue_btn.add_theme_font_size_override("font_size", 20)
	continue_btn.pressed.connect(_back_to_menu)
	vbox.add_child(continue_btn)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_toggle_pause()
		get_viewport().set_input_as_handled()


func _toggle_pause() -> void:
	var paused := not get_tree().paused
	get_tree().paused = paused
	pause_overlay.visible = paused
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED)


func _back_to_menu() -> void:
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


# --- Public API -------------------------------------------------------------

func set_health(current: float, _maximum: float) -> void:
	health_label.text = "HP  %d" % int(ceil(current))


func set_ammo(current: int, remaining: int) -> void:
	ammo_label.text = "%d / %d" % [current, remaining]


func set_ammo_hidden(hidden: bool) -> void:
	ammo_label.visible = not hidden


func set_objective(text: String) -> void:
	objective_label.text = text


func set_interact_hint(text: String) -> void:
	interact_label.text = text
	interact_label.visible = text != ""


func show_subtitle(text: String, duration: float) -> void:
	subtitle_label.text = text
	subtitle_label.visible = true
	subtitle_timer.wait_time = duration
	subtitle_timer.start()


func show_mission_complete(title_text: String, subtitle_text: String) -> void:
	get_tree().paused = true
	complete_overlay.visible = true
	var title: Label = complete_overlay.get_node("CenterContainer/VBoxContainer/Title")
	title.text = title_text
	var subtitle: Label = complete_overlay.get_node("CenterContainer/VBoxContainer/CompleteSubtitle")
	subtitle.text = subtitle_text
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func set_phase(phase_name: String) -> void:
	phase_label.text = phase_name


func set_kills(count: int) -> void:
	kills_label.text = "KILLS  %d" % count


func set_reloading(active: bool) -> void:
	reload_label.visible = active


func show_message(text: String) -> void:
	message_label.text = text
	message_label.visible = true
	message_timer.start()


func flash_damage() -> void:
	damage_vignette.color = Color(1, 0, 0, 0.32)
	var tween := create_tween()
	tween.tween_property(damage_vignette, "color", Color(1, 0, 0, 0.0), 0.6)


func show_death() -> void:
	death_label.visible = true


func hide_death() -> void:
	death_label.visible = false
