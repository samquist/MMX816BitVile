extends SimplePlayerProjectile

export var explosion : PackedScene

var speed := 280.0
var max_distance := 260.0
var start_x := 0.0
var hit_target
const destroyer := true
onready var particles_2d: Particles2D = $particles2D

func _Setup() -> void:
	start_x = global_position.x
	particles_2d.position.x = -8 * facing_direction
	set_horizontal_speed(speed * facing_direction)
	set_vertical_speed(0)
	enable_visuals()

func _Update(_delta) -> void:
	if not ending:
		if abs(global_position.x - start_x) >= max_distance or has_hit_scenery():
			explode()
	elif timer > 0.5:
		destroy()

func _DamageTarget(body) -> int:
	hit_target = body
	return ._DamageTarget(body)

func _OnDeflect() -> void:
	explode()

func _OnHit(_remaining_hp) -> void:
	explode()

func explode() -> void:
	if ending:
		return
	set_vertical_speed(0)
	set_horizontal_speed(0)
	var exp_node = instantiate(explosion)
	if hit_target and "hit_targets" in exp_node:
		exp_node.hit_targets.append(hit_target)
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
