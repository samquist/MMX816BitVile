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
var frames_cache = {}
var active_overlays = {}

onready var character = get_parent()
onready var playerSprite = character.get_node("animatedSprite")
onready var gun_sprite = playerSprite.get_node_or_null("gun")
onready var head_sprite = playerSprite.get_node_or_null("head")
onready var body_sprite = playerSprite.get_node_or_null("body")
onready var arms_sprite = playerSprite.get_node_or_null("arms")
onready var legs_sprite = playerSprite.get_node_or_null("legs")
onready var overlay_sprites = [legs_sprite, body_sprite, head_sprite, arms_sprite, gun_sprite]

func _ready() -> void:
	setup_layers()

func setup_layers() -> void:
	if base_frames or not nogun_texture:
		return
	base_frames = playerSprite.frames
	var nogun_frames = get_frames_for_texture(nogun_texture)
	var cur_anim = playerSprite.animation
	var cur_frame = playerSprite.frame
	var cur_playing = playerSprite.playing
	playerSprite.frames = nogun_frames
	playerSprite.animation = cur_anim
	playerSprite.frame = cur_frame
	playerSprite.playing = cur_playing
	for node_name in ["Shot", "AltFire", "LegFire"]:
		var ability = character.get_node_or_null(node_name)
		if ability and "normal_sprites" in ability:
			ability.normal_sprites = nogun_frames
	for sprite in overlay_sprites:
		if sprite:
			sprite.playing = false
			sprite.visible = false
	apply_overlay(gun_sprite, gun_texture)

func display(full_part_name : String) -> void:
	if not base_frames:
		setup_layers()
	var prefix = ""
	if "icarus" in full_part_name:
		prefix = "icarus"
	elif "hermes" in full_part_name:
		prefix = "hermes"
	else:
		return
	var part = full_part_name.replace("icarus_", "").replace("hermes_", "")
	if part == "body":
		var g_tex = get(prefix + "_gun_texture")
		apply_overlay(gun_sprite, g_tex if g_tex else gun_texture)
		apply_overlay(body_sprite, get(prefix + "_body_texture"))
	elif part == "head":
		apply_overlay(head_sprite, get(prefix + "_head_texture"))
	elif part == "arms":
		apply_overlay(arms_sprite, get(prefix + "_arms_texture"))
	elif part == "legs":
		apply_overlay(legs_sprite, get(prefix + "_legs_texture"))

func apply_overlay(sprite : AnimatedSprite, tex : Texture) -> void:
	if not sprite:
		return
	if not tex:
		active_overlays.erase(sprite)
		sprite.visible = false
		return
	active_overlays[sprite] = tex
	sprite.frames = get_frames_for_texture(tex)
	sprite.animation = playerSprite.animation
	sprite.frame = playerSprite.frame

func get_frames_for_texture(tex : Texture) -> SpriteFrames:
	if tex in frames_cache:
		return frames_cache[tex]
	var frames = SpriteFrames.new()
	frames.resource_name = base_frames.resource_name
	if frames.has_animation("default"):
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
	frames_cache[tex] = frames
	return frames

func is_shooting() -> bool:
	return playerSprite.frames.resource_name == "pointing_cannon"

func _process(_delta: float) -> void:
	var shooting = is_shooting()
	for sprite in overlay_sprites:
		if not sprite:
			continue
		sprite.visible = (sprite in active_overlays) and not shooting
		if sprite.visible:
			if sprite.animation != playerSprite.animation:
				sprite.animation = playerSprite.animation
			if sprite.frame != playerSprite.frame:
				sprite.frame = playerSprite.frame
			sprite.flip_h = playerSprite.flip_h
			sprite.flip_v = playerSprite.flip_v
