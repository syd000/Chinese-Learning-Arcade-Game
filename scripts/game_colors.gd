extends Node

# BASE PALETTE
const CREAM = Color("#F6EDDA")
const IVORY = Color("#FFF9EE")
const SAGE = Color("#DCE8D5")
const SKY = Color("#B8D5E5")
const PEACH = Color("#E9C9A8")
const BROWN = Color("#604A36")
const MUTED_BROWN = Color("#927D66")
const GREEN = Color("#A8C99B")
const RED = Color("#E6A49A")
const WHITE = Color("#FFFFFF")

# My colors
const CREAM1 = Color("#F8F0E4") # bg
const BROWN1 = Color("#655346") # text
const CREAM2 = Color("#E9DAC5") # button
const LIGHT_GREEN1 = Color("#D5E3CE") # hover
const GREEN1 = Color("#83A68B") # accent
const LIGHT_BROWN1 = Color("#A68A70") # secondary


# GENERAL UI COLORS
const BACKGROUND = CREAM1
const TEXT_PRIMARY = BROWN1
const TEXT_SECONDARY = LIGHT_BROWN1
const SECONDARY_BACKGROUND = GREEN1

# BUTTON COLORS
const BUTTON_BACKGROUND = CREAM2
const BUTTON_TEXT = BROWN1

const BUTTON_HOVER_BACKGROUND = LIGHT_GREEN1
const BUTTON_HOVER_TEXT = BROWN1

const BUTTON_PRESSED_BACKGROUND = GREEN1
const BUTTON_PRESSED_TEXT = BROWN1

const BUTTON_DISABLED_BACKGROUND = CREAM1
const BUTTON_DISABLED_TEXT = BROWN1

# CARD COLORS
const CARD_BACKGROUND = GREEN1
const CARD_HOVER_BACKGROUND = LIGHT_GREEN1

const CARD_TITLE_TEXT = BROWN1
const CARD_DESCRIPTION_TEXT = LIGHT_BROWN1

# POPUP AND PANEL COLORS
const POPUP_BACKGROUND = GREEN1
const POPUP_TITLE_TEXT = BROWN1
const POPUP_BODY_TEXT = BROWN1

const PANEL_BACKGROUND = GREEN1

# FEEDBACK COLORS
const CORRECT_BACKGROUND = GREEN
const CORRECT_TEXT = BROWN1

const INCORRECT_BACKGROUND = RED
const INCORRECT_TEXT = BROWN1


# REUSABLE STYLEBOX
# ==========================================
func make_style(
	color: Color,
	corner_radius: int = 14,
	padding: int = 12
) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(corner_radius)
	style.set_content_margin_all(padding)
	return style

# BUTTON STYLING
func style_button(button: Button):
	button.add_theme_stylebox_override(
		"normal",
		make_style(BUTTON_BACKGROUND, 12, 10)
	)

	button.add_theme_stylebox_override(
		"hover",
		make_style(BUTTON_HOVER_BACKGROUND, 12, 10)
	)

	button.add_theme_stylebox_override(
		"pressed",
		make_style(BUTTON_PRESSED_BACKGROUND, 12, 10)
	)

	button.add_theme_stylebox_override(
		"disabled",
		make_style(BUTTON_DISABLED_BACKGROUND, 12, 10)
	)

	button.add_theme_color_override(
		"font_color",
		BUTTON_TEXT
	)

	button.add_theme_color_override(
		"font_hover_color",
		BUTTON_HOVER_TEXT
	)

	button.add_theme_color_override(
		"font_pressed_color",
		BUTTON_PRESSED_TEXT
	)

	button.add_theme_color_override(
		"font_disabled_color",
		BUTTON_DISABLED_TEXT
	)


# LABEL STYLING
func style_label(label: Label):
	var color = TEXT_PRIMARY
	match str(label.name):
		"GameTitle": color = CARD_TITLE_TEXT

		"GameDescription": color = CARD_DESCRIPTION_TEXT

		"PopupTitle": color = POPUP_TITLE_TEXT

		"PopupText": color = POPUP_BODY_TEXT

		"SubtitleLabel", "DescriptionLabel", "InstructionsText": color = TEXT_SECONDARY

	label.add_theme_color_override("font_color", color)


# CARD STYLING
func style_card(card: PanelContainer):

	card.add_theme_stylebox_override(
		"panel",
		make_style(CARD_BACKGROUND, 18, 12)
	)


func card_hover(card: PanelContainer):

	card.add_theme_stylebox_override(
		"panel",
		make_style(CARD_HOVER_BACKGROUND, 18, 12)
	)


func card_unhover(card: PanelContainer):

	card.add_theme_stylebox_override(
		"panel",
		make_style(CARD_BACKGROUND, 18, 12)
	)


# PANEL STYLING
func style_panel(panel: PanelContainer):

	panel.add_theme_stylebox_override(
		"panel",
		make_style(PANEL_BACKGROUND, 18, 16)
	)


# APPLY EVERYTHING AUTOMATICALLY
func apply_ui(node: Node):

	if node is Button: style_button(node)

	elif node is Label: style_label(node)

	elif node is PanelContainer:
		if node.name == "GameCard":

			style_card(node)

			var enter = card_hover.bind(node)
			var exit = card_unhover.bind(node)

			if not node.mouse_entered.is_connected(enter):
				node.mouse_entered.connect(enter)

			if not node.mouse_exited.is_connected(exit):
				node.mouse_exited.connect(exit)

		else:
			style_panel(node)

	elif node is ColorRect:
		if node.name == "Background":
			node.color = BACKGROUND

	elif node is PopupPanel:
		node.add_theme_stylebox_override(
			"panel",
			make_style(POPUP_BACKGROUND, 18, 16)
		)

	for child in node.get_children():
		apply_ui(child)
