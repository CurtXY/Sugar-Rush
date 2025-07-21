extends Node

var ability_text = "Lors de l'invocation, cette carte gagne +1 /+1 pour chaque pâtisserie adversaire sur le terrain."
var bake_ability_text = "Echangez la position de cette carte avec 1 pâtisserie ennemie ou alliée."

var selection = null

var effect_type = "Self"
var effect_value 

var evolve : bool = false

var heal = 1
var attack_boost = 1

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	var card_to_switch
	var cards_to_highlight = []
	var count = 1
	
	for ally in battle_manager.ally_cards_on_field:
		if ally.card_type == "Unit":
			cards_to_highlight.append(ally)
	for opponent in battle_manager.opponent_cards_on_field:
		if opponent.card_type == "Unit":
			cards_to_highlight.append(opponent)
	if effect_value in cards_to_highlight:
		cards_to_highlight.erase(effect_value)
	if cards_to_highlight.size() == 0:
		count = 0
	while count != 0:
		Autoload.UI_selection.visible = true
		Autoload.UI_selection.text = Autoload.selection_text_all
		battle_manager.highlight_cards(cards_to_highlight, true)
		await battle_manager.card_selection()
		var card_selected = Autoload.card_select
		if card_selected.card_type == "Unit" and card_selected in cards_to_highlight:
			count -= 1
			Autoload.UI_selection.visible = false
			Autoload.UI_selection.text = ""
			card_to_switch = card_selected
			battle_manager.highlight_cards(cards_to_highlight, false)
			cards_to_highlight.clear()
	
	if card_to_switch:
		Autoload.card_manager.switch_places(effect_value, card_to_switch)
		effect_value.move_lefts += 1
		card_to_switch.move_lefts += 1

@rpc("any_peer")
func trigger_summon(player_id, battle_manager):
	var boost = battle_manager.opponent_cards_on_field.size() - 1
	if boost != 0:
		battle_manager.card_stat_boost(player_id, str(effect_value.name), boost, boost)
		battle_manager.rpc("card_stat_boost", player_id, str(effect_value.name), boost, boost)
