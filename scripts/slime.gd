extends CharacterBody2D

var speed = 100
var health = 10
var alive = true
var normal = true  # 是否正在攻击状态中
var state = "idle"
var direction = 0
var attack = false  # 检查是否需发动攻击
var hit = false  # 检查是否受到攻击
var attackType = 0
var bulletNum = 0
var ball_speed = 640

@onready var player: CharacterBody2D = $"../../Player/Player_Reimu"  # 与玩家角色互动
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D  # 动画
@onready var collision_shape: CollisionShape2D = $CollisionShape2D  # 碰撞检测

@onready var attack_coll_left: CollisionShape2D = $AttackArea/AttackCollLeft
@onready var attack_coll_right: CollisionShape2D = $AttackArea/AttackCollRight

@onready var attack_sound: AudioStreamPlayer2D = $AttackSound
@onready var hit_sound: AudioStreamPlayer2D = $HitSound
@onready var dead_sound: AudioStreamPlayer2D = $DeadSound

@export var green_ball : PackedScene

func _physics_process(delta: float) -> void:  # 每帧执行一次，默认每秒60帧
	if alive and not is_on_floor():  # 受重力影响
		velocity += get_gravity() * 4.0 * delta  # delta - 每帧的时长(1/60s)
	
	if health <= 0:
		death()
	
	#direction = -1.0 * (player.position - self.position).normalized()  # 朝向
	if player.global_position.x - self.global_position.x > 0:
		direction = 1
	else:
		direction = -1	
	
	if normal:
		if direction > 0:
			animated_sprite.flip_h = true
		elif direction < 0:
			animated_sprite.flip_h = false
	
	if alive:  # 活着时的行动
		if normal:  # 平时状态（非攻击）
			attack_coll_left.disabled = true
			attack_coll_right.disabled = true
			if state == "idle":  # 静止状态
				velocity.x = 0
				animated_sprite.play("idle")
			elif state == "chase":  # 追逐状态
				velocity.x = direction * speed
				animated_sprite.play("move")
			else:
				print(state)
		else:  # 攻击/受攻击状态
			if hit:  # 受攻击
				animated_sprite.play("hit1")
				if animated_sprite.frame == 3:
					normal = true
					hit = false
			elif attackType == 1:
				animated_sprite.play("attack1")
				if animated_sprite.frame == 3:
					attack_sound.play()
				if animated_sprite.frame >= 5 and animated_sprite.frame <= 6:
					if direction > 0:
						attack_coll_right.disabled = false
					elif direction < 0:
						attack_coll_left.disabled = false
				else:
					attack_coll_left.disabled = true
					attack_coll_right.disabled = true
				if animated_sprite.frame == 7:
					normal = true
			elif attackType == 2:  # 抛射
					animated_sprite.play("shoot")
					if animated_sprite.frame == 1:
						if bulletNum > 0:
							var ball0 = green_ball.instantiate()  # 发射子弹
							ball0.position = global_position
							if player.global_position.x - global_position.x > 0:
								ball0.direction = 1
							else:
								ball0.direction = -1
							var rng = RandomNumberGenerator.new()
							rng.randomize()  # 使用当前时间作为种子，也可以使用rng.seed = 某个固定值来设置种子
							var R = rng.randf()
							var v_y1 = ball_speed * (player.global_position.y - global_position.y) / (player.global_position.x - global_position.x)
							var v_y2 = (1.0/2.0) * 49.0 * (player.global_position.x - global_position.x) / ball_speed
							#print(player.position)
							ball0.velocity = Vector2(ball_speed * ball0.direction, v_y1+v_y2-ball_speed*R)  # -640-320*R
							get_tree().current_scene.add_child(ball0)
							bulletNum -= 1
					if animated_sprite.frame == 3:
						normal = true
						bulletNum = 1
		
		if attack:  # 有目标在（近战）攻击范围内或决定抛射
			normal = false  # 进入攻击状态
			#if attackType == 2:
			#	target_position = player.position
		
	move_and_slide()  # ？

func _on_area_2d_body_entered(body: Node2D) -> void:  # 玩家进入探知范围
	#print("I am a " + name + ", a " + str(body.name) + " entered.")
	if body.name == "Player_Reimu" and body.alive:
		#target_position = body.position
		var distance = global_position.distance_to(body.global_position)
		var height = body.global_position.y - global_position.y
		#print(distance)
		var rng = RandomNumberGenerator.new()
		rng.randomize()  # 使用当前时间作为种子，也可以使用rng.seed = 某个固定值来设置种子
		var random_number = rng.randf()  # 生成一个0到1之间的随机浮点数
		
		if height > 50 or (height >= 0 and distance > 250 and random_number > 0.8):
			#print("position: " + str(global_position))
			#print("body.position: " + str(body.global_position))
			#print(height)
			#print(" ")
			attack = true
			direction = (player.global_position - self.global_position).normalized()
			attackType = 2
			bulletNum = 1
		else:
			state = "chase"

func _on_area_2d_body_exited(body: Node2D) -> void:  # 玩家离开探知范围
	if body.name == "Player_Reimu":
		state = "idle"
		if attack:
			attack = false

func hitted(type: int):  # 被击中处理 0-近战, 1-子弹
	normal = false
	hit = true
	if type == 0:
		velocity.x -= 4.0 * direction * speed
		health -= 2
	elif type == 1:
		velocity.x -= 2.0 * direction * speed
		health -= 1
	hit_sound.play()

func death():  # 死亡处理
	velocity.x = 0
	alive = false
	collision_shape.disabled = true
	animated_sprite.play("death")
	if animated_sprite.frame == 0:  # 死亡音效
		dead_sound.play()
	await animated_sprite.animation_finished  # 播放死亡动画后删除对象
	queue_free()

func _on_hit_detector_body_entered(body: Node2D) -> void:  # 撞到玩家的反应
	if body.name == "Player_Reimu":
		pass
		#attack = false
		#collision_shape.disabled = false
		#body.velocity.y -= 1200
		#death()

func _on_attack_detector_body_entered(body: Node2D) -> void:  # 玩家进入攻击区域
	if body.name == "Player_Reimu" and body.alive:
		attack = true
		attackType = 1

func _on_attack_detector_body_exited(body: Node2D) -> void:  # 玩家走出攻击区域
	if body.name == "Player_Reimu":
		attack = false
		#attackType = 0

func _on_attack_area_body_entered(body: Node2D) -> void:  # 攻击到玩家
	if body.name == "Player_Reimu" and not hit:  # 用敌人的碰撞区域判定
		if body.immune_timer.time_left <= 0.1:
			#print("Hit！")
			body.hitted()
