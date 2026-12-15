extends SimplePlayerProjectile
class_name BumpityBoom

export var explosion : PackedScene
export var max_travel_distance := 95.0
export var air_max_travel_distance := 140.0
export var air_launch_angle := 70.0

const launch_speed := 210.0
const launch_vertical_speed := -15.0
const air_launch_speed := 260.0
const gravity_force := 900.0
const bounce_restitution := 0.72
const bounce_horizontal_damping := 0.92
const max_fuse_time := 0.85
const destroyer := true

var fired_from_air := false
var last_speed := Vector2.ZERO
var last_position := Vector2.ZERO
var distance_traveled := 0.0
var last_bounce := -1.0

onready var sound: AudioStreamPlayer2D = $sound
onready var particles_2d: Particles2D = $particles2D

func _Setup() -> void:
	last_position = global_position
	distance_traveled = 0.0
	last_bounce = -1.0
	if fired_from_air:
		var rad = deg2rad(air_launch_angle)
		set_horizontal_speed(cos(rad) * air_launch_speed * get_facing_direction())
		set_vertical_speed(sin(rad) * air_launch_speed)
	else:
		set_horizontal_speed(launch_speed * get_facing_direction())
		set_vertical_speed(launch_vertical_speed)
	last_speed = Vector2(get_horizontal_speed(), get_vertical_speed())
	set_rotation(last_speed.angle())
	enable_visuals()

func set_direction(new_direction) -> void:
	facing_direction = new_direction

func _Update(delta) -> void:
	if not ending:
		distance_traveled += global_position.distance_to(last_position)
		last_position = global_position
		
		process_gravity(delta, gravity_force)
		if is_on_floor() or is_on_wall() or is_on_ceiling():
			if fired_from_air or (is_on_floor() and is_on_wall()):
				explode()
				return
			bounce()
		var limit = air_max_travel_distance if fired_from_air else max_travel_distance
		var vel = Vector2(get_horizontal_speed(), get_vertical_speed())
		if distance_traveled >= limit or timer >= max_fuse_time or (timer > 0.1 and vel.length() < 25.0):
			explode()
			return
		
		if vel.length_squared() > 0.01:
			set_rotation(vel.angle())
		last_speed = vel
	
	if ending and timer > 0.5:
		destroy()

func bounce() -> void:
	if timer > last_bounce + 0.02 and get_slide_count() > 0:
		var normal = get_slide_collision(0).normal
		var bounced = last_speed.bounce(normal)
		if abs(normal.y) > 0.5:
			set_vertical_speed(bounced.y * bounce_restitution)
			set_horizontal_speed(last_speed.x * bounce_horizontal_damping)
		else:
			set_horizontal_speed(bounced.x * bounce_restitution)
			set_vertical_speed(bounced.y * bounce_restitution)
		last_bounce = timer
		sound.play_rp()

func _DamageTarget(_body) -> int:
	return 0

func _OnDeflect() -> void:
	explode()

func _OnHit(_remaining_hp) -> void:
	explode()

func explode() -> void:
	if ending:
		return
	set_vertical_speed(0)
	set_horizontal_speed(0)
	instantiate(explosion)
	disable_visuals()
	particles_2d.emitting = false
	ending = true

func instantiate(scene : PackedScene) -> Node2D:
	var instance = scene.instance()
	get_tree().current_scene.get_node("Objects").call_deferred("add_child", instance, true)
	instance.set_global_position(global_position)
	instance.set_creator(creator)
	instance.call_deferred("initialize", get_facing_direction())
	return instance
