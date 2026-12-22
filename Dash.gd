extends Movement
class_name Dash

export var dash_duration := 0.25
export var upgraded := false
export var invulnerability_duration := 0.0
export var leeway := 0.1
onready var particles = character.get_node("animatedSprite").get_node("Dash Smoke Particles")
onready var dash_particle = get_node("dash_particle")
var ghost_particle
var sprite_effect
var _dash
var emitted_dash  := false
var left_ground_timer := 0.0
var can_dash := true
const ram_sfx = preload("res://src/Sounds/Ridearmor - Punch.ogg")
const ram_vfx_frames = preload("res://src/Effects/Textures/area_shield.tres")
var recoil_timer := 0.0
var recoil_speed := 0.0
var recoil_tween : SceneTreeTween
var ram_sound : AudioStreamPlayer
var ram_vfx : AnimatedSprite

export var shot_pos_adjust := Vector2 (6,4)
func get_shot_adust_position() -> Vector2:
	return shot_pos_adjust

func _ready() -> void:
	sprite_effect = get_node("duringImage")
	ghost_particle = get_node("particles2D")
	ram_sound = AudioStreamPlayer.new()
	ram_sound.stream = ram_sfx
	ram_sound.volume_db = -8.0
	ram_sound.bus = "SFX"
	add_child(ram_sound)
	ram_vfx = AnimatedSprite.new()
	ram_vfx.frames = ram_vfx_frames
	ram_vfx.animation = "New Anim"
	ram_vfx.scale = Vector2(0.8, 0.8)
	ram_vfx.visible = false
	ram_vfx.playing = true
	add_child(ram_vfx)
	
func get_activation_leeway_time() -> float:
	return leeway

func _Setup() -> void:
	Event.emit_signal("dash")
	set_direction(get_pressed_direction())
	update_bonus_horizontal_only_conveyor()
	emit_particles(particles, true)
	character.reduce_hitbox()
	invulnerable(true)
	emitted_dash = false
	changed_animation = false
	left_ground_timer = 0
	can_dash = true
	recoil_timer = 0.0
	if recoil_tween:
		recoil_tween.kill()
	deactivate_low_jumpcasts()
	jumpcast_timer = 0


func emit_dash_particle():
	if not emitted_dash:
		if get_pressed_direction() != 0:
			_dash = dash_particle.emit(get_pressed_direction())
		else:
			_dash = dash_particle.emit(character.get_facing_direction())
		emitted_dash = true

func _Update(_delta: float) -> void:
	if recoil_timer > 0.0:
		recoil_timer -= _delta
		character.set_horizontal_speed(recoil_speed)
		if character.animatedSprite.frames.has_animation("damage_resist"):
			character.animatedSprite.animation = "damage_resist"
			character.animatedSprite.frame = 2
			character.animatedSprite.playing = false
		if recoil_timer <= 0.0:
			EndAbility()
		return
	process_invulnerability()
	increase_left_ground_timer(_delta)
	if can_dash and should_dash():
		on_dash()
		force_movement(horizontal_velocity)
		emit_dash_particle()
		if not character.is_on_floor():
			character.set_vertical_speed(0)
		if check_dash_ram():
			return
	else:
		can_dash = false
		if left_ground_timer == 0.0: #not left_ground:
			left_ground_timer = 0.01
			character.set_vertical_speed(0)
			invulnerable(false)
		change_animation_if_falling("fall")
		set_movement_and_direction(horizontal_velocity)
		process_gravity(_delta)

func increase_left_ground_timer(_delta: float) -> void:
	if left_ground_timer > 0.0:
		left_ground_timer += _delta


func process_gravity(delta:float, gravity := default_gravity, _s = "null") -> void:
	.process_gravity(delta,gravity)
	activate_low_jumpcasts_after_delay(delta)

func on_dash() -> void: #override
	pass

func synchronize_sprite_effect():
	if invulnerability_duration > 0:
		sprite_effect.frames = character.animatedSprite.frames
		sprite_effect.frame = character.animatedSprite.frame
		sprite_effect.set_scale(Vector2(character.get_facing_direction(), 1))
		ghost_particle.set_scale(Vector2(character.get_facing_direction(), 1))
	

func change_animation_if_falling(_s) -> void:
	EndAbility()
	character.start_dashfall()

func _Interrupt():
	recoil_timer = 0.0
	if recoil_tween:
		recoil_tween.kill()
	ram_vfx.visible = false
	character.animatedSprite.playing = true
	if not changed_animation:
		character.call_deferred("increase_hitbox")
	emit_particles(particles,false)
	invulnerable(false)
	._Interrupt()

func check_dash_ram() -> bool:
	if not ("has_mkii_arms" in character and character.has_mkii_arms):
		ram_vfx.visible = false
		return false
	ram_vfx.visible = true
	ram_vfx.rotation_degrees = 90.0 * character.get_facing_direction()
	character.set_invulnerability(0.05)
	for enemy in get_tree().get_nodes_in_group("Enemies"):
		if is_instance_valid(enemy) and enemy is EnemyDamage and enemy.active and enemy.character.has_health():
			if abs(enemy.global_position.x - character.global_position.x) < 18.0 and abs(enemy.global_position.y - character.global_position.y) < 20.0:
				enemy.damage(3.0, character)
				ram_sound.play()
				character.set_invulnerability(0.25)
				if enemy.character.has_health():
					start_recoil()
					return true
	return false

func start_recoil() -> void:
	can_dash = false
	ram_vfx.visible = false
	recoil_timer = 0.22
	recoil_speed = -character.get_facing_direction() * (horizontal_velocity / 4.0)
	character.set_horizontal_speed(recoil_speed)
	character.set_vertical_speed(-210.0, false)
	if character.animatedSprite.frames.has_animation("damage_resist"):
		character.animatedSprite.animation = "damage_resist"
		character.animatedSprite.frame = 2
		character.animatedSprite.playing = false
	if recoil_tween:
		recoil_tween.kill()
	recoil_tween = create_tween()
	recoil_tween.tween_method(character, "set_vertical_speed", -210.0, 0.0, 0.22)
	emit_particles(particles, false)
	invulnerable(false)

func invulnerable(state : bool):
	if upgraded and invulnerability_duration > 0:
		if state:
			if not name in character.toggleable_invulnerabilities:
				character.toggleable_invulnerabilities.append(name)
		else:
			character.toggleable_invulnerabilities.erase(name)
		sprite_effect.visible = false
		ghost_particle.emitting = state


func process_invulnerability():
	if upgraded and invulnerability_duration > 0:
		synchronize_sprite_effect()
		if timer > invulnerability_duration:
			invulnerable (false)

func should_dash() -> bool:
	return character.is_on_floor()

func _StartCondition() -> bool:
	if facing_a_wall():
		return false
	if should_dash():
		return true
	return false

func _EndCondition() -> bool:
	if recoil_timer > 0.0:
		return false
	if facing_a_wall():
		return true
	
	if character.is_on_floor():
		if left_ground_timer > 0.1:
			on_touch_floor()
			return true
		if not Is_Input_Happening():
			return true
		elif Has_time_ran_out():
			return true
		elif character.facing_right and character.has_just_pressed_left():
			last_time_pressed = 0.0
			return true
		elif not character.facing_right and character.has_just_pressed_right():
			last_time_pressed = 0.0
			return true
	
	return false

func Has_time_ran_out() -> bool:
	return dash_duration < timer

func stop_particles():
	particles.visible = false
