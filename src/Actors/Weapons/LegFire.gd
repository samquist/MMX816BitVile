extends AltFire
class_name LegFire

func find_default_weapon():
	if default_weapon_path != NodePath():
		return get_node_or_null(default_weapon_path)
	for weapon in weapons:
		if weapon is LegWeapon and weapon.active:
			return weapon
	return weapons[0] if weapons.size() > 0 else null
