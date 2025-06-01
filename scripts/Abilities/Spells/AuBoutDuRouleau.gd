extends Node

var ability_text = "1 pâtisserie alliée frappe 1 pâtisserie ennemie adjacente (attaque gratuite). Si elle tue, soignez-la entièrement.
"

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	var count = 1
	var cards_to_highlight = []
	var ally_card
	var opponent_card
	
#	sélection d'un allié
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
		var node = Node.new()
		node.name = "ExtraScript"
		node.set_script(get_script())
		ally_card.add_child(node)
#	sélection d'un ennemi
	count = 1
	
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
#	frappe de l'allié sur l'ennemi (attaque gratuite)
	if ally_card and opponent_card:
		battle_manager.card_attack(player_id, str(ally_card.name), str(opponent_card.name))
		battle_manager.rpc("card_attack", player_id, str(ally_card.name), str(opponent_card.name))
		ally_card.attack_lefts += 1
#	si mort, soin full health

func trigger_kill(player_id, battle_manager):
		var ally_card = get_parent()
		battle_manager.heal_card(player_id, str(ally_card.name), ally_card.health)
		battle_manager.rpc("heal_card", player_id, str(ally_card.name), ally_card.health)
