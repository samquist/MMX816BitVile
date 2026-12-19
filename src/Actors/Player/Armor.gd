extends Node2D

export var nogun_texture : Texture
export var gun_texture : Texture

export var hermes_gun_texture : Texture
export var icarus_gun_texture : Texture
export var hermes_head_texture : Texture
export var icarus_head_texture : Texture
export var hermes_body_texture : Texture
export var icarus_body_texture : Texture
export var hermes_arms_texture : Texture
export var icarus_arms_texture : Texture
export var hermes_legs_texture : Texture
export var icarus_legs_texture : Texture

var base_frames : SpriteFrames

onready var character = get_parent()
onready var playerSprite = character.get_node("animatedSprite")
onready var gun_sprite = playerSprite.get_node("gun")
onready var head_sprite = playerSprite.get_node("head")
onready var body_sprite = playerSprite.get_node("body")
onready var arms_sprite = playerSprite.get_node("arms")
onready var legs_sprite = playerSprite.get_node("legs")
onready var layers = [legs_sprite, body_sprite, head_sprite, arms_sprite, gun_sprite]

func _ready() -> void:
	if not nogun_texture:
		return
	base_frames = playerSprite.frames
	var nogun_frames = make_frames(nogun_texture)
	var anim = playerSprite.animation
	playerSprite.frames = nogun_frames
	playerSprite.animation = anim
	character.get_node("Shot").normal_sprites = nogun_frames
	character.get_node("AltFire").normal_sprites = nogun_frames
	character.get_node("LegFire").normal_sprites = nogun_frames
	for sprite in layers:
		sprite.playing = false
		sprite.visible = false
	set_layer(gun_sprite, gun_texture)

func display(part_name : String) -> void:
	if part_name == "hermes_body":
		set_layer(gun_sprite, hermes_gun_texture)
		set_layer(body_sprite, hermes_body_texture)
	elif part_name == "icarus_body":
		set_layer(gun_sprite, icarus_gun_texture)
		set_layer(body_sprite, icarus_body_texture)
	elif part_name == "hermes_head":
		set_layer(head_sprite, hermes_head_texture)
	elif part_name == "icarus_head":
		set_layer(head_sprite, icarus_head_texture)
	elif part_name == "hermes_arms":
		set_layer(arms_sprite, hermes_arms_texture)
	elif part_name == "icarus_arms":
		set_layer(arms_sprite, icarus_arms_texture)
	elif part_name == "hermes_legs":
		set_layer(legs_sprite, hermes_legs_texture)
	elif part_name == "icarus_legs":
		set_layer(legs_sprite, icarus_legs_texture)

func set_layer(sprite : AnimatedSprite, tex : Texture) -> void:
	if not tex:
		sprite.frames = null
		sprite.visible = false
		return
	sprite.frames = make_frames(tex)
	sprite.animation = playerSprite.animation
	sprite.frame = playerSprite.frame

func make_frames(tex : Texture) -> SpriteFrames:
	var frames = SpriteFrames.new()
	frames.resource_name = base_frames.resource_name
	frames.remove_animation("default")
	for anim in base_frames.get_animation_names():
		frames.add_animation(anim)
		frames.set_animation_speed(anim, base_frames.get_animation_speed(anim))
		frames.set_animation_loop(anim, base_frames.get_animation_loop(anim))
		for i in range(base_frames.get_frame_count(anim)):
			var frame_tex = base_frames.get_frame(anim, i)
			if frame_tex is AtlasTexture:
				var at = AtlasTexture.new()
				at.atlas = tex
				at.region = frame_tex.region
				at.margin = frame_tex.margin
				at.filter_clip = frame_tex.filter_clip
				frames.add_frame(anim, at)
			else:
				frames.add_frame(anim, frame_tex)
	return frames

func _process(_delta: float) -> void:
	var shooting = playerSprite.frames.resource_name == "pointing_cannon"
	for sprite in layers:
		sprite.visible = sprite.frames != null and not shooting
		if sprite.visible:
			sprite.animation = playerSprite.animation
			sprite.frame = playerSprite.frame
			sprite.flip_h = playerSprite.flip_h
			sprite.flip_v = playerSprite.flip_v
