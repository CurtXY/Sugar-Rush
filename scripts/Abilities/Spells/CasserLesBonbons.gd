extends Node

var ability_text = "Infligez 1 dégâts à 2 pâtisseries."

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	var count = 2
	var damage = 1
	var cards_to_highlight = []
	var cards_to_apply = []
#	sélection d'un ennemi
	for opponent in battle_manager.opponent_cards_on_field:
		if opponent.card_type == "Unit":
			cards_to_highlight.append(opponent)
	if cards_to_highlight.size() == 0:
		count = 0
	if cards_to_highlight.size() == 1:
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
	#while count != 0:
		#var card_selected = await battle_manager.card_selection_for_ability(1, battle_manager.opponent_cards_on_field, false)
		#if card_selected:
			#count -= 1
			#cards_to_apply.append(card_selected)
			#cards_to_highlight.erase(card_selected)
	for card in cards_to_apply:
		battle_manager.damage_card(player_id, str(card.name), damage)
		battle_manager.rpc("damage_card", player_id, str(card.name), damage)
	
	battle_manager.spell_played(player_id, str(battle_manager.spell_being_played.name))
	battle_manager.rpc("spell_played", player_id, str(battle_manager.spell_being_played.name))
