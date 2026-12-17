extends SimplePlayerProjectile

var move_dir := Vector2.RIGHT
var ignored_target = null
var ignore_timer := 0.0
var overlapping_ignored := false
var hit_targets = []

func _Setup() -> void:
	set_horizontal_speed(move_dir.x * 340.0)
	set_vertical_speed(move_dir.y * 340.0)
	enable_visuals()

func set_direction(new_direction) -> void:
	facing_direction = new_direction

func _Update(delta) -> void:
	if ignore_timer > 0.0:
		ignore_timer -= delta
		if ignore_timer <= 0.0 and overlapping_ignored and is_instance_valid(ignored_target):
			overlapping_ignored = false
			hit(ignored_target)
	if not ending and timer >= 0.85:
		destroy()

func hit(target) -> void:
	if not active or ending:
		return
	if target == ignored_target and ignore_timer > 0.0:
		overlapping_ignored = true
		return
	if not target in hit_targets:
		hit_targets.append(target)
		target.damage(damage, self)

func leave(target) -> void:
	if target == ignored_target:
		overlapping_ignored = false

func _OnDeflect() -> void:
	destroy()

func _OnScreenExit() -> void:
	destroy()

func _on_lamp_entered(body) -> void:
	if active and not ending and body.has_method("energize"):
		body.energize()
