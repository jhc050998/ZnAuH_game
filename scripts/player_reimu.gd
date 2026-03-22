extends CharacterBody2D

@onready var game_manager: Node = %GameManager

const SPEED = 520.0
const JUMP_VELOCITY = -1200.0  # -1200

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D  # 动画
@onready var coll_shape_left: CollisionShape2D = $CollShapeLeft  # 朝左时的碰撞检测区域
@onready var coll_shape_right: CollisionShape2D = $CollShapeRight  # 朝右时的碰撞检测区域

@onready var attack_coll_left: CollisionShape2D = $AttackArea/AttackCollLeft  # 向左攻击打击的区域
@onready var attack_coll_right: CollisionShape2D = $AttackArea/AttackCollRight  # 向右攻击打击的区域
@onready var immune_timer: Timer = $Immune_timer
@onready var gameover_timer: Timer = $gameover_timer

@onready var jump_sound_1: AudioStreamPlayer2D = $JumpSound1  # 跳跃落地音效

@onready var attack_sound: AudioStreamPlayer2D = $AttackSound  # 近战攻击音效
@onready var hit_sound: AudioStreamPlayer2D = $HitSound  # 被击中音效
@onready var dead_sound: AudioStreamPlayer2D = $DeadSound  # 死亡音效

@export var bullet_spell : PackedScene

var normal = true  # 非攻击/受击状态
var health = 3  # 生命值
var magic = 777  # 魔法值
var hit = false  # 受击状态
var alive = true  # 存活
var deathPlayed = false  # 播放死亡动画用
var attackType = 0  # 攻击类型（近战/远程）
var bulletNum = 0
var pos_dir = 1  # 全局朝向，或左或右
var air_style = 0  # 空中状态：0跌落，1地面起跳，2空中起跳, 3飞行
var air_jump_chance = 1

func _physics_process(delta: float) -> void:
	if not is_on_floor():  # 受重力影响（不在地面）
		if not air_style == 3:  # (且不在飞行)
			velocity += get_gravity() * 3.0 * delta  # get_gravity - (0.0, 980.0)
		#print(get_gravity() * 3.0 * delta)
	else:
		if air_jump_chance == 0:
			air_jump_chance = 1
	
	if alive:
		game_manager.check_player(health, magic)  # 检查显示的状态数字
		if health <= 0:
			death()
		
		if Input.is_action_pressed("fly"):
			if magic > 0:
				air_style = 3
				magic -= 1
			else:
				air_style = 1
		
		if Input.is_action_just_pressed("fly"):
			if magic > 0:
				velocity.y = 0
		
		if Input.is_action_just_released("fly"):
			if air_style == 3:
				air_style = 1

		if Input.is_action_just_pressed("jump") and normal:  # 跳跃处理
			if is_on_floor():
				velocity.y = JUMP_VELOCITY
				air_style = 1
			elif air_jump_chance > 0:
				velocity.y = JUMP_VELOCITY
				air_style = 2
				air_jump_chance -= 1

		var direction := Input.get_axis("move_left", "move_right")  # 朝向（由按键控制）
		var direction_v := Input.get_axis("move_up", "move_down")
		if normal:
			if direction > 0:
				animated_sprite.flip_h = false
				coll_shape_left.disabled = false
				coll_shape_right.disabled = true
				pos_dir = 1
			elif direction < 0:
				animated_sprite.flip_h = true
				coll_shape_left.disabled = true
				coll_shape_right.disabled = false
				pos_dir = -1
	
		if normal:  # 平时状态（非攻击）
			attack_coll_left.disabled = true
			attack_coll_right.disabled = true
			if is_on_floor():  # 在地面
				if direction == 0:
					animated_sprite.play("idle")
				else:
					animated_sprite.play("walk")
			else:  # 在空中
				if air_style != 0:
					if air_style == 1:  # 自地面跳起
						animated_sprite.play("jump")
						if animated_sprite.frame == 4:
							air_style = 0
					elif air_style == 2:  # 半空中跳起
						animated_sprite.play("jump_in_air")
						if animated_sprite.frame == 5:
							air_style = 0
					elif air_style == 3:  # 飞行
						animated_sprite.play("dash")
						if direction_v:
							velocity.y = direction_v * SPEED
						else:
							velocity.y = move_toward(velocity.y, 0, SPEED)
				else:  # 跌落的情形
					animated_sprite.play("fall")
			# 左右移动（不分地面空中）
			if direction:
				velocity.x = direction * SPEED
			else:
				velocity.x = move_toward(velocity.x, 0, SPEED)
		else:  # 攻击/受攻击状态
			if hit:
				animated_sprite.play("hit1")
				if animated_sprite.frame == 5:
					normal = true
					hit = false
					if immune_timer.is_stopped():
						immune_timer.start()
			elif attackType == 1:  # 近战攻击的处理
				animated_sprite.play("attack")
				if animated_sprite.frame == 4:  # 帧4时攻击生效
					attack_sound.play()  # 近战武器挥动音效
					position.x = position.x + pos_dir * 10  # 攻击时向前的突进
					if coll_shape_right.disabled:
						attack_coll_right.disabled = false
					elif coll_shape_left.disabled:
						attack_coll_left.disabled = false
				else:
					attack_coll_left.disabled = true
					attack_coll_right.disabled = true
				if animated_sprite.frame == 9:  # 帧9时动作结束
					attackType = 0
					normal = true
			elif attackType == 2:  # 发射子弹的处理
				animated_sprite.play("shoot")
				if animated_sprite.frame == 1 and bulletNum > 0:
					var bullet0 = bullet_spell.instantiate()
					bullet0.global_position = global_position  # 子弹发射位置
					if animated_sprite.flip_h == false:  # 子弹发射朝向
						bullet0.direction = 1
					else:
						bullet0.direction = -1
					get_tree().current_scene.add_child(bullet0)
					bulletNum -= 1
				if animated_sprite.frame == 2:
					attackType = 0
					normal = true
	
		if Input.is_action_just_pressed("attack"):  # 按下攻击键J
			if is_on_floor() and !hit:
				attackType = 1
				normal = false
				velocity.x = 0
				
		if Input.is_action_just_pressed("shoot"):  # 按下发射键K
			if not hit and magic > 10:
				attackType = 2
				normal = false
				bulletNum = 1
				velocity.x = 0
				magic -= 10
	else:
		if not deathPlayed:
			animated_sprite.play("death")
			if animated_sprite.frame == 0:
				dead_sound.play()
			deathPlayed = true
	
	if immune_timer.time_left <= 0.1:
		immune_timer.stop()
	
	#if Input.is_action_just_released("attack"):
	#	normal = true
	move_and_slide()

func hitted():  # 被击中处理
	normal = false
	hit = true
	if health > 0:
		health -= 1
	velocity.x = 0
	hit_sound.play()

func death():  # 死亡处理
	alive = false
	if gameover_timer.is_stopped():
		gameover_timer.start()

func _on_attack_area_body_entered(body: Node2D) -> void:  # 攻击生效区域对敌人造成杀伤
	if "slime" in body.name:  # 用敌人的碰撞区域判定
		body.hitted(0)
		
func _on_gameover_timer_timeout() -> void:
	print("You dog!")
	get_tree().reload_current_scene()
