extends Control

var equipped_weapons = {
	"ArmWeapons": null,
	"ShoulderWeapons": null,
	"LegWeapons": null,
	"GigaAttacks": null,
}
onready var cover_screen: ColorRect = $"../../CoverScreen"

var weapons = []
var weapon_groups = []
onready var pause: CanvasLayer = $"../.."
onready var giga_attacks = $"../Armor Group/GigaAttacks"

func is_equipped(choice : Control) -> bool:
	return equipped_weapons[choice.get_parent().name] == choice

func equip(choice : X8TextureButton) -> bool:
	var group = choice.get_parent()
	if group.name == "GigaAttacks" and equipped_weapons["GigaAttacks"] == choice:
		equipped_weapons["GigaAttacks"] = null
		if equipped_weapons["ArmWeapons"]:
			equipped_weapons["ArmWeapons"].equip_on_player()
		return false
	if equipped_weapons[group.name] != choice:
		clear_player_projectiles()
	equipped_weapons[group.name] = choice
	choice.equip_on_player()
	for option in group.get_children():
		if option != choice:
			option.dim()
	return true

func clear_player_projectiles() -> void:
	for p in get_tree().get_nodes_in_group("Player Projectile"):
		if is_instance_valid(p) and p.has_method("destroy"):
			p.destroy()

func on_unlock_buttons() -> void:
	call_deferred("give_focus_to_first_weapon")

func give_focus_to_first_weapon() -> void:
	var first = equipped_weapons["ArmWeapons"]
	if first:
		first.silent = true
		first.grab_focus()

func find_button(group, player_weapon):
	for w in group.get_children():
		if w.visible and w.weapon == player_weapon:
			return w
	return null

func set_weapon_as_player_current_weapon() -> void:
	for weapon in weapons:
		if not weapon.weapon:
			weapon.set_player_weapon()
	if GameManager.is_player_in_scene():
		var shot = GameManager.player.get_node("Shot")
		var alt_fire = GameManager.player.get_node("AltFire")
		var leg_fire = GameManager.player.get_node("LegFire")
		var arm_btn = find_button($ArmWeapons, shot.arm_weapon)
		var shoulder_btn = find_button($ShoulderWeapons, alt_fire.current_weapon)
		var leg_btn = find_button($LegWeapons, leg_fire.current_weapon)
		equipped_weapons["ArmWeapons"] = arm_btn if arm_btn else $"ArmWeapons/X Buster"
		equipped_weapons["ShoulderWeapons"] = shoulder_btn if shoulder_btn else $"ShoulderWeapons/Front Runner"
		equipped_weapons["LegWeapons"] = leg_btn if leg_btn else $"LegWeapons/Bumpity Boom"
		equipped_weapons["GigaAttacks"] = find_button(giga_attacks, shot.current_weapon)
	else:
		if not equipped_weapons["ArmWeapons"]:
			equipped_weapons["ArmWeapons"] = $"ArmWeapons/X Buster"
		if not equipped_weapons["ShoulderWeapons"]:
			equipped_weapons["ShoulderWeapons"] = $"ShoulderWeapons/Front Runner"
		if not equipped_weapons["LegWeapons"]:
			equipped_weapons["LegWeapons"] = $"LegWeapons/Bumpity Boom"

func _ready() -> void:
	weapon_groups = get_children()
	weapon_groups.append(giga_attacks)
	for group in weapon_groups:
		for weapon in group.get_children():
			weapons.append(weapon)
	var _s = pause.connect("pause_starting",self,"show_weapons")
	_s = pause.connect("unlock_buttons",self,"on_unlock_buttons")

func show_weapons() -> void:
	for weapon in weapons:
		if weapon.name in GameManager.collectibles or weapon.name in ["X Buster", "Front Runner", "Bumpity Boom"]:
			weapon.visible = true
		elif weapon.name == "Giga Impact":
			if GameManager.is_player_in_scene():
				weapon.visible = GameManager.player.is_full_armor() == "hermes"
		elif weapon.name == "X Drive":
			if GameManager.is_player_in_scene():
				weapon.visible = GameManager.player.is_full_armor() == "icarus"
		else:
			weapon.visible = false
	for group in weapon_groups:
		group.visible = false
		for weapon in group.get_children():
			if weapon.visible:
				group.visible = true
				break
	
	set_weapon_as_player_current_weapon()
	for weapon in weapons:
		weapon.modulate = Color.white if is_equipped(weapon) else Color.dimgray
