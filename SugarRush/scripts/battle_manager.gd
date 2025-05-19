extends Node


@onready var battle_timer = $"../BattleTimer"
@onready var card_manager = $"../CardManager"
var card_database_ref = preload("res://scripts/CardDatabase.gd")

var empty_card_slots = []
var ally_cards_on_field = []
var opponent_cards_on_field = []

var turns_count : int = 0
var max_sugar : int = 1
var current_sugar : int
var opponent_sugar : int 

var game_start : bool = true
var selection :bool = false

func _ready():
	for i in range($"../Field/CardSlots".get_children().size()):
		empty_card_slots.append($"../Field/CardSlots".get_children()[i])
	# current_sugar = max_sugar
	#$"../SugarCount".text = str(current_sugar)


func _on_end_turn_button_pressed():
	for card in card_manager.cards_on_field:
		card.move_lefts = 1
		card.attack_lefts = 1
	
	enable_end_button(false)
	
	$"../InputManager".inputs_disabled = true
	if $"../InputManager".card_selected:
		$"../CardManager".select_card($"../InputManager".card_selected)
	
	#if !game_start:
	sugar_update()
	
	rpc("change_turn")

@rpc("any_peer")
func update_bake_count(player_id):
	var cards
	
	if multiplayer.get_unique_id() == player_id:
		cards = ally_cards_on_field
	else:
		cards = opponent_cards_on_field
	
	for card in cards:
		card.bake_count += 1
		card.get_node("BakeCount/Label").text = str(card.bake_count)
		

@rpc("any_peer")
func change_turn():
	enable_end_button(true)
	$"../InputManager".inputs_disabled = false
	$"../Deck".deck_clicked()
	
	var player_id = multiplayer.get_unique_id()
	
	update_bake_count(player_id)
	rpc("update_bake_count", player_id)
	
	check_bake_count()
	
	for card in ally_cards_on_field:
		card_manager.enable_slot_detector(card)
		card_manager.enable_slot_detector(card)


func check_bake_count():
	var player_id = multiplayer.get_unique_id()
	for card in ally_cards_on_field:
		if card.card_type != "Leader":
			if card.bake_count == card.perfect_bake:
				#print("cooked!")
				if card.card_ability_script:
					if card.card_ability_script.effect_type == "OppAdj":
						card.card_ability_script.effect_value = card.opponent_cards_adjacent
					card.card_ability_script.trigger_ability(player_id, $".")
			if card.bake_count == card.burnt_bake:
				#print("burnt")
				destroy_card(player_id, str(card.name), true)
				rpc("destroy_card",player_id, str(card.name), false)


func sugar_update():
	max_sugar += 1 
	current_sugar = min(max_sugar, 10)
	$"../SugarCount".text = str(current_sugar)

func enable_end_button(bruh):
	if bruh == true:
		$"../EndTurnButton".visible = true
		$"../EndTurnButton".disabled = false
	else:
		$"../EndTurnButton".visible = false
		$"../EndTurnButton".disabled = true

#func opponent_turn():
	#$"../EndTurnButton".disabled = true
	#$"../EndTurnButton".visible = false
	#
	#battle_timer.start()
	#await battle_timer.timeout
	#
	#if $"../OpponentDeck".opponent_deck.size() != 0:
		#$"../OpponentDeck".draw_card()
		#battle_timer.start()
		#await battle_timer.timeout
	#
	#await try_playing_card()
	#
	#end_opponent_turn()

#func try_playing_card():
	#var opponent_hand = $"../OpponentHand".opponent_hand
	#if opponent_hand.size() == 0:
		#end_opponent_turn()
		#return
	#var random_empty_card_slot = get_random_available_slot()
	#
	#var card_with_highest_atk = opponent_hand[0]
	#for card in opponent_hand:
		#if card.attack > card_with_highest_atk.attack:
			#card_with_highest_atk = card
	#
	#var tween = get_tree().create_tween()
	#tween.tween_property(card_with_highest_atk, "position", random_empty_card_slot.position, 0.2)
	#var tween2 = get_tree().create_tween()
	#tween2.tween_property(card_with_highest_atk, "scale", Vector2(1,1), 0.2)
	#card_with_highest_atk.get_node("AnimationPlayer").play("card_flip")
	#
	#$"../OpponentHand".remove_card_from_hand(card_with_highest_atk)
	#
	#random_empty_card_slot.card_in_slot = true
	#random_empty_card_slot.card_in_the_slot = card_with_highest_atk
	#card_with_highest_atk.card_is_in_slot = random_empty_card_slot

#func end_opponent_turn():
	#$"../EndTurnButton".disabled = false
	#$"../EndTurnButton".visible = true
	#$"../Deck".drawn_card_this_turn = false
	#
	#max_sugar += 1
	#current_sugar = max_sugar
	#$"../SugarCount".text = str(current_sugar)
	
func get_random_available_slot():
	for slot in empty_card_slots:
		if slot.card_in_slot:
			empty_card_slots.erase(slot)
	var random_slot = empty_card_slots.pick_random()
	empty_card_slots.erase(random_slot)
	return random_slot

@rpc("any_peer") # attacking = playerscene --- attacked = opponentscene
func card_attack(player_id, attacking_card_name, attacked_card_name):
	var attacking_card
	var attacked_card
	
	if multiplayer.get_unique_id() == player_id:
		attacking_card = card_manager.get_node(attacking_card_name)
		attacked_card = get_parent().get_parent().get_node("OpponentScene/CardManager/"+attacked_card_name)
		
		attacking_card.attack_lefts -= 1
		
		var last_position = attacking_card.position
	
		var tween = get_tree().create_tween()
		tween.tween_property(attacking_card, "position", attacked_card.position, 0.1)
		await tween.finished
		
		var tween2 = get_tree().create_tween()
		tween2.tween_property(attacking_card, "position", last_position, 0.2)
		await tween2.finished
		
		attacking_card.health -= attacked_card.attack
		attacked_card.health -= attacking_card.attack

		attacked_card.get_node("Health/Label").text = str(max(0, attacked_card.health))
		attacking_card.get_node("Health/Label").text = str(max(0, attacking_card.health))
		
		destroy_card(player_id, str(attacked_card.name), false)
		#rpc("destroy_card", player_id, str(attacked_card.name))
		#if attacked_card.health <= 0:
			#attacked_card.card_is_in_slot.card_in_the_slot = null
			#attacked_card.card_is_in_slot.card_in_slot = false
			#card_manager.cards_on_field.erase(attacked_card)
			#opponent_cards_on_field.erase(attacked_card)
			#if attacked_card.card_type == "Leader":
				#check_win_or_lose(attacked_card)
			#attacked_card.queue_free()
		destroy_card(player_id, str(attacking_card.name), true)
		#rpc("destroy_card", player_id, str(attacking_card.name))
		#if attacking_card.health <= 0:
			#attacking_card.card_is_in_slot.card_in_the_slot = null
			#attacking_card.card_is_in_slot.card_in_slot = false
			#card_manager.cards_on_field.erase(attacking_card)
			#ally_cards_on_field.erase(attacking_card)
			#if attacking_card.card_type == "Leader":
				#check_win_or_lose(attacking_card)
			#attacking_card.queue_free()
	
	else:
		attacking_card = get_parent().get_parent().get_node("OpponentScene/CardManager/"+attacking_card_name)
		attacked_card = card_manager.get_node(attacked_card_name)
		
		var last_position = attacking_card.position
		
		var tween = get_tree().create_tween()
		tween.tween_property(attacking_card, "position", attacked_card.position, 0.1)
		await tween.finished
		
		var tween2 = get_tree().create_tween()
		tween2.tween_property(attacking_card, "position", last_position, 0.2)
		await tween2.finished
		
		attacking_card.health -= attacked_card.attack
		attacked_card.health -= attacking_card.attack

		attacked_card.get_node("Health/Label").text = str(max(0, attacked_card.health))
		attacking_card.get_node("Health/Label").text = str(max(0, attacking_card.health))
		
		print(attacking_card, attacked_card)
		
		destroy_card(player_id, str(attacked_card.name), true)
		#rpc("destroy_card", player_id, str(attacked_card.name))
		#if attacked_card.health <= 0:
			#attacked_card.card_is_in_slot.card_in_the_slot = null
			#attacked_card.card_is_in_slot.card_in_slot = false
			#card_manager.cards_on_field.erase(attacked_card)
			#ally_cards_on_field.erase(attacked_card)
			#if attacked_card.card_type == "Leader":
				#check_win_or_lose(attacked_card)
			#attacked_card.queue_free()
			
		destroy_card(player_id, str(attacking_card.name), false)
		#rpc("destroy_card", player_id, str(attacking_card.name))
		#if attacking_card.health <= 0:
			#attacking_card.card_is_in_slot.card_in_the_slot = null
			#attacking_card.card_is_in_slot.card_in_slot = false
			#card_manager.cards_on_field.erase(attacking_card)
			#opponent_cards_on_field.erase(attacking_card)
			#if attacking_card.card_type == "Leader":
				#check_win_or_lose(attacking_card)
			#attacking_card.queue_free()

# mettre cette fonction dans la fonction d'attaque
@rpc("any_peer")
func destroy_card(player_id, card_name, ally: bool):
	var card 
	var opponent_scene = get_parent().get_parent().get_node("OpponentScene")
	
	if player_id == multiplayer.get_unique_id():
		if ally:
			card = card_manager.get_node(card_name)
		else:
			card = opponent_scene.get_node("CardManager/"+ card_name)
	else:
		if ally:
			card = card_manager.get_node(card_name)
			#card = opponent_scene.get_node("CardManager/"+ card_name)
		else:
			card = opponent_scene.get_node("CardManager/"+ card_name)
			#card = card_manager.get_node(card_name)
	
	if card.health <= 0 or card.bake_count == card.burnt_bake:
		card.card_is_in_slot.card_in_the_slot = null
		card.card_is_in_slot.card_in_slot = false
		card_manager.cards_on_field.erase(card)
		if card in ally_cards_on_field:
			ally_cards_on_field.erase(card)
		if card in opponent_cards_on_field:
			opponent_cards_on_field.erase(card)
		if card.card_type == "Leader":
			check_win_or_lose(card)
		
		for ally_card in ally_cards_on_field:
			card_manager.enable_slot_detector(ally_card)
			card_manager.enable_slot_detector(ally_card)
		
		card.queue_free()

func check_win_or_lose(card):
	if card.name == "Leader" and card is Card:
		print("chèvre")
		get_tree().paused = true
	if card.name == "Leader" and card is OpponentCard:
		$"../CanvasLayer/Win".visible = true
		get_tree().paused = true
	

@rpc("any_peer")
func leader_placement(player_id, slot_name, leader_name):
	var slot 
	var leader
	var leader_path
	
	if player_id == multiplayer.get_unique_id():
		leader_path = preload("res://scenes/card.tscn")
		leader = leader_path.instantiate()
		leader.name = "Leader"
		card_manager.enable_slot_detector(leader)
		card_manager.add_child(leader)
		slot = $"../Field/CardSlots".get_node(slot_name)
		ally_cards_on_field.append(leader)
		Autoload.leader = leader
		
		highlight_starting_slots(false)
		confirm_leader_placement()
		rpc("confirm_leader_placement")
		$"../InputManager".inputs_disabled = true
		$"../CanvasLayer/LeaderPlacement".visible = false
		game_start = false
		
	else:
		var opponent_scene = get_parent().get_parent().get_node("OpponentScene")
		leader_path = preload("res://scenes/opponent_card.tscn")
		leader = leader_path.instantiate()
		leader.name = "Leader"
		opponent_scene.get_node("CardManager").add_child(leader)
		slot = card_manager.reverse_card_slot($"../Field/CardSlots".get_node(slot_name))
		opponent_cards_on_field.append(leader)
		
	var card_image_path = str("res://assets/" + leader_name + ".png")
	leader.scale = Vector2(1.5, 1.5)
	leader.get_node("Image/CardImage").texture = load(card_image_path)
	leader.card_type = card_database_ref.CARDS[leader_name][3]
	leader.attack = card_database_ref.CARDS[leader_name][0]
	leader.get_node("Attack/Label").text = str(card_database_ref.CARDS[leader_name][0])
	leader.health = card_database_ref.CARDS[leader_name][1]
	leader.get_node("Health/Label").text = str(card_database_ref.CARDS[leader_name][1])
	leader.get_node("Crown").visible = true
	leader.get_node("Sugar").visible = false
	leader.get_node("AnimationPlayer").play("card_flip")
	
	
	
	leader.position = slot.position
	leader.card_is_in_slot = slot
	leader.z_index = -1
	slot.card_in_slot = true
	slot.card_in_the_slot = leader
	card_manager.cards_on_field.append(leader)
	
	

func highlight_starting_slots(boolean:bool):
	var slots = [$"../Field/CardSlots/CardSlot", $"../Field/CardSlots/CardSlot2", $"../Field/CardSlots/CardSlot3", $"../Field/CardSlots/CardSlot4", $"../Field/CardSlots/CardSlot5", $"../Field/CardSlots/CardSlot6", $"../Field/CardSlots/CardSlot7", $"../Field/CardSlots/CardSlot8"]
	if boolean == true:
		for slot in slots:
			slot.modulate = Color.ROYAL_BLUE
	else :
		for slot in slots:
			slot.modulate = Color.WHITE



func _on_player_scene_host_drew():
	if multiplayer.is_server():
		Autoload.game_state = Autoload.GamePhase.LEADER_PLACEMENT_1
		start_leader_placement()
		

@rpc("any_peer")
func start_leader_placement():
	$"../CanvasLayer/LeaderPlacement".visible = true
	enable_leader_placement()

func enable_leader_placement():
	$"../InputManager".inputs_disabled = false
	highlight_starting_slots(true)

@rpc("any_peer")
func confirm_leader_placement():
		if Autoload.game_state == Autoload.GamePhase.LEADER_PLACEMENT_1:
			Autoload.game_state = Autoload.GamePhase.LEADER_PLACEMENT_2
			if multiplayer.is_server():
				rpc("start_leader_placement")
		elif Autoload.game_state == Autoload.GamePhase.LEADER_PLACEMENT_2:
			Autoload.game_state = Autoload.GamePhase.GAME
			if multiplayer.is_server():
				start_game()

func start_game():
	$"../InputManager".inputs_disabled = false


func _on_player_scene_client_drew():
	Autoload.game_state = Autoload.GamePhase.LEADER_PLACEMENT_1

func highlight_card_slots(slots, yes_or_no):
	if yes_or_no == true:
		for slot in slots:
			slot.modulate = Color.ROYAL_BLUE
	else :
		for slot in slots:
			slot.modulate = Color.WHITE

func highlight_cards(cards, yes_or_no):
	if yes_or_no == true:
		for card in cards:
			card.modulate = Color.ROYAL_BLUE
	else:
		for card in cards:
			card.modulate = Color.WHITE

func boost_card(selection, attack_boost, health_boost):
	var player_id = multiplayer.get_unique_id()
	if selection == "ally":
		var allies = []
		for ally in ally_cards_on_field:
			if ally.card_type == "Unit":
				allies.append(ally)
		highlight_cards(allies, true)
		
		await wait_for_mouse_click()
		
		if Autoload.card_select:
			card_stat_boost(player_id, str(Autoload.card_select.name), attack_boost, health_boost)
			rpc("card_stat_boost", player_id, str(Autoload.card_select.name), attack_boost, health_boost)
			highlight_cards(allies, false)

func wait_for_mouse_click():
	return await $"../InputManager".mouse_clicked

@rpc("any_peer")
func card_stat_boost(player_id, card_name, attack_boost, health_boost):
	var card
	
	if multiplayer.get_unique_id() == player_id:
		card = card_manager.get_node(card_name)
	else :
		var opponent_scene = get_parent().get_parent().get_node("OpponentScene")
		card = opponent_scene.get_node("CardManager/"+card_name)
	
	if attack_boost > 0:
		card.attack += attack_boost
		card.get_node("Attack/Label").text = str(card.attack)
	if health_boost > 0:
		card.health += health_boost
		card.get_node("Health/Label").text = str(card.health)

@rpc("any_peer")
func reduc_adj_opponents():
	pass
