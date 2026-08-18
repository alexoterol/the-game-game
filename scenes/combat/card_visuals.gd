class_name CardVisuals
extends RefCounted
## Shared styling for anything that renders a CardData/ItemData as a button
## (CombatUI's hand, RewardUI's choices) — one place to keep their look in
## sync instead of duplicating StyleBox setup in both scripts.
##
## card_color/item_color drive the BORDER, not the text: several colors
## (e.g. Pacto Oscuro's near-black purple) are too dark to read as font
## color against a dark button, so body text always stays a fixed light
## color and the accent color reads as a border instead — kept across
## every button state so a card doesn't lose its identity color the
## moment it's selected (toggled buttons use the "pressed" style).

const TEXT_COLOR := Color(0.92, 0.9, 0.88, 1)


static func style_button(button: Button, accent_color: Color) -> void:
	button.add_theme_stylebox_override("normal", _make_style(accent_color, Color(0.14, 0.12, 0.17, 1), 3))
	button.add_theme_stylebox_override("hover", _make_style(accent_color, Color(0.19, 0.16, 0.22, 1), 3))
	button.add_theme_stylebox_override("pressed", _make_style(accent_color, Color(0.24, 0.21, 0.16, 1), 5))
	button.add_theme_stylebox_override("disabled", _make_style(accent_color.darkened(0.4), Color(0.12, 0.11, 0.13, 0.7), 2))

	button.add_theme_color_override("font_color", TEXT_COLOR)
	button.add_theme_color_override("font_hover_color", TEXT_COLOR)
	button.add_theme_color_override("font_pressed_color", TEXT_COLOR)
	button.add_theme_color_override("font_disabled_color", TEXT_COLOR.darkened(0.3))


static func _make_style(accent_color: Color, bg_color: Color, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = accent_color
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(6)
	style.content_margin_left = 10.0
	style.content_margin_top = 8.0
	style.content_margin_right = 10.0
	style.content_margin_bottom = 8.0
	return style
