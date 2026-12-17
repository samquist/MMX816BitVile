extends Shot
class_name AltFire
onready var buster: Node2D = get_node_or_null("Buster")
onready var icarus_buster: Node2D = get_node_or_null("Icarus Buster")

func _StartCondition() -> bool:
	if not current_weapon:
		return false
	if character.has_method("has_control") and not character.has_control():
		return false
	if character.is_alt_fire_attacking() or current_weapon.is_cooling_down():
		return false
	return has_infinite_regular_ammo() or current_weapon.has_ammo()

func _EndCondition() -> bool:
	if current_weapon is ShoulderWeapon and current_weapon.is_attacking:
		return false
	return ._EndCondition()

func _Interrupt() -> void:
	if current_weapon is ShoulderWeapon:
		current_weapon.cancel_attack()
	._Interrupt()

func enable_animation_layer() -> void:
	if current_weapon is ShoulderWeapon:
		if character.is_executing("Shot"):
			character.stop_shot()
		character.set_animation_layer(normal_sprites)
		disabled_layer = true
	else:
		.enable_animation_layer()

func disable_animation_layer() -> void:
	if not (current_weapon is ShoulderWeapon):
		.disable_animation_layer()

func set_buster_as_weapon() -> void:
	equip_default_weapon()

func equip_default_weapon() -> void:
	if buster:
		equip_weapon(buster)
	elif weapons.size() > 0:
		equip_weapon(weapons[0])

func equip_weapon(weapon) -> void:
	if current_weapon is ShoulderWeapon and current_weapon != weapon:
		current_weapon.cancel_attack()
	set_current_weapon(weapon)

func unlock_weapon(collectible : String) -> void:
	for child in get_children():
		if child.has_method("should_unlock") and child.should_unlock(collectible):
			child.active = true
	update_list_of_weapons()

func switch_to_icarus():
	pass

func switch_to_hermes():
	pass
