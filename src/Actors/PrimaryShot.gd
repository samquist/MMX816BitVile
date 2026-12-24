extends Shot
class_name PrimaryShot

export var upgraded := false
var current_weapon_index := 0
var charge_level := 0
var charged_shot := true
var arm_weapon
onready var damage: Node2D = $"../Damage"
onready var charge: Node2D = $"../Charge"
onready var chargesound: AudioStreamPlayer = $charge


func _ready() -> void:
	if active:
		Event.listen("charged_shot_release",self,"charged_shot_release")
		Event.listen("weapon_select_left",self,"change_current_weapon_left")
		Event.listen("weapon_select_right",self,"change_current_weapon_right")
		Event.listen("weapon_select_buster",self,"set_buster_as_weapon")
		Event.listen("select_weapon",self,"direct_weapon_select")
		Event.listen("add_to_ammo_reserve",self,"_on_add_to_ammo_reserve")

func charged_shot_release(_charge_level):
	if not character.has_control():
		Log("Couldn't charged fire, character has no control")
		return
	if current_weapon.has_ammo() or current_weapon_is_buster():
		if not current_weapon.is_cooling_down():
			fire_charged(_charge_level)
	elif has_infinite_charged_ammo():
		if current_weapon.name == "GigaCrash":
			if current_weapon.has_ammo():
				fire_charged(_charge_level)
			return
		if not current_weapon_is_buster() and _charge_level < 3:
			return
		if not current_weapon.is_cooling_down():
			fire_charged(_charge_level)

func fire_charged(_charge_level) -> void:
	Log("Firing Charged")
	charge_level = _charge_level
	if executing:
		EndAbility()
	ExecuteOnce()

func Should_Execute() -> bool:
	if active and not conflicting_abilities():
		if current_weapon_is_automatic():
			if action_pressed():
				input = get_action_value()
				return true
		elif check_all_actions_for_input():
			input = get_action_value()
			return true
	return false

func _StartCondition() -> bool:
	if current_weapon and character.has_control():
		if current_weapon.name == "XDrive":
			return current_weapon.has_ammo()
		if current_weapon_is_buster():
			return not current_weapon.is_cooling_down() and current_weapon.has_ammo()
		elif not current_weapon.is_cooling_down():
			return has_infinite_regular_ammo() or current_weapon.has_ammo()
		else:
			Log("Couldn't fire, either cooling down or character has no control")
			Log("Weapon: " + current_weapon.name + ", cooldown: " + str(current_weapon.timer))
			save_shot()
	return false

func _EndCondition() -> bool:
	if current_weapon and current_weapon.name == "DriftDiamond" and current_weapon.active_shots.size() > 0:
		return false
	if current_weapon_is_automatic() and action_pressed() and character.has_control():
		return false
	return ._EndCondition()

func _Update(_delta: float) -> void:
	if got_hit():
		return
	
	if not is_initial_frame():
		if current_weapon_is_automatic():
			if action_pressed() and _StartCondition():
				fire(current_weapon)
		elif action_just_pressed():
			if _StartCondition():
				fire(current_weapon)

func save_shot() -> void:
	if action_just_pressed() and current_weapon.can_buffer:
		if not damage.executing and not current_weapon.last_fired_shot_was_charged:
			Log("Saving fire for next available frame")
			next_shot_ready = true

func manual_save_shot() -> void:
	Log("Saving fire for next available frame manually")
	next_shot_ready = true

func fire (weapon):
	enable_animation_layer()
	restart_animation()
	weapon.fire(charge_level)
	timer = 0.0
	charge_level = 0
	#Log("Fired at " + str(OS.get_ticks_msec()))

func get_giga_cycle() -> Array:
	var list = []
	if arm_weapon and arm_weapon.active:
		list.append(arm_weapon)
	for weapon in weapons:
		if weapon.name in ["GigaCrash", "XDrive"] and weapon.active:
			list.append(weapon)
	return list

func set_buster_as_weapon() -> void:
	if arm_weapon and arm_weapon.active:
		set_current_weapon(arm_weapon)
	else:
		.set_buster_as_weapon()

func equip_buster() -> void:
	arm_weapon = null
	.set_buster_as_weapon()

func change_current_weapon_left():
	var list = get_giga_cycle()
	if list.size() <= 1:
		return
	Log("Changing weapon left")
	var index = list.find(current_weapon)
	if index - 1 < 0:
		set_current_weapon(list[list.size() - 1])
	else:
		set_current_weapon(list[index - 1])
	Log("New weapon: " + current_weapon.name)

func change_current_weapon_right():
	var list = get_giga_cycle()
	if list.size() <= 1:
		return
	Log("Changing weapon right")
	var index = list.find(current_weapon)
	if index + 1 > list.size() - 1:
		set_current_weapon(list[0])
	else:
		set_current_weapon(list[index + 1])
	Log("New weapon: " + current_weapon.name)

func set_current_weapon(weapon):
	current_weapon = weapon
	if weapon and not weapon.name in ["GigaCrash", "XDrive"]:
		arm_weapon = weapon
	update_character_palette()
	Log("Changed Weapon to " + current_weapon.name)
	Event.emit_signal("changed_weapon", current_weapon)
	next_shot_ready = false

func direct_weapon_select(weapon_resource):
	for weapon in get_giga_cycle():
		if "weapon" in weapon:
			if weapon.weapon == weapon_resource:
				set_current_weapon(weapon)
				return

func update_character_palette() -> void:
	if not current_weapon:
		set_buster_as_weapon()
	if current_weapon_is_buster():
		character.change_palette(current_weapon.get_palette(),false)
	else:
		character.change_palette(current_weapon.get_palette())

func current_weapon_is_buster() -> bool:
	return "Buster" in current_weapon.name

func current_weapon_is_automatic() -> bool:
	return current_weapon is Buster

func get_charged_level():
	if charge.executing:
		charge_level = charge.get_charge_level()
		charge.EndAbility()
		return charge_level
	return 0

func weapon_cooldown_ended(_weapon) -> void:
	if next_shot_ready and character.listening_to_inputs and not current_weapon.is_cooling_down():
		if has_infinite_regular_ammo() or current_weapon.has_ammo():
			Log("Starting saved shot")
			next_shot_ready = false
			if executing:
				EndAbility()
			ExecuteOnce()
	
func unlock_weapon(collectible : String) -> void:
	for child in get_children():
		if child is BossWeapon:
			if child.should_unlock(collectible):
				child.active = true

func _on_add_to_ammo_reserve(amount) -> void:
	var lowest_ammo_weapon

	for weapon in weapons:
		if weapon is BossWeapon:
			if lowest_ammo_weapon:
				if weapon.current_ammo < lowest_ammo_weapon.current_ammo:
					lowest_ammo_weapon = weapon
			else:
				if weapon.current_ammo < 28:
					lowest_ammo_weapon = weapon
	
	if lowest_ammo_weapon:
		lowest_ammo_weapon.increase_ammo(amount)
		if lowest_ammo_weapon != current_weapon:
			chargesound.play()
