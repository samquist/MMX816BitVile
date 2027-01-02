extends Control

onready var pause: CanvasLayer = $"../.."
onready var armor_weapons: VBoxContainer = $"../Lives/ArmorWeapons"

func _ready() -> void:
	pause.connect("pause_starting", self, "show_parts")

func show_parts() -> void:
	for weapon in armor_weapons.get_children():
		weapon.modulate = Color.white
		weapon.visible = weapon.name in GameManager.collectibles
