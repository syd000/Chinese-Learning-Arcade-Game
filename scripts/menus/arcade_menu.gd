
extends Control

const CARD_SCENE = preload("res://scenes/menus/game_card.tscn")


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
		"scene": "res://scenes/minigames/minigame_template.tscn",
		"image": ""
	},
	{
		"title": "07. Coming Soon",
		"description": "更多游戏即将到来",
		"scene": "",
		"image": ""
	}
]


const GAMES_PER_PAGE = 6

@onready var game_grid = $MainLayout/GameGrid
@onready var page_label = $MainLayout/PageControls/PageLabel
@onready var previous_button = $MainLayout/PageControls/PreviousButton
@onready var next_button = $MainLayout/PageControls/NextButton
@onready var back_button = $BackButton

var current_page = 0


func _ready():
	GameColors.apply_ui(self)

	previous_button.pressed.connect(previous_page)
	next_button.pressed.connect(next_page)
	back_button.pressed.connect(return_to_main_menu)

	show_page()


func show_page():
	for child in game_grid.get_children():
		child.queue_free()

	var total_pages = int(ceil(float(GAMES.size()) / GAMES_PER_PAGE))

	page_label.text = str(current_page + 1) + " / " + str(total_pages)

	var start_index = current_page * GAMES_PER_PAGE
	var end_index = min(start_index + GAMES_PER_PAGE, GAMES.size())

	for i in range(start_index, end_index):
		var card = CARD_SCENE.instantiate()
		game_grid.add_child(card)

		var image = null

		if GAMES[i]["image"] != "":
			image = load(GAMES[i]["image"])

		card.set_game(
			GAMES[i]["title"],
			GAMES[i]["description"],
			GAMES[i]["scene"],
			image
		)

		card.game_selected.connect(open_game)


func previous_page():
	if current_page > 0:
		current_page -= 1
		show_page()


func next_page():
	var total_pages = int(ceil(float(GAMES.size()) / GAMES_PER_PAGE))

	if current_page < total_pages - 1:
		current_page += 1
		show_page()


func open_game(scene_path):
	if scene_path == "":
		return

	get_tree().change_scene_to_file(scene_path)


func return_to_main_menu():
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
