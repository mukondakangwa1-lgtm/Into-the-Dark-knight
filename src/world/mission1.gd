class_name Mission1
extends Node3D
## Mission 1 — "The Night Comes".
## A coastal village on the edge of the bottomless sea. A quiet night breaks
## when the corrupted rise, and a fallen-angel agent comes for the mother.


class AgentCollider:
	extends StaticBody3D

	var owner_mission: Node3D

	func take_damage(_dmg: float, _hit: Vector3, _head: bool) -> void:
		if owner_mission != null and is_instance_valid(owner_mission):
			owner_mission.call("_agent_hit", _dmg)


enum State { INTRO, FIND_MACHETE, FIND_RIFLE, WAVE_1, WAVE_2, AGENT, FINALE, DONE }

const SPAWN := Vector3(1.8, 0.1, 3.0)
const MACHETE_SPOT := Vector3(1.2, 0.1, 3.9)
const CABINET_SPOT := Vector3(-3.0, 0.1, 2.5)
const AGENT_SPEED := 1.8

var state := State.INTRO
var player: Player
var hud: Hud
var day_night: DayNightCycle
var mother: Node3D
var agent: StaticBody3D
var agent_body: Node3D
var robe_material: StandardMaterial3D
var agent_glow: OmniLight3D
var pillar_light: OmniLight3D
var pillar_mesh: MeshInstance3D
var kills := 0
var wave_1_alive := 0
var wave_2_alive := 0
var agent_phase := 0
var agent_target := Vector3.ZERO
var mother_grabbed := false
var agent_taunt_done := false


func _ready() -> void:
	get_tree().paused = false
	_build_world()

	player = Player.new()
	player.global_position = SPAWN
	add_child(player)
	hud = Hud.new()
	add_child(hud)
	player.setup(hud, SPAWN)
	player.set_start_loadout(false, false)
	player.weapon.configure(65.0, 6, 24, 0.7, 1.8, true, 0.006)
	hud.set_ammo_hidden(true)
	hud.set_kills(0)
	hud.set_phase("NIGHT")
	hud.set_objective("The house is quiet. Too quiet.")

	day_night = DayNightCycle.new()
	day_night.start_cycle_time = 0.82
	day_night.cycle_seconds = 600.0
	add_child(day_night)

	_build_mother()
	_build_agent()
	_intro()


func _process(delta: float) -> void:
	_update_interact()
	_update_agent(delta)


# --- Intro and item pickups ------------------------------------------------

func _intro() -> void:
	await get_tree().create_timer(1.0).timeout
	if not is_instance_valid(self):
		return
	hud.show_subtitle("A coastal village. The sea here has no bottom.", 4.0)
	await get_tree().create_timer(4.5).timeout
	if not is_instance_valid(self):
		return
	hud.show_subtitle("Mother: You're up late, my son. Sleep.", 3.5)
	await get_tree().create_timer(4.0).timeout
	if not is_instance_valid(self):
		return
	hud.show_subtitle("Outside, lights are falling over the water...", 4.0)
	await get_tree().create_timer(4.5).timeout
	if not is_instance_valid(self):
		return
	state = State.FIND_MACHETE
	hud.set_objective("Find the machete.")


func _update_interact() -> void:
	var hint := ""
	match state:
		State.FIND_MACHETE:
			if _near(MACHETE_SPOT, 2.0):
				hint = "Press E — take the machete"
				if Input.is_action_just_pressed("interact"):
					_give_machete()
		State.FIND_RIFLE:
			if _near(CABINET_SPOT, 2.0):
				hint = "Press E — open the cabinet"
				if Input.is_action_just_pressed("interact"):
					_give_rifle()
	hud.set_interact_hint(hint)


func _near(spot: Vector3, radius: float) -> bool:
	return player != null and is_instance_valid(player) \
		and player.global_position.distance_to(spot) <= radius


func _give_machete() -> void:
	player.give_machete()
	hud.set_interact_hint("")
	hud.set_objective("Something is wrong outside — get the rifle from the cabinet.")
	hud.show_subtitle("The sea is too quiet. Move.", 3.0)
	state = State.FIND_RIFLE


func _give_rifle() -> void:
	player.set_rifle_unlocked(true)
	hud.set_ammo_hidden(false)
	hud.set_interact_hint("")
	hud.show_message("1 — MACHETE · 2 — RIFLE")
	_start_wave_1()


# --- Combat waves ----------------------------------------------------------

func _spawn_corrupted(pos: Vector3) -> Zombie:
	var zombie := Zombie.new()
	zombie.set_variant("corrupted")
	zombie.setup(player)
	zombie.global_position = pos
	add_child(zombie)
	zombie.died.connect(_on_zombie_died)
	return zombie


func _start_wave_1() -> void:
	state = State.WAVE_1
	hud.set_objective("Defend the house!")
	hud.show_subtitle("Mother: Don't let them in, my son!", 3.5)
	wave_1_alive = 2
	_spawn_corrupted(Vector3(2.5, 0.1, -3.5))
	_spawn_corrupted(Vector3(-2.5, 0.1, -3.5))


func _start_wave_2() -> void:
	state = State.WAVE_2
	hud.set_objective("They keep coming — hold the line.")
	hud.show_subtitle("Mother: There are more of them!", 3.0)
	wave_2_alive = 4
	_spawn_corrupted(Vector3(4.0, 0.1, 0.5))
	_spawn_corrupted(Vector3(-4.0, 0.1, 0.5))
	_spawn_corrupted(Vector3(0.0, 0.1, 3.2))
	_spawn_corrupted(Vector3(3.5, 0.1, 4.2))


func _on_zombie_died(_zombie: Zombie) -> void:
	kills += 1
	hud.set_kills(kills)
	if state == State.WAVE_1:
		wave_1_alive -= 1
		if wave_1_alive <= 0:
			_delayed_wave_2()
	elif state == State.WAVE_2:
		wave_2_alive -= 1
		if wave_2_alive <= 0:
			_start_agent_scene()


func _delayed_wave_2() -> void:
	await get_tree().create_timer(1.5).timeout
	if is_instance_valid(self) and state == State.WAVE_1:
		_start_wave_2()


# --- The fallen-angel agent ------------------------------------------------

func _start_agent_scene() -> void:
	state = State.AGENT
	hud.set_objective("It is coming for the house.")
	hud.show_subtitle("The lights over the sea go still.", 3.0)
	await get_tree().create_timer(2.2).timeout
	if not is_instance_valid(self):
		return
	_intensify_pillar()
	_place_agent(Vector3(0, 0.1, -30))
	hud.show_subtitle("A figure steps out of the light.", 3.5)
	agent_phase = 1
	agent_target = Vector3(0, 0.1, -4.6)
	await _await_phase(2)
	if not is_instance_valid(self):
		return
	hud.show_subtitle("It knows this house. It knows you.", 3.5)
	await get_tree().create_timer(3.5).timeout
	agent_target = Vector3(3.2, 0.1, -1.5)
	await _await_phase(3)
	if not is_instance_valid(self):
		return
	hud.show_subtitle("Mother: Run, my son! Run!", 3.0)
	await get_tree().create_timer(3.2).timeout
	if not is_instance_valid(self):
		return
	hud.show_subtitle("The figure: So. The child of two worlds... " \
		+ "You were worth the wait.", 4.5)
	await get_tree().create_timer(4.7).timeout
	if not is_instance_valid(self):
		return
	hud.show_subtitle("Mother: Don't touch him! He knows nothing!", 3.0)
	await get_tree().create_timer(3.2).timeout
	hud.show_subtitle("The figure: He will. They always remember — in the end.", 4.5)
	await get_tree().create_timer(4.7).timeout
	agent_target = Vector3(0, 0.1, -30)
	await _await_phase(4)
	_finish_agent_sequence()


func _finish_agent_sequence() -> void:
	_fade_agent_and_mother()
	hud.show_subtitle("She is taken into the dark.", 3.5)
	state = State.FINALE
	hud.set_objective("She's gone. Find her.")
	await get_tree().create_timer(5.0).timeout
	if is_instance_valid(self) and state == State.FINALE:
		_finish_mission()


func _await_phase(target: int) -> void:
	while agent_phase < target:
		await get_tree().process_frame


func _update_agent(delta: float) -> void:
	if agent == null or agent_phase <= 0 or agent_phase >= 4:
		return
	var to := agent_target - agent.position
	if to.length() < 0.6:
		_on_agent_reached()
		return
	agent.position += to.normalized() * AGENT_SPEED * delta
	agent_body.look_at(agent.position + to, Vector3.UP)
	if mother_grabbed:
		mother.global_position = agent.global_position + Vector3(0.7, 0.0, 0.3)


func _on_agent_reached() -> void:
	match agent_phase:
		1:
			agent_phase = 2
		2:
			mother_grabbed = true
			agent_phase = 3
		3:
			agent_phase = 4


func _agent_hit(_dmg: float) -> void:
	if agent_phase <= 0 or agent_phase >= 4:
		return
	robe_material.emission_enabled = true
	robe_material.emission = Color(1.0, 1.0, 1.0)
	robe_material.emission_energy_multiplier = 3.0
	var tween := create_tween()
	tween.tween_property(robe_material, "emission_energy_multiplier", 0.0, 0.4)
	if not agent_taunt_done:
		agent_taunt_done = true
		hud.show_subtitle("He barely flinches.", 2.5)


func _finish_mission() -> void:
	state = State.DONE
	hud.show_mission_complete("MISSION 1 — THE NIGHT COMES",
		"She was taken into the dark, beyond the bottomless sea.\n" \
		+ "Find her.\n\n— TO BE CONTINUED —")


# --- World building --------------------------------------------------------

func _build_world() -> void:
	_make_box(self, Vector3(0, -0.25, 55), Vector3(200, 0.5, 150),
		Color(0.14, 0.21, 0.12), true)

	# The bottomless sea (dark, reflective, slightly above the shore line).
	var water_mat := StandardMaterial3D.new()
	water_mat.albedo_color = Color(0.02, 0.04, 0.07)
	water_mat.metallic = 0.6
	water_mat.roughness = 0.2
	_make_box(self, Vector3(0, -0.18, -135), Vector3(300, 0.4, 240),
		Color(0.02, 0.04, 0.07), false).material_override = water_mat

	# Beach.
	_make_box(self, Vector3(0, 0.02, -26), Vector3(24, 0.06, 14),
		Color(0.42, 0.4, 0.32), false)

	# The house (front/back walls have a 1.2 m door gap).
	_make_box(self, Vector3(2.8, 1.5, -4.5), Vector3(4.4, 3.0, 0.3),
		Color(0.4, 0.32, 0.25), true)
	_make_box(self, Vector3(-2.8, 1.5, -4.5), Vector3(4.4, 3.0, 0.3),
		Color(0.4, 0.32, 0.25), true)
	_make_box(self, Vector3(2.8, 1.5, 4.5), Vector3(4.4, 3.0, 0.3),
		Color(0.4, 0.32, 0.25), true)
	_make_box(self, Vector3(-2.8, 1.5, 4.5), Vector3(4.4, 3.0, 0.3),
		Color(0.4, 0.32, 0.25), true)
	_make_box(self, Vector3(5.0, 1.5, 0.0), Vector3(0.3, 3.0, 9.6),
		Color(0.4, 0.32, 0.25), true)
	_make_box(self, Vector3(-5.0, 1.5, 0.0), Vector3(0.3, 3.0, 9.6),
		Color(0.4, 0.32, 0.25), true)
	_make_box(self, Vector3(0, 3.35, 0), Vector3(10.6, 0.3, 9.6),
		Color(0.22, 0.16, 0.12), true)

	# Furniture.
	_make_box(self, Vector3(1.2, 0.35, 3.9), Vector3(0.9, 0.7, 0.7),
		Color(0.35, 0.26, 0.16), true)
	_make_box(self, Vector3(-3.0, 0.85, 2.5), Vector3(0.9, 1.7, 0.55),
		Color(0.3, 0.22, 0.14), true)
	_make_box(self, Vector3(3.2, 0.4, 3.2), Vector3(2.0, 0.8, 1.2),
		Color(0.33, 0.28, 0.22), true)
	_make_box(self, Vector3(3.2, 0.85, 3.2), Vector3(1.9, 0.15, 1.1),
		Color(0.5, 0.48, 0.45), false)
	_make_box(self, Vector3(-0.5, 0.8, 3.9), Vector3(2.4, 1.6, 0.3),
		Color(0.38, 0.3, 0.2), true)

	# Interior lights.
	var lamp1 := OmniLight3D.new()
	lamp1.position = Vector3(0, 2.3, -0.5)
	lamp1.omni_range = 14.0
	lamp1.light_energy = 1.5
	lamp1.light_color = Color(1.0, 0.85, 0.6)
	add_child(lamp1)
	var lamp2 := OmniLight3D.new()
	lamp2.position = Vector3(-2.0, 2.3, 2.0)
	lamp2.omni_range = 10.0
	lamp2.light_energy = 1.0
	lamp2.light_color = Color(1.0, 0.85, 0.6)
	add_child(lamp2)

	# Village huts.
	_make_box(self, Vector3(8, 1.4, -8), Vector3(5, 2.8, 4),
		Color(0.36, 0.3, 0.24), true)
	_make_box(self, Vector3(-9, 1.3, -10), Vector3(4.5, 2.6, 4.5),
		Color(0.3, 0.34, 0.28), true)
	_make_box(self, Vector3(10, 1.25, -16), Vector3(5, 2.5, 4),
		Color(0.38, 0.34, 0.26), true)
	_make_box(self, Vector3(-8, 1.2, 2), Vector3(4, 2.4, 4),
		Color(0.34, 0.3, 0.3), true)

	# Street lamps (lit — it is night).
	for pos in [Vector3(1.2, 0, -7.5), Vector3(-6, 0, -4), \
			Vector3(6, 0, -6), Vector3(0, 0, 2)]:
		_make_lamp(pos)

	# Dock into the sea.
	_make_box(self, Vector3(5.5, 0.125, -34), Vector3(5, 0.25, 14),
		Color(0.4, 0.32, 0.22), true)

	# Trees and bushes behind the house.
	for i in 10:
		_make_tree(Vector3(randf_range(-45, 45), 0, randf_range(12, 45)),
			randf_range(0.9, 1.3))
	for i in 8:
		_make_box(self, Vector3(randf_range(-40, 40), 0.3, randf_range(10, 40)),
			Vector3(1.4, 0.6, 1.4), Color(0.13, 0.28, 0.12), false)

	# Boundary walls.
	_make_wall(Vector3(0, 3, 125), Vector3(140, 6, 2))
	_make_wall(Vector3(70, 3, -60), Vector3(2, 6, 380))
	_make_wall(Vector3(-70, 3, -60), Vector3(2, 6, 380))
	_make_wall(Vector3(0, 3, -260), Vector3(140, 6, 2))

	# The sea cannot be entered (the player would fall forever otherwise):
	# invisible walls along the shore, leaving only the dock as access.
	_make_wall(Vector3(-28.75, 1.5, -18), Vector3(62.5, 3, 0.5))
	_make_wall(Vector3(34.25, 1.5, -18), Vector3(51.5, 3, 0.5))
	_make_wall(Vector3(3, 1.5, -36), Vector3(0.5, 3, 12))
	_make_wall(Vector3(8, 1.5, -36), Vector3(0.5, 3, 12))
	_make_wall(Vector3(5.5, 1.5, -42), Vector3(5, 3, 0.5))

	# The strange light over the sea.
	pillar_light = OmniLight3D.new()
	pillar_light.position = Vector3(0, 12, -60)
	pillar_light.omni_range = 70.0
	pillar_light.light_energy = 2.2
	pillar_light.light_color = Color(0.65, 0.8, 1.0)
	add_child(pillar_light)
	var pillar_mat := StandardMaterial3D.new()
	pillar_mat.albedo_color = Color(0.6, 0.75, 1.0)
	pillar_mat.emission_enabled = true
	pillar_mat.emission = Color(0.5, 0.7, 1.0)
	pillar_mat.emission_energy_multiplier = 1.5
	pillar_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pillar_mat.albedo_color = Color(0.6, 0.75, 1.0, 0.55)
	pillar_mesh = MeshInstance3D.new()
	var pillar_cyl := CylinderMesh.new()
	pillar_cyl.top_radius = 1.3
	pillar_cyl.bottom_radius = 1.3
	pillar_cyl.height = 45.0
	pillar_mesh.mesh = pillar_cyl
	pillar_mesh.material_override = pillar_mat
	pillar_mesh.position = Vector3(0, 22.5, -60)
	add_child(pillar_mesh)


func _make_box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, \
		collision: bool) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	bm.material = mat
	mesh.mesh = bm
	mesh.position = pos
	parent.add_child(mesh)
	if collision:
		var body := StaticBody3D.new()
		body.position = pos
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		shape.shape = box
		body.add_child(shape)
		parent.add_child(body)
	return mesh


func _make_wall(pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	add_child(body)


func _make_tree(pos: Vector3, scale: float) -> void:
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.26, 0.19, 0.12)
	wood.roughness = 1.0
	var trunk := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.16
	cyl.bottom_radius = 0.24
	cyl.height = 3.2 * scale
	trunk.mesh = cyl
	trunk.material_override = wood
	trunk.position = pos + Vector3(0, 1.6 * scale, 0)
	add_child(trunk)
	var body := StaticBody3D.new()
	body.position = pos + Vector3(0, 1.6 * scale, 0)
	var shape := CollisionShape3D.new()
	var cshape := CylinderShape3D.new()
	cshape.radius = 0.26
	cshape.height = 3.2 * scale
	shape.shape = cshape
	body.add_child(shape)
	add_child(body)
	var leaf_mat := StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.1, 0.24, 0.1)
	leaf_mat.roughness = 1.0
	for i in 2:
		var cone := MeshInstance3D.new()
		var cone_mesh := CylinderMesh.new()
		cone_mesh.top_radius = 0.0
		cone_mesh.bottom_radius = 1.4 * scale
		cone_mesh.height = 2.4 * scale
		cone.mesh = cone_mesh
		cone.material_override = leaf_mat
		cone.position = pos + Vector3(0, (3.0 + i * 1.3) * scale, 0)
		add_child(cone)


func _make_lamp(pos: Vector3) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.14, 0.15, 0.17)
	mat.metallic = 0.6
	mat.roughness = 0.4
	var pole := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.06
	cyl.bottom_radius = 0.09
	cyl.height = 4.6
	pole.mesh = cyl
	pole.material_override = mat
	pole.position = pos + Vector3(0, 2.3, 0)
	add_child(pole)
	var body := StaticBody3D.new()
	body.position = pos + Vector3(0, 2.3, 0)
	var shape := CollisionShape3D.new()
	var cshape := CylinderShape3D.new()
	cshape.radius = 0.1
	cshape.height = 4.6
	shape.shape = cshape
	body.add_child(shape)
	add_child(body)
	var lamp := OmniLight3D.new()
	lamp.position = pos + Vector3(0, 4.6, 0)
	lamp.omni_range = 13.0
	lamp.light_energy = 1.6
	lamp.light_color = Color(1.0, 0.82, 0.5)
	add_child(lamp)


# --- Characters ------------------------------------------------------------

func _build_mother() -> void:
	mother = Node3D.new()
	mother.position = Vector3(3.2, 0.1, -1.5)
	add_child(mother)

	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.7
	shape.shape = cap
	shape.position.y = 0.85
	body.add_child(shape)
	mother.add_child(body)

	var dress_mat := StandardMaterial3D.new()
	dress_mat.albedo_color = Color(0.5, 0.28, 0.24)
	dress_mat.roughness = 0.95
	var dress := MeshInstance3D.new()
	var dress_mesh := CylinderMesh.new()
	dress_mesh.top_radius = 0.22
	dress_mesh.bottom_radius = 0.4
	dress_mesh.height = 1.0
	dress.mesh = dress_mesh
	dress.material_override = dress_mat
	dress.position.y = 0.85
	mother.add_child(dress)

	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color(0.62, 0.46, 0.36)
	skin_mat.roughness = 0.8
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.17
	head_mesh.height = 0.34
	head.mesh = head_mesh
	head.material_override = skin_mat
	head.position.y = 1.62
	mother.add_child(head)

	var hair_mat := StandardMaterial3D.new()
	hair_mat.albedo_color = Color(0.1, 0.07, 0.06)
	hair_mat.roughness = 1.0
	var hair := MeshInstance3D.new()
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.19
	hair_mesh.height = 0.38
	hair.mesh = hair_mesh
	hair.material_override = hair_mat
	hair.position.y = 1.66
	hair.scale = Vector3(1.0, 0.6, 1.0)
	mother.add_child(hair)


func _build_agent() -> void:
	agent = AgentCollider.new()
	agent.owner_mission = self
	agent.position = Vector3(0, -200, 0)
	add_child(agent)

	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 2.5
	shape.shape = cap
	shape.position.y = 1.25
	agent.add_child(shape)

	agent_body = Node3D.new()
	agent.add_child(agent_body)

	robe_material = StandardMaterial3D.new()
	robe_material.albedo_color = Color(0.06, 0.05, 0.09)
	robe_material.roughness = 0.7
	var robe := MeshInstance3D.new()
	var robe_mesh := CylinderMesh.new()
	robe_mesh.top_radius = 0.18
	robe_mesh.bottom_radius = 0.5
	robe_mesh.height = 2.3
	robe.mesh = robe_mesh
	robe.material_override = robe_material
	robe.position.y = 1.15
	agent_body.add_child(robe)

	var hood_mat := StandardMaterial3D.new()
	hood_mat.albedo_color = Color(0.05, 0.04, 0.08)
	hood_mat.roughness = 0.8
	var hood := MeshInstance3D.new()
	var hood_mesh := CylinderMesh.new()
	hood_mesh.top_radius = 0.05
	hood_mesh.bottom_radius = 0.32
	hood_mesh.height = 0.7
	hood.mesh = hood_mesh
	hood.material_override = hood_mat
	hood.position.y = 2.15
	agent_body.add_child(hood)

	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(0.9, 0.95, 1.0)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(0.8, 0.9, 1.0)
	eye_mat.emission_energy_multiplier = 4.0
	for side in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.04
		eye_mesh.height = 0.08
		eye.mesh = eye_mesh
		eye.material_override = eye_mat
		eye.position = Vector3(side * 0.1, 2.08, -0.28)
		agent_body.add_child(eye)

	var wing_mat := StandardMaterial3D.new()
	wing_mat.albedo_color = Color(0.03, 0.03, 0.05)
	wing_mat.roughness = 0.9
	for side in [-1.0, 1.0]:
		var wing := MeshInstance3D.new()
		var wing_mesh := BoxMesh.new()
		wing_mesh.size = Vector3(1.3, 0.05, 0.9)
		wing.mesh = wing_mesh
		wing.material_override = wing_mat
		wing.position = Vector3(side * 0.75, 1.7, 0.15)
		wing.rotation.z = side * 0.45
		agent_body.add_child(wing)

	agent_glow = OmniLight3D.new()
	agent_glow.position.y = 1.9
	agent_glow.omni_range = 10.0
	agent_glow.light_energy = 0.0
	agent_glow.light_color = Color(0.8, 0.9, 1.0)
	agent.add_child(agent_glow)


func _place_agent(pos: Vector3) -> void:
	agent.position = pos
	agent_body.scale = Vector3.ONE
	agent_glow.light_energy = 2.5
	var flash := OmniLight3D.new()
	flash.position = pos + Vector3(0, 2, 0)
	flash.omni_range = 25.0
	flash.light_energy = 8.0
	flash.light_color = Color(0.8, 0.9, 1.0)
	add_child(flash)
	var tween := create_tween()
	tween.tween_property(flash, "light_energy", 0.0, 1.2)
	tween.tween_callback(flash.queue_free)


func _intensify_pillar() -> void:
	var tween := create_tween()
	tween.tween_property(pillar_light, "light_energy", 5.5, 1.5)
	var mat: StandardMaterial3D = pillar_mesh.material_override
	tween.parallel().tween_property(mat, "emission_energy_multiplier", 4.0, 1.5)


func _fade_agent_and_mother() -> void:
	agent_phase = 5
	agent.collision_layer = 0
	agent_glow.light_energy = 0.0
	var tween := create_tween()
	tween.tween_property(agent_body, "scale", Vector3.ONE * 0.01, 1.2)
	tween.parallel().tween_property(mother, "scale", Vector3.ONE * 0.01, 1.2)
	tween.parallel().tween_property(pillar_light, "light_energy", 8.0, 0.4)
	tween.tween_property(pillar_light, "light_energy", 1.5, 1.5)
