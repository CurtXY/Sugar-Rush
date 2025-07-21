extends Node

var ability_text = "Lors de l'invocation, une patisserie allié (moi y compris) gagne un déplacement supplémentaire ce tour."
var bake_ability_text = "Octroyez +2 / +1 aux alliés adjacents."

var selection = null

var effect_type = "AllAdj"
var effect_value 

var attack_boost = 2
var health_boost = 1
var move_boost = 1

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	print(effect_value)
	if effect_value:
		for ally in effect_value:
			if ally.card_type == "Unit":
				battle_manager.card_stat_boost(player_id, str(ally.name), attack_boost, health_boost)
				battle_manager.rpc("card_stat_boost", player_id, str(ally.name), attack_boost, health_boost)


@rpc("any_peer")
func trigger_summon(player_id, battle_manager):
	var ally_card
	var cards_to_highlight = []
	var count = 1
	
	for ally in battle_manager.ally_cards_on_field:
		if ally.card_type == "Unit":
			cards_to_highlight.append(ally)
	if cards_to_highlight.size() == 0:
		count = 0
	while count != 0:
		Autoload.UI_selection.visible = true
		Autoload.UI_selection.text = Autoload.selection_text_ally
		battle_manager.highlight_cards(cards_to_highlight, true)
		await battle_manager.card_selection()
		var card_selected = Autoload.card_select
		if card_selected:
			if card_selected.card_type == "Unit" and card_selected in battle_manager.ally_cards_on_field:
				count -= 1
				Autoload.UI_selection.visible = false
				Autoload.UI_selection.text = ""
				ally_card = card_selected
				battle_manager.highlight_cards(cards_to_highlight, false)
				cards_to_highlight.clear()
	
	if ally_card:
		ally_card.move_lefts += move_boost
