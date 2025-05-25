extends Node

var ability_text = "Chaleur tournante
-> peut modifier de 1 la cuisson d’un allié ET d’un ennemi
"
var selection = null

var effect_type = "Self"
var effect_value 

func trigger_leader_ability(player_id, battle_manager):
	var bake_boost = 1
	var ally_card
	var opponent_card
	var cards_to_highlight = []
	var count = 1
	
	for ally in battle_manager.ally_cards_on_field:
		if ally.card_type == "Unit":
			cards_to_highlight.append(ally)
	while count != 0:
		battle_manager.highlight_cards(cards_to_highlight, true)
		await battle_manager.card_selection()
		var card_selected = Autoload.card_select
		if card_selected.card_type == "Unit" and card_selected in battle_manager.ally_cards_on_field:
			count -= 1
			ally_card = card_selected
			battle_manager.highlight_cards(cards_to_highlight, false)
			cards_to_highlight.clear()
	count += 1
	for opponent in battle_manager.opponent_cards_on_field:
		if opponent.card_type == "Unit":
			cards_to_highlight.append(opponent)
	while count != 0:
		battle_manager.highlight_cards(cards_to_highlight, true)
		await battle_manager.card_selection()
		var card_selected = Autoload.card_select
		if card_selected.card_type == "Unit" and card_selected in battle_manager.opponent_cards_on_field:
			count -= 1
			opponent_card = card_selected
			battle_manager.highlight_cards(cards_to_highlight, false)
			cards_to_highlight.clear()
	
	battle_manager.boost_card_bake_count(player_id, str(ally_card.name), bake_boost)
	battle_manager.rpc("boost_card_bake_count", player_id, str(ally_card.name), bake_boost)
	battle_manager.boost_card_bake_count(player_id, str(opponent_card.name), bake_boost, false)
	battle_manager.rpc("boost_card_bake_count", player_id, str(opponent_card.name), bake_boost, false)
	
	print("done")

func trigger_kill(player_id, battle_manager):
	effect_value.bake_count -= 1
	effect_value.bake_count = max(0, effect_value.bake_count)
	effect_value.get_node("BakeCount/Label").text = str(effect_value.bake_count)
