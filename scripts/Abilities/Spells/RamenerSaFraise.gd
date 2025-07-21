extends Node

var ability_text = "Choisissez un allié. Quand un allié adjacent frappe un ennemi, il le frappe aussi.
"


@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	var count = 1
	var cards_to_highlight = []
	var ally_card = await battle_manager.card_selection_for_ability(1, battle_manager.ally_cards_on_field)
	if !ally_card:
		return
	
#	sélection d'un allié
	#for ally in battle_manager.ally_cards_on_field:
		#if ally.card_type == "Unit":
			#cards_to_highlight.append(ally)
	#if cards_to_highlight.size() == 0:
		#count = 0
	#while count != 0:
		#Autoload.UI_selection.visible = true
		#Autoload.UI_selection.text = Autoload.selection_text_ally
		#battle_manager.highlight_cards(cards_to_highlight, true)
		#await battle_manager.card_selection()
		#var card_selected = Autoload.card_select
		#if card_selected.card_type == "Unit" and card_selected in battle_manager.ally_cards_on_field:
			#count -= 1
			#Autoload.UI_selection.visible = false
			#Autoload.UI_selection.text = ""
			#ally_card = card_selected
			#battle_manager.highlight_cards(cards_to_highlight, false)
			#cards_to_highlight.clear()
	
#	lui donner le pouvoir
	if ally_card:
		var node = Node.new()
		node.name = "ExtraScript"
		node.set_script(self.get_script())
		ally_card.add_child(node)
		
		battle_manager.spell_played(player_id, str(battle_manager.spell_being_played.name))
		battle_manager.rpc("spell_played", player_id, str(battle_manager.spell_being_played.name))

func trigger_attack(player_id, battle_manager, attacking_card, attacked_card):
	
	if attacking_card != get_parent():
		if attacked_card in battle_manager.opponent_cards_on_field:
			await battle_manager.wait(1.5)
			battle_manager.card_attack(player_id, str(get_parent().name), str(attacked_card.name))
			battle_manager.rpc("card_attack", player_id, str(get_parent().name), str(attacked_card.name))
