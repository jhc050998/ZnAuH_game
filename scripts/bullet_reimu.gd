extends Area2D

var speed : float = 768
var direction : float = 1

@onready var attack_coll: CollisionShape2D = $AttackColl

func _ready() -> void:  # 子弹的寿命(3s)
	await get_tree().create_timer(3).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	position += Vector2(speed, 0) * direction * delta

func _on_body_entered(body: Node2D) -> void:
	if "slime" in body.name:  # 用敌人的碰撞区域判定（击中敌人）
		body.hitted(1)
		queue_free()
		
	if body is TileMapLayer:
		queue_free()
