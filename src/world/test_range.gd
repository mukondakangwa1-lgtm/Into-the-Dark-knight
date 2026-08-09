class_name TestRange
extends Node3D
## Demo level: a small town next to a bushy forest, with a full day/night
## cycle. During the day you explore; when night falls, the dead rise and
## hunt you. Street lamps switch on at dusk.

const MAX_ZOMBIES := 8
const ZOMBIE_SPAWN_INTERVAL := 2.5

var player: Player
var hud: Hud
var day_night: DayNightCycle
var lamps: Array[OmniLight3D] = []
var zombies: Array[Zombie] = []
var kills := 0
var spawn_timer: Timer


func _ready() -> void:
	get_tree().paused = false
	_build_world()

	player = Player.new()
	player.global_position = Vector3(0, 0.1, 6)
	add_child(player)

	hud = Hud.new()
	add_child(hud)
	player.setup(hud, Vector3(0, 0.1, 6))

	day_night = DayNightCycle.new()
	add_child(day_night)
	day_night.phase_changed.connect(_on_phase_changed)

	spawn_timer = Timer.new()
	spawn_timer.wait_time = ZOMBIE_SPAWN_INTERVAL
	spawn_timer.timeout.connect(_spawn_zombie)
	add_child(spawn_timer)

	hud.set_kills(0)
	hud.set_phase(DayNightCycle.PHASE_NAMES[day_night.current_phase])


# --- World building ---------------------------------------------------------

func _build_world() -> void:
	_make_box(self, Vector3(0, -0.5, 0), Vector3(400, 1, 400), Color(0.24, 0.32, 0.18), true)
	# Road is cosmetic only (no collision) so walking over it is seamless.
	_make_box(self, Vector3(0, 0.02, 0), Vector3(7, 0.04, 400), Color(0.22, 0.22, 0.24), false)

	# Town buildings.
	_make_box(self, Vector3(14, 2.5, -8), Vector3(8, 5, 7), Color(0.45, 0.38, 0.32), true)
	_make_box(self, Vector3(22, 2.0, 4), Vector3(7, 4, 6), Color(0.5, 0.44, 0.36), true)
	_make_box(self, Vector3(16, 1.75, 14), Vector3(6, 3.5, 5), Color(0.42, 0.42, 0.46), true)

	# Scattered crates.
	for i in 8:
		_make_box(self, Vector3(randf_range(4, 30), 0.5, randf_range(-24, -6)),
			Vector3(1.2, 1, 1.2), Color(0.4, 0.33, 0.2), true)

	# Trees in the bush.
	for i in 26:
		_make_tree(Vector3(randf_range(-60, -6), 0, randf_range(-60, 60)), randf_range(0.9, 1.4))

	# Bushes.
	for i in 18:
		_make_bush(Vector3(randf_range(-50, 4), 0.25, randf_range(-50, 50)), randf_range(0.7, 1.3))

	# Rocks.
	for i in 10:
		_make_rock(Vector3(randf_range(-40, 40), 0.3, randf_range(-40, 40)), randf_range(0.5, 1.2))

	# Street lamps along the road.
	for z in [-30.0, -15.0, 0.0, 15.0, 30.0]:
		_make_lamp(Vector3(5.5, 0, z))
		_make_lamp(Vector3(-5.5, 0, z))

	# Invisible boundary walls.
	_make_wall(Vector3(0, 3, 195), Vector3(400, 6, 2))
	_make_wall(Vector3(0, 3, -195), Vector3(400, 6, 2))
	_make_wall(Vector3(195, 3, 0), Vector3(2, 6, 400))
	_make_wall(Vector3(-195, 3, 0), Vector3(2, 6, 400))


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
	wood.albedo_color = Color(0.3, 0.22, 0.14)
	wood.roughness = 1.0
	var trunk := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.18
	cyl.bottom_radius = 0.26
	cyl.height = 3.4 * scale
	trunk.mesh = cyl
	trunk.material_override = wood
	trunk.position = pos + Vector3(0, 1.7 * scale, 0)
	add_child(trunk)

	var body := StaticBody3D.new()
	body.position = pos + Vector3(0, 1.7 * scale, 0)
	var shape := CollisionShape3D.new()
	var cshape := CylinderShape3D.new()
	cshape.radius = 0.28
	cshape.height = 3.4 * scale
	shape.shape = cshape
	body.add_child(shape)
	add_child(body)

	var leaf_mat := StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.12, 0.26, 0.12)
	leaf_mat.roughness = 1.0
	for i in 2:
		var cone := MeshInstance3D.new()
		var cone_mesh := CylinderMesh.new()
		cone_mesh.top_radius = 0.0
		cone_mesh.bottom_radius = 1.5 * scale
		cone_mesh.height = 2.6 * scale
		cone.mesh = cone_mesh
		cone.material_override = leaf_mat
		cone.position = pos + Vector3(0, (3.2 + i * 1.4) * scale, 0)
		add_child(cone)


func _make_bush(pos: Vector3, scale: float) -> void:
	var mesh := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.9 * scale
	sphere.height = 1.2 * scale
	sphere.radial_segments = 12
	sphere.rings = 6
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.14, 0.3, 0.12)
	mat.roughness = 1.0
	mesh.mesh = sphere
	mesh.material_override = mat
	mesh.position = pos
	add_child(mesh)


func _make_rock(pos: Vector3, scale: float) -> void:
	var mesh := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.8 * scale
	sphere.height = 1.2 * scale
	sphere.radial_segments = 10
	sphere.rings = 5
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.35, 0.36, 0.38)
	mat.roughness = 1.0
	mesh.mesh = sphere
	mesh.material_override = mat
	mesh.scale = Vector3(randf_range(0.8, 1.3), randf_range(0.45, 0.7), randf_range(0.8, 1.3))
	mesh.position = pos
	add_child(mesh)

	var body := StaticBody3D.new()
	body.position = pos
	body.scale = mesh.scale
	var shape := CollisionShape3D.new()
	var sshape := SphereShape3D.new()
	sshape.radius = 0.8 * scale
	shape.shape = sshape
	body.add_child(shape)
	add_child(body)


func _make_lamp(pos: Vector3) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.15, 0.16, 0.18)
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

	var head_mat := StandardMaterial3D.new()
	head_mat.albedo_color = Color(0.9, 0.85, 0.6)
	head_mat.emission_enabled = true
	head_mat.emission = Color(1.0, 0.8, 0.45)
	head_mat.emission_energy_multiplier = 1.5
	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.22
	sphere.height = 0.44
	head.mesh = sphere
	head.material_override = head_mat
	head.position = pos + Vector3(0, 4.7, 0)
	add_child(head)

	var lamp := OmniLight3D.new()
	lamp.position = pos + Vector3(0, 4.6, 0)
	lamp.omni_range = 14.0
	lamp.light_energy = 0.0
	lamp.light_color = Color(1.0, 0.82, 0.5)
	add_child(lamp)
	lamps.append(lamp)


# --- Day/night + zombies ----------------------------------------------------

func _on_phase_changed(phase: int) -> void:
	hud.set_phase(DayNightCycle.PHASE_NAMES[phase])
	var lamps_on := phase == DayNightCycle.Phase.DUSK or phase == DayNightCycle.Phase.NIGHT
	for lamp in lamps:
		lamp.light_energy = 1.6 if lamps_on else 0.0
	if phase == DayNightCycle.Phase.NIGHT:
		spawn_timer.start()
		hud.show_message("NIGHT FALLS — THE DEAD RISE")
	else:
		spawn_timer.stop()
		if phase == DayNightCycle.Phase.DAWN:
			hud.show_message("SUNRISE — THE HORDE RETREATS")
		for z in zombies:
			z.despawn()
		zombies.clear()


func _spawn_zombie() -> void:
	if zombies.size() >= MAX_ZOMBIES or player == null or not is_instance_valid(player):
		return
	var zombie := Zombie.new()
	zombie.setup(player)
	var angle := randf() * TAU
	var distance := randf_range(22.0, 42.0)
	zombie.global_position = player.global_position \
		+ Vector3(cos(angle) * distance, 0.1, sin(angle) * distance)
	add_child(zombie)
	zombies.append(zombie)
	zombie.died.connect(_on_zombie_died)


func _on_zombie_died(zombie: Zombie) -> void:
	kills += 1
	hud.set_kills(kills)
	zombies.erase(zombie)
