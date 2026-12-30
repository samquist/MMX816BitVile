extends X8OptionButton

func setup() -> void:
	set_showdebug(get_showdebug())
	display()

func increase_value() -> void: #override
	set_showdebug(!get_showdebug())
	display()

func decrease_value() -> void: #override
	set_showdebug(!get_showdebug())
	display()

func set_showdebug(value:bool) -> void:
	Configurations.set("ShowDebug",value)

func get_showdebug():
	if Configurations.get("ShowDebug"):
		return true
	return false

func display():
	if Configurations.get("ShowDebug"):
		display_value("ON_VALUE")
	else:
		display_value("OFF_VALUE")


func _on_OptionsMenu_initialize() -> void:
	if not OS.is_debug_build(): 
		print("Debug options: ................. initialize")
		get_parent().visible = GameManager.debug_enabled
		if not GameManager.debug_enabled:
			set_showdebug(false)
		display()
