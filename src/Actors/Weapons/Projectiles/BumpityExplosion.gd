extends SimplePlayerProjectile
class_name BumpityExplosion

export var hitbox_end_frame := 5
var target_list : Array
var interval := 0.064
var damage_timer := 0.0
const continuous_damage := true
const destroyer := true
onready var animation := AnimationController.new($animatedSprite)
onready var sound: AudioStreamPlayer2D = $sound
onready var light: Light2D = $light

func _DamageTarget(body) -> int:
	target_list.append(body)
	return 0

func _OnHit(_target_remaining_HP) -> void:
	pass

func _OnDeflect() -> void:
	pass

func _Setup() -> void:
	enable_visuals()
	animation.play("default")
	damage_timer = interval
	sound.play_rp(0.05, 1.0)
	light.light(0.7, Vector2(4, 2.5), Color.gold)

func _Update(delta) -> void:
	if attack_stage == 0:
		damage_timer += delta
		if damage_timer >= interval:
			damage_targets_in_list()
			damage_timer = 0.0
		if animation.get_frame() >= hitbox_end_frame or animation.has_finished_last():
			light.dim(0.35, 0)
			disable_damage()
			next_attack_stage()
	elif attack_stage == 1 and animation.has_finished_last():
		animatedSprite.visible = false
		if not sound.playing or timer > 1.2:
			destroy()

func damage_targets_in_list() -> void:
	if target_list.size() > 0:
		for body in target_list:
			if is_instance_valid(body):
				body.damage(damage, self)

func leave(_body) -> void:
	if _body in target_list:
		target_list.erase(_body)
