extends Area2D

@export var object_id: String = ""
@export var prompt_text: String = "Kiểm tra"

signal player_entered(obj: Node)
signal player_exited(obj: Node)

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if body.name == "Player":
		player_entered.emit(self)

func _on_body_exited(body: Node) -> void:
	if body.name == "Player":
		player_exited.emit(self)
