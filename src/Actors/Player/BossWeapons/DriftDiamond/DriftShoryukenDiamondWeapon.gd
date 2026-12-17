extends BossWeapon

var active_fist

func _ready() -> void:
	can_buffer = false

func is_cooling_down() -> bool:
	return is_instance_valid(active_fist) or .is_cooling_down()

func buster_notify_cooldown_end() -> void:
	if not is_cooling_down():
		.buster_notify_cooldown_end()

func fire_regular() -> void:
	if is_instance_valid(active_fist):
		return
	play(weapon.sound)
	active_fist = instantiate_projectile(weapon.regular_shot)
	set_position_as_shot_position(active_fist)
	active_fist.connect("projectile_end", self, "_on_fist_done")

func _on_fist_done(_shot) -> void:
	active_fist = null

func _on_Forced_ability_start(_ability) -> void:
	pass
