extends SimplePlayerProjectile
class_name BumpityBoom

export var explosion : PackedScene

var fired_from_air := false
var last_speed := Vector2.ZERO
var bounced := false

onready var sound: AudioStreamPlayer2D = $sound
onready var particles_2d: Particles2D = $particles2D

func _Setup() -> void:
	if fired_from_air:
		var rad = deg2rad(70.0)
		set_horizontal_speed(cos(rad) * 260.0 * get_facing_direction())
		set_vertical_speed(sin(rad) * 260.0)
	else:
		set_horizontal_speed(210.0 * get_facing_direction())
		set_vertical_speed(-15.0)
	last_speed = Vector2(get_horizontal_speed(), get_vertical_speed())
	set_rotation(last_speed.angle())
	enable_visuals()

func set_direction(new_direction) -> void:
	facing_direction = new_direction

func _Update(delta) -> void:
	if not ending:
		process_gravity(delta, 900.0)
		if has_hit_scenery():
			if fired_from_air or is_on_wall() or is_on_ceiling() or bounced or timer > 0.25:
				explode()
				return
			bounced = true
			bounce()
		var vel = Vector2(get_horizontal_speed(), get_vertical_speed())
		set_rotation(vel.angle())
		last_speed = vel
	
	if ending and timer > 0.5:
		destroy()

func bounce() -> void:
	if get_slide_count() > 0:
		var normal = get_slide_collision(0).normal
		var bounce_vel = last_speed.bounce(normal)
		if abs(normal.y) > 0.5:
			set_vertical_speed(bounce_vel.y * 0.72)
			set_horizontal_speed(last_speed.x * 0.92)
		else:
			set_horizontal_speed(bounce_vel.x * 0.72)
			set_vertical_speed(bounce_vel.y * 0.72)
		sound.play_rp()

func _OnDeflect() -> void:
	explode()

func _OnHit(_remaining_hp) -> void:
	explode()

func explode() -> void:
	if ending:
		return
	instantiate(explosion)
	disable_visuals()
	particles_2d.emitting = false

func instantiate(scene : PackedScene) -> Node2D:
	var instance = scene.instance()
	get_tree().current_scene.get_node("Objects").call_deferred("add_child",instance,true)
	instance.set_global_position(global_position)
	instance.set_creator(creator)
	instance.call_deferred("initialize",get_facing_direction())
	return instance
