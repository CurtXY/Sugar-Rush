extends Node

var ability_text = "Augmenter de 1 la cuisson d’une pâtisserie alliée.
Celle-ci peut agir 2x ce tour.
"

@rpc("any_peer")
func trigger_ability(player_id, battle_manager):
	var bake_boost = 1
	var count = 1
	var cards_to_highlight = []
	var ally_card = await battle_manager.card_selection_for_ability(1, battle_manager.ally_cards_on_field)
	if !ally_card:
		return
#	sélection d'un ennemi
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
	
	if ally_card:
		battle_manager.boost_card_bake_count(player_id, str(ally_card.name), bake_boost)
		battle_manager.rpc("boost_card_bake_count", player_id, str(ally_card.name), bake_boost)
		
		battle_manager.wait(1)
		
		if ally_card:
			ally_card.attack_lefts += 1
			ally_card.move_lefts += 1
		
		battle_manager.spell_played(player_id, str(battle_manager.spell_being_played.name))
		battle_manager.rpc("spell_played", player_id, str(battle_manager.spell_being_played.name))
