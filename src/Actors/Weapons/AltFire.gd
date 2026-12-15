extends Shot
class_name AltFire

export var default_weapon_path : NodePath

var default_weapon

signal alt_weapon_changed(new_weapon)

func _ready() -> void:
	if active and default_weapon == null:
		default_weapon = find_default_weapon()
		if default_weapon and current_weapon == null:
			equip_weapon(default_weapon)

func find_default_weapon():
	if default_weapon_path != NodePath():
		return get_node_or_null(default_weapon_path)
	for weapon in weapons:
		if weapon is ShoulderWeapon and weapon.active:
			return weapon
	var buster = get_node_or_null("Buster")
	if buster:
		return buster
	return weapons[0] if weapons.size() > 0 else null

func _StartCondition() -> bool:
	if not current_weapon or not character.has_control():
		return false
	if character.is_alt_fire_attacking():
		return false
	if current_weapon.is_cooling_down():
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

func uses_arm_layer() -> bool:
	return current_weapon is ShoulderWeapon and current_weapon.uses_arm_pointing_layer

func enable_animation_layer() -> void:
	if uses_arm_layer():
		.enable_animation_layer()
	else:
		if character.is_executing("Shot"):
			character.stop_shot()
		character.set_animation_layer(normal_sprites)
		disabled_layer = true

func disable_animation_layer() -> void:
	if uses_arm_layer():
		.disable_animation_layer()

func set_buster_as_weapon() -> void:
	equip_default_weapon()

func equip_default_weapon() -> void:
	if not default_weapon:
		default_weapon = find_default_weapon()
	if default_weapon:
		equip_weapon(default_weapon)

func equip_weapon(weapon) -> void:
	if not weapon:
		return
	if current_weapon is ShoulderWeapon and current_weapon != weapon:
		current_weapon.cancel_attack()
	set_current_weapon(weapon)
	emit_signal("alt_weapon_changed", current_weapon)

func unlock_weapon(collectible: String) -> void:
	for child in get_children():
		if child.has_method("should_unlock") and child.should_unlock(collectible):
			child.active = true
	update_list_of_weapons()

func weapon_cooldown_ended(_weapon) -> void:
	pass

func switch_to_icarus() -> void:
	pass

func switch_to_hermes() -> void:
	pass

