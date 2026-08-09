class_name Zombie
extends CharacterBody3D
## A shambling night-hunter. Chases the player, attacks in melee range,
## dies to headshots faster. Builds its own body procedurally.

signal died(zombie: Zombie)

const ATTACK_RANGE := 1.9
const ATTACK_COOLDOWN := 1.1

var speed := 3.0
var sprint_speed := 4.2
var max_hp := 70.0
var attack_damage := 12.0

var variant := "shambler"
var hp := 70.0
var target: Player
var can_attack := true
var is_dead := false
var is_despawned := false

var body_material: StandardMaterial3D
var head_material: StandardMaterial3D


## "shambler" (test range) or "corrupted" (Nephilim-made villager).
func set_variant(kind: String) -> void:
	variant = kind


func setup(player: Player) -> void:
	target = player


func _ready() -> void:
	add_to_group("enemies")
	if variant == "corrupted":
		speed = 3.5
		sprint_speed = 4.8
		max_hp = 85.0
		attack_damage = 14.0
		hp = max_hp
	_build_body()


func _build_body() -> void:
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.75
	var col := CollisionShape3D.new()
	col.shape = capsule
	col.position.y = 0.875
	add_child(col)

	var skin_color := Color(0.34, 0.4, 0.24)
	var head_color := Color(0.48, 0.53, 0.33)
	if variant == "corrupted":
		skin_color = Color(0.46, 0.42, 0.38)
		head_color = Color(0.52, 0.47, 0.42)

	body_material = StandardMaterial3D.new()
	body_material.albedo_color = skin_color
	body_material.roughness = 1.0
	head_material = StandardMaterial3D.new()
	head_material.albedo_color = head_color
	head_material.roughness = 0.9

	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.35
	body_mesh.height = 1.7
	body.mesh = body_mesh
	body.material_override = body_material
	body.position.y = 0.85
	add_child(body)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.21
	head_mesh.height = 0.42
	head.mesh = head_mesh
	head.material_override = head_material
	head.position.y = 1.62
	add_child(head)

	var arm_mesh := CapsuleMesh.new()
	arm_mesh.radius = 0.07
	arm_mesh.height = 0.9
	for side in [-1.0, 1.0]:
		var arm := MeshInstance3D.new()
		arm.mesh = arm_mesh
		arm.material_override = body_material
		arm.position = Vector3(side * 0.42, 1.15, -0.1)
		arm.rotation_degrees.z = -side * 25.0
		add_child(arm)

	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(1.0, 0.1, 0.05)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(1.0, 0.1, 0.05)
	eye_mat.emission_energy_multiplier = 2.0
	for side in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.035
		eye_mesh.height = 0.07
		eye.mesh = eye_mesh
		eye.material_override = eye_mat
		eye.position = Vector3(side * 0.09, 1.68, -0.19)
		add_child(eye)

	if variant == "corrupted":
		var cloth_mat := StandardMaterial3D.new()
		cloth_mat.albedo_color = Color(0.16, 0.1, 0.08)
		cloth_mat.roughness = 1.0
		var cloth := MeshInstance3D.new()
		var cloth_mesh := BoxMesh.new()
		cloth_mesh.size = Vector3(0.52, 0.55, 0.3)
		cloth.mesh = cloth_mesh
		cloth.material_override = cloth_mat
		cloth.position = Vector3(0, 1.05, -0.08)
		add_child(cloth)

		var brand_mat := StandardMaterial3D.new()
		brand_mat.albedo_color = Color(0.9, 0.05, 0.05)
		brand_mat.emission_enabled = true
		brand_mat.emission = Color(1.0, 0.1, 0.05)
		brand_mat.emission_energy_multiplier = 3.0
		var brand := MeshInstance3D.new()
		var brand_mesh := SphereMesh.new()
		brand_mesh.radius = 0.06
		brand_mesh.height = 0.12
		brand.mesh = brand_mesh
		brand.material_override = brand_mat
		brand.position = Vector3(0, 1.08, -0.32)
		add_child(brand)


func _physics_process(delta: float) -> void:
	if is_dead or is_despawned or not is_instance_valid(target):
		velocity.x = 0.0
		velocity.z = 0.0
		velocity.y -= 9.8 * delta
		move_and_slide()
		return
	var to_target := target.global_position - global_position
	to_target.y = 0.0
	var dist := to_target.length()
	if dist > ATTACK_RANGE:
		var move_speed := sprint_speed if dist > 12.0 else speed
		var dir := to_target / maxf(dist, 0.001)
		velocity.x = dir.x * move_speed
		velocity.z = dir.z * move_speed
		if dist > 0.1:
			look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z))
	else:
		velocity.x = 0.0
		velocity.z = 0.0
		if can_attack:
			can_attack = false
			target.take_damage(attack_damage)
			_attack_again()
	velocity.y -= 9.8 * delta
	move_and_slide()


func _attack_again() -> void:
	await get_tree().create_timer(ATTACK_COOLDOWN).timeout
	if is_instance_valid(self):
		can_attack = true


func take_damage(dmg: float, _hit_point: Vector3 = Vector3.ZERO, is_headshot := false) -> void:
	if is_dead or is_despawned:
		return
	hp -= dmg * (2.0 if is_headshot else 1.0)
	_flash_hit()
	if hp <= 0.0:
		die()


func _flash_hit() -> void:
	body_material.emission_enabled = true
	body_material.emission = Color(1.0, 0.15, 0.1)
	body_material.emission_energy_multiplier = 3.0
	head_material.emission_enabled = true
	head_material.emission = Color(1.0, 0.15, 0.1)
	head_material.emission_energy_multiplier = 3.0
	var tween := create_tween()
	tween.tween_property(body_material, "emission_energy_multiplier", 0.0, 0.25)
	tween.parallel().tween_property(head_material, "emission_energy_multiplier", 0.0, 0.25)


func die() -> void:
	if is_dead:
		return
	is_dead = true
	set_physics_process(false)
	collision_layer = 0
	collision_mask = 0
	died.emit(self)
	var tween := create_tween()
	var fall_rotation := Vector3(rotation.x + PI / 2.0, rotation.y, rotation.z)
	tween.tween_property(self, "rotation", fall_rotation, 0.45)
	tween.tween_callback(queue_free)


func despawn() -> void:
	## Called at daybreak: the horde retreats back into the dark.
	if is_despawned or is_dead:
		return
	is_despawned = true
	set_physics_process(false)
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector3.ONE * 0.01, 0.6)
	tween.tween_callback(queue_free)
