extends Sprite

func setup(color_idx : int, offset_pos : Vector2, facing : int, angle_rad := 0.0) -> void:
	frame = color_idx
	position = Vector2(offset_pos.x * facing, offset_pos.y)
	rotation = Vector2(cos(angle_rad) * facing, sin(angle_rad)).angle()
	flip_v = facing < 0
	Tools.timer(0.06, "queue_free", self)
