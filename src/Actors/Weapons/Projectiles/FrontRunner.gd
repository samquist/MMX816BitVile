extends Lemon
class_name FrontRunner

export var up_angle := 45.0
export var down_angle := 30.0
export var spawn_offset := 12.0

var aim_direction := 0

func references_setup(direction) -> void:
	set_direction(direction)
	update_facing_direction()
	scale = Vector2.ONE
	animatedSprite.scale = Vector2.ONE
	$particles2D.scale = Vector2.ONE
	animatedSprite.set_frame(0)
	original_pitch = audio.pitch_scale

func update_facing_direction() -> void:
	facing_right = direction.x >= 0

func launch_setup(direction, _launcher_velocity := 0.0) -> void:
	var angle = 0.0
	if aim_direction < 0:
		angle = deg2rad(-up_angle)
	elif aim_direction > 0:
		angle = deg2rad(down_angle)
	var dir_vec = Vector2(cos(angle) * direction, sin(angle))
	
	position += dir_vec * spawn_offset
	set_horizontal_speed(dir_vec.x * horizontal_velocity)
	set_vertical_speed(dir_vec.y * horizontal_velocity, false)
	rotation = dir_vec.angle()
	animatedSprite.flip_v = direction < 0

func play_fire_sound(_pitch := true):
	.play_fire_sound(false)

func emit_hit_particle():
	if not emitted_hit_particle:
		hit_particle.emit(1)
		emitted_hit_particle = true

func _on_visibilityNotifier2D_screen_exited() -> void:
	countdown_to_destruction = 0.01

func hit(target):
	if active:
		hit_time = 0.01
		target.damage(damage, self)
		emit_hit_particle()
		countdown_to_destruction = 0.01
		disable_projectile_visual()
		call_deferred("disable_damage")
		remove_from_group("Player Projectile")
		if target.is_in_group("Enemies"):
			Event.emit_signal("charge_hit_enemy")

func deflect(_body) -> void:
	if is_in_group("Player Projectile"):
		disable_visual_and_mechanics()
		$deflect_particle.emit(1)
