class_name MeleeWeapon
extends Node3D
## The machete: a quick melee swing that hits enemies in a cone in front
## of the player. Visibility = ownership (hidden until picked up).

const DAMAGE := 40.0
const RANGE := 2.4
const COOLDOWN := 0.5
const ARC_ANGLE := 1.2

var player: Player
var ready := true
var pivot: Node3D


func setup(owner_player: Player) -> void:
	player = owner_player
	_build_machete()


func _build_machete() -> void:
	pivot = Node3D.new()
	pivot.position = Vector3(0.28, -0.24, -0.5)
	pivot.rotation = Vector3(-0.15, -0.12, 0.0)
	add_child(pivot)

	var blade_mat := StandardMaterial3D.new()
	blade_mat.albedo_color = Color(0.75, 0.78, 0.82)
	blade_mat.metallic = 0.7
	blade_mat.roughness = 0.35
	var grip_mat := StandardMaterial3D.new()
	grip_mat.albedo_color = Color(0.12, 0.09, 0.06)
	grip_mat.roughness = 0.9

	var blade := MeshInstance3D.new()
	var blade_mesh := BoxMesh.new()
	blade_mesh.size = Vector3(0.045, 0.52, 0.02)
	blade.mesh = blade_mesh
	blade.material_override = blade_mat
	blade.position = Vector3(0, 0.28, 0)
	pivot.add_child(blade)

	var grip := MeshInstance3D.new()
	var grip_mesh := BoxMesh.new()
	grip_mesh.size = Vector3(0.04, 0.2, 0.035)
	grip.mesh = grip_mesh
	grip.material_override = grip_mat
	grip.position = Vector3(0, -0.08, 0)
	pivot.add_child(grip)

	var guard := MeshInstance3D.new()
	var guard_mesh := BoxMesh.new()
	guard_mesh.size = Vector3(0.11, 0.03, 0.05)
	guard.mesh = guard_mesh
	guard.material_override = grip_mat
	guard.position = Vector3(0, 0.03, 0)
	pivot.add_child(guard)


func try_fire() -> void:
	if not visible or not ready or player == null:
		return
	ready = false
	_swing()
	_hit_check()
	await get_tree().create_timer(COOLDOWN).timeout
	if is_instance_valid(self):
		ready = true


func _swing() -> void:
	var tween := create_tween()
	tween.tween_property(pivot, "rotation", Vector3(-1.6, 0.25, 0.0), 0.12)
	tween.tween_property(pivot, "rotation", Vector3(-0.15, -0.12, 0.0), 0.28)


func _hit_check() -> void:
	var cam := player.camera
	var forward := -cam.global_transform.basis.z
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy == null or not is_instance_valid(enemy):
			continue
		var to := enemy.global_position - player.global_position
		var dist := to.length()
		if dist <= RANGE and forward.angle_to(to / maxf(dist, 0.001)) < ARC_ANGLE:
			enemy.take_damage(DAMAGE, player.global_position + to * 0.5)
			return
