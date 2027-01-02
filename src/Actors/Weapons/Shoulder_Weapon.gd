extends Weapon
class_name ShoulderWeapon

export var attack_duration := 0.45
export var freeze_movement := true
export var cooldown_time := 0.27
export var fire_frame := 0
export var wait_for_animation := false
export var ground_animation := "shot_strong"
export var ground_up_animation := "shot_strong_up"
export var ground_down_animation := "shot_strong_down"
export var air_animation := "shot_strong_air"
export var air_up_animation := "shot_strong_air_up"
export var air_down_animation := "shot_strong_air_down"
export var air_end_fall_frame := 5
export var anim_speed_scale := 1.0
export var muzzle_color := -1
export var weapon : Resource

const interrupted_moves = ["Jump", "DashJump", "AirJump", "WallJump", "DashWallJump", "AirDash", "Dash", "Walk", "WallSlide"]
const blocking_states = ["Damage", "Death", "Forced", "WeaponStasis", "Ride"]

var is_attacking := false
var attack_timer := 0.0
var cooldown_timer := 0.0
var aim_dir := 0
var was_on_floor := false
var active_anim := ""
var last_frame := 0
var has_fired := false

func _ready() -> void:
	Event.listen("damage",self,"cancel_attack")
	Event.listen("player_death",self,"cancel_attack")
	character.listen("cutscene_deactivate",self,"end_for_cutscene")
	Event.listen("enemy_kill",self,"on_enemy_kill")
	character.listen("received_damage",self,"cancel_attack")

func has_ammo() -> bool:
	return shots_currently_alive < max_shots_alive

func should_unlock(collectible : String) -> bool:
	return weapon != null and weapon.collectible == collectible

func is_cooling_down() -> bool:
	return is_attacking or cooldown_timer > 0.0

func get_aim() -> int:
	var up = Input.is_action_pressed("move_up") or Input.is_action_pressed("up_emulated")
	var down = Input.is_action_pressed("move_down") or Input.is_action_pressed("down_emulated")
	if up and not down:
		return -1
	if down and not up:
		return 1
	return 0

func get_spawn_pos() -> Vector2:
	if aim_dir > 0:
		return character.altfire_position.position
	if aim_dir < 0 and character.altfiredown_position:
		return character.altfiredown_position.position
	if character.altfireup_position:
		return character.altfireup_position.position
	return character.altfire_position.position

func position_shot(shot) -> void:
	shot.global_position = character.global_position
	if "aim_direction" in shot:
		shot.aim_direction = aim_dir
	shot.projectile_setup(character.get_facing_direction(), get_spawn_pos())

func get_attack_anim(on_floor : bool) -> String:
	var anim = ground_up_animation
	if not on_floor:
		if aim_dir < 0:
			anim = air_down_animation
		elif aim_dir > 0:
			anim = air_animation
		else:
			anim = air_up_animation
	elif aim_dir < 0:
		anim = ground_down_animation
	elif aim_dir > 0:
		anim = ground_animation
	var frames = character.animatedSprite.frames
	if frames.has_animation(anim):
		return anim
	return air_animation if not on_floor else ground_animation

func land_animation() -> void:
	active_anim = get_attack_anim(true)
	var max_f = character.animatedSprite.frames.get_frame_count(active_anim) - 1
	if last_frame > max_f:
		last_frame = max_f
	character.play_animation(active_anim, last_frame)

func update_freeze(_delta : float, on_floor : bool) -> void:
	character.set_vertical_speed(0, on_floor)
	character.set_horizontal_speed(0)

func get_muzzle_angle() -> float:
	if aim_dir < 0:
		return deg2rad(-70.0)
	elif aim_dir > 0:
		return 0.0
	return deg2rad(-45.0)

func get_muzzle_pos() -> Vector2:
	return get_spawn_pos()

func spawn_projectile() -> void:
	if has_fired:
		return
	has_fired = true
	add_projectile_to_scene(0)
	if muzzle_color >= 0:
		character.spawn_muzzle_flash(muzzle_color, get_muzzle_pos(), get_muzzle_angle())
	Event.emit_signal("shot", self)

func fire(_charge_level := 0) -> void:
	if is_cooling_down() or shots.empty() or not character.has_control():
		return
	aim_dir = get_aim()
	was_on_floor = character.is_on_floor()
	active_anim = get_attack_anim(was_on_floor)
	last_frame = 0
	has_fired = false
	
	var speed = anim_speed_scale * (1.03 if character.has_v_head else 1.0)
	attack_timer = attack_duration
	if wait_for_animation:
		var frames = character.animatedSprite.frames
		var anim_dur = float(frames.get_frame_count(active_anim)) / (frames.get_animation_speed(active_anim) * speed)
		attack_timer = max(attack_duration, anim_dur)
	if character.has_v_head:
		attack_timer = max(0.1, attack_timer - 0.03)
	
	is_attacking = true
	cooldown_timer = max(0.0, cooldown_time - (0.02 if character.has_v_head else 0.0))
	if freeze_movement:
		for move_name in interrupted_moves:
			if character.is_executing(move_name):
				character.force_end(move_name)
		character.set_horizontal_speed(0)
		character.set_vertical_speed(0, was_on_floor)
	
	character.animatedSprite.speed_scale = speed
	character.play_animation(active_anim, 0)
	if fire_frame <= 0:
		spawn_projectile()

func finish_attack() -> void:
	if not has_fired and character.has_health() and not character.is_executing_either(blocking_states):
		spawn_projectile()
	is_attacking = false
	attack_timer = 0.0
	active_anim = ""
	character.animatedSprite.speed_scale = 1.0
	if not character.has_health() or character.is_executing_either(blocking_states):
		return
	if character.is_on_floor():
		character.play_animation("weak" if character.is_low_health() else "idle")
	else:
		character.play_animation("fall", air_end_fall_frame)
		var fall = character.get_executing_ability("Fall")
		if fall:
			fall.changed_animation = true

func on_enemy_kill(enemy) -> void:
	# bosses send the string "boss", regular enemies send themselves
	if typeof(enemy) == TYPE_STRING and enemy == "boss":
		end_for_cutscene()

func end_for_cutscene() -> void:
	if not is_attacking:
		return
	cancel_attack()
	reset_pose()

func reset_pose() -> void:
	if not character.has_health() or character.is_executing_either(blocking_states):
		return
	character.animatedSprite.speed_scale = 1.0
	character.animatedSprite.playing = true
	if character.is_on_floor():
		character.play_animation("weak" if character.is_low_health() else "idle")
	else:
		character.play_animation("fall", air_end_fall_frame)

func cancel_attack() -> void:
	is_attacking = false
	attack_timer = 0.0
	active_anim = ""
	has_fired = true
	character.animatedSprite.speed_scale = 1.0

func _physics_process(delta : float) -> void:
	if is_attacking:
		if not character.has_health() or not character.has_control() or character.is_executing_either(blocking_states):
			cancel_attack()
			reset_pose()
			return
		var on_floor = character.is_on_floor()
		if not was_on_floor and on_floor:
			land_animation()
			was_on_floor = true
		elif character.get_animation() == active_anim:
			last_frame = character.animatedSprite.frame
		else:
			var max_f = character.animatedSprite.frames.get_frame_count(active_anim) - 1
			last_frame = min(last_frame + 1, max_f)
			character.play_animation(active_anim, last_frame)
		if not has_fired and last_frame >= fire_frame:
			spawn_projectile()
		if freeze_movement:
			update_freeze(delta, on_floor)
		attack_timer -= delta
		if attack_timer <= 0.0:
			finish_attack()
	elif cooldown_timer > 0.0:
		cooldown_timer = max(0.0, cooldown_timer - delta)
