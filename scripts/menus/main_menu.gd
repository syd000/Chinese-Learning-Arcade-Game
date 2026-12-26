extends Control


@onready var play_button = $CenterContainer/MenuContent/PlayButton
@onready var how_to_play_button = $CenterContainer/MenuContent/HowToPlayButton
@onready var credits_button = $CenterContainer/MenuContent/CreditsButton
@onready var quit_button = $CenterContainer/MenuContent/QuitButton

@onready var popup_panel = $PopupPanel
@onready var popup_title = $PopupPanel/MarginContainer/PopupContent/PopupTitle
@onready var popup_text = $PopupPanel/MarginContainer/PopupContent/PopupText
@onready var close_button = $PopupPanel/MarginContainer/PopupContent/CloseButton


func _ready():
	GameColors.apply_ui(self)

	popup_panel.hide()
	popup_panel.popup_centered(Vector2i(520, 100))

	play_button.pressed.connect(_on_play_pressed)
	how_to_play_button.pressed.connect(_on_how_to_play_pressed)
	credits_button.pressed.connect(_on_credits_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	close_button.pressed.connect(_on_close_pressed)


func _on_play_pressed():
	get_tree().change_scene_to_file(
		"res://scenes/menus/arcade_menu.tscn"
	)


func _on_how_to_play_pressed():
	popup_title.text = "How to Play"
	popup_text.text = "Choose a minigame and answer questions using your Chinese knowledge. Learn new words, earn points, and replay whenever you want!"
	popup_panel.popup_centered(Vector2i(520, 100))


func _on_credits_pressed():
	popup_title.text = "Credits"
	popup_text.text = "Chinese Arcade\n\nDesigned and developed as a Chinese vocabulary learning project.\n\nMade with Godot."
	popup_panel.popup_centered(Vector2i(520, 320))


func _on_quit_pressed():
	get_tree().quit()


func _on_close_pressed():
	popup_panel.hide()
