extends KinematicBody2D

export var damage := 1.67
export var damage_to_bosses := 3.34
export var damage_to_weakness := 15.0
export var break_guards := false

var aim_direction := 0
var facing_direction := 1
var timer := 0.0
var sound_timer := 0.0
var tick_timer := 0.0
var active := true
var start_pos := Vector2.ZERO
var target_pos := Vector2.ZERO
var targets = []
var shields = []
var hits = {}

onready var sprite: Sprite = $sprite
onready var audio: AudioStreamPlayer2D = $audioStreamPlayer2D
onready var shot_sound: AudioStreamPlayer2D = $shot_sound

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
	var dir = Vector2(cos(angle) * direction, sin(angle))
	position += Vector2(spawn_point.x * direction, spawn_point.y)
	start_pos = position
	target_pos = start_pos + dir * 78.0
	scale = Vector2(0.35, 0.35)
	shot_sound.play()
	audio.play()
	call_deferred("emit_signal", "projectile_started")

func _physics_process(delta : float) -> void:
	if not active:
		return
	timer += delta
	sound_timer += delta
	if sound_timer >= 0.26:
		sound_timer = 0.0
		audio.play()
	tick_timer += delta
	if tick_timer >= 0.19:
		tick_timer = 0.0
		tick_hits()
	sprite.rotation += 22.0 * delta * facing_direction
	if timer < 0.32:
		var t = ease(timer / 0.32, 0.5)
		position = start_pos.linear_interpolate(target_pos, t)
		scale = Vector2.ONE * lerp(0.35, 1.0, t)
	else:
		position = target_pos
		var hover = timer - 0.32
		if hover >= 0.71:
			destroy()
		elif hover >= 0.59:
			scale = Vector2.ONE * lerp(1.0, 0.0, (hover - 0.59) / 0.12)
		else:
			scale = Vector2.ONE

func tick_hits() -> void:
	for s in shields.duplicate():
		if not is_instance_valid(s) or not self in s.colliding_projectiles:
			shields.erase(s)
		elif s.active:
			s.hit_sound.play()
		else:
			var dmg = s.character.get_node_or_null("Damage")
			if dmg and not dmg in targets:
				targets.append(dmg)
	for target in targets.duplicate():
		if not is_instance_valid(target):
			targets.erase(target)
		else:
			deal_hit(target)

func deal_hit(target) -> void:
	var count = hits.get(target, 0)
	if count >= 5:
		return
	if not target.has_method("should_be_damaged") or target.should_be_damaged(self):
		target.damage(damage, self)
		hits[target] = count + 1

func get_facing_direction() -> int:
	return facing_direction

func hit(target) -> void:
	if not active:
		return
	if timer < 0.32:
		target_pos = position
		timer = 0.32
		scale = Vector2.ONE
	if targets.empty() and shields.empty():
		tick_timer = 0.0
	if not target in targets:
		targets.append(target)
	deal_hit(target)

func leave(target) -> void:
	targets.erase(target)

func deflect(body) -> void:
	if active and not body in shields:
		if targets.empty() and shields.empty():
			tick_timer = 0.0
		shields.append(body)

func destroy() -> void:
	if not active:
		return
	active = false
	emit_signal("projectile_end", self)
	queue_free()
