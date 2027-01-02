extends Sprite

var timer := 0.0

func setup(color_idx : int, offset_pos : Vector2, facing : int, angle_rad := 0.0) -> void:
	frame = color_idx
	position = Vector2(offset_pos.x * facing, offset_pos.y)
	rotation = Vector2(cos(angle_rad) * facing, sin(angle_rad)).angle()
	flip_v = facing < 0

func _physics_process(delta : float) -> void:
	timer += delta
	if timer >= 0.06:
		queue_free()
