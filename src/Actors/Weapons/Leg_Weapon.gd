extends ShoulderWeapon
class_name LegWeapon

export var ground_spawn_y_offset := -10.0
export var air_recoil_velocity := -215.0
export var air_recoil_horizontal_speed := 135.0
export var fire_sound : AudioStream

var air_recoil := false
onready var audio: AudioStreamPlayer = $audioStreamPlayer

func get_aim() -> int:
	return 0

func get_attack_anim(on_floor : bool) -> String:
	return air_animation if not on_floor else ground_animation

func get_muzzle_angle() -> float:
	return 0.0 if was_on_floor else deg2rad(70.0)

func get_muzzle_pos() -> Vector2:
	var angle = get_muzzle_angle()
	return get_spawn_pos() + Vector2(cos(angle), sin(angle))

func get_spawn_pos() -> Vector2:
	var pos = character.legfire_position.position
	if character.is_on_floor():
		pos.y += ground_spawn_y_offset
	return pos

func add_projectile_to_scene(charge_level : int):
	if fire_sound:
		audio.stream = fire_sound
		audio.pitch_scale = rand_range(0.95, 1.05)
		audio.play()
	var shot = shots[charge_level].instance()
	get_tree().current_scene.get_node("Objects").add_child(shot, true)
	var offset = get_spawn_pos()
	var facing = character.get_facing_direction()
	shot.global_position = character.global_position + Vector2(offset.x * facing, offset.y)
	if "fired_from_air" in shot:
		shot.fired_from_air = not was_on_floor
	if not was_on_floor:
		air_recoil = true
		character.set_vertical_speed(air_recoil_velocity, false)
	shots_currently_alive += 1
	shot.connect("projectile_end",self,"on_shot_end")
	shot.set_creator(character)
	shot.call_deferred("initialize", facing)
	return shot

func update_freeze(delta : float, on_floor : bool) -> void:
	if air_recoil and not on_floor:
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
	air_recoil = false
	.update_freeze(delta, on_floor)

func finish_attack() -> void:
	.finish_attack()
	air_recoil = false

func cancel_attack() -> void:
	air_recoil = false
	.cancel_attack()
