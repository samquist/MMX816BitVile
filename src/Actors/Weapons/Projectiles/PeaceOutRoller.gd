extends SimplePlayerProjectile

export var split_projectile : PackedScene
var fired_from_air := false
onready var sound: AudioStreamPlayer2D = $sound

func _Setup() -> void:
	if fired_from_air:
		var rad = deg2rad(55.0)
		set_horizontal_speed(cos(rad) * 260.0 * get_facing_direction())
		set_vertical_speed(sin(rad) * 260.0)
	else:
		set_horizontal_speed(285.0 * get_facing_direction())
		set_vertical_speed(-30.0)
	enable_visuals()

func set_direction(new_direction) -> void:
	facing_direction = new_direction

func _Update(delta) -> void:
	if not ending:
		process_gravity(delta, 900.0)
		if has_hit_scenery() and get_slide_count() > 0:
			var col = get_slide_collision(0)
			if col.collider.has_method("energize"):
				col.collider.energize()
			split(col.normal, null)
	elif not sound.playing or timer > 1.5:
		queue_free()

func hit(target) -> void:
	if active and not ending:
		target.damage(damage, self)
		var diff = global_position - target.global_position
		if abs(diff.x) >= abs(diff.y):
			split(Vector2(1 if diff.x >= 0 else -1, 0), target)
		else:
			split(Vector2(0, 1 if diff.y >= 0 else -1), target)

func _OnDeflect() -> void:
	if not ending:
		split(Vector2(-facing_direction, 0), null)

func _OnScreenExit() -> void:
	if not ending:
		destroy()

func split(normal : Vector2, ignored_target) -> void:
	if ending:
		return
	disable_visuals()
	remove_from_group("Player Projectile")
	sound.play_rp()
	emit_signal("projectile_end", self)
	var perp = Vector2(-normal.y, normal.x)
	var spawn_pos = global_position + normal * 4.0
	for dir in [perp, -perp]:
		var orb = split_projectile.instance()
		orb.move_dir = dir
		orb.ignored_target = ignored_target
		orb.ignore_timer = 0.5 if ignored_target else 0.0
		get_tree().current_scene.get_node("Objects").call_deferred("add_child", orb, true)
		orb.set_global_position(spawn_pos)
		orb.set_creator(creator)
		orb.call_deferred("initialize", 1 if dir.x >= 0 else -1)
