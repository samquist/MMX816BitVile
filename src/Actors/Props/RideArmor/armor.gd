extends "res://src/Actors/Props/RideArmor/RepeatAnimation.gd"

const base_pilot_frames = preload("res://src/Actors/Props/RideArmor/pilot_sprites/ra_x.res")

func _ready() -> void:
	material = GameManager.player.animatedSprite.material
	visible = false

func _on_signal() -> void:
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
	var new_frames = SpriteFrames.new()
	new_frames.remove_animation("default")
	for anim in base_pilot_frames.get_animation_names():
		new_frames.add_animation(anim)
		new_frames.set_animation_speed(anim, base_pilot_frames.get_animation_speed(anim))
		new_frames.set_animation_loop(anim, base_pilot_frames.get_animation_loop(anim))
		for i in range(base_pilot_frames.get_frame_count(anim)):
			var frame_tex = base_pilot_frames.get_frame(anim, i)
			if frame_tex is AtlasTexture:
				var at = AtlasTexture.new()
				at.atlas = tex
				at.region = frame_tex.region
				at.margin = frame_tex.margin
				at.filter_clip = frame_tex.filter_clip
				new_frames.add_frame(anim, at)
			else:
				new_frames.add_frame(anim, frame_tex)
	frames = new_frames
	visible = true
