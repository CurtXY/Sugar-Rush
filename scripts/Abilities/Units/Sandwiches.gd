extends Node

var ability_text = "Effet invocation: que je subis des dégâts, rendez 1 pv aux pâtisseries alliées adjacentes.
CP 2: octroyez -1 / - 0 à 2 pâtisseries ennemies.
CB 4.
"
var selection = null

var effect_type = "Allies"
var effect_value 

var evolve : bool = false

var heal = 1
var attack_reduc = 1
var health_reduc = 0

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	var cards_to_apply = []
	var cards_to_highlight = []
	var count = 2
	
	for opponent in battle_manager.opponent_cards_on_field:
		if opponent.card_type == "Unit":
			cards_to_highlight.append(opponent)
	if cards_to_highlight.size() == 0:
		count = 0
	elif cards_to_highlight.size() == 1:
		count = 1
	while count != 0:
		Autoload.UI_selection.visible = true
		Autoload.UI_selection.text = Autoload.selection_text_opponent
		battle_manager.highlight_cards(cards_to_highlight, true)
		await battle_manager.card_selection()
		var card_selected = Autoload.card_select
		if card_selected:
			if card_selected.card_type == "Unit" and card_selected in battle_manager.opponent_cards_on_field:
				count -= 1
				Autoload.UI_selection.visible = false
				Autoload.UI_selection.text = ""
				cards_to_apply.append(card_selected)
				battle_manager.highlight_cards(cards_to_highlight, false)
				cards_to_highlight.erase(card_selected)
	
	for card in cards_to_apply:
		battle_manager.card_stat_reduc(player_id, str(card.name), attack_reduc, health_reduc)
		battle_manager.rpc("card_stat_reduc", player_id, str(card.name), attack_reduc, health_reduc)

@rpc("any_peer")
func trigger_summon(player_id, battle_manager):
	pass

@rpc("any_peer")
func trigger_damage(player_id, battle_manager, card):
	for ally in card.ally_cards_adjacent:
		if ally != card:
			battle_manager.heal_card(player_id, str(ally.name), heal)
			battle_manager.rpc("heal_card", player_id, str(ally.name), heal)
