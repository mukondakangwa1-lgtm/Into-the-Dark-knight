class_name Weapon
extends Node3D
## Hitscan assault rifle with procedural visuals. Attached to the player's
## camera rig. Auto fire, recoil, spread, reload and ammo management.

signal ammo_changed(current: int, reserve: int)

var damage := 25.0
var fire_range := 300.0
var fire_interval := 0.11
var mag_size := 30
var start_reserve := 90
var reload_time := 1.6
var recoil_pitch := 0.011
var recoil_yaw := 0.004
var spread := 0.012
var semi_auto := false

var ammo_in_mag := 30
var reserve := 90
var is_reloading := false
var can_fire := true
var player: Player

var muzzle_flash: OmniLight3D
var flash_mesh: MeshInstance3D
var flash_timer: Timer
var fire_timer: Timer


## Re-tunes the weapon (e.g. into an old hunting rifle) before use.
func configure(p_damage: float, p_mag: int, p_reserve: int, p_interval: float, \
		p_reload: float, p_semi: bool, p_spread: float = 0.012) -> void:
	damage = p_damage
	mag_size = p_mag
	start_reserve = p_reserve
	fire_interval = p_interval
	reload_time = p_reload
	semi_auto = p_semi
	spread = p_spread
	ammo_in_mag = mag_size
	reserve = start_reserve


func setup(owner_player: Player) -> void:
	player = owner_player
	_build_gun()
	fire_timer = Timer.new()
	fire_timer.one_shot = true
	fire_timer.wait_time = fire_interval
	fire_timer.timeout.connect(func() -> void: can_fire = true)
	add_child(fire_timer)
	flash_timer = Timer.new()
	flash_timer.one_shot = true
	flash_timer.wait_time = 0.05
	flash_timer.timeout.connect(_hide_flash)
	add_child(flash_timer)


func try_fire() -> void:
	if not can_fire or is_reloading or ammo_in_mag <= 0 or player == null:
		return
	if semi_auto and not Input.is_action_just_pressed("fire"):
		return
	can_fire = false
	ammo_in_mag -= 1
	fire_timer.start()
	_shoot_hitscan()
	_show_flash()
	player.add_recoil(recoil_pitch, randf_range(-recoil_yaw, recoil_yaw))
	ammo_changed.emit(ammo_in_mag, reserve)
	if ammo_in_mag == 0:
		start_reload()


func start_reload() -> void:
	if is_reloading or ammo_in_mag >= mag_size or reserve <= 0:
		return
	is_reloading = true
	if player != null and player.hud != null:
		player.hud.set_reloading(true)
	await get_tree().create_timer(reload_time).timeout
	if not is_instance_valid(self):
		return
	var needed := mag_size - ammo_in_mag
	var take := mini(needed, reserve)
	ammo_in_mag += take
	reserve -= take
	is_reloading = false
	if player != null and is_instance_valid(player) and player.hud != null:
		player.hud.set_reloading(false)
	ammo_changed.emit(ammo_in_mag, reserve)


func _shoot_hitscan() -> void:
	var cam := player.camera
	var space := get_world_3d().direct_space_state
	var forward := -cam.global_transform.basis.z
	forward = forward.rotated(cam.global_transform.basis.x, randf_range(-spread, spread))
	forward = forward.rotated(cam.global_transform.basis.y, randf_range(-spread, spread))
	var from := cam.global_position
	var to := from + forward * fire_range
	var query := PhysicsRayQueryParameters3D.create(from, to)
	var exclude: Array[RID] = []
	exclude.append(player.get_rid())
	query.exclude = exclude
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return
	var collider: Object = hit.collider
	if collider.has_method("take_damage"):
		var hit_node := collider as Node3D
		var is_headshot := false
		if hit_node != null:
			is_headshot = hit.position.y > hit_node.global_position.y + 1.3
		collider.call("take_damage", DAMAGE, hit.position, is_headshot)


func _build_gun() -> void:
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.13, 0.14, 0.16)
	metal.roughness = 0.55
	metal.metallic = 0.4
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.06, 0.07, 0.08)
	dark.roughness = 0.8

	_add_box(self, Vector3(0, 0, -0.26), Vector3(0.085, 0.115, 0.42), metal)
	_add_box(self, Vector3(0, -0.01, 0.12), Vector3(0.07, 0.1, 0.24), dark)
	_add_box(self, Vector3(0, -0.15, -0.2), Vector3(0.06, 0.18, 0.12), dark)
	_add_box(self, Vector3(0, -0.1, 0.02), Vector3(0.05, 0.13, 0.07), dark)
	_add_box(self, Vector3(0, 0.08, -0.55), Vector3(0.02, 0.06, 0.02), metal)

	var barrel := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.022
	cyl.bottom_radius = 0.022
	cyl.height = 0.55
	barrel.mesh = cyl
	barrel.material_override = metal
	barrel.position = Vector3(0, 0.035, -0.6)
	barrel.rotation_degrees.x = 90.0
	add_child(barrel)

	muzzle_flash = OmniLight3D.new()
	muzzle_flash.position = Vector3(0, 0.035, -0.88)
	muzzle_flash.omni_range = 7.0
	muzzle_flash.light_energy = 0.0
	muzzle_flash.light_color = Color(1.0, 0.72, 0.35)
	add_child(muzzle_flash)

	var flash_mat := StandardMaterial3D.new()
	flash_mat.albedo_color = Color(1.0, 0.8, 0.4)
	flash_mat.emission_enabled = true
	flash_mat.emission = Color(1.0, 0.8, 0.4)
	flash_mat.emission_energy_multiplier = 4.0
	flash_mesh = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.07
	sphere.height = 0.14
	flash_mesh.mesh = sphere
	flash_mesh.material_override = flash_mat
	flash_mesh.position = Vector3(0, 0.035, -0.88)
	flash_mesh.visible = false
	add_child(flash_mesh)


func _show_flash() -> void:
	muzzle_flash.light_energy = 3.0
	flash_mesh.visible = true
	flash_timer.start()


func _hide_flash() -> void:
	if not is_inside_tree():
		return
	muzzle_flash.light_energy = 0.0
	flash_mesh.visible = false


func _add_box(parent: Node3D, pos: Vector3, size: Vector3, \
		mat: StandardMaterial3D) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = mat
	mesh.mesh = bm
	mesh.position = pos
	parent.add_child(mesh)
	return mesh
