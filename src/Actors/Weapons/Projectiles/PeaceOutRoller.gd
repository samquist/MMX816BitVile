extends SimplePlayerProjectile

export var split_projectile : PackedScene
var fired_from_air := false
onready var sound: AudioStreamPlayer2D = $sound

func _Setup() -> void:
	if fired_from_air:
		var rad = deg2rad(70.0)
		set_horizontal_speed(cos(rad) * 260.0 * get_facing_direction())
		set_vertical_speed(sin(rad) * 260.0)
	else:
		set_horizontal_speed(210.0 * get_facing_direction())
		set_vertical_speed(-15.0)
	enable_visuals()

func set_direction(new_direction) -> void:
	facing_direction = new_direction

func _Update(delta) -> void:
	if not ending:
		process_gravity(delta, 900.0)
		if has_hit_scenery() and get_slide_count() > 0:
			var col = get_slide_collision(0)
			if col.collider and col.collider.has_method("energize"):
				col.collider.energize()
			split(col.normal, null)
	elif timer > 0.5:
		destroy()

func hit(target) -> void:
	if active and not ending:
		target.damage(damage, self)
		split(get_enemy_normal(target), target)

func _OnDeflect() -> void:
	if not ending:
		split(Vector2(-facing_direction, 0), null)

func get_enemy_normal(target) -> Vector2:
	var shape_node = target.get_parent().get_node_or_null("area2D/collisionShape2D")
	if "custom_hitbox" in target and target.custom_hitbox:
		shape_node = target.custom_hitbox.get_node_or_null("collisionShape2D")
	var diff = global_position - (shape_node.global_position if shape_node else target.global_position)
	var nx = abs(diff.x)
	var ny = abs(diff.y)
	if shape_node and shape_node.shape is RectangleShape2D:
		nx /= max(shape_node.shape.extents.x, 1.0)
		ny /= max(shape_node.shape.extents.y, 1.0)
	if nx >= ny:
		return Vector2(-facing_direction if diff.x == 0 else sign(diff.x), 0)
	return Vector2(0, -1 if diff.y == 0 else sign(diff.y))

func split(normal : Vector2, ignored_target) -> void:
	if ending:
		return
	disable_visuals()
	remove_from_group("Player Projectile")
	sound.play_rp()
	var tangent = normal.tangent().normalized()
	var spawn_pos = global_position + normal * 4.0
	for dir in [tangent, -tangent]:
		var orb = split_projectile.instance()
		orb.move_dir = dir
		orb.ignored_target = ignored_target
		orb.ignore_timer = 0.5 if ignored_target else 0.0
		get_tree().current_scene.get_node("Objects").call_deferred("add_child", orb, true)
		orb.set_global_position(spawn_pos)
		orb.set_creator(creator)
		orb.call_deferred("initialize", 1 if dir.x >= 0 else -1)
