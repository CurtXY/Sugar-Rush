extends Node

var ability_text = "Effet invocation: octroyer +1 / + 0 à 1 pâtisserie alliée (moi compris)
CP 2: octroyez +2 / + 1 à 1 pâtisserie alliée (moi compris).
CB 4.
"
var selection = "ally"

var effect_type = "Ally"
var effect_value

var attack_boost = 1
var health_boost = 0


func trigger_ability(player_id, battle_manager):
	attack_boost += 1
	health_boost += 1
	var ally_card
	var cards_to_highlight = []
	var count = 1
	var played
	
	for ally in battle_manager.ally_cards_on_field:
		if ally.card_type == "Unit":
			cards_to_highlight.append(ally)
	if cards_to_highlight.size() == 0:
		count = 0
	while count != 0:
		Autoload.UI_selection.visible = true
		Autoload.UI_selection.text = Autoload.selection_text_ally
		battle_manager.highlight_cards(cards_to_highlight, true)
		if battle_manager.opponent_turn == true:
			Autoload.input_manager.inputs_disabled = false
		await battle_manager.card_selection()
		if battle_manager.opponent_turn == true:
			Autoload.input_manager.inputs_disabled = true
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
		battle_manager.card_stat_boost(player_id, str(ally_card.name), attack_boost, health_boost)
		battle_manager.rpc("card_stat_boost", player_id, str(ally_card.name), attack_boost, health_boost)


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
		if card_selected.card_type == "Unit" and card_selected in battle_manager.ally_cards_on_field:
			count -= 1
			Autoload.UI_selection.visible = false
			Autoload.UI_selection.text = ""
			ally_card = card_selected
			battle_manager.highlight_cards(cards_to_highlight, false)
			cards_to_highlight.clear()
	
	if ally_card:
		battle_manager.card_stat_boost(player_id, str(ally_card.name), attack_boost, health_boost)
		battle_manager.rpc("card_stat_boost", player_id, str(ally_card.name), attack_boost, health_boost)
