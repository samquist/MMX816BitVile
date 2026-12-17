extends X8TextureButton
onready var ammo: TextureProgress = get_node("ammo/current")
onready var parent = get_parent()
var weapons_container

export var weapon_resource : Resource
var weapon

func _ready() -> void:
	weapons_container = menu.get_node("pause/Weapons")
	call_deferred("set_player_weapon")
	var _s = menu.connect("pause_starting",self,"on_start")
	if weapon_resource:
		texture_normal = weapon_resource.icon

func on_start() -> void:
	if not weapon:
		set_player_weapon()
	ammo.value = get_bar_value()

func get_bar_value() -> float:
	if weapon:
		return inverse_lerp(0.0,weapon.max_ammo,weapon.current_ammo) * 28
	return 28.0

func set_player_weapon() -> void:
	if not weapon_resource or not GameManager.is_player_in_scene():
		return
	var ability_name = "Shot"
	if parent.name == "ShoulderWeapons":
		ability_name = "AltFire"
	elif parent.name == "LegWeapons":
		ability_name = "LegFire"
	for path in [ability_name, "Shot"]:
		var ability = GameManager.player.get_node_or_null(path)
		if not ability:
			continue
		for _weapon in ability.get_children():
			if "weapon" in _weapon and _weapon.weapon and _weapon.weapon.collectible == weapon_resource.collectible:
				weapon = _weapon
				return

func equip_on_player() -> void:
	if not GameManager.is_player_in_scene():
		return
	if parent.name == "ShoulderWeapons":
		var alt_fire = GameManager.player.get_node("AltFire")
		if name == "Front Runner" or not weapon:
			alt_fire.equip_default_weapon()
			GlobalVariables.set("equipped_shoulder", "")
		else:
			alt_fire.equip_weapon(weapon)
			GlobalVariables.set("equipped_shoulder", weapon.name)
	elif parent.name == "LegWeapons":
		var leg_fire = GameManager.player.get_node("LegFire")
		if name == "Bumpity Boom" or not weapon:
			leg_fire.equip_default_weapon()
			GlobalVariables.set("equipped_leg", "")
		else:
			leg_fire.equip_weapon(weapon)
			GlobalVariables.set("equipped_leg", weapon.name)
	else:
		var shot = GameManager.player.get_node("Shot")
		if name == "X Buster" or not weapon:
			shot.equip_buster()
			GlobalVariables.set("equipped_arm", "")
		else:
			shot.set_current_weapon(weapon)
			if parent.name == "ArmWeapons":
				GlobalVariables.set("equipped_arm", weapon.name)
	Savefile.save()

func _on_focus_entered() -> void:
	play_sound()
	flash()

func _on_focus_exited() -> void:
	if weapons_container.is_equipped(self):
		return
	else:
		dim()

func on_press() -> void:
	if weapons_container.equip(self):
		strong_flash()
		Tools.timer(0.075,"play",menu.equip,null,true)
	else:
		flash()
		menu.play_choice_sound()
