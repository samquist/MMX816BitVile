extends SimplePlayerProjectile
class_name BumpityBoom

export var explosion : PackedScene

var fired_from_air := false
var last_speed := Vector2.ZERO
var last_pos := Vector2.ZERO
var distance := 0.0
var last_bounce := -1.0
const destroyer := true

onready var sound: AudioStreamPlayer2D = $sound
onready var particles_2d: Particles2D = $particles2D

func _Setup() -> void:
	last_pos = global_position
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
		distance += global_position.distance_to(last_pos)
		last_pos = global_position
		process_gravity(delta, 900.0)
		if is_on_floor() or is_on_wall() or is_on_ceiling():
			if fired_from_air or (is_on_floor() and is_on_wall()):
				explode()
				return
			bounce()
		var limit = 140.0 if fired_from_air else 95.0
		var vel = Vector2(get_horizontal_speed(), get_vertical_speed())
		if distance >= limit or timer >= 0.85 or (timer > 0.1 and vel.length() < 25.0):
			explode()
			return
		set_rotation(vel.angle())
		last_speed = vel
	
	if ending and timer > 0.5:
		destroy()

func bounce() -> void:
	if timer > last_bounce + 0.02 and get_slide_count() > 0:
		var normal = get_slide_collision(0).normal
		var bounced = last_speed.bounce(normal)
		if abs(normal.y) > 0.5:
			set_vertical_speed(bounced.y * 0.72)
			set_horizontal_speed(last_speed.x * 0.92)
		else:
			set_horizontal_speed(bounced.x * 0.72)
			set_vertical_speed(bounced.y * 0.72)
		last_bounce = timer
		sound.play_rp()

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
	get_tree().current_scene.get_node("Objects").call_deferred("add_child",instance,true)
	instance.set_global_position(global_position)
	instance.set_creator(creator)
	instance.call_deferred("initialize",get_facing_direction())
	return instance
