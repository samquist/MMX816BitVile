extends SimplePlayerProjectile

var hit_targets = []
var start_vel := Vector2.ZERO

func _Setup() -> void:
	animatedSprite.playing = true
	animatedSprite.rotation = start_vel.angle() - PI / 2.0
	if randf() > 0.5:
		animatedSprite.flip_h = true
	set_horizontal_speed(start_vel.x)
	set_vertical_speed(start_vel.y)
	enable_visuals()

func set_direction(new_direction) -> void:
	facing_direction = new_direction

func _Update(_delta) -> void:
	if timer > 0.6:
		disable_damage()
		animatedSprite.modulate = Color(1, 1, 1, max(0.0, (0.8 - timer) / 0.2))
	velocity *= (1.0 - timer / 24.0)
	if timer > 0.8:
		destroy()

func hit(target) -> void:
	if active and not ending and not target in hit_targets:
		hit_targets.append(target)
		target.damage(damage, self)

func _OnDeflect() -> void:
	destroy()

func _OnScreenExit() -> void:
	destroy()
