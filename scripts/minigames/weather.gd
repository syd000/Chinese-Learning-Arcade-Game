
extends Control

@export var game_title = "Weather Station 天气站"
@export_multiline var instructions = "You are the village weather reporter!\n\nLook at the weather or clock, read the Chinese question, and choose the correct answer.\n\nCorrect answers earn 10 points. Use hints when you need help!"

const VOCAB_PATH = "res://data/vocabulary/weather.json"
const QUESTIONS_PATH = "res://data/questions/weather_questions.json"
const CHINESE_FONT = preload("res://assets/fonts/NotoSansSC-Regular.ttf")
const TOTAL_ROUNDS = 8
const MAX_GAME_HEIGHT = 495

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

var vocabulary = {}
var questions = []
var round_questions = []
var current_round = 0
var score = 0
var current_question = {}
var current_answers = []
var answered = false
var hint_used = false

var game_ui
var progress_label
var score_label
var question_label
var question_pinyin
var translation_label
var clue_panel
var clue_icon
var clue_text
var answer_container
var feedback_label
var hint_button
var next_button
var end_panel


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
	load_data()
	create_game_ui()
	start_game()


# DATA

func load_data():
	var vocab_file = FileAccess.open(VOCAB_PATH, FileAccess.READ)
	var question_file = FileAccess.open(QUESTIONS_PATH, FileAccess.READ)
	if vocab_file == null or question_file == null:
		push_error("Weather game: Could not load JSON files.")
		return
	var vocab_data = JSON.parse_string(vocab_file.get_as_text())
	var question_data = JSON.parse_string(question_file.get_as_text())
	if not vocab_data is Array or not question_data is Array:
		push_error("Weather game: Invalid JSON format.")
		return
	for word in vocab_data:
		vocabulary[word["id"]] = word
	questions = question_data


# UI

func create_game_ui():
	$MainLayout/GameArea/PlaceholderText.queue_free()
	game_ui = VBoxContainer.new()
	game_ui.custom_minimum_size = Vector2(750, 0)
	game_ui.custom_minimum_size = Vector2(750, MAX_GAME_HEIGHT)
	game_ui.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	game_ui.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	game_ui.add_theme_constant_override("separation", 6)
	game_area.add_child(game_ui)

	var status = HBoxContainer.new()
	game_ui.add_child(status)
	progress_label = make_label("Report 1 / 8", 16)
	status.add_child(progress_label)
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.add_child(spacer)
	score_label = make_label("⭐ 0 points", 16)
	status.add_child(score_label)

	question_label = make_label("", 25, true)
	question_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_ui.add_child(question_label)
	question_pinyin = make_label("", 14)
	question_pinyin.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_ui.add_child(question_pinyin)
	translation_label = make_label("", 13)
	translation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	translation_label.modulate = GameColors.TEXT_SECONDARY
	game_ui.add_child(translation_label)

	clue_panel = PanelContainer.new()
	clue_panel.custom_minimum_size = Vector2(0, 112)
	clue_panel.add_theme_stylebox_override("panel", GameColors.make_style(GameColors.SAGE, 14, 8))
	game_ui.add_child(clue_panel)
	var clue_layout = VBoxContainer.new()
	clue_layout.alignment = BoxContainer.ALIGNMENT_CENTER
	clue_layout.add_theme_constant_override("separation", 2)
	clue_panel.add_child(clue_layout)
	clue_icon = make_label("", 48)
	clue_icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clue_layout.add_child(clue_icon)
	clue_text = make_label("", 18)
	clue_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clue_layout.add_child(clue_text)

	answer_container = HBoxContainer.new()
	answer_container.alignment = BoxContainer.ALIGNMENT_CENTER
	answer_container.add_theme_constant_override("separation", 10)
	game_ui.add_child(answer_container)

	feedback_label = make_label("", 14)
	feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	game_ui.add_child(feedback_label)

	var controls = HBoxContainer.new()
	controls.alignment = BoxContainer.ALIGNMENT_CENTER
	controls.add_theme_constant_override("separation", 10)
	game_ui.add_child(controls)
	hint_button = Button.new()
	hint_button.text = "💡 Hint"
	hint_button.custom_minimum_size = Vector2(110, 34)
	hint_button.pressed.connect(show_hint)
	controls.add_child(hint_button)
	next_button = Button.new()
	next_button.text = "Next Report →"
	next_button.custom_minimum_size = Vector2(150, 34)
	next_button.disabled = true
	next_button.pressed.connect(next_question)
	controls.add_child(next_button)

	end_panel = VBoxContainer.new()
	end_panel.custom_minimum_size = Vector2(600, 300)
	end_panel.alignment = BoxContainer.ALIGNMENT_CENTER
	end_panel.add_theme_constant_override("separation", 12)
	game_area.add_child(end_panel)
	end_panel.hide()


func make_label(content: String, font_size: int, chinese := false) -> Label:
	var label = Label.new()
	label.text = content
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", GameColors.TEXT_PRIMARY)
	#if chinese:
	label.add_theme_font_override("font", CHINESE_FONT)
	return label


# GAME FLOW

func start_game():
	score = 0
	current_round = 0
	round_questions = questions.duplicate()
	round_questions.shuffle()
	round_questions = round_questions.slice(0, min(TOTAL_ROUNDS, round_questions.size()))
	game_ui.show()
	end_panel.hide()
	show_question()


func show_question():
	if current_round >= round_questions.size():
		finish_game()
		return
	current_question = round_questions[current_round]
	answered = false
	hint_used = false
	progress_label.text = "Report %d / %d" % [current_round + 1, round_questions.size()]
	score_label.text = "⭐ %d points" % score
	question_label.text = current_question["question"]
	question_pinyin.text = current_question["question_pinyin"]
	translation_label.text = ""
	feedback_label.text = ""
	hint_button.disabled = false
	hint_button.text = "💡 Hint"
	next_button.disabled = true
	show_clue()
	show_answers()


# VISUAL CLUES

func show_clue():
	var clue_type = current_question["clue_type"]
	var clue_value = current_question["clue_value"]
	if clue_type == "weather":
		match clue_value:
			"sunny":
				clue_icon.text = "☀️"
				clue_text.text = "A bright, sunny day!"
			"rain":
				clue_icon.text = "🌧️"
				clue_text.text = "It's raining outside!"
			"snow":
				clue_icon.text = "❄️"
				clue_text.text = "Snow is falling!"
	elif clue_type == "clock":
		clue_icon.text = "🕒"
		clue_text.text = "CURRENT TIME\n" + clue_value


# ANSWERS

func show_answers():
	for child in answer_container.get_children():
		child.queue_free()
	current_answers.clear()
	current_answers.append(current_question["correct_id"])
	for id in current_question["distractor_ids"]:
		current_answers.append(id)
	current_answers.shuffle()
	for id in current_answers:
		if not vocabulary.has(id):
			continue
		var word = vocabulary[id]
		var card = Button.new()
		card.custom_minimum_size = Vector2(160, 72)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.text = word["hanzi"]
		card.add_theme_font_size_override("font_size", 26)
		card.add_theme_font_override("font", CHINESE_FONT)
		GameColors.style_button(card)
		card.pressed.connect(func(): check_answer(id, card))
		answer_container.add_child(card)


func check_answer(id: String, card: Button):
	if answered:
		return
	if id == current_question["correct_id"]:
		answered = true
		if not hint_used:
			score += 10
		score_label.text = "⭐ %d points" % score
		card.add_theme_stylebox_override("normal", GameColors.make_style(GameColors.CORRECT_BACKGROUND, 12, 8))
		show_feedback(true, id)
		hint_button.disabled = true
		next_button.disabled = false
	else:
		card.add_theme_stylebox_override("normal", GameColors.make_style(GameColors.INCORRECT_BACKGROUND, 12, 8))
		card.disabled = true
		show_feedback(false, id)


# LEARNING FEEDBACK

func show_feedback(correct: bool, id: String):
	var word = vocabulary[id]
	if correct:
		feedback_label.text = "✓ Correct! %s (%s) — %s\nExample: %s\n%s" % [
			word["hanzi"], word["pinyin"], word["meaning"],
			word["example"], word["translation"]
		]
		feedback_label.add_theme_color_override("font_color", GameColors.CORRECT_TEXT)
	else:
		feedback_label.text = "Not quite! %s means %s. Try another card!" % [
			word["hanzi"], word["meaning"]
		]
		feedback_label.add_theme_color_override("font_color", GameColors.INCORRECT_TEXT)


func show_hint():
	if hint_used:
		return
	hint_used = true
	translation_label.text = current_question["translation"]
	hint_button.text = "Hint used"


# NEXT ROUND

func next_question():
	current_round += 1
	show_question()


# RESULTS

func finish_game():
	game_ui.hide()
	end_panel.show()
	for child in end_panel.get_children():
		child.queue_free()
	var heading = make_label("Weather Station Complete! ☀️", 26)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_panel.add_child(heading)
	var result = make_label("Final Score: %d / %d" % [score, round_questions.size() * 10], 22)
	result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_panel.add_child(result)
	var message = make_label("Great work, village weather reporter!\nKeep practicing your Chinese!", 16)
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_panel.add_child(message)
	var replay = Button.new()
	replay.text = "Play Again ↻"
	replay.custom_minimum_size = Vector2(180, 40)
	GameColors.style_button(replay)
	replay.pressed.connect(start_game)
	end_panel.add_child(replay)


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
