extends Weapon
class_name Buster

export var automatic_fire := true
export var auto_fire_interval := 0.16
export var max_auto_shots_alive := 6
export var shot_lifetime := 0.45
export var can_charge := false

var fire_cooldown := 0.0

func _ready() -> void:
	Event.listen("shot_lemon", self, "on_lemon_shot_created")

func _physics_process(delta: float) -> void:
	if fire_cooldown > 0.0:
		fire_cooldown = max(0.0, fire_cooldown - delta)

func on_lemon_shot_created(emitter, shot):
	if emitter != self:
		connect_shot_event(shot)

func fire(_charge_level := 0) -> void:
	if is_cooling_down():
		return
	fire_cooldown = auto_fire_interval
	.fire(0)

func add_projectile_to_scene(charge_level) -> void:
	var shot = .add_projectile_to_scene(charge_level)
	if shot_lifetime > 0.0 and shot is WeaponShot:
		shot.max_lifetime = shot_lifetime
	if charge_level < 1:
		Event.emit_signal("shot_lemon", self, shot)

func has_ammo() -> bool:
	var shot_limit : int = max_auto_shots_alive if automatic_fire and max_auto_shots_alive > 0 else max_shots_alive
	return shots_currently_alive < shot_limit

func is_cooling_down() -> bool:
	return fire_cooldown > 0.0

func connect_charged_shot_event(_shot):
	_shot.connect("projectile_started", self, "on_charged_shot_created")
	_shot.connect("projectile_end", self, "on_charged_shot_end")
	if _shot.has_method("set_creator"):
		_shot.set_creator(arm_cannon.character)
	if _shot.has_method("initialize"):
		_shot.call_deferred("initialize", arm_cannon.character.get_facing_direction())
	
