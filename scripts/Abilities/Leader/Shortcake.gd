extends Node

var ability_text = "octroie coeur fondant à une unité ennemie -> quand elle meurt, les unités alliés récupèrent 2 pv."
var bake_ability_text

var selection = null

var effect_type = "Self"
var effect_value 

@rpc("any_peer")
func trigger_leader_ability(player_id, battle_manager):
	var opponent_card
	var cards_to_highlight = []
	var count = 1
	
	for opponent in battle_manager.opponent_cards_on_field:
		if opponent.card_type == "Unit":
			cards_to_highlight.append(opponent)
	if cards_to_highlight.size() == 0:
		count = 0
	while count != 0:
		Autoload.UI_selection.visible = true
		Autoload.UI_selection.text = Autoload.selection_text_opponent
		battle_manager.highlight_cards(cards_to_highlight, true)
		await battle_manager.card_selection()
		var card_selected = Autoload.card_select
		if card_selected.card_type == "Unit" and card_selected in battle_manager.opponent_cards_on_field:
			count -= 1
			Autoload.UI_selection.visible = false
			Autoload.UI_selection.text = ""
			opponent_card = card_selected
			battle_manager.highlight_cards(cards_to_highlight, false)
			cards_to_highlight.clear()
	
	#lui donner le pouvoir
	if opponent_card:
		var node = Node.new()
		node.name = "CoeurFondant"
		var new_script = preload("res://scripts/Abilities/Leader/CoeurFondant.gd")
		node.set_script(new_script)
		opponent_card.add_child(node)
