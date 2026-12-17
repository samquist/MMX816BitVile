extends SimplePlayerProjectile

var hit_targets = []
var start_vel := Vector2.ZERO
var dimmed := false
onready var light: Light2D = $light

func _Setup() -> void:
	animatedSprite.playing = true
	animatedSprite.rotation = start_vel.angle() - PI / 2.0
	if randf() > 0.5:
		animatedSprite.flip_h = true
	set_horizontal_speed(start_vel.x)
	set_vertical_speed(start_vel.y)
	light.light(0.28, Vector2(2.0, 1.5), Color.gold)
	enable_visuals()

func set_direction(new_direction) -> void:
	facing_direction = new_direction

func _Update(_delta) -> void:
	if timer > 0.45 and not dimmed:
		dimmed = true
		light.dim(0.35, 0)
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
