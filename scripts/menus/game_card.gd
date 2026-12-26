
extends PanelContainer

signal game_selected(scene_path)

@onready var preview = $CardContent/Preview
@onready var game_title = $CardContent/GameTitle
@onready var game_description = $CardContent/GameDescription

var scene_path = ""


const GAMES = [
	{
		"title": "01. Weather & Time",
		"description": "天气、时间和数字",
		"scene": "res://scenes/minigames/weather_time.tscn",
		"image": "res://assets/minigames/weather_time.png"
	},
	{
		"title": "02. Simon Says",
		"description": "动词与动作",
		"scene": "res://scenes/minigames/simon_says.tscn",
		"image": ""
	},
	{
		"title": "03. Find the Villager",
		"description": "方向与问路",
		"scene": "res://scenes/minigames/find_villager.tscn",
		"image": ""
	},
	{
		"title": "04. Little Restaurant",
		"description": "食物与点餐",
		"scene": "res://scenes/minigames/little_restaurant.tscn",
		"image": ""
	},
	{
		"title": "05. Market Day",
		"description": "购物与数字",
		"scene": "res://scenes/minigames/market_day.tscn",
		"image": ""
	},
	{
		"title": "06. Coming Soon",
		"description": "更多游戏即将到来",
		"scene": "",
		"image": ""
	}
]


func _ready():
	GameColors.apply_ui(self)
	GameColors.style_card(self)

	mouse_entered.connect(on_hover)
	mouse_exited.connect(on_unhover)

	pivot_offset = size / 2
	
	#var style = StyleBoxFlat.new()
	#style.bg_color = Color("#FFF9EE")
	#style.set_corner_radius_all(18)
	#style.set_content_margin_all(12)
	#add_theme_stylebox_override("panel", style)



func set_game(title, description, path, image = null):
	game_title.text = title
	game_description.text = description
	scene_path = path

	if image != null:
		preview.texture = image


func on_hover():
	GameColors.card_hover(self)
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.04, 1.04), 0.12)


func on_unhover():
	GameColors.card_unhover(self)
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2.ONE, 0.12)


func _gui_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			game_selected.emit(scene_path)
