class_name DayNightCycle
extends Node3D
## Drives the sun, moon, sky, ambient light and fog through a full
## day/night cycle. Night falls hard: it gets genuinely dark, and only
## flashlights and lamps keep the world visible.

signal phase_changed(phase: int)

enum Phase { DAWN, DAY, DUSK, NIGHT }

const PHASE_NAMES := ["DAWN", "DAY", "DUSK", "NIGHT"]

@export var start_cycle_time := 0.32
@export var cycle_seconds := 240.0

var sun: DirectionalLight3D
var moon: DirectionalLight3D
var environment: Environment
var sky_material: ProceduralSkyMaterial

var cycle_time := 0.32
var current_phase := Phase.DAY


func _ready() -> void:
	cycle_time = start_cycle_time
	_build_environment()
	_update_sky(0.0)


func _build_environment() -> void:
	sky_material = ProceduralSkyMaterial.new()
	var sky := Sky.new()
	sky.sky_material = sky_material

	environment = Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.55, 0.6, 0.68)
	environment.ambient_light_energy = 0.85
	environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	environment.fog_enabled = true
	environment.fog_density = 0.0008
	environment.fog_light_color = Color(0.55, 0.6, 0.68)
	var env_node := WorldEnvironment.new()
	env_node.environment = environment
	add_child(env_node)

	sun = DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.95, 0.85)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 120.0
	add_child(sun)

	moon = DirectionalLight3D.new()
	moon.light_color = Color(0.55, 0.65, 1.0)
	moon.light_energy = 0.0
	moon.shadow_enabled = true
	add_child(moon)


func _physics_process(delta: float) -> void:
	cycle_time = fmod(cycle_time + delta / cycle_seconds, 1.0)
	_update_sky(delta)


func _update_sky(_delta: float) -> void:
	var elevation_deg := -25.0 + 115.0 * (0.5 - 0.5 * cos(cycle_time * TAU))
	var daylight := clampf((elevation_deg + 6.0) / 55.0, 0.0, 1.0)

	sun.rotation_degrees.x = elevation_deg - 90.0
	sun.light_energy = lerpf(0.0, 1.15, daylight)
	moon.rotation_degrees.x = sun.rotation_degrees.x + 180.0
	moon.light_energy = lerpf(0.35, 0.0, daylight)

	var warmth := 1.0 - daylight
	sun.light_color = Color(1.0, 0.95 - 0.25 * warmth, 0.85 - 0.35 * warmth)

	var night_top := Color(0.012, 0.014, 0.03)
	var day_top := Color(0.25, 0.42, 0.72)
	sky_material.sky_top_color = night_top.lerp(day_top, daylight)
	var night_horizon := Color(0.02, 0.03, 0.05)
	var day_horizon := Color(0.75, 0.82, 0.9)
	sky_material.sky_horizon_color = night_horizon.lerp(day_horizon, daylight)
	sky_material.ground_bottom_color = Color(0.008, 0.01, 0.015) \
		.lerp(Color(0.18, 0.22, 0.26), daylight)
	sky_material.ground_horizon_color = sky_material.sky_horizon_color

	environment.ambient_light_energy = lerpf(0.015, 0.85, daylight)
	environment.fog_density = lerpf(0.012, 0.0008, daylight)
	environment.fog_light_color = Color(0.03, 0.05, 0.08).lerp(Color(0.6, 0.65, 0.72), daylight)

	var phase := Phase.DAY
	if daylight < 0.25:
		phase = Phase.NIGHT
	elif daylight < 0.55:
		phase = Phase.DAWN if cycle_time < 0.5 else Phase.DUSK
	if phase != current_phase:
		current_phase = phase
		phase_changed.emit(phase)


func is_night() -> bool:
	return current_phase == Phase.NIGHT
