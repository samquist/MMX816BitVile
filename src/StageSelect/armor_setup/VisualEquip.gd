extends HBoxContainer

onready var part_options := get_children()
onready var default_part = part_options[1]
onready var armor: Control = $"../../../Armor"
onready var tween := TweenController.new(self,false)
onready var menu: CanvasLayer = $"../../../../.."

var current_armor : Array

const palette_shader = preload("res://src/Actors/vile_palette_shader.shader")
const sprite_dir = "res://src/Actors/Player/x_sprites/"

signal unlocked_hermes
signal unlocked_icarus

func _ready() -> void:
	var _s = menu.connect("initialize",self,"initialize")

func initialize() -> void:
	emit_unlocked_set_signals()
	show_parts()
	update_current_armor()
	for part in part_options:
		part._on_focus_exited()

func show_parts() -> void:
	align()
	for part in part_options:
		part.visible = part.name in GameManager.collectibles
		if part.visible:
			part.modulate = Color.dimgray
			align(part.name)
			update_current_armor()
			if part.name in current_armor:
				part.modulate = Color.white
				equip(part)
	default_part.visible = true

func update_current_armor():
	var all_armor_pieces := get_collected_armor_pieces()
	current_armor = filter_parts(all_armor_pieces)
	emit_current_set_signals()
	print_debug("ArmorSetup: Current armor: " + str(current_armor))

func emit_unlocked_set_signals():
	var hermes_pieces := 0
	var icarus_pieces := 0
	for item in GameManager.collectibles:
		if "hermes" in item: hermes_pieces += 1
		elif "icarus" in item: icarus_pieces += 1
	
	if hermes_pieces == 4: emit_signal("unlocked_hermes")
	if icarus_pieces == 4: emit_signal("unlocked_icarus")
	

func emit_current_set_signals():
	var parts = 0
	for piece in current_armor:
		if "hermes" in piece: parts += 1
		elif "icarus" in piece: parts -= 1
	
	if parts == 4: Event.emit_signal("full_hermes")
	elif parts == -4: Event.emit_signal("full_icarus")
	else: Event.emit_signal("mixed_set")
	update_armor_palette(parts)

func update_armor_palette(parts : int) -> void:
	if not armor or armor.get_child_count() == 0:
		return
	var mat = armor.get_child(0).material
	if not (mat is ShaderMaterial and mat.shader == palette_shader):
		mat = ShaderMaterial.new()
		mat.shader = palette_shader
		for kid in armor.get_children():
			kid.material = mat
	var base_pal = load(sprite_dir + "x_base_palette.png")
	var swap_pal = null
	if parts == 4:
		swap_pal = load(sprite_dir + "x_v_palette.png")
	elif parts == -4:
		swap_pal = load(sprite_dir + "x_mkii_palette.png")
	mat.set_shader_param("base_palette", base_pal)
	mat.set_shader_param("swap_palette", swap_pal if swap_pal else base_pal)
	mat.set_shader_param("use_palette_swap", swap_pal != null)
	

func get_collected_armor_pieces() -> Array:
	var armor_pieces := []
	for collectible in GameManager.collectibles:
		if is_armor(collectible) and not is_in_exceptions(collectible):
			armor_pieces.append(collectible)
	return armor_pieces

func filter_parts(all_armor : Array) -> Array:
	var currently_equipped_pieces := []
	var body_parts_with_armor = []
	var i := all_armor.size()-1
	
	while i >= 0:
		var body_part = get_body_part_name(all_armor[i])
		if not body_part in body_parts_with_armor:
			currently_equipped_pieces.append(all_armor[i])
			body_parts_with_armor.append(body_part)
		i -= 1
	
	if currently_equipped_pieces.size() < 4:   #check if there are body parts wo armor
		var n = ["head","arms","body","legs"]  #and adds as exception so the button
		for exception in n:                    #will light up
			if not exception in body_parts_with_armor:
				GameManager.add_equip_exception(exception)
	return currently_equipped_pieces

func equip(part : X8TextureButton) -> void:
	for option in part_options:
		if option != part:
			option.dim()
	update_current_armor()
	visual_armor_unequip(get_body_part_name(part.name))
	visual_armor_equip(part.name)
	visual_equip_neck_parts(part)

func visual_equip_neck_parts(part : X8TextureButton) -> void:
	if is_armor(part.name) and get_body_part_name(part.name) == "body":
		visual_armor_equip(part.name + "_neck",false)

func visual_armor_equip(part_name : String, reset := true) -> void:
	if reset:
		tween.end()
		tween.reset()
	var piece :TextureRect= armor.get_node(part_name)
	var original_y := piece.rect_position.y
	var duration := 0.15
	piece.visible = true
	piece.rect_position.y -= 7
	piece.modulate.a = 0.0
	tween.create(Tween.EASE_IN,Tween.TRANS_QUAD,true)
	tween.add_attribute("modulate:a",1.0,duration,piece) 
	tween.add_attribute("rect_position:y",original_y+3,duration,piece) 
	tween.set_sequential()
	tween.add_callback("flash",self,[piece])
	tween.add_attribute("rect_position:y",original_y-1,0.06,piece)
	tween.add_attribute("rect_position:y",original_y,0.06,piece)

func visual_armor_unequip(body_area : String ) -> void:
	for kids in armor.get_children():
		if body_area in kids.name:
			kids.visible = false

func flash(piece : TextureRect) -> void:
	piece.modulate = Color(5,5,5,1)
	tween.create(Tween.EASE_OUT,Tween.TRANS_CUBIC,true)
	tween.add_attribute("modulate",Color.white,0.3,piece) 

func align(part_name := "none") -> void:
	print("Aligning part: ")
	print(part_name)
	if "icarus" in part_name:
		alignment = BoxContainer.ALIGN_END
	elif "hermes" in part_name:
		alignment = BoxContainer.ALIGN_BEGIN
	else:
		alignment = BoxContainer.ALIGN_CENTER


func is_armor(armor_name : String) -> bool:
	return "icarus" in armor_name or "hermes" in armor_name

func get_body_part_name(collectible_name : String) -> String:
	if collectible_name.length() <= 4:
		return collectible_name
	return collectible_name.substr(7)

func is_in_exceptions(armor_name : String) -> bool:
	if get_body_part_name(armor_name) in GameManager.equip_exceptions:
		print_debug("ArmorSetup: Exception detected: " + armor_name + " in " + str(GameManager.equip_exceptions))
		return true
	return false
