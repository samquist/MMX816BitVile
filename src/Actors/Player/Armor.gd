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

export var show_armor_sprites := false

const sprite_dir = "res://src/Actors/Player/x_sprites/"

var base_frames : SpriteFrames
var leftarm_frames : SpriteFrames
var leftarm_missile_frames : SpriteFrames
var leftarm_punch_frames : SpriteFrames

var normal_layer_frames = {}
var leftarm_layer_frames = {}
var missile_arms_frames : SpriteFrames
var punch_arms_frames : SpriteFrames

onready var character = get_parent()
onready var shot_ability = character.get_node("Shot")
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
	leftarm_frames = shot_ability.arm_pointing_sprites
	var nogun_frames = make_frames(base_frames, nogun_texture)
	leftarm_missile_frames = make_frames(leftarm_frames, load(sprite_dir + "x_leftarm_missile.png"))
	leftarm_punch_frames = make_frames(leftarm_frames, load(sprite_dir + "x_leftarm_punch.png"))
	var anim = playerSprite.animation
	playerSprite.frames = nogun_frames
	playerSprite.animation = anim
	shot_ability.normal_sprites = nogun_frames
	character.get_node("AltFire").normal_sprites = nogun_frames
	character.get_node("LegFire").normal_sprites = nogun_frames
	for sprite in layers:
		sprite.playing = false
		sprite.visible = false
	set_layer(gun_sprite, gun_texture)
	character.listen("equipped_armor", self, "update_armor_palette")
	update_armor_palette()

func update_armor_palette() -> void:
	var full = character.is_full_armor()
	var base_pal = load(sprite_dir + "x_base_palette.png")
	var swap_pal = null
	if full == "hermes":
		swap_pal = load(sprite_dir + "x_v_palette.png")
	elif full == "icarus":
		swap_pal = load(sprite_dir + "x_mkii_palette.png")
	var all_sprites = [playerSprite] + layers
	for sprite in all_sprites:
		if sprite.material:
			sprite.material.set_shader_param("base_palette", base_pal)
			sprite.material.set_shader_param("swap_palette", swap_pal if swap_pal else base_pal)
			sprite.material.set_shader_param("use_palette_swap", swap_pal != null)

func display(part_name : String) -> void:
	if not show_armor_sprites:
		return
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
		set_layer(arms_sprite, hermes_arms_texture, sprite_dir + "x_v_arms_leftarm.png")
		missile_arms_frames = make_frames(leftarm_frames, load(sprite_dir + "x_v_arms_leftarm_missile.png"))
		punch_arms_frames = make_frames(leftarm_frames, load(sprite_dir + "x_v_arms_leftarm_punch.png"))
	elif part_name == "icarus_arms":
		set_layer(arms_sprite, icarus_arms_texture, sprite_dir + "x_mkii_arms_leftarm.png")
		missile_arms_frames = make_frames(leftarm_frames, load(sprite_dir + "x_mkii_arms_leftarm_missile.png"))
		punch_arms_frames = make_frames(leftarm_frames, load(sprite_dir + "x_mkii_arms_leftarm_punch.png"))
	elif part_name == "hermes_legs":
		set_layer(legs_sprite, hermes_legs_texture)
	elif part_name == "icarus_legs":
		set_layer(legs_sprite, icarus_legs_texture)

func set_layer(sprite : AnimatedSprite, tex : Texture, leftarm_path := "") -> void:
	if not tex:
		normal_layer_frames.erase(sprite)
		leftarm_layer_frames.erase(sprite)
		sprite.frames = null
		sprite.visible = false
		return
	normal_layer_frames[sprite] = make_frames(base_frames, tex)
	if leftarm_path != "":
		var la_tex = load(leftarm_path)
		if la_tex:
			leftarm_layer_frames[sprite] = make_frames(leftarm_frames, la_tex)
	sprite.frames = normal_layer_frames[sprite]
	sprite.animation = playerSprite.animation
	sprite.frame = playerSprite.frame

func make_frames(source_frames : SpriteFrames, tex : Texture) -> SpriteFrames:
	var frames = SpriteFrames.new()
	frames.resource_name = source_frames.resource_name
	frames.remove_animation("default")
	for anim in source_frames.get_animation_names():
		frames.add_animation(anim)
		frames.set_animation_speed(anim, source_frames.get_animation_speed(anim))
		frames.set_animation_loop(anim, source_frames.get_animation_loop(anim))
		for i in range(source_frames.get_frame_count(anim)):
			var frame_tex = source_frames.get_frame(anim, i)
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
	var wname = shot_ability.current_weapon.name if shot_ability.current_weapon else ""
	var target_pointing = leftarm_frames
	if wname == "BlastLauncher":
		target_pointing = leftarm_missile_frames
	elif wname == "DriftDiamond":
		target_pointing = leftarm_punch_frames
	if shot_ability.arm_pointing_sprites != target_pointing:
		shot_ability.arm_pointing_sprites = target_pointing
		if playerSprite.frames.resource_name == "pointing_cannon":
			playerSprite.frames = target_pointing
	var shooting = playerSprite.frames.resource_name == "pointing_cannon"
	for sprite in layers:
		var target_frames = null
		if shooting:
			if sprite == arms_sprite and wname == "BlastLauncher" and missile_arms_frames:
				target_frames = missile_arms_frames
			elif sprite == arms_sprite and wname == "DriftDiamond" and punch_arms_frames:
				target_frames = punch_arms_frames
			else:
				target_frames = leftarm_layer_frames.get(sprite, null)
		else:
			target_frames = normal_layer_frames.get(sprite, null)
		if sprite.frames != target_frames:
			sprite.frames = target_frames
		sprite.visible = sprite.frames != null
		if sprite.visible:
			sprite.animation = playerSprite.animation
			sprite.frame = playerSprite.frame
			sprite.flip_h = playerSprite.flip_h
			sprite.flip_v = playerSprite.flip_v
