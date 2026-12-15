extends Lemon
class_name FrontRunner

export var up_aim_angle_degrees := 45.0
export var down_aim_angle_degrees := 35.0
export var spawn_forward_offset := 12.0

var aim_direction := 0
var has_aim_direction := false

func set_aim_direction(dir: int) -> void:
	aim_direction = int(clamp(dir, -1, 1))
	has_aim_direction = true

func references_setup(direction) -> void:
	set_direction(direction)
	update_facing_direction()
	scale = Vector2.ONE
	animatedSprite.scale = Vector2.ONE
	$particles2D.scale = Vector2.ONE
	animatedSprite.set_frame(0)
	original_pitch = audio.pitch_scale

func update_facing_direction() -> void:
	if direction.x < 0:
		facing_right = false
	elif direction.x >= 0:
		facing_right = true

func launch_setup(direction, _launcher_velocity := 0.0) -> void:
	if not has_aim_direction:
		aim_direction = get_vertical_aim_input()
	
	var pitch_deg : float = 0.0
	if aim_direction < 0:
		pitch_deg = -up_aim_angle_degrees
	elif aim_direction > 0:
		pitch_deg = down_aim_angle_degrees
	var pitch_rad : float = deg2rad(pitch_deg)
	var dir_vec := Vector2(cos(pitch_rad) * direction, sin(pitch_rad))
	
	position += dir_vec * spawn_forward_offset
	set_horizontal_speed(dir_vec.x * horizontal_velocity)
	set_vertical_speed(dir_vec.y * horizontal_velocity, false)
	
	scale = Vector2.ONE
	rotation = dir_vec.angle()
	animatedSprite.scale = Vector2.ONE
	animatedSprite.flip_v = direction < 0

func get_vertical_aim_input() -> int:
	var holding_up : bool = Input.is_action_pressed("move_up") or Input.is_action_pressed("up_emulated")
	var holding_down : bool = Input.is_action_pressed("move_down") or Input.is_action_pressed("down_emulated")
	if holding_up and not holding_down:
		return -1
	elif holding_down and not holding_up:
		return 1
	return 0

func emit_hit_particle():
	if not emitted_hit_particle:
		hit_particle.emit(1)
		emitted_hit_particle = true

func _on_visibilityNotifier2D_screen_exited() -> void:
	countdown_to_destruction = 0.01

func call_screenexit_event():
	pass

func hit(target):
	if target.damage(damage, self) > 0:
		hit_time = 0.01
		emit_hit_particle()
		countdown_to_destruction = 0.01
		disable_projectile_visual()
		remove_from_group("Player Projectile")
		call_screenexit_event()
		if target.is_in_group("Enemies"):
			Event.emit_signal("charge_hit_enemy")

func deflect(_body) -> void:
	if is_in_group("Player Projectile"):
		disable_visual_and_mechanics()
		$deflect_particle.emit(1)
