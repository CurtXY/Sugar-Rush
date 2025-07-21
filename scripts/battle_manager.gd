extends Node

signal end_turn
signal spell_canceled_from_button

@onready var battle_timer = $"../BattleTimer"
@onready var card_manager = $"../CardManager"
@onready var sfx = $"../SoundEffects"

var card_database_ref = preload("res://scripts/CardDatabase.gd")

var empty_card_slots = []
var ally_cards_on_field = []
var opponent_cards_on_field = []

var turns_count : int = 0
var max_sugar : int = 1
var current_sugar : int
var opponent_sugar : int 
var leader_ability_used : bool = false

var game_start : bool = true
var starting_slots = []
var selection :bool = false
var opponent_turn : bool = false

var spell_being_played 

func _ready():
	for i in range($"../Field/CardSlots".get_children().size()):
		empty_card_slots.append($"../Field/CardSlots".get_children()[i])
	# current_sugar = max_sugar
	#$"../SugarCount".text = str(current_sugar)


func _on_end_turn_button_pressed():
	sfx.stream = load("res://assets/Music/SoundEffects/GUI Element 13.wav")
	sfx.play()
	
	for card in card_manager.cards_on_field:
		card.move_lefts = 1
		card.attack_lefts = 1
	
	enable_end_button(false)
	
	$"../InputManager".inputs_disabled = true
	if $"../InputManager".card_selected:
		$"../CardManager".select_card($"../InputManager".card_selected)
	
	#if !game_start:
	sugar_update()
	
	emit_signal("end_turn")
	
	for card in card_manager.cards_on_field:
		card.damaged_this_turn = false
	
	opponent_turn = true
	
	rpc("change_turn")
	
	var turn_panel = load("res://scenes/turn_panel.tscn")
	var instance = turn_panel.instantiate()
	$"../CanvasLayer".add_child(instance)
	instance.get_node("Panel/OpponentTurn").visible = true
	instance.get_node("AnimationPlayer").play("fade")
	sfx.stream = load("res://assets/Music/SoundEffects/Change Of Turns 4.wav")
	sfx.play()
	await wait(3)
	instance.queue_free()

@rpc("any_peer")
func update_bake_count(player_id):
	var cards
	
	if multiplayer.get_unique_id() == player_id:
		cards = ally_cards_on_field
	else:
		cards = opponent_cards_on_field
	
	for card in cards:
		card.bake_count += 1
		card.get_node("OnField/BakeCount/Label").text = str(card.bake_count)
		

@rpc("any_peer")
func change_turn():
	opponent_turn = false
	
	var turn_panel = load("res://scenes/turn_panel.tscn")
	var instance = turn_panel.instantiate()
	$"../CanvasLayer".add_child(instance)
	instance.get_node("Panel/YourTurn").visible = true
	instance.get_node("AnimationPlayer").play("fade")
	sfx.stream = load("res://assets/Music/SoundEffects/Change Of Turns 4.wav")
	sfx.play()
	await wait(3)
	instance.queue_free()
	
	enable_end_button(true)
	$"../InputManager".inputs_disabled = false
	$"../Deck".deck_clicked()
	
	await wait(1)
	
	sugar_ui_update()
	
	var player_id = multiplayer.get_unique_id()
	
	update_bake_count(player_id)
	rpc("update_bake_count", player_id)
	
	check_bake_count()
	
	for card in ally_cards_on_field:
		card_manager.enable_slot_detector(card)
		card_manager.enable_slot_detector(card)
		if card.key_words:
			for keyword in card.key_words:
				if keyword == "Régénération":
					heal_card(player_id, str(card.name), card.health)
					rpc("heal_card", player_id, str(card.name), card.health)

func sugar_ui_update():
	$"../SugarCount".text = str(current_sugar)
	if current_sugar == 0:
		for mana_orb in $"../CanvasLayer/ManaBar/ManaJauge".get_children():
			mana_orb.visible= false
		return
	for i in $"../CanvasLayer/ManaBar/ManaJauge".get_child_count():
		if i < current_sugar:
			if i == 0:
				$"../CanvasLayer/ManaBar/ManaJauge/ManaOrb".visible = true
			elif i > 0:
				$"../CanvasLayer/ManaBar/ManaJauge".get_node("ManaOrb"+str(i+1)).visible = true
				
		if i >= current_sugar:
			$"../CanvasLayer/ManaBar/ManaJauge".get_node("ManaOrb"+str(i+1)).visible = false

@rpc("any_peer")
func boost_card_bake_count(player_id, card_name, bake_boost, ally = true):
	var card
	
	if ally:
		if multiplayer.get_unique_id() == player_id:
			card = card_manager.get_node(card_name)
			card.bake_count = max(0, card.bake_count + bake_boost)
			card.get_node("OnField/BakeCount/Label").text = str(card.bake_count)
			wait(0.5)
			check_card_bake_count(card)
		else:
			card = Autoload.opponent_scene.get_node("CardManager/"+card_name)
			card.bake_count = max(0, card.bake_count + bake_boost)
			card.get_node("OnField/BakeCount/Label").text = str(card.bake_count)
	else:
		if multiplayer.get_unique_id() == player_id:
			card = Autoload.opponent_scene.get_node("CardManager/"+card_name)
			card.bake_count = max(0, card.bake_count + bake_boost)
			card.get_node("OnField/BakeCount/Label").text = str(card.bake_count)
		else:
			card = card_manager.get_node(card_name)
			card.bake_count = max(0, card.bake_count + bake_boost)
			card.get_node("OnField/BakeCount/Label").text = str(card.bake_count)
			wait(0.5)
			check_card_bake_count(card)
	
func check_card_bake_count(card):
	var player_id = multiplayer.get_unique_id()
	if card.card_type != "Leader":
			if card.bake_count == card.perfect_bake:
				#print("cooked!")
				if card.card_ability_script:
					if card.card_ability_script.effect_type == "OppAdj":
						card.card_ability_script.effect_value = card.opponent_cards_adjacent
					if card.card_ability_script.effect_type == "Self":
						card.card_ability_script.effect_value = card
					if card.card_ability_script.effect_type == "Ally":
						pass
					if card.card_ability_script.effect_type == "Allies":
						card.card_ability_script.effect_value = ally_cards_on_field
					card.card_ability_script.trigger_ability(player_id, $".")
			if card.bake_count == card.burnt_bake:
				#print("burnt")
				destroy_card(player_id, str(card.name), true)
				rpc("destroy_card",player_id, str(card.name), false)
	pass
func check_bake_count():
	var player_id = multiplayer.get_unique_id()
	for card in ally_cards_on_field:
		if card.card_type != "Leader":
			if card.bake_count == card.perfect_bake:
				#print("cooked!")
				if card.card_ability_script:
					if card.card_ability_script.effect_type == "OppAdj":
						card.card_ability_script.effect_value = card.opponent_cards_adjacent
					if card.card_ability_script.effect_type == "Self":
						card.card_ability_script.effect_value = card
					if card.card_ability_script.effect_type == "Ally":
						pass
					if card.card_ability_script.effect_type == "Allies":
						card.card_ability_script.effect_value = ally_cards_on_field
					if card.card_ability_script.effect_type == "AllAdj":
						card.card_ability_script.effect_value = card.ally_cards_adjacent
						card.card_ability_script.effect_value.erase(card)
					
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
		#$"../EndTurnButton".visible = true
		$"../EndTurnButton".disabled = false
		$"../LeaderAbility".visible = true
		$"../LeaderAbility".disabled = false
	else:
		#$"../EndTurnButton".visible = false
		$"../EndTurnButton".disabled = true
		$"../LeaderAbility".visible = false
		$"../LeaderAbility".disabled = true

func get_random_available_slot():
	for slot in empty_card_slots:
		if slot.card_in_slot:
			empty_card_slots.erase(slot)
	var random_slot = empty_card_slots.pick_random()
	empty_card_slots.erase(random_slot)
	return random_slot


func inflict_damage(card, damage, attacker = null):
	
	if damage != 0:
		if card.key_words.size() != 0:
			for keyword in card.key_words:
				if keyword == "Bouclier":
					card.key_words.erase(keyword)
					return
		card.current_health -= damage
		card.current_health = max(0, card.current_health)
		card.damaged_this_turn = true
		card.get_node("OnField/Health/Label").text = str(max(0, card.current_health))
		if card.current_health != 0 :
			card.emit_signal("damaged", attacker)
		else:
			if card in ally_cards_on_field:
				destroy_card(Autoload.player_id, str(card.name), true)
			else:
				destroy_card(Autoload.player_id, str(card.name), false)

@rpc("any_peer")
func damage_card(player_id, card_name, damage, ally = false):
#	de base, diriger contre un adversaire. Mais si ally = true, alors diriger sur carte allié
	var card
	
	if !ally:
		if multiplayer.get_unique_id() == player_id:
			card = Autoload.opponent_scene.get_node("CardManager/"+card_name)
		else:
			card = card_manager.get_node(card_name)
	else:
		if multiplayer.get_unique_id() == player_id:
			card = card_manager.get_node(card_name)
		else:
			card = Autoload.opponent_scene.get_node("CardManager/"+card_name)
	
	inflict_damage(card, damage)

@rpc("any_peer") # attacking = playerscene --- attacked = opponentscene
func card_attack(player_id, attacking_card_name, attacked_card_name):
	var attacking_card
	var attacked_card
	var already_attacked = false
	
	if multiplayer.get_unique_id() == player_id:
		attacking_card = card_manager.get_node(attacking_card_name)
		attacked_card = get_parent().get_parent().get_node("OpponentScene/CardManager/"+attacked_card_name)
		
		attacking_card.attack_lefts -= 1
		
		var last_position = attacking_card.position
		
		var tween = get_tree().create_tween()
		tween.tween_property(attacking_card, "position", attacked_card.position, 0.1)
		await tween.finished
		
		sfx.stream = load("res://assets/Music/SoundEffects/Impact.wav")
		sfx.play()
		
		var tween2 = get_tree().create_tween()
		tween2.tween_property(attacking_card, "position", last_position, 0.2)
		await tween2.finished
		
		if attacking_card.key_words.size() != 0:
			for keyword in attacking_card.key_words:
				if keyword == "Frappe Rapide":
					inflict_damage(attacked_card, attacking_card.attack, attacking_card)
					if attacked_card.current_health > 0:
						inflict_damage(attacking_card, attacked_card.attack)
				elif keyword == "Berserk":
					inflict_damage(attacked_card, attacking_card.attack + 1, attacking_card)
					inflict_damage(attacking_card, attacked_card.attack)
				elif keyword == "Vol-vie": 
					inflict_damage(attacked_card, attacking_card.attack, attacking_card)
					inflict_damage(attacking_card, attacked_card.attack)
					if attacking_card.current_health > 0:
						print("vol-vie en cours")
						heal_card(player_id, attacking_card_name, attacking_card.attack)
						#rpc("heal_card", player_id, attacking_card_name, attacking_card.attack)
				elif !already_attacked:
						already_attacked = true
						inflict_damage(attacked_card, attacking_card.attack, attacking_card)
						inflict_damage(attacking_card, attacked_card.attack)
		else:
			inflict_damage(attacked_card, attacking_card.attack, attacking_card)
			inflict_damage(attacking_card, attacked_card.attack)
		
		if attacked_card.key_words.size() != 0:
			for keyword in attacked_card.key_words:
				if keyword == "Vol-vie":
					if attacked_card.current_health > 0:
						print("vol-vie en cours")
						heal_card(player_id, attacked_card_name, attacked_card.attack, false)
		
		if attacking_card.current_health > 0 and attacked_card.current_health <= 0:
			attacking_card.emit_signal("kill")
		
		#destroy_card(player_id, str(attacked_card.name), false)
		#destroy_card(player_id, str(attacking_card.name), true)
		
		for ally in attacking_card.ally_cards_adjacent:
			if ally.card_type == "Unit":
				if ally.has_node("ExtraScript"):
					if ally.get_node("ExtraScript").has_method("trigger_attack"):
						ally.get_node("ExtraScript").trigger_attack(player_id, $".", attacking_card, attacked_card)
	
	else:
		attacking_card = get_parent().get_parent().get_node("OpponentScene/CardManager/"+attacking_card_name)
		attacked_card = card_manager.get_node(attacked_card_name)
		
		var last_position = attacking_card.position
		
		var tween = get_tree().create_tween()
		tween.tween_property(attacking_card, "position", attacked_card.position, 0.1)
		await tween.finished
		
		sfx.stream = load("res://assets/Music/SoundEffects/Impact.wav")
		sfx.play()
		
		var tween2 = get_tree().create_tween()
		tween2.tween_property(attacking_card, "position", last_position, 0.2)
		await tween2.finished
		
		if attacking_card.key_words.size() != 0:
			for keyword in attacking_card.key_words:
				if keyword == "Frappe Rapide":
					inflict_damage(attacked_card, attacking_card.attack, attacking_card)
					if attacked_card.current_health > 0:
						inflict_damage(attacking_card, attacked_card.attack)
				elif keyword == "Berserk":
					inflict_damage(attacked_card, attacking_card.attack + 1, attacking_card)
					inflict_damage(attacking_card, attacked_card.attack)
				elif keyword == "Vol-vie": 
					inflict_damage(attacked_card, attacking_card.attack, attacking_card)
					inflict_damage(attacking_card, attacked_card.attack)
					if attacking_card.current_health > 0:
						heal_card(player_id, attacking_card_name, attacking_card.attack)
						#rpc("heal_card", player_id, attacking_card_name, attacking_card.attack)
				elif !already_attacked:
						already_attacked = true
						inflict_damage(attacked_card, attacking_card.attack, attacking_card)
						inflict_damage(attacking_card, attacked_card.attack)
						
		else:
			inflict_damage(attacked_card, attacking_card.attack, attacking_card)
			inflict_damage(attacking_card, attacked_card.attack)
		
		if attacked_card.key_words.size() != 0:
			for keyword in attacked_card.key_words:
				if keyword == "Vol-vie":
					if attacked_card.current_health > 0:
						print("vol-vie en cours")
						heal_card(player_id, attacked_card_name, attacked_card.attack, false)
		
		#destroy_card(player_id, str(attacked_card.name), true)
		#destroy_card(player_id, str(attacking_card.name), false)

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
	
	if card.current_health <= 0 or card.bake_count == card.burnt_bake:
		if card is Card:
			card.emit_signal("dead")
			print(card)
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
		
		card.get_node("OnField/Image/CardImage").material = load("res://scenes/destroy_card_shader.tres")
		card.get_node("AnimationPlayer").play("destroy_card")
		sfx.stream = load("res://assets/Music/SoundEffects/foom_0.wav")
		sfx.play()
		await wait(1.3)
		
		card.queue_free()

func check_win_or_lose(card):
	if card.card_type == "Leader" and card is Card:
		$"../CanvasLayer/Lose".visible = true
		get_tree().paused = true
	if card.card_type == "Leader" and card is OpponentCard:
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
		leader.name = leader_name
		leader.get_node("CanvasLayer").visible = false
		leader.get_node("OnField").visible = true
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
		leader.name = leader_name
		opponent_scene.get_node("CardManager").add_child(leader)
		slot = card_manager.reverse_card_slot($"../Field/CardSlots".get_node(slot_name))
		opponent_cards_on_field.append(leader)
		
	var card_image_path = str("res://assets/Inhand/INHAND_" + leader_name + ".png")
	#leader.scale = Vector2(1.8, 1.8)
	leader.get_node("OnField/Image/CardImage").texture = load(card_image_path)
	leader.card_name = leader_name
	leader.card_type = card_database_ref.CARDS[leader_name][3]
	leader.attack = card_database_ref.CARDS[leader_name][0]
	leader.get_node("OnField/Attack/Label").text = str(card_database_ref.CARDS[leader_name][0])
	leader.health = card_database_ref.CARDS[leader_name][1]
	leader.current_health = leader.health
	leader.burnt_bake = 999
	var leader_card_ability_script = card_database_ref.CARDS[leader_name][5]
	if leader_card_ability_script:
		leader.card_ability_script = load(leader_card_ability_script).new()
	if leader.key_words:
		pass
	else:
		leader.get_node("OnField/Keywords").visible = false
	leader.get_node("OnField/BakeCount").visible = false
	leader.get_node("OnField/Health/Label").text = str(card_database_ref.CARDS[leader_name][1])
	leader.get_node("Crown").visible = true
	#leader.get_node("OnField/Sugar").visible = false
	
	leader.get_node("AnimationPlayer").play("card_flip")
	
	
	
	leader.position = slot.position
	leader.card_is_in_slot = slot
	leader.z_index = -1
	slot.card_in_slot = true
	slot.card_in_the_slot = leader
	card_manager.cards_on_field.append(leader)
	print(Autoload.leader)
	
	

func highlight_starting_slots(boolean:bool):
	starting_slots.clear()
	for i in range(1, 9):
		if i == 1:
			starting_slots.append($"../Field/CardSlots".get_node("CardSlot"))
		else:
			starting_slots.append($"../Field/CardSlots".get_node("CardSlot"+str(i)))
	if boolean == true:
		for slot in starting_slots:
			slot.modulate = Color.SADDLE_BROWN
	else :
		for slot in starting_slots:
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
				rpc("start_game")

@rpc("any_peer")
func start_game():
	if multiplayer.is_server():
		opponent_turn = false
		$"../InputManager".inputs_disabled = false
		$"../EndTurnButton".visible = true
		$"../EndTurnButton".disabled = false
		sugar_ui_update()
	else:
		opponent_turn = true



func _on_player_scene_client_drew():
	Autoload.game_state = Autoload.GamePhase.LEADER_PLACEMENT_1

func highlight_card_slots(slots, yes_or_no):
	if yes_or_no == true:
		for slot in slots:
			slot.modulate = Color.SADDLE_BROWN
	else :
		for slot in slots:
			slot.modulate = Color.WHITE

func highlight_cards(cards, yes_or_no):
	if yes_or_no == true:
		for card in cards:
			card.modulate = Color.SADDLE_BROWN
	else:
		for card in cards:
			card.modulate = Color.WHITE

func boost_card(selection, attack_boost, health_boost):
	var player_id = multiplayer.get_unique_id()
	if selection == "self":
		pass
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

func card_selection():
	selection = true
	await wait_for_mouse_click()
	

@rpc("any_peer")
func card_stat_boost(player_id, card_name, attack_boost, health_boost):
	var card
	
	if multiplayer.get_unique_id() == player_id:
		card = card_manager.get_node(card_name)
		card.emit_signal("boosted", attack_boost, health_boost, card_name)
	else :
		var opponent_scene = get_parent().get_parent().get_node("OpponentScene")
		card = opponent_scene.get_node("CardManager/"+card_name)
	
	if attack_boost > 0:
		card.attack += attack_boost
		card.get_node("OnField/Attack/Label").text = str(card.attack)
	if health_boost > 0:
		card.health += health_boost
		card.current_health += health_boost
		card.get_node("OnField/Health/Label").text = str(card.current_health)

@rpc("any_peer")
func reduc_adj_opponents(player_id, name_array, attack_reduc, health_reduc):
	var cards_to_apply = []
	var card
	
	if multiplayer.get_unique_id() == player_id:
		for i in name_array:
			card = get_parent().get_parent().get_node("OpponentScene/CardManager/"+i)
			cards_to_apply.append(card)
	else:
		for i in name_array:
			card = card_manager.get_node(i)
			cards_to_apply.append(card)
	
	for foe in cards_to_apply:
		if foe.card_type == "Unit":
			foe.attack -= attack_reduc
			foe.get_node("Attack/Label").text = str(foe.attack)
			foe.current_health -= health_reduc
			if foe.current_health <= 0 :
				if multiplayer.get_unique_id() == player_id:
					destroy_card(player_id, str(foe.name), false)
				else:
					destroy_card(player_id, str(foe.name), true)
			else:
				foe.get_node("Health/Label").text = str(foe.current_health)

@rpc("any_peer")
func card_stat_reduc(player_id, card_name, attack_reduc, health_reduc):
	var card
	
	if multiplayer.get_unique_id() == player_id:
		card = get_parent().get_parent().get_node("OpponentScene/CardManager/"+card_name)
	else:
		card = card_manager.get_node(card_name)
	
	if card.card_type == "Unit":
			card.attack -= attack_reduc
			card.get_node("OnField/Attack/Label").text = str(card.attack)
			card.get_node("OnField/Attack/Label").modulate = Color.DARK_RED
			card.current_health -= health_reduc
			if card.current_health <= 0 :
				if multiplayer.get_unique_id() == player_id:
					destroy_card(player_id, str(card.name), false)
				else:
					destroy_card(player_id, str(card.name), true)
			else:
				card.get_node("OnField/Health/Label").text = str(card.current_health)
				card.get_node("OnField/Health/Label").modulate = Color.DARK_RED


@rpc("any_peer")
func heal_allies(player_id, heal):
	sfx.stream = load("res://assets/Music/SoundEffects/Cure2.wav")
	sfx.play()
	if multiplayer.get_unique_id() == player_id:
		for ally in ally_cards_on_field:
			ally.current_health = min(ally.current_health + heal, ally.health)
			ally.get_node("OnField/Health/Label").text = str(ally.current_health)
			if ally.current_health == ally.health:
				ally.get_node("OnField/Health/Label").modulate = Color.BLACK
	else:
		for opponent in opponent_cards_on_field:
			opponent.health = min(opponent.current_health + heal, opponent.health)
			opponent.get_node("OnField/Health/Label").text = str(opponent.current_health)

@rpc("any_peer")
func heal_card(player_id, card_name, heal, ally = true):
	var card
	
	sfx.stream = load("res://assets/Music/SoundEffects/Cure2.wav")
	sfx.play()
	if ally:
		if multiplayer.get_unique_id() == player_id:
			card = card_manager.get_node(card_name)
			card.current_health = min(card.current_health + heal, card.health)
			card.get_node("OnField/Health/Label").text = str(card.current_health)
			#print("healed")
		else:
			card = Autoload.opponent_scene.get_node("CardManager/"+card_name)
			card.current_health = min(card.current_health + heal, card.health)
			card.get_node("OnField/Health/Label").text = str(card.current_health)
	else:
		if multiplayer.get_unique_id() == player_id:
			card = Autoload.opponent_scene.get_node("CardManager/"+card_name)
			card.current_health = min(card.current_health + heal, card.health)
			card.get_node("OnField/Health/Label").text = str(card.current_health)
		else:
			card = card_manager.get_node(card_name)
			card.current_health = min(card.current_health + heal, card.health)
			card.get_node("OnField/Health/Label").text = str(card.current_health)
			#print("healed")

func wait(time):
	var timer = get_tree().create_timer(time)
	await timer.timeout

@rpc("any_peer")
func crounch(opponent_card_name, damage):
	var card = card_manager.get_node(opponent_card_name)
	card.ally_cards_adjacent.erase(card)
	var random_card = card.ally_cards_adjacent.pick_random()
	print(random_card)
	damage_card(Autoload.player_id, str(random_card.name), damage, true)
	rpc("damage_card", Autoload.player_id, str(random_card.name), damage, true)


func _on_leader_ability_pressed():
	if !leader_ability_used:
		if current_sugar >= 2:
			current_sugar -= 2
			$"../SugarCount".text = str(current_sugar)
			Autoload.leader.card_ability_script.trigger_leader_ability(Autoload.player_id, self)

func card_selection_for_ability(num_of_cards, cards_selection, ally = true):
	var cards_to_highlight = []
	var count = num_of_cards
	var card_to_return
	
	for card in cards_selection:
		if card.card_type == "Unit":
			cards_to_highlight.append(card)
	if cards_to_highlight.size() == 0:
		count = 0
	while count != 0:
		Autoload.UI_selection.visible = true
		if ally:
			Autoload.UI_selection.text = Autoload.selection_text_ally
		else:
			Autoload.UI_selection.text = Autoload.selection_text_opponent
		highlight_cards(cards_to_highlight, true)
		await card_selection()
		print("clicked")
		var card_selected = Autoload.card_select
		print("card_selected:", card_selected)
		if card_selected:
			if card_selected.card_type == "Unit" and card_selected in cards_selection:
				count -= 1
				Autoload.UI_selection.visible = false
				Autoload.UI_selection.text = ""
				card_to_return = card_selected
				highlight_cards(cards_to_highlight, false)
				return card_selected
				#cards_to_highlight.clear()
		elif spell_canceled_from_button and Autoload.spell_canceled:
			print("canceled from button")
			Autoload.UI_selection.visible = false
			Autoload.UI_selection.text = ""
			highlight_cards(cards_to_highlight, false)
			card_manager._on_stop_spell_pressed()
			Autoload.spell_canceled = false
			break
		else:
			# unhighlight les cartes highlighted + faire disparaitre le texte selection
			print("canceled (from ability_script)")
			Autoload.UI_selection.visible = false
			Autoload.UI_selection.text = ""
			highlight_cards(cards_to_highlight, false)
			card_manager._on_stop_spell_pressed()
			Autoload.spell_canceled = false
			break

@rpc("any_peer")
func spell_played(player_id, spell_name):
	var spell_card
	
	if multiplayer.get_unique_id() == player_id:
		spell_card = card_manager.get_node(spell_name)
		$"../CanvasLayer/StopSpell".visible = false
		$"../CanvasLayer/StopSpell".disabled = true
		spell_card.queue_free()
	else :
		spell_card = Autoload.opponent_scene.get_node("CardManager/" + spell_name)
		spell_card.get_node("AnimationPlayer").play("card_flip")
		Autoload.UI_selection.visible = true
		Autoload.UI_selection.text = spell_card.card_ability_script.ability_text
		spell_card.get_node("Area2D/CollisionShape2D").disabled = false
		await wait(3)
		spell_card.get_node("Area2D/CollisionShape2D").disabled = true
		Autoload.UI_selection.visible = false
		Autoload.UI_selection.text = ""
		spell_card.queue_free()
	
	print("Spell played")

func card_selection_for_CP(num_of_cards, cards_selection, selection_type: String):
	var cards_to_highlight = []
	var count = num_of_cards
	var card_to_return
	
	for card in cards_selection:
		if card.card_type == "Unit":
			cards_to_highlight.append(card)
	if cards_to_highlight.size() == 0:
		count = 0
	Autoload.UI_selection.visible = true
	if selection_type == "Ally":
		Autoload.UI_selection.text += "\n" + Autoload.selection_text_ally
	elif selection_type == "Opponent":
		Autoload.UI_selection.text += "\n" + Autoload.selection_text_opponent
	elif selection_type == "All":
		Autoload.UI_selection.text += "\n" + Autoload.selection_text_all
	while count != 0:
		highlight_cards(cards_to_highlight, true)
		await card_selection()
		
		var card_selected = Autoload.card_select
		if card_selected:
			if card_selected.card_type == "Unit" and card_selected in cards_selection:
				count -= 1
				Autoload.UI_selection.visible = false
				Autoload.UI_selection.text = ""
				card_to_return = card_selected
				highlight_cards(cards_to_highlight, false)
				return card_selected
				#cards_to_highlight.clear()
