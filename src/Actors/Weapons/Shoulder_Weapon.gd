extends Weapon
class_name ShoulderWeapon

export var attack_duration := 0.45
export var freeze_movement := true
export var cooldown_time := 0.08
export var fire_frame := 0
export var wait_for_animation := false
export var ground_animation := "shot_strong"
export var ground_up_animation := "shot_strong_up"
export var ground_down_animation := "shot_strong_down"
export var air_animation := "shot_strong_air"
export var air_up_animation := "shot_strong_air_up"
export var air_down_animation := "shot_strong_air_down"
export var air_end_fall_frame := 5
export var uses_arm_pointing_layer := false
export var collectible := ""

const interrupted_moves = [
	"Jump", "DashJump", "AirJump", "WallJump", "DashWallJump",
	"AirDash", "Dash", "Walk", "WallSlide"
]
const blocking_states = ["Damage", "Death", "Forced", "WeaponStasis", "Ride"]

var is_attacking := false
var attack_timer := 0.0
var cooldown_timer := 0.0
var current_aim_direction := 0
var was_on_floor := false
var active_attack_anim := ""
var last_attack_frame := 0
var has_fired := false
var pending_charge := 0

func _ready() -> void:
	Event.listen("damage", self, "cancel_attack")
	Event.listen("player_death", self, "cancel_attack")
	character.listen("cutscene_deactivate", self, "cancel_attack")
	if character.has_signal("received_damage"):
		character.listen("received_damage", self, "cancel_attack")

func has_ammo() -> bool:
	if ammo_per_shot > 0.0 and current_ammo <= 0.0:
		return false
	return shots_currently_alive < max_shots_alive

func is_cooling_down() -> bool:
	return is_attacking or cooldown_timer > 0.0

func should_unlock(item_collectible: String) -> bool:
	return collectible != "" and collectible == item_collectible

func get_vertical_aim_input() -> int:
	var holding_up = Input.is_action_pressed("move_up") or Input.is_action_pressed("up_emulated")
	var holding_down = Input.is_action_pressed("move_down") or Input.is_action_pressed("down_emulated")
	if holding_up and not holding_down:
		return -1
	elif holding_down and not holding_up:
		return 1
	return 0

func get_spawn_position(aim_dir: int) -> Vector2:
	if aim_dir < 0 and character.altfireup_position:
		return character.altfireup_position.position
	if aim_dir > 0 and character.altfiredown_position:
		return character.altfiredown_position.position
	return character.altfire_position.position

func position_shot(shot) -> void:
	shot.global_position = character.global_position
	if shot.has_method("set_aim_direction"):
		shot.set_aim_direction(current_aim_direction)
	shot.projectile_setup(character.get_facing_direction(), get_spawn_position(current_aim_direction))

func connect_charged_shot_event(_shot):
	_shot.connect("projectile_started", self, "on_charged_shot_created")
	_shot.connect("projectile_end", self, "on_charged_shot_end")
	if _shot.has_method("set_creator"):
		_shot.set_creator(arm_cannon.character)
	if _shot.has_method("initialize"):
		_shot.call_deferred("initialize", arm_cannon.character.get_facing_direction())

func get_attack_animation(on_floor: bool) -> String:
	var anim = ground_animation
	if not on_floor:
		if current_aim_direction < 0:
			anim = air_up_animation
		elif current_aim_direction > 0:
			anim = air_down_animation
		else:
			anim = air_animation
	elif current_aim_direction < 0:
		anim = ground_up_animation
	elif current_aim_direction > 0:
		anim = ground_down_animation
	var frames = character.animatedSprite.frames
	if frames.has_animation(anim):
		return anim
	if not on_floor and frames.has_animation(air_animation):
		return air_animation
	if frames.has_animation(ground_animation):
		return ground_animation
	return ""

func get_animation_duration(anim: String) -> float:
	var frames = character.animatedSprite.frames
	if anim != "" and frames.has_animation(anim):
		return float(frames.get_frame_count(anim)) / max(1.0, frames.get_animation_speed(anim))
	return 0.0

func transition_to_ground_animation() -> void:
	var ground_anim = get_attack_animation(true)
	var frames = character.animatedSprite.frames
	if ground_anim == "" or not frames.has_animation(ground_anim):
		return
	
	var cur_frame = character.animatedSprite.frame if character.get_animation() == active_attack_anim else last_attack_frame
	var air_count = max(1, frames.get_frame_count(active_attack_anim)) if frames.has_animation(active_attack_anim) else 1
	var ground_count = max(1, frames.get_frame_count(ground_anim))
	
	var next_frame = cur_frame + 1
	if air_count != ground_count:
		next_frame = round(float(cur_frame + 1) / float(air_count) * float(ground_count))
	next_frame = int(clamp(next_frame, 0, ground_count - 1))
	
	active_attack_anim = ground_anim
	last_attack_frame = next_frame
	character.play_animation(ground_anim, next_frame)

func stop_movement_abilities() -> void:
	for move_name in interrupted_moves:
		if character.is_executing(move_name):
			character.force_end(move_name)

func play_fire_sound() -> void:
	pass

func update_freeze_movement(_delta: float, on_floor: bool) -> void:
	character.set_vertical_speed(0, on_floor)
	character.set_horizontal_speed(0)

func spawn_projectile() -> void:
	if has_fired:
		return
	has_fired = true
	play_fire_sound()
	var level = int(clamp(pending_charge, 0, shots.size() - 1))
	add_projectile_to_scene(level)
	reduce_ammo(ammo_per_shot)
	Event.emit_signal("shot", self)

func fire(charge_level := 0) -> void:
	if is_cooling_down() or shots.empty():
		return
	
	current_aim_direction = get_vertical_aim_input()
	was_on_floor = character.is_on_floor()
	active_attack_anim = get_attack_animation(was_on_floor)
	last_attack_frame = 0
	has_fired = false
	pending_charge = charge_level
	
	var lock_duration = attack_duration
	if wait_for_animation:
		lock_duration = max(attack_duration, get_animation_duration(active_attack_anim))
	
	if lock_duration > 0.0:
		is_attacking = true
		attack_timer = lock_duration
		if freeze_movement:
			stop_movement_abilities()
			character.set_horizontal_speed(0)
			character.set_vertical_speed(0, was_on_floor)
	
	cooldown_timer = cooldown_time
	
	if active_attack_anim != "":
		character.play_animation(active_attack_anim, 0)
	if fire_frame <= 0 or active_attack_anim == "":
		spawn_projectile()

func finish_attack() -> void:
	if not has_fired and character.has_health() and not character.is_executing_either(blocking_states):
		spawn_projectile()
	is_attacking = false
	attack_timer = 0.0
	active_attack_anim = ""
	if not character.has_health() or character.is_executing_either(blocking_states):
		return
	if character.is_on_floor():
		character.play_animation("weak" if character.is_low_health() else "idle")
	else:
		var fall_count = character.animatedSprite.frames.get_frame_count("fall")
		var fall_frame = int(clamp(air_end_fall_frame, 0, max(0, fall_count - 1)))
		character.play_animation("fall", fall_frame)
		var fall_ability = character.get_executing_ability("Fall")
		if fall_ability:
			fall_ability.changed_animation = true

func cancel_attack() -> void:
	is_attacking = false
	attack_timer = 0.0
	active_attack_anim = ""
	has_fired = true

func _physics_process(delta: float) -> void:
	if is_attacking:
		if not character.has_health() or character.is_executing_either(blocking_states):
			cancel_attack()
			return
		var on_floor = character.is_on_floor()
		if not was_on_floor and on_floor:
			transition_to_ground_animation()
			was_on_floor = true
		elif active_attack_anim != "":
			if character.get_animation() == active_attack_anim:
				last_attack_frame = character.animatedSprite.frame
			else:
				var max_frame = max(0, character.animatedSprite.frames.get_frame_count(active_attack_anim) - 1)
				last_attack_frame = int(clamp(last_attack_frame + 1, 0, max_frame))
				character.play_animation(active_attack_anim, last_attack_frame)
		if not has_fired:
			var target_frame = fire_frame
			if active_attack_anim != "":
				var frames = character.animatedSprite.frames
				if frames.has_animation(active_attack_anim):
					target_frame = min(fire_frame, frames.get_frame_count(active_attack_anim) - 1)
			if last_attack_frame >= target_frame:
				spawn_projectile()
		if freeze_movement:
			update_freeze_movement(delta, on_floor)
		attack_timer -= delta
		if attack_timer <= 0.0:
			finish_attack()
	elif cooldown_timer > 0.0:
		cooldown_timer = max(0.0, cooldown_timer - delta)
