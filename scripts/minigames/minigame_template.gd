
extends Control

@export var game_title = "Minigame"
@export_multiline var instructions = "Instructions will go here."

@onready var title_label = $Background/MainLayout/Header/GameTitle
@onready var placeholder_text = $Background/MainLayout/GameArea/PlaceholderText

@onready var pause_overlay = $PauseOverlay
@onready var pause_panel = $PauseOverlay/PausePanel
@onready var instructions_panel = $PauseOverlay/InstructionsPanel

@onready var pause_button = $Background/MainLayout/Header/PauseButton
@onready var resume_button = $PauseOverlay/PausePanel/PauseLayout/ResumeButton
@onready var how_to_play_button = $PauseOverlay/PausePanel/PauseLayout/HowToPlayButton
@onready var return_button = $PauseOverlay/PausePanel/PauseLayout/ReturnButton
@onready var instructions_text = $PauseOverlay/InstructionsPanel/InstructionsLayout/InstructionsText
@onready var instructions_back_button = $PauseOverlay/InstructionsPanel/InstructionsLayout/InstructionsBackButton


func _ready():
	pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS

	title_label.text = game_title
	placeholder_text.text = "Your minigame will appear here!"
	instructions_text.text = instructions

	pause_overlay.hide()
	instructions_panel.hide()

	pause_button.pressed.connect(pause_game)
	resume_button.pressed.connect(resume_game)
	how_to_play_button.pressed.connect(show_instructions)
	return_button.pressed.connect(return_to_arcade)
	instructions_back_button.pressed.connect(back_to_pause)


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
