extends "res://src/Actors/Props/RideArmor/RepeatAnimation.gd"

const base_pilot_frames = preload("res://src/Actors/Props/RideArmor/pilot_sprites/ra_x.res")

func _ready() -> void:
	material = GameManager.player.animatedSprite.material
	visible = false

func _on_signal() -> void:
	if not GameManager.player.get_node("Armor").show_armor_sprites:
		visible = false
		return
	var part = name.replace("_armor", "")
	var file_part = "chest" if part == "body" else part
	for piece in GameManager.player.current_armor:
		if piece == "hermes_" + part:
			set_armor_texture("res://src/Actors/Props/RideArmor/pilot_sprites/ra_v_" + file_part + ".png")
			return
		elif piece == "icarus_" + part:
			set_armor_texture("res://src/Actors/Props/RideArmor/pilot_sprites/ra_mkii_" + file_part + ".png")
			return
	visible = false

func set_armor_texture(path : String) -> void:
	var tex = load(path)
	if not tex:
		visible = false
		return
	frames = GameManager.player.get_node("Armor").make_frames(base_pilot_frames, tex)
	visible = true
