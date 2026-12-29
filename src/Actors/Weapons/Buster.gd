extends Weapon
class_name Buster

export var auto_fire_interval := 0.117
export var shot_range := 100.0
var fire_cooldown := 0.0

func _ready() -> void:
	._ready()
	Event.listen("shot_lemon", self,"on_lemon_shot_created")

func _physics_process(delta : float) -> void:
	if fire_cooldown > 0.0:
		fire_cooldown = max(0.0, fire_cooldown - delta)

func on_lemon_shot_created(emitter, shot):
	if emitter != self:
		connect_shot_event(shot)

func fire(_charge_level := 0) -> void:
	if is_cooling_down():
		return
	fire_cooldown = auto_fire_interval * (0.95 if character.has_v_head else 1.0)
	.fire(0)

func add_projectile_to_scene(charge_level) -> void:
	var shot = .add_projectile_to_scene(charge_level)
	character.spawn_muzzle_flash(0, character.shot_position.position)
	if shot_range > 0.0:
		shot.max_range = shot_range
		shot.owner_node = character
	shot.get_node("particles2D").emitting = false
	shot.get_node("particles2D").visible = false
	if charge_level < 1:
		Event.emit_signal("shot_lemon", self, shot)

func has_ammo() -> bool:
	return shots_currently_alive < 6

func is_cooling_down() -> bool:
	return fire_cooldown > 0.0

func connect_charged_shot_event(_shot):
	_shot.connect("projectile_started", self,"on_charged_shot_created")
	_shot.connect("projectile_end", self,"on_charged_shot_end")
	if _shot.has_method("set_creator"):
		_shot.set_creator(arm_cannon.character)
	if _shot.has_method("initialize"):
		_shot.call_deferred("initialize",arm_cannon.character.get_facing_direction())
	
