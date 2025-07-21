extends Node

var ability_text = "Quand je tue une pâtisserie, réduisez mon compteur 'Cuisson' de 1."
var bake_ability_text = "Infligez 2 dégats à une pâtisserie adverse."

var selection = null

var effect_type = "Self"
var effect_value 

var evolve : bool = false

var heal = 1
var attack_boost = 1

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	var damage = 2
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
	
	if opponent_card:
		battle_manager.damage_card(player_id, str(opponent_card.name), damage)
		battle_manager.rpc("damage_card", player_id, str(opponent_card.name), damage)

@rpc("any_peer")
func trigger_summon(player_id, battle_manager):
	pass

func trigger_kill(player_id, battle_manager):
	var bake_boost = -1
	effect_value.bake_count -= 1
	effect_value.bake_count = max(0, effect_value.bake_count)
	effect_value.get_node("OnField/BakeCount/Label").text = str(effect_value.bake_count)
	
	battle_manager.boost_card_bake_count(player_id, str(effect_value.name), bake_boost, true)
	battle_manager.rpc("boost_card_bake_count", player_id, str(effect_value.name), bake_boost, true)
