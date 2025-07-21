extends Node2D

signal left_mouse_button_clicked
signal left_mouse_button_released
signal mouse_clicked

const COLLISION_MASK_CARD = 1
const COLLISION_MASK_CARD_SLOT = 2
const COLLISION_MASK_DECK = 4
const COLLISION_MASK_OPPONENT_CARD = 8
const COLLISION_MASK_DETECTOR = 11

@onready var card_manager_reference = $"../CardManager"
@onready var deck_reference = $"../Deck"
@onready var battle_manager = $"../BattleManager"

var right_button_pressed : bool = false
var card_selected 
var inputs_disabled = true
var card_info_on_screen : bool = false
var blabla = true

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var player_id = multiplayer.get_unique_id()
		if event.pressed and Autoload.game_state == Autoload.GamePhase.LEADER_PLACEMENT_1:
			var slot = raycast_at_cursor()
			if slot in battle_manager.starting_slots and slot.card_in_slot == false:
				battle_manager.leader_placement(player_id, str(slot.name), Autoload.leader_name)
				battle_manager.rpc("leader_placement", player_id, str(slot.name), Autoload.leader_name)
				
		elif event.pressed and Autoload.game_state == Autoload.GamePhase.LEADER_PLACEMENT_2:
			var slot = raycast_at_cursor()
			if slot in battle_manager.starting_slots and slot.card_in_slot == false:
				battle_manager.leader_placement(player_id, str(slot.name), Autoload.leader_name)
				battle_manager.rpc("leader_placement", player_id, str(slot.name), Autoload.leader_name)
			else:
				return
		elif event.pressed and battle_manager.selection:
			Autoload.card_select = raycast_for_card_selection()
			battle_manager.selection = false
			emit_signal("mouse_clicked")
		elif event.pressed and !card_selected:
			raycast_at_cursor()
			emit_signal("left_mouse_button_clicked")
		elif card_selected and event.pressed:
			#for opponent in card_selected.opponent_cards_adjacent:
				#if opponent.key_words:
					#for keyword in opponent.key_words:
						#if keyword == "Provocation":
							#battle_manager.highlight_cards([opponent], true)
							
			raycast_move_or_attack()
			#card_manager_reference.select_card(card_selected)
		else:
			emit_signal("left_mouse_button_released")
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		if battle_manager.opponent_turn and blabla:
			inputs_disabled = false
			blabla = false
		var card_for_info = raycast_for_card_selection()
		if event.pressed and card_info_on_screen:
			if $"../CanvasLayer".has_node("CardInfo"):
				$"../CanvasLayer".remove_child($"../CanvasLayer".get_node("CardInfo"))
				card_info_on_screen = false
				if battle_manager.opponent_turn:
					inputs_disabled = true
				else:
					inputs_disabled = false
				Autoload.card_for_info = null
				blabla = true
		if event.pressed and card_for_info and !card_info_on_screen:
			card_info_on_screen = true
			inputs_disabled = true
			Autoload.card_for_info = card_for_info
			var card_info_scene = preload("res://scenes/card_info.tscn")
			var card_info_node = card_info_scene.instantiate()
			$"../CanvasLayer".add_child(card_info_node)

func raycast_at_cursor():
	if inputs_disabled or battle_manager.selection:
		return
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	var result = space_state.intersect_point(parameters)
	
	if result.size() > 0:
			for i in range(result.size()):
					var result_collision_mask = result[i].collider.collision_mask
					if battle_manager.game_start:
						if result_collision_mask == COLLISION_MASK_CARD_SLOT :
							return result[i].collider.get_parent()
					else:
						if result_collision_mask == COLLISION_MASK_CARD:
							var card_found = result[i].collider.get_parent()
							#print(card_found)
							if card_found and card_found in $"../PlayerHand".player_hand:
								card_manager_reference.start_drag(card_found)
							if card_found and card_found in card_manager_reference.cards_on_field:
								card_manager_reference.select_card(card_found)
						if result_collision_mask == COLLISION_MASK_DECK:
							if battle_manager.current_sugar >= 2:
								battle_manager.current_sugar -= 2
								$"../SugarCount".text = str(battle_manager.current_sugar)
								battle_manager.sugar_ui_update()
								deck_reference.deck_clicked()
						if battle_manager.game_start:
							if result_collision_mask == COLLISION_MASK_CARD_SLOT :
								return result[i].collider.get_parent()
					#if result_collision_mask == COLLISION_MASK_DETECTOR:
						#return

func raycast_move_or_attack():
	if inputs_disabled:
		return
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	var result = space_state.intersect_point(parameters)
	
	var player_id = multiplayer.get_unique_id()
	
	#print(result)
	if result.size() > 0:
		# faut que je check si la souris est au même endroit qu'un slot dans la liste de la card_selected
		result.sort_custom(highest_collision_mask)
		
		for i in range(result.size()):
			
			
			var result_collision_mask = result[i].collider.collision_mask
			print(result_collision_mask)
			if result_collision_mask == COLLISION_MASK_OPPONENT_CARD:
				if result[i].collider.get_parent() in card_selected.opponent_cards_adjacent:
					if card_selected.attack_lefts != 0:
						battle_manager.card_attack(player_id, str(card_selected.name), str(result[i].collider.get_parent().name))
						battle_manager.rpc("card_attack", player_id, str(card_selected.name), str(result[i].collider.get_parent().name))
						card_manager_reference.select_card(card_selected)
						return
			
			if result_collision_mask == COLLISION_MASK_CARD_SLOT:
				var result_item = result[i].collider.get_parent()
				# à revoir, car provoque des erreurs, soit le click ne fait rien du tout
				#if result_item == card_selected :
					#card_manager_reference.select_card(card_selected)
					#return
				if result_item.card_in_slot == true:
					if card_selected.move_lefts != 0 and result_item.card_in_the_slot.move_lefts != 0:
						if result_item.card_in_the_slot != card_selected and result_item.card_in_the_slot in card_selected.ally_cards_adjacent:
							card_manager_reference.switch_places(result_item.card_in_the_slot, card_selected)
							card_manager_reference.select_card(card_selected)
					else:
						card_manager_reference.select_card(card_selected)
				elif result_item in card_selected.adjacent_card_slots:
					if card_selected.move_lefts != 0:
						card_manager_reference.card_move(player_id, str(result_item.name), str(card_selected.name))
						card_manager_reference.rpc("card_move", player_id, str(result_item.name), str(card_selected.name))
						card_manager_reference.select_card(card_selected)
						return
					#else:
						#pass # return ?
				else:
					card_manager_reference.select_card(card_selected)
			#if result[i].collider.get_parent() == card_selected:
				#card_manager_reference.select_card(card_selected)
			if result_collision_mask == COLLISION_MASK_CARD:
				var result_item = result[i].collider.get_parent()
				if result_item == card_selected:
					#card_manager_reference.switch_places(result_item, card_selected)
				#else:
					card_manager_reference.select_card(card_selected)
	else:
		card_manager_reference.select_card(card_selected)

func highest_collision_mask(a, b):
	if a.collider.collision_mask > b.collider.collision_mask:
		return true
	return false

func raycast_for_card_selection():
	if inputs_disabled:
		return
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	var result = space_state.intersect_point(parameters)
	
	if result.size() > 0:
		for i in range(result.size()):
				var result_collision_mask = result[i].collider.collision_mask
				if result_collision_mask == COLLISION_MASK_CARD:
					var card_found = result[i].collider.get_parent()
					return card_found
				elif result_collision_mask == COLLISION_MASK_OPPONENT_CARD:
					var card_found = result[i].collider.get_parent()
					return card_found
				else:
					if battle_manager.spell_being_played:
						Autoload.spell_canceled = true


func _on_end_turn_button_gui_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pass


func _on_option_button_pressed():
	var option = load("res://scenes/settings.tscn")
	var instance = option.instantiate()
	$"../CanvasLayer".add_child(instance)


func _on_help_button_pressed():
	print("Help")
