extends ShoulderWeapon

var stream_timer := 0.0
var stream_elapsed := 0.0
var winding_down := false
var loop_tween : SceneTreeTween

onready var fire_loop: AudioStreamPlayer = $fire_loop

func get_aim() -> int:
	return 0

func get_attack_anim(on_floor : bool) -> String:
	return air_animation if not on_floor else ground_animation

func get_spawn_pos() -> Vector2:
	var pos = character.legfire_position.position
	pos.x -= 4.0
	if character.is_on_floor():
		pos.y -= 10.0
	return pos

func spawn_projectile() -> void:
	if has_fired:
		return
	has_fired = true
	stream_timer = 0.0
	stream_elapsed = 0.0
	winding_down = false
	attack_timer = attack_duration + 1.0
	character.animatedSprite.frame = fire_frame
	character.animatedSprite.playing = false
	play_fireloop()
	spawn_flame()
	Event.emit_signal("shot", self)

func start_wind_down() -> void:
	winding_down = true
	stop_fireloop()
	character.animatedSprite.frame = fire_frame + 1
	character.animatedSprite.speed_scale = 2.0
	character.animatedSprite.playing = true
	attack_timer = 0.14

func spawn_flame() -> void:
	var p = shots[0].instance()
	var offset = get_spawn_pos()
	var facing = character.get_facing_direction()
	var rad = deg2rad(9.0 if was_on_floor else 70.0) + deg2rad(rand_range(-6.0, 6.0))
	p.start_vel = Vector2(cos(rad) * facing, sin(rad)) * 245.0
	get_tree().current_scene.get_node("Objects").add_child(p, true)
	p.global_position = character.global_position + Vector2(offset.x * facing, offset.y)
	p.set_creator(character)
	p.call_deferred("initialize", facing)

func update_freeze(_delta : float, on_floor : bool) -> void:
	for move_name in interrupted_moves:
		if character.is_executing(move_name):
			character.force_end(move_name)
	if character.is_executing("Shot"):
		character.stop_shot()
	.update_freeze(_delta, on_floor)

func _physics_process(delta : float) -> void:
	if is_attacking and has_fired and not winding_down:
		character.animatedSprite.frame = fire_frame
		character.animatedSprite.playing = false
		last_frame = fire_frame
		stream_elapsed += delta
		if stream_elapsed >= attack_duration:
			start_wind_down()
			return
		stream_timer += delta
		if stream_timer >= 0.06:
			stream_timer = 0.0
			spawn_flame()

func play_fireloop() -> void:
	if loop_tween:
		loop_tween.kill()
	fire_loop.volume_db = -9.0

func stop_fireloop() -> void:
	if loop_tween:
		loop_tween.kill()
	loop_tween = create_tween()
	loop_tween.tween_property(fire_loop, "volume_db", -80.0, 0.45)

func finish_attack() -> void:
	if not winding_down:
		stop_fireloop()
	winding_down = false
	character.animatedSprite.playing = true
	.finish_attack()

func cancel_attack() -> void:
	if not is_attacking:
		return
	winding_down = false
	if loop_tween:
		loop_tween.kill()
	fire_loop.volume_db = -80.0
	character.animatedSprite.playing = true
	.cancel_attack()
	if arm_cannon.executing:
		arm_cannon.EndAbility()
	if character.get_node("Damage").prevent_knockbacks and character.has_health():
		if character.is_on_floor():
			character.play_animation("weak" if character.is_low_health() else "idle")
		else:
			character.play_animation("fall", air_end_fall_frame)
