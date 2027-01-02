extends BossWeapon

func _ready() -> void:
	can_buffer = false
	max_shots = 1

func _on_Forced_ability_start(_ability) -> void:
	pass
