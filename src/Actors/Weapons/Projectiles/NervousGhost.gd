extends KinematicBody2D

export var damage := 3.75
export var damage_to_bosses := 7.5
export var damage_to_weakness := 15.0
export var break_guards := false
export var line_frames : Array
const bypass_shield := true

var aim_direction := 0
var facing_direction := 1
var timer := 0.0
var active := true
var hit_targets = []

onready var ray: RayCast2D = $rayCast2D
onready var line: Line2D = $line
onready var start_ball: AnimatedSprite = $start
onready var collision: AnimatedSprite = $collision
onready var collider: CollisionShape2D = $collisionShape2D
onready var audio: AudioStreamPlayer2D = $audioStreamPlayer2D

signal projectile_started
signal projectile_end(projectile)

func _ready() -> void:
	Event.listen("disable_unneeded_objects", self, "destroy")

func projectile_setup(direction : int, spawn_point : Vector2, _launcher_velocity := 0.0) -> void:
	facing_direction = direction
	var angle = deg2rad(-45.0)
	if aim_direction < 0:
		angle = deg2rad(-70.0)
	elif aim_direction > 0:
		angle = 0.0
	var dir_vec = Vector2(cos(angle) * direction, sin(angle))
	position += Vector2(spawn_point.x * direction, spawn_point.y)
	rotation = dir_vec.angle()
	update_laser()
	collider.disabled = false
	audio.play()
	call_deferred("emit_signal", "projectile_started")

func update_laser() -> void:
	ray.force_raycast_update()
	var dist = 400.0
	if ray.is_colliding():
		dist = max(0.0, to_local(ray.get_collision_point()).x)
		collision.position.x = dist
		collision.visible = true
	else:
		collision.visible = false
	line.points[0].x = min(4.0, dist)
	line.points[1].x = dist
	collider.shape.extents = Vector2(max(1.0, dist * 0.5), 3.0)
	collider.position.x = dist * 0.5

func _physics_process(delta : float) -> void:
	if not active:
		return
	line.texture = line_frames[collision.frame]
	update_laser()
	timer += delta
	if timer >= 0.2:
		var t = clamp((timer - 0.2) / 0.05, 0.0, 1.0)
		line.width = lerp(16.0, 0.0, t)
		start_ball.scale = Vector2.ONE * (1.0 - t)
		collision.scale = Vector2.ONE * (1.0 - t)
	if timer >= 0.25:
		destroy()

func get_facing_direction() -> int:
	return facing_direction

func hit(target) -> void:
	if active and not target in hit_targets:
		hit_targets.append(target)
		target.damage(damage, self)

func leave(_target) -> void:
	pass

func deflect(_body) -> void:
	pass

func destroy() -> void:
	if not active:
		return
	active = false
	line.visible = false
	start_ball.visible = false
	collision.visible = false
	collider.set_deferred("disabled", true)
	remove_from_group("Player Projectile")
	emit_signal("projectile_end", self)
	if audio.playing:
		audio.connect("finished", self, "queue_free")
	else:
		queue_free()
