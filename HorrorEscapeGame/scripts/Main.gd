extends Node2D

const SAFE_CODE := "407"

var has_key: bool = false
var safe_opened: bool = false
var found_painting_clue: bool = false

var _nearby_objects: Array[Node] = []
var _dialogue_queue: Array[String] = []
var _typing_text: String = ""
var _typing_index: int = 0
var _typing_timer: float = 0.0
var _is_typing: bool = false
var _keypad_input: String = ""
var _shake_time: float = 0.0
var _red_light_time: float = 0.0

@onready var player: CharacterBody2D = $Player
@onready var audio: Node = $AudioSynth
@onready var camera: Camera2D = $Camera2D
@onready var door_light: PointLight2D = $DoorLight

@onready var objective_label: Label = $HUD/TopBar/ObjectiveLabel
@onready var interact_btn: Button = $HUD/Controls/InteractBtn
@onready var dialogue_panel: PanelContainer = $HUD/DialoguePanel
@onready var dialogue_label: Label = $HUD/DialoguePanel/Margin/DialogueLabel
@onready var keypad_panel: PanelContainer = $HUD/KeypadPanel
@onready var keypad_display: Label = $HUD/KeypadPanel/Margin/VBox/CodeDisplay
@onready var ending_panel: ColorRect = $HUD/EndingPanel

func _ready() -> void:
	_build_room_visuals()
	_setup_interactables()
	_setup_touch_controls()
	_setup_keypad()
	if not OS.has_feature("mobile"):
		$HUD/Controls/DPad.visible = false

	player.stepped.connect(func(): audio.play_step())
	dialogue_panel.visible = false
	keypad_panel.visible = false
	ending_panel.visible = false
	_update_hud()

	_show_dialogue([
		"Đầu bạn đau nhức... Bạn tỉnh dậy trong một căn phòng tối om.",
		"Cửa phòng đã bị khóa chặt. Hãy dùng đèn pin tìm manh mối để thoát ra!"
	])

func _process(delta: float) -> void:
	_red_light_time += delta
	door_light.energy = 0.55 + sin(_red_light_time * 7.0) * 0.15

	if _shake_time > 0.0:
		_shake_time -= delta
		camera.offset = Vector2(randf_range(-2.5, 2.5), randf_range(-2.5, 2.5))
	else:
		camera.offset = Vector2.ZERO

	if _is_typing:
		_typing_timer += delta
		if _typing_timer >= 0.028:
			_typing_timer = 0.0
			_typing_index += 1
			dialogue_label.text = _typing_text.substr(0, _typing_index)
			if _typing_index % 3 == 0:
				audio.play_blip()
			if _typing_index >= _typing_text.length():
				_is_typing = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		if dialogue_panel.visible:
			_advance_dialogue()
		elif not keypad_panel.visible and not ending_panel.visible:
			_on_interact_pressed()

func _build_room_visuals() -> void:
	var floor_tex := PixelArtFactory.create_floor_texture()
	var wall_tex := PixelArtFactory.create_wall_texture()

	var floor_rect := TextureRect.new()
	floor_rect.texture = floor_tex
	floor_rect.stretch_mode = TextureRect.STRETCH_TILE
	floor_rect.size = Vector2(256, 128)
	floor_rect.position = Vector2(32, 26)
	floor_rect.z_index = -10
	$RoomVisuals.add_child(floor_rect)

	# Top wall
	var top_wall := TextureRect.new()
	top_wall.texture = wall_tex
	top_wall.stretch_mode = TextureRect.STRETCH_TILE
	top_wall.size = Vector2(256, 16)
	top_wall.position = Vector2(32, 10)
	top_wall.z_index = -5
	$RoomVisuals.add_child(top_wall)

	# Set object textures
	$Interactables/Diary/Sprite2D.texture = PixelArtFactory.create_diary_texture()
	$Interactables/Painting/Sprite2D.texture = PixelArtFactory.create_painting_texture()
	$Interactables/Safe/Sprite2D.texture = PixelArtFactory.create_safe_texture()
	$Interactables/Door/Sprite2D.texture = PixelArtFactory.create_door_texture()
	door_light.texture = PixelArtFactory.create_radial_light_texture(96)

func _setup_interactables() -> void:
	for obj in $Interactables.get_children():
		obj.player_entered.connect(_on_object_entered)
		obj.player_exited.connect(_on_object_exited)

func _setup_touch_controls() -> void:
	var dpad := $HUD/Controls/DPad
	_bind_dir_btn(dpad.get_node("Up"), Vector2.UP)
	_bind_dir_btn(dpad.get_node("Down"), Vector2.DOWN)
	_bind_dir_btn(dpad.get_node("Left"), Vector2.LEFT)
	_bind_dir_btn(dpad.get_node("Right"), Vector2.RIGHT)
	interact_btn.pressed.connect(_on_interact_pressed)
	dialogue_panel.gui_input.connect(_on_dialogue_gui_input)
	$HUD/EndingPanel/VBox/RestartBtn.pressed.connect(_restart_game)

func _bind_dir_btn(btn: Button, dir: Vector2) -> void:
	btn.button_down.connect(func(): player.virtual_dir += dir)
	btn.button_up.connect(func(): player.virtual_dir -= dir)

func _setup_keypad() -> void:
	var grid := $HUD/KeypadPanel/Margin/VBox/Grid
	for i in range(1, 10):
		var btn := grid.get_node("Btn" + str(i)) as Button
		var digit := str(i)
		btn.pressed.connect(func(): _on_digit_pressed(digit))
	grid.get_node("Btn0").pressed.connect(func(): _on_digit_pressed("0"))
	grid.get_node("BtnClear").pressed.connect(func():
		audio.play_beep()
		_keypad_input = ""
		_update_keypad_display()
	)
	grid.get_node("BtnOk").pressed.connect(_on_keypad_submit)
	$HUD/KeypadPanel/Margin/VBox/CloseBtn.pressed.connect(func():
		keypad_panel.visible = false
		player.can_move = true
	)

func _on_digit_pressed(d: String) -> void:
	if _keypad_input.length() >= 3:
		return
	audio.play_beep()
	_keypad_input += d
	_update_keypad_display()

func _update_keypad_display() -> void:
	var shown := _keypad_input
	while shown.length() < 3:
		shown += "_"
	keypad_display.text = shown

func _on_keypad_submit() -> void:
	if _keypad_input == SAFE_CODE:
		keypad_panel.visible = false
		safe_opened = true
		has_key = true
		audio.play_unlock()
		audio.play_scare()
		_shake_time = 0.45
		_update_hud()
		_show_dialogue([
			"CẠCH! Két sắt đã mở!",
			"Bạn lấy được [Chìa Khóa Rỉ Sét] bên trong.",
			"...Chợt có tiếng thì thầm lạnh gáy ngay sau lưng bạn: 'Đừng quay lại...'"
		])
	else:
		audio.play_error()
		_shake_time = 0.2
		_keypad_input = ""
		_update_keypad_display()

func _on_object_entered(obj: Node) -> void:
	if not _nearby_objects.has(obj):
		_nearby_objects.append(obj)
	_update_hud()

func _on_object_exited(obj: Node) -> void:
	_nearby_objects.erase(obj)
	_update_hud()

func _on_interact_pressed() -> void:
	if dialogue_panel.visible:
		_advance_dialogue()
		return
	if _nearby_objects.is_empty():
		return

	var target: Node = _nearby_objects.back()
	match target.object_id:
		"diary":
			_show_dialogue([
				"Cuốn nhật ký cũ rách nát trên sàn...",
				"'Ngày 13: Hắn nhốt tôi trong Phòng 404. Mật mã két sắt được cào phía sau bức tranh cô bé...'"
			])
		"painting":
			found_painting_clue = true
			_show_dialogue([
				"Bức tranh vẽ một cô bé không có mắt đang nhìn thẳng vào bạn...",
				"Bạn lật nhẹ góc khung tranh lên: Có 3 con số cào bằng móng tay: [ 4 - 0 - 7 ]."
			])
		"safe":
			if safe_opened:
				_show_dialogue(["Két sắt đã trống rỗng."])
			else:
				_keypad_input = ""
				_update_keypad_display()
				keypad_panel.visible = true
				player.can_move = false
		"door":
			if has_key:
				audio.play_unlock()
				player.can_move = false
				ending_panel.visible = true
			else:
				audio.play_error()
				_show_dialogue(["Cửa bị khóa chặt bằng ổ khóa sắt. Bạn cần tìm chìa khóa."])

func _show_dialogue(lines: Array[String]) -> void:
	_dialogue_queue = lines.duplicate()
	player.can_move = false
	dialogue_panel.visible = true
	_start_next_line()

func _start_next_line() -> void:
	if _dialogue_queue.is_empty():
		dialogue_panel.visible = false
		player.can_move = true
		return
	_typing_text = _dialogue_queue.pop_front()
	_typing_index = 0
	_typing_timer = 0.0
	_is_typing = true
	dialogue_label.text = ""

func _advance_dialogue() -> void:
	if _is_typing:
		_is_typing = false
		dialogue_label.text = _typing_text
	else:
		_start_next_line()

func _on_dialogue_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_advance_dialogue()
	elif event is InputEventScreenTouch and event.pressed:
		_advance_dialogue()

func _update_hud() -> void:
	if has_key:
		objective_label.text = "Túi đồ: Chìa Khóa Rỉ Sét | Hãy mở cửa thoát!"
	elif found_painting_clue:
		objective_label.text = "Manh mối: 407 | Kiểm tra két sắt ở góc phòng"
	else:
		objective_label.text = "Mục tiêu: Tìm manh mối thoát khỏi Phòng 404"

	if _nearby_objects.is_empty():
		interact_btn.disabled = true
		interact_btn.text = "Kiểm tra"
	else:
		interact_btn.disabled = false
		interact_btn.text = _nearby_objects.back().prompt_text

func _restart_game() -> void:
	get_tree().reload_current_scene()
