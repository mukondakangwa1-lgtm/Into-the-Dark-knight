class_name Player
extends CharacterBody3D
## First-person player controller. Builds its own rig (camera, gun, flashlight)
## procedurally, so there is no scene file to keep in sync.

signal health_changed(current: float, max_health: float)

const WALK_SPEED := 5.0
const SPRINT_SPEED := 7.6
const CROUCH_SPEED := 2.4
const JUMP_VELOCITY := 4.6
const GROUND_ACCEL := 16.0
const AIR_ACCEL := 5.0
const MOUSE_SENSITIVITY := 0.0022
const MAX_HEALTH := 100.0
const STAND_HEIGHT := 1.8
const CROUCH_HEIGHT := 1.2
const STAND_EYE := 1.6
const CROUCH_EYE := 1.05
const REGEN_DELAY := 5.0
const REGEN_RATE := 14.0
const GRAVITY := 9.8

var health := MAX_HEALTH
var hud: Hud
var spawn_point := Vector3.ZERO

var camera: Camera3D
var weapon: Weapon
var melee: MeleeWeapon
var flashlight: SpotLight3D
var gun_rig: Node3D
var collision_shape: CollisionShape3D
var capsule_shape: CapsuleShape3D
var active_index := 1
var rifle_unlocked := true

var yaw := 0.0
var pitch := 0.0
var recoil_pitch := 0.0
var recoil_yaw := 0.0
var is_crouching := false
var alive := true
var last_damage_time := -999.0
var bob_time := 0.0
var eye_height := STAND_EYE


func _ready() -> void:
	_build_rig()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _build_rig() -> void:
	capsule_shape = CapsuleShape3D.new()
	capsule_shape.radius = 0.35
	capsule_shape.height = STAND_HEIGHT
	collision_shape = CollisionShape3D.new()
	collision_shape.shape = capsule_shape
	collision_shape.position.y = STAND_HEIGHT / 2.0
	add_child(collision_shape)

	camera = Camera3D.new()
	camera.fov = 70.0
	camera.near = 0.05
	camera.position.y = STAND_EYE
	add_child(camera)
	camera.make_current()

	gun_rig = Node3D.new()
	gun_rig.position = Vector3(0.22, -0.22, -0.55)
	camera.add_child(gun_rig)

	flashlight = SpotLight3D.new()
	flashlight.position = Vector3(0.1, -0.08, -0.2)
	flashlight.spot_range = 45.0
	flashlight.spot_angle = 38.0
	flashlight.light_energy = 4.0
	flashlight.shadow_enabled = true
	camera.add_child(flashlight)

	weapon = Weapon.new()
	weapon.setup(self)
	gun_rig.add_child(weapon)

	melee = MeleeWeapon.new()
	melee.setup(self)
	gun_rig.add_child(melee)


func setup(hud_node: Hud, spawn: Vector3) -> void:
	hud = hud_node
	spawn_point = spawn
	global_position = spawn_point
	if hud != null:
		health_changed.connect(hud.set_health)
		weapon.ammo_changed.connect(hud.set_ammo)
		health_changed.emit(health, MAX_HEALTH)
		weapon.ammo_changed.emit(weapon.ammo_in_mag, weapon.reserve)


func _physics_process(delta: float) -> void:
	rotation.y = yaw
	if not alive:
		velocity = Vector3.ZERO
		move_and_slide()
		return
	_handle_actions()
	_update_movement(delta)
	_update_eye_height(delta)
	_update_camera(delta)
	_update_regen(delta)


func _handle_actions() -> void:
	if Input.is_action_pressed("fire"):
		if active_index == 0:
			melee.try_fire()
		else:
			weapon.try_fire()
	if Input.is_action_just_pressed("reload"):
		weapon.start_reload()
	if Input.is_action_just_pressed("slot_1"):
		_switch_to(0)
	if Input.is_action_just_pressed("slot_2"):
		_switch_to(1)
	if Input.is_action_just_pressed("flashlight"):
		flashlight.visible = not flashlight.visible
	if Input.is_action_just_pressed("crouch"):
		is_crouching = not is_crouching


func _update_movement(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	var sprinting := Input.is_action_pressed("sprint") and input_dir.y < -0.5 and not is_crouching
	var speed := SPRINT_SPEED if sprinting else (CROUCH_SPEED if is_crouching else WALK_SPEED)
	var target := direction * speed
	var accel := GROUND_ACCEL if is_on_floor() else AIR_ACCEL
	var factor := minf(accel * delta, 1.0)
	velocity.x = lerpf(velocity.x, target.x, factor)
	velocity.z = lerpf(velocity.z, target.z, factor)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY
	elif velocity.y < 0.0:
		velocity.y = 0.0
	move_and_slide()


func _update_eye_height(delta: float) -> void:
	var target_eye := CROUCH_EYE if is_crouching else STAND_EYE
	eye_height = lerpf(eye_height, target_eye, minf(delta * 10.0, 1.0))
	if is_crouching:
		capsule_shape.height = CROUCH_HEIGHT
		collision_shape.position.y = CROUCH_HEIGHT / 2.0
	else:
		capsule_shape.height = STAND_HEIGHT
		collision_shape.position.y = STAND_HEIGHT / 2.0
	var speed := Vector2(velocity.x, velocity.z).length()
	var bob := 0.0
	if is_on_floor() and speed > 1.0:
		bob_time += delta * (10.5 if speed > 6.0 else 7.5)
		bob = sin(bob_time) * 0.03 * clampf(speed / 7.0, 0.0, 1.0)
	camera.position.y = eye_height + bob


func _update_camera(delta: float) -> void:
	recoil_pitch = lerpf(recoil_pitch, 0.0, minf(delta * 9.0, 1.0))
	recoil_yaw = lerpf(recoil_yaw, 0.0, minf(delta * 9.0, 1.0))
	camera.rotation.x = pitch + recoil_pitch
	camera.rotation.y = recoil_yaw
	var sprinting := Input.is_action_pressed("sprint") and not is_crouching
	var target_fov := 76.0 if sprinting else 70.0
	camera.fov = lerpf(camera.fov, target_fov, minf(delta * 6.0, 1.0))


func _update_regen(delta: float) -> void:
	if health >= MAX_HEALTH:
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - last_damage_time > REGEN_DELAY:
		health = minf(health + REGEN_RATE * delta, MAX_HEALTH)
		health_changed.emit(health, MAX_HEALTH)


func _input(event: InputEvent) -> void:
	if not alive:
		return
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * MOUSE_SENSITIVITY
		pitch -= event.relative.y * MOUSE_SENSITIVITY
		pitch = clampf(pitch, deg_to_rad(-89.0), deg_to_rad(89.0))


func add_recoil(pitch_amount: float, yaw_amount: float) -> void:
	recoil_pitch += pitch_amount
	recoil_yaw += yaw_amount


func _switch_to(index: int) -> void:
	if index == 1 and not rifle_unlocked:
		return
	if index == 0 and not melee.visible:
		return
	active_index = index
	melee.visible = active_index == 0
	weapon.visible = active_index == 1


## Sets the loadout the player begins a mission with.
func set_start_loadout(with_machete: bool, with_rifle: bool) -> void:
	melee.visible = with_machete
	rifle_unlocked = with_rifle
	weapon.visible = with_rifle
	active_index = 1 if with_rifle else 0


func give_machete() -> void:
	melee.visible = true
	if not rifle_unlocked:
		active_index = 0


func set_rifle_unlocked(unlocked: bool) -> void:
	rifle_unlocked = unlocked
	weapon.visible = unlocked and active_index == 1
	if unlocked:
		weapon.ammo_changed.emit(weapon.ammo_in_mag, weapon.reserve)


func take_damage(dmg: float, _hit_point: Vector3 = Vector3.ZERO, _is_headshot := false) -> void:
	if not alive:
		return
	health = maxf(health - dmg, 0.0)
	last_damage_time = Time.get_ticks_msec() / 1000.0
	health_changed.emit(health, MAX_HEALTH)
	if hud != null:
		hud.flash_damage()
	if health <= 0.0:
		die()


func die() -> void:
	alive = false
	velocity = Vector3.ZERO
	if hud != null:
		hud.show_death()
	await get_tree().create_timer(2.5).timeout
	if not is_instance_valid(self):
		return
	respawn()


func respawn() -> void:
	alive = true
	health = MAX_HEALTH
	global_position = spawn_point
	velocity = Vector3.ZERO
	yaw = 0.0
	pitch = 0.0
	recoil_pitch = 0.0
	recoil_yaw = 0.0
	health_changed.emit(health, MAX_HEALTH)
	if hud != null:
		hud.hide_death()
