extends ShoulderWeapon
class_name LegWeapon

export var ground_spawn_y_offset := -10.0
export var air_recoil_velocity := -215.0
export var air_recoil_horizontal_speed := 135.0
export var fire_sound : AudioStream

var air_recoil_active := false

onready var audio: AudioStreamPlayer = $audioStreamPlayer

func get_vertical_aim_input() -> int:
	return 0

func get_spawn_position(_aim_dir: int) -> Vector2:
	var pos = character.legfire_position.position
	if character.is_on_floor():
		pos.y += ground_spawn_y_offset
	return pos

func play_fire_sound() -> void:
	if fire_sound:
		audio.stream = fire_sound
		audio.pitch_scale = rand_range(0.95, 1.05)
		audio.play()

func add_projectile_to_scene(charge_level : int):
	var shot = shots[charge_level].instance()
	get_tree().current_scene.get_node("Objects").add_child(shot, true)
	position_shot(shot)
	if shot is BumpityBoom:
		shot.fired_from_air = not was_on_floor
	if not was_on_floor and air_recoil_velocity < 0.0:
		air_recoil_active = true
		character.set_vertical_speed(air_recoil_velocity, false)
	if shot is GenericProjectile:
		shots_currently_alive += 1
		shot.connect("projectile_end", self, "on_shot_end")
		shot.set_creator(character)
		shot.call_deferred("initialize", character.get_facing_direction())
	else:
		connect_shot_event(shot)
	return shot

func position_shot(shot) -> void:
	var spawn_offset = get_spawn_position(0)
	var facing = character.get_facing_direction()
	if shot is GenericProjectile:
		shot.global_position = character.global_position + Vector2(spawn_offset.x * facing, spawn_offset.y)
	else:
		shot.global_position = character.global_position
		shot.projectile_setup(facing, spawn_offset)

func update_freeze_movement(delta: float, on_floor: bool) -> void:
	if air_recoil_active and not on_floor:
		character.add_vertical_speed(character.gravity * delta)
		if character.get_vertical_speed() > character.maximum_fall_velocity:
			character.set_vertical_speed(character.maximum_fall_velocity, false)
		var dir = 0
		if character.listening_to_inputs:
			if Input.is_action_pressed("move_left"):
				dir -= 1
			if Input.is_action_pressed("move_right"):
				dir += 1
		character.set_direction(dir)
		character.set_horizontal_speed(air_recoil_horizontal_speed * dir)
		return
	air_recoil_active = false
	.update_freeze_movement(delta, on_floor)

func finish_attack() -> void:
	.finish_attack()
	air_recoil_active = false

func cancel_attack() -> void:
	air_recoil_active = false
	.cancel_attack()
