extends SimplePlayerProjectile
class_name BumpityExplosion

var target_list : Array
var hit_targets : Array
const destroyer := true
onready var animation := AnimationController.new($animatedSprite)
onready var sound: AudioStreamPlayer2D = $sound
onready var light: Light2D = $light

func _DamageTarget(body) -> int:
	if not body in hit_targets and not body in target_list:
		target_list.append(body)
	return 0

func _OnHit(_target_remaining_HP) -> void:
	pass

func _OnDeflect() -> void:
	pass

func _Setup() -> void:
	enable_visuals()
	animation.play("default")
	sound.play_rp(0.05, 0.725)
	light.light(0.7, Vector2(4, 2.5), Color.gold)

func _Update(_delta) -> void:
	if attack_stage == 0:
		for body in target_list.duplicate():
			if not is_instance_valid(body):
				target_list.erase(body)
			elif not body.has_method("should_be_damaged") or body.should_be_damaged(self):
				body.damage(damage, self)
				hit_targets.append(body)
				target_list.erase(body)
		if animation.get_frame() >= 5 or animation.has_finished_last():
			light.dim(0.35, 0)
			disable_damage()
			next_attack_stage()
	elif attack_stage == 1 and animation.has_finished_last():
		animatedSprite.visible = false
		if not sound.playing or timer > 1.2:
			destroy()

func leave(_body) -> void:
	if _body in target_list:
		target_list.erase(_body)
