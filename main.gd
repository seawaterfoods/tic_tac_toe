extends Control

var board: Array = []
var current_player: String = "X"
var game_over: bool = false
var buttons: Array = []
var status_label: Label


func _ready():
	_build_ui()
	_reset_game()


func _build_ui():
	var bg = ColorRect.new()
	bg.color = Color(0.12, 0.12, 0.18)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 24)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(vbox)

	# 標題
	var title = Label.new()
	title.text = "井字遊戲"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(0.95, 0.88, 0.7))
	vbox.add_child(title)

	# 狀態列
	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 28)
	status_label.add_theme_color_override("font_color", Color(0.7, 0.85, 1.0))
	vbox.add_child(status_label)

	# 棋盤格
	var grid_center = CenterContainer.new()
	vbox.add_child(grid_center)

	var grid = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	grid_center.add_child(grid)

	for i in range(9):
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(130, 130)
		btn.add_theme_font_size_override("font_size", 52)
		btn.pressed.connect(_on_cell_pressed.bind(i))
		grid.add_child(btn)
		buttons.append(btn)

	# 重新開始按鈕
	var restart_center = CenterContainer.new()
	vbox.add_child(restart_center)

	var restart = Button.new()
	restart.text = "重新開始"
	restart.custom_minimum_size = Vector2(200, 55)
	restart.add_theme_font_size_override("font_size", 22)
	restart.pressed.connect(_reset_game)
	restart_center.add_child(restart)


func _reset_game():
	board = ["", "", "", "", "", "", "", "", ""]
	current_player = "X"
	game_over = false
	status_label.text = "輪到 X"
	for btn in buttons:
		btn.text = ""
		btn.disabled = false


func _on_cell_pressed(index: int):
	if game_over or board[index] != "":
		return

	board[index] = current_player
	buttons[index].text = current_player
	buttons[index].disabled = true

	if _check_win(current_player):
		status_label.text = current_player + " 獲勝！"
		game_over = true
		_disable_all()
		return

	if _check_draw():
		status_label.text = "平局！"
		game_over = true
		return

	current_player = "O" if current_player == "X" else "X"
	status_label.text = "輪到 " + current_player


func _check_win(player: String) -> bool:
	var lines = [
		[0, 1, 2], [3, 4, 5], [6, 7, 8],  # 橫排
		[0, 3, 6], [1, 4, 7], [2, 5, 8],  # 直排
		[0, 4, 8], [2, 4, 6]               # 對角
	]
	for line in lines:
		if board[line[0]] == player and board[line[1]] == player and board[line[2]] == player:
			return true
	return false


func _check_draw() -> bool:
	for cell in board:
		if cell == "":
			return false
	return true


func _disable_all():
	for btn in buttons:
		btn.disabled = true
