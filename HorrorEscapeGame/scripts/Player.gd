extends CharacterBody2D

@export var move_speed: float = 68.0

var virtual_dir: Vector2 = Vector2.ZERO
var can_move: bool = true
var _step_timer: float = 0.0
var _flicker_time: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var light: PointLight2D = $PointLight2D

signal stepped

func _ready() -> void:
	sprite.texture = PixelArtFactory.create_player_texture()
	light.texture = PixelArtFactory.create_radial_light_texture(160)

func _physics_process(delta: float) -> void:
	_flicker_time += delta
	light.energy = 1.15 + sin(_flicker_time * 13.0) * 0.05 + cos(_flicker_time * 27.0) * 0.03

	if not can_move:
		velocity = Vector2.ZERO
		return

	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if input_dir == Vector2.ZERO:
		input_dir = virtual_dir

	if input_dir != Vector2.ZERO:
		input_dir = input_dir.normalized()
		velocity = input_dir * move_speed
		if input_dir.x < -0.1:
			sprite.flip_h = true
		elif input_dir.x > 0.1:
			sprite.flip_h = false

		_step_timer -= delta
		if _step_timer <= 0.0:
			_step_timer = 0.28
			stepped.emit()
	else:
		velocity = Vector2.ZERO
		_step_timer = 0.05

	move_and_slide()
