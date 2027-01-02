extends Sprite

export var animation_z := 0.0
export var armor_piece := "undefined"
export var shared := false
export var armorless : Texture
export var hermes_texture : Texture
export var icarus_texture : Texture

const debug_current_armor = ["no_head","no_body","icarus_arms","hermes_legs"]
const palette_shader = preload("res://src/Actors/vile_palette_shader.shader")
const sprite_dir = "res://src/Actors/Player/x_sprites/"

var armor_name : String

func _ready() -> void:
	var _s = get_parent().connect("color",self,"change_palette")
	_s = $"../..".connect("reset",self,"reset_palette")
	for collectible in GameManager.current_armor:
		if not "no" in collectible and armor_piece in collectible:
			armor_name = collectible
			if "hermes" in collectible and hermes_texture:
				texture = hermes_texture
			elif "icarus" in collectible and icarus_texture:
				texture = icarus_texture
			apply_armor_palette()
			return
	if not shared:
		texture = armorless
	apply_armor_palette()

func get_full_armor() -> String:
	var armor_set := 0
	for piece in GameManager.current_armor:
		if "hermes" in piece:
			armor_set += 1
		elif "icarus" in piece:
			armor_set -= 1
	if armor_set == 4:
		return "hermes"
	elif armor_set == -4:
		return "icarus"
	return "no_armor"

func apply_armor_palette() -> void:
	var mat = ShaderMaterial.new()
	mat.shader = palette_shader
	var base_pal = load(sprite_dir + "x_base_palette.png")
	var full = get_full_armor()
	var swap_pal = null
	if full == "hermes":
		swap_pal = load(sprite_dir + "x_v_palette.png")
	elif full == "icarus":
		swap_pal = load(sprite_dir + "x_mkii_palette.png")
	mat.set_shader_param("base_palette", base_pal)
	mat.set_shader_param("swap_palette", swap_pal if swap_pal else base_pal)
	mat.set_shader_param("use_palette_swap", swap_pal != null)
	material = mat

func change_palette(_weapon : WeaponResource) -> void:
	pass

func reset_palette() -> void:
	apply_armor_palette()
