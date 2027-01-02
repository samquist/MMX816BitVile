extends SimplePlayerProjectile

onready var sound: AudioStreamPlayer2D = $sound
onready var return_sound: AudioStreamPlayer2D = $return_sound

var speed := 330.0
var return_speed := 290.0
var max_distance := 140.0
var start_x := 0.0
var returning := false
var hit_once := false

func _Setup() -> void:
	start_x = global_position.x
	animatedSprite.play("default")
	set_horizontal_speed(speed * facing_direction)
	set_vertical_speed(0)
	enable_visuals()

func _Update(delta) -> void:
	if not returning:
		var origin_x = creator.global_position.x if is_instance_valid(creator) else start_x
		if abs(global_position.x - origin_x) >= max_distance or has_hit_scenery():
			return_sound.play()
			return_to_player()
		return

	if not is_instance_valid(creator) or timer > 3.0:
		finish()
		return

	var target = Vector2(creator.global_position.x + creator.shot_position.position.x * creator.get_facing_direction(), creator.shot_position.global_position.y)
	var dir = target - global_position
	if dir.length() <= 14.0:
		finish()
		return
	global_position += dir.normalized() * return_speed * delta

func process_movement():
	if not returning:
		.process_movement()

func handle_off_screen(delta: float) -> void:
	if not returning:
		.handle_off_screen(delta)

func _OnScreenExit() -> void:
	if not returning:
		return_sound.play()
		return_to_player()

func return_to_player() -> void:
	if returning:
		return
	returning = true
	timer = 0.0
	animatedSprite.play("return")
	disable_damage()
	remove_from_group("Player Projectile")
	collision_layer = 0
	collision_mask = 0

func _DamageTarget(_body) -> int:
	if returning or hit_once:
		return 0
	hit_once = true
	return ._DamageTarget(_body)

func _OnHit(_target_remaining_HP) -> void:
	sound.play()
	return_to_player()

func _OnDeflect() -> void:
	return_to_player()

func finish() -> void:
	if sound.playing:
		active = false
		visible = false
		emit_signal("projectile_end", self)
		sound.connect("finished", self, "queue_free")
	else:
		destroy()
