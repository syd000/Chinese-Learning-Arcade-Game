extends Control

@export var game_title = "Simon Says 动作游戏"
@export_multiline var instructions = "Learn the action words first, then watch and repeat the Chinese sequence.\n\nEach round adds another action. You have three lives!"

const VERBS_PATH = "res://data/vocabulary/verbs.json"
const CHINESE_FONT = preload("res://assets/fonts/NotoSansSC-Regular.ttf")
const TOTAL_ROUNDS = 6
const STARTING_LIVES = 3
const WORD_TIME = 2.0
const GAP_TIME = 0.7

@onready var title_label = $MainLayout/GameTitle
@onready var game_area = $MainLayout/GameArea
@onready var pause_overlay = $PauseOverlay
@onready var pause_panel = $PauseOverlay/PausePanel
@onready var instructions_panel = $PauseOverlay/InstructionsPanel
@onready var pause_button = $PauseButton
@onready var resume_button = $PauseOverlay/PausePanel/PauseLayout/ResumeButton
@onready var how_to_play_button = $PauseOverlay/PausePanel/PauseLayout/HowToPlayButton
@onready var return_button = $PauseOverlay/PausePanel/PauseLayout/ReturnButton
@onready var instructions_text = $PauseOverlay/InstructionsPanel/InstructionsLayout/InstructionsText
@onready var instructions_back_button = $PauseOverlay/InstructionsPanel/InstructionsLayout/InstructionsBackButton

var actions = []
var actions_by_id = {}
var sequence: Array[String] = []
var action_buttons: Array[Button] = []

var round_number = 0
var score = 0
var lives = STARTING_LIVES
var input_step = 0
var accepting_input = false
var study_index = 0
var meaning_revealed = false

var game_ui
var progress_label
var score_label
var lives_label
var prompt_label
var stage_icon
var stage_hanzi
var stage_detail
var action_grid
var feedback_label
var replay_button
var next_button
var end_panel
var result_title
var result_score
var result_message

var study_panel
var study_hanzi
var study_meaning
var study_example
var study_button


func _ready():
	GameColors.apply_ui(self)
	pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	title_label.text = game_title
	instructions_text.text = instructions
	pause_overlay.hide()
	instructions_panel.hide()

	pause_button.pressed.connect(pause_game)
	resume_button.pressed.connect(resume_game)
	how_to_play_button.pressed.connect(show_instructions)
	return_button.pressed.connect(return_to_arcade)
	instructions_back_button.pressed.connect(back_to_pause)

	if load_data():
		create_game_ui()
		start_learning()


# DATA

func load_data() -> bool:
	if not FileAccess.file_exists(VERBS_PATH):
		push_error("Simon Says: verbs.json not found.")
		return false

	var file = FileAccess.open(VERBS_PATH, FileAccess.READ)
	var data = JSON.parse_string(file.get_as_text())

	if not data is Array or data.is_empty():
		push_error("Simon Says: Invalid verb JSON.")
		return false

	for action in data:
		actions.append(action)
		actions_by_id[action["id"]] = action

	return true


# UI

func create_game_ui():
	$MainLayout/GameArea/PlaceholderText.queue_free()

	game_ui = VBoxContainer.new()
	game_ui.custom_minimum_size = Vector2(750, 0)
	game_ui.add_theme_constant_override("separation", 7)
	game_area.add_child(game_ui)

	var status = HBoxContainer.new()
	game_ui.add_child(status)

	progress_label = make_label("Round 1 / 6", 16)
	status.add_child(progress_label)

	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.add_child(spacer)

	lives_label = make_label("❤️ ❤️ ❤️", 16)
	status.add_child(lives_label)

	score_label = make_label("⭐ 0", 16)
	status.add_child(score_label)

	prompt_label = make_label("", 17)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_ui.add_child(prompt_label)

	var stage_panel = PanelContainer.new()
	stage_panel.custom_minimum_size = Vector2(0, 115)
	stage_panel.add_theme_stylebox_override("panel", GameColors.make_style(GameColors.SAGE, 16, 8))
	game_ui.add_child(stage_panel)

	var stage_layout = VBoxContainer.new()
	stage_layout.alignment = BoxContainer.ALIGNMENT_CENTER
	stage_layout.add_theme_constant_override("separation", 0)
	stage_panel.add_child(stage_layout)

	stage_icon = make_label("", 30)
	stage_icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage_layout.add_child(stage_icon)

	stage_hanzi = make_label("", 42, true)
	stage_hanzi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage_layout.add_child(stage_hanzi)

	stage_detail = make_label("", 13)
	stage_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage_layout.add_child(stage_detail)

	action_grid = GridContainer.new()
	action_grid.columns = 3
	action_grid.add_theme_constant_override("h_separation", 10)
	action_grid.add_theme_constant_override("v_separation", 8)
	action_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	game_ui.add_child(action_grid)

	for action in actions:
		var card = Button.new()
		card.custom_minimum_size = Vector2(155, 62)
		card.text = action["hanzi"]
		card.add_theme_font_size_override("font_size", 27)
		card.add_theme_font_override("font", CHINESE_FONT)
		GameColors.style_button(card)
		card.pressed.connect(_on_action_pressed.bind(action["id"]))
		action_grid.add_child(card)
		action_buttons.append(card)

	feedback_label = make_label("", 14)
	feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	game_ui.add_child(feedback_label)

	var controls = HBoxContainer.new()
	controls.alignment = BoxContainer.ALIGNMENT_CENTER
	controls.add_theme_constant_override("separation", 10)
	game_ui.add_child(controls)

	replay_button = Button.new()
	replay_button.text = "↻ Replay Sequence"
	replay_button.custom_minimum_size = Vector2(160, 36)
	replay_button.disabled = true
	replay_button.pressed.connect(play_sequence)
	controls.add_child(replay_button)

	next_button = Button.new()
	next_button.text = "Next Round →"
	next_button.custom_minimum_size = Vector2(150, 36)
	next_button.disabled = true
	next_button.pressed.connect(start_next_round)
	controls.add_child(next_button)

	# LEARNING SCREEN
	study_panel = VBoxContainer.new()
	study_panel.custom_minimum_size = Vector2(600, 280)
	study_panel.alignment = BoxContainer.ALIGNMENT_CENTER
	study_panel.add_theme_constant_override("separation", 12)
	game_area.add_child(study_panel)

	var study_title = make_label("Learn the Actions 动作", 24)
	study_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	study_panel.add_child(study_title)

	var study_instruction = make_label("Look at each word. Try to guess its meaning first!", 15)
	study_instruction.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	study_panel.add_child(study_instruction)

	study_hanzi = make_label("", 52, true)
	study_hanzi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	study_panel.add_child(study_hanzi)

	study_meaning = make_label("", 20)
	study_meaning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	study_panel.add_child(study_meaning)

	study_example = make_label("", 15)
	study_example.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	study_example.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	study_panel.add_child(study_example)

	study_button = Button.new()
	study_button.text = "Reveal Meaning"
	study_button.custom_minimum_size = Vector2(190, 42)
	GameColors.style_button(study_button)
	study_button.pressed.connect(_on_study_button_pressed)
	study_panel.add_child(study_button)

	# RESULTS
	end_panel = VBoxContainer.new()
	end_panel.custom_minimum_size = Vector2(600, 280)
	end_panel.alignment = BoxContainer.ALIGNMENT_CENTER
	end_panel.add_theme_constant_override("separation", 12)
	game_area.add_child(end_panel)

	result_title = make_label("", 28)
	result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_panel.add_child(result_title)

	result_score = make_label("", 22)
	result_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_panel.add_child(result_score)

	result_message = make_label("", 16)
	result_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_panel.add_child(result_message)

	var replay_game_button = Button.new()
	replay_game_button.text = "Study Again ↻"
	replay_game_button.custom_minimum_size = Vector2(180, 40)
	GameColors.style_button(replay_game_button)
	replay_game_button.pressed.connect(start_learning)
	end_panel.add_child(replay_game_button)

	game_ui.hide()
	end_panel.hide()
	study_panel.hide()


func make_label(content: String, font_size: int, chinese := false) -> Label:
	var label = Label.new()
	label.text = content
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", GameColors.TEXT_PRIMARY)
	label.add_theme_font_override("font", CHINESE_FONT)
	return label


# LEARNING PHASE

func start_learning():
	study_index = 0
	meaning_revealed = false
	game_ui.hide()
	end_panel.hide()
	study_panel.show()
	show_study_word()


func show_study_word():
	var action = actions[study_index]
	study_hanzi.text = action["hanzi"]
	study_meaning.text = ""
	study_example.text = ""
	study_button.text = "Reveal Meaning"
	meaning_revealed = false


func _on_study_button_pressed():
	var action = actions[study_index]

	if not meaning_revealed:
		study_meaning.text = "%s  %s — %s" % [
			action["emoji"], action["pinyin"], action["meaning"]
		]
		study_example.text = "%s\n%s" % [
			action["example"], action["translation"]
		]
		study_button.text = "Next Word →"
		meaning_revealed = true
	else:
		study_index += 1

		if study_index >= actions.size():
			study_panel.hide()
			start_game()
		else:
			show_study_word()


# GAME FLOW

func start_game():
	score = 0
	lives = STARTING_LIVES
	round_number = 0
	sequence.clear()
	study_panel.hide()
	end_panel.hide()
	game_ui.show()
	update_status()
	start_next_round()


func start_next_round():
	if round_number >= TOTAL_ROUNDS:
		finish_game()
		return

	round_number += 1

	var previous_id = ""
	if not sequence.is_empty():
		previous_id = sequence[-1]

	var next_action = actions.pick_random()
	while next_action["id"] == previous_id and actions.size() > 1:
		next_action = actions.pick_random()

	sequence.append(next_action["id"])
	feedback_label.text = ""
	update_status()
	play_sequence()


func update_status():
	progress_label.text = "Round %d / %d" % [round_number, TOTAL_ROUNDS]
	score_label.text = "⭐ %d" % score

	var hearts = ""
	for i in range(lives):
		hearts += "❤️ "

	lives_label.text = hearts if lives > 0 else "No lives"


# SEQUENCE

func play_sequence():
	accepting_input = false
	input_step = 0
	next_button.disabled = true
	replay_button.disabled = true
	set_buttons_enabled(false)

	prompt_label.text = "Memorize the Chinese sequence..."
	stage_icon.text = ""
	stage_detail.text = "WATCH CAREFULLY"

	for i in range(sequence.size()):
		var action = actions_by_id[sequence[i]]
		stage_hanzi.text = action["hanzi"]
		stage_detail.text = "%d / %d" % [i + 1, sequence.size()]
		await get_tree().create_timer(WORD_TIME).timeout
		stage_hanzi.text = "..."
		await get_tree().create_timer(GAP_TIME).timeout

	stage_hanzi.text = "你的回合！"
	stage_detail.text = "YOUR TURN"
	prompt_label.text = "Repeat the actions in the correct order!"
	accepting_input = true
	replay_button.disabled = false
	set_buttons_enabled(true)


# PLAYER INPUT

func set_buttons_enabled(enabled: bool):
	for card in action_buttons:
		card.disabled = not enabled


func _on_action_pressed(id: String):
	if not accepting_input:
		return

	if id == sequence[input_step]:
		input_step += 1
		var action = actions_by_id[id]
		stage_hanzi.text = action["hanzi"]
		stage_detail.text = "%d / %d correct" % [input_step, sequence.size()]
		feedback_label.text = "✓ Good job!"
		feedback_label.add_theme_color_override("font_color", GameColors.CORRECT_TEXT)

		if input_step == sequence.size():
			round_complete()
	else:
		wrong_action(id)


func wrong_action(id: String):
	accepting_input = false
	lives -= 1
	set_buttons_enabled(false)
	replay_button.disabled = true

	var action = actions_by_id[id]
	stage_hanzi.text = "❌ " + action["hanzi"]
	stage_detail.text = action["pinyin"]
	feedback_label.text = "%s means %s. Watch the sequence again!" % [
		action["hanzi"], action["meaning"]
	]
	feedback_label.add_theme_color_override("font_color", GameColors.INCORRECT_TEXT)
	update_status()

	await get_tree().create_timer(1.8).timeout

	if lives <= 0:
		finish_game()
	else:
		play_sequence()


# ROUND FEEDBACK

func round_complete():
	accepting_input = false
	set_buttons_enabled(false)
	replay_button.disabled = true
	next_button.disabled = false
	score += 10
	update_status()

	stage_hanzi.text = "很好！"
	stage_detail.text = "SEQUENCE COMPLETE"

	var lines = []
	for id in sequence:
		var action = actions_by_id[id]
		lines.append("%s (%s) — %s" % [
			action["hanzi"], action["pinyin"], action["meaning"]
		])

	feedback_label.text = "Correct! +10 points\n" + "\n".join(lines)
	feedback_label.add_theme_color_override("font_color", GameColors.CORRECT_TEXT)
	prompt_label.text = "You remembered the entire sequence!"


# RESULTS

func finish_game():
	accepting_input = false
	set_buttons_enabled(false)
	game_ui.hide()
	end_panel.show()

	if round_number >= TOTAL_ROUNDS:
		result_title.text = "You Did It! 🎉"
		result_message.text = "You completed all six rounds!"
	else:
		result_title.text = "Game Over!"
		result_message.text = "Keep practicing your Chinese verbs!"

	result_score.text = "Final Score: %d / %d" % [score, TOTAL_ROUNDS * 10]


# PAUSE MENU

func pause_game():
	pause_overlay.show()
	pause_panel.show()
	instructions_panel.hide()
	get_tree().paused = true


func resume_game():
	get_tree().paused = false
	pause_overlay.hide()


func show_instructions():
	pause_panel.hide()
	instructions_panel.show()


func back_to_pause():
	instructions_panel.hide()
	pause_panel.show()


func return_to_arcade():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menus/arcade_menu.tscn")
