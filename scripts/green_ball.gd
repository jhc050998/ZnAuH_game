extends Area2D

var direction : float = 1
var velocity : Vector2 = Vector2(0, 0)

func _ready() -> void:  # 子弹的寿命(3s)
	#await get_tree().create_timer(3).timeout
	#queue_free()
	#velocity = Vector2(640, 320) * direction
	pass

func _physics_process(delta: float) -> void:
	position += velocity * delta  # 计算位置
	velocity += Vector2(0, 49)


func _on_body_entered(body: Node2D) -> void:
	if "Player_Reimu" in body.name:  # 用玩家的碰撞区域判定
		body.hitted()
		queue_free()
	
	if body is TileMapLayer:
		queue_free()
