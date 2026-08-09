class_name MainMenu
extends Control
## Title screen. Built procedurally; the only scene file is a bare Control.

func _ready() -> void:
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_build_ui()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.06, 0.09)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var title := Label.new()
	title.text = "INTO THE DARK KNIGHT"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 72)
	title.add_theme_color_override("font_color", Color(0.92, 0.9, 0.82))
	title.anchor_left = 0.5
	title.anchor_right = 0.5
	title.anchor_top = 0.16
	title.offset_left = -520.0
	title.offset_right = 520.0
	title.offset_top = 0.0
	title.offset_bottom = 100.0
	add_child(title)

	var subtitle := Label.new()
	subtitle.text = "A CO-OP SURVIVAL FPS — ZOMBIES · NEPHILIM · DAY & NIGHT"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 20)
	subtitle.add_theme_color_override("font_color", Color(1.0, 0.75, 0.35))
	subtitle.anchor_left = 0.5
	subtitle.anchor_right = 0.5
	subtitle.anchor_top = 0.3
	subtitle.offset_left = -420.0
	subtitle.offset_right = 420.0
	subtitle.offset_top = 0.0
	subtitle.offset_bottom = 40.0
	add_child(subtitle)

	var center := CenterContainer.new()
	center.anchor_left = 0.5
	center.anchor_right = 0.5
	center.anchor_top = 0.5
	center.anchor_bottom = 0.5
	center.offset_left = -200.0
	center.offset_right = 200.0
	center.offset_top = -120.0
	center.offset_bottom = 140.0
	add_child(center)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	center.add_child(vbox)

	var mission := Button.new()
	mission.text = "MISSION 1 — THE NIGHT COMES"
	mission.custom_minimum_size = Vector2(340, 54)
	mission.add_theme_font_size_override("font_size", 22)
	mission.pressed.connect(_start_mission1)
	vbox.add_child(mission)

	var start := Button.new()
	start.text = "TEST RANGE — FREE PLAY"
	start.custom_minimum_size = Vector2(340, 54)
	start.add_theme_font_size_override("font_size", 20)
	start.pressed.connect(_start_demo)
	vbox.add_child(start)

	var coop := Button.new()
	coop.text = "CO-OP (2–4 PLAYERS) — COMING SOON"
	coop.disabled = true
	coop.custom_minimum_size = Vector2(340, 54)
	coop.add_theme_font_size_override("font_size", 18)
	vbox.add_child(coop)

	var quit := Button.new()
	quit.text = "QUIT"
	quit.custom_minimum_size = Vector2(340, 54)
	quit.add_theme_font_size_override("font_size", 22)
	quit.pressed.connect(get_tree().quit)
	vbox.add_child(quit)

	var version := Label.new()
	version.text = "Build 0.1 — prototype · Made with Godot 4"
	version.add_theme_font_size_override("font_size", 14)
	version.add_theme_color_override("font_color", Color(1, 1, 1, 0.4))
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version.anchor_left = 0.0
	version.anchor_right = 1.0
	version.anchor_top = 1.0
	version.anchor_bottom = 1.0
	version.offset_top = -40.0
	version.offset_bottom = -16.0
	add_child(version)


func _start_mission1() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/levels/mission1.tscn")


func _start_demo() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/levels/test_range.tscn")
