extends Node2D

const COLLISION_MASK_CARD = 1
const COLLISION_MASK_CARD_SLOT = 2
const COLLISION_MASK_FIELD = 32
const DEFAULT_CARD_MOVE_SPEED = 0.2

var is_hovering_on_card : bool
var card_being_dragged 
var screen_size

var cards_on_field = []

@onready var player_hand_reference = $"../PlayerHand"
@onready var battle_manager = $"../BattleManager"
@onready var sfx = $"../SoundEffects"

# Called when the node enters the scene tree for the first time.
func _ready():
	screen_size = get_viewport_rect().size
	$"../InputManager".connect("left_mouse_button_released", on_left_mouse_button_released)
	$"../InputManager".connect("left_mouse_button_clicked", on_left_mouse_button_clicked)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if card_being_dragged:
		var mouse_pos = get_global_mouse_position()
		card_being_dragged.position = Vector2(clamp(mouse_pos.x, 0, screen_size.x), clamp(mouse_pos.y, 0, screen_size.y))

func on_left_mouse_button_clicked():
	pass

func on_left_mouse_button_released():
	if card_being_dragged:
		finish_drag()

func start_drag(card):
	if card in cards_on_field:
		return
	if $"../InputManager".card_selected:
		return
	card_being_dragged = card
	card_being_dragged.scale = Vector2(0.8, 0.8)
	if card.card_type == "Unit":
		$"../BattleManager".highlight_card_slots(Autoload.leader.adjacent_card_slots, true)

func finish_drag():
	$"../BattleManager".highlight_card_slots(Autoload.leader.adjacent_card_slots, false)
	var player_id = multiplayer.get_unique_id()
	var card_slot_found = raycast_check_for_card_slot()
	var field_found = raycast_check_for_field()
	if card_being_dragged.card_type == "Unit":
		if card_slot_found and not card_slot_found.card_in_slot:
			if card_being_dragged.card_type == "Unit" and card_slot_found in Autoload.leader.adjacent_card_slots:
				if card_being_dragged.get_node("CanvasLayer/Sugar/Label").text.to_int() <= $"../SugarCount".text.to_int():
					card_being_dragged.scale = Vector2(1, 1)
					play_card_here_and_clients_opponent(player_id, str(card_being_dragged.name), str(card_slot_found.name))
					rpc("play_card_here_and_clients_opponent", player_id, str(card_being_dragged.name), str(card_slot_found.name))
				
				else:
					player_hand_reference.add_card_to_hand(card_being_dragged, DEFAULT_CARD_MOVE_SPEED)
		else:
			player_hand_reference.add_card_to_hand(card_being_dragged, DEFAULT_CARD_MOVE_SPEED)
	if card_being_dragged.card_type == "Spell":
		if field_found:
			if card_being_dragged.sugar_cost <= $"../SugarCount".text.to_int():
				
				play_spell_here_and_client_opponent(player_id, str(card_being_dragged.name))
				rpc("play_spell_here_and_client_opponent", player_id, str(card_being_dragged.name))
		else:
			player_hand_reference.add_card_to_hand(card_being_dragged, DEFAULT_CARD_MOVE_SPEED)
	
	card_being_dragged = null

@rpc("any_peer")
func play_card_here_and_clients_opponent(player_id, card_name, card_slot_name):
	var card
	var card_slot
	
	if multiplayer.get_unique_id() == player_id:
		card = get_node(card_name)
		card_slot = $"../Field/CardSlots".get_node(card_slot_name)
		card.get_node("CanvasLayer").visible = false
		card.get_node("OnField").visible = true
		if card.card_type != "Leader":
			battle_manager.current_sugar = max(0, battle_manager.current_sugar - card.sugar_cost)
			$"../SugarCount".text = str(battle_manager.current_sugar)
			battle_manager.sugar_ui_update()
		player_hand_reference.remove_card_from_hand(card)
		card.position = card_slot.position
		is_hovering_on_card = false
		$"../BattleManager".ally_cards_on_field.append(card)
		enable_slot_detector(card)
		if card.card_ability_script:
			await battle_manager.wait(0.2)
			if card.card_ability_script.has_method("trigger_summon"):
				if card.card_ability_script.effect_type == "OppAdj":
					card.card_ability_script.effect_value = card.opponent_cards_adjacent
				if card.card_ability_script.effect_type == "Self":
					card.card_ability_script.effect_value = card
				if card.card_ability_script.effect_type == "Allies":
					card.card_ability_script.effect_value = battle_manager.ally_cards_on_field
				card.card_ability_script.trigger_summon(player_id, $"../BattleManager")
		
	else:
		var opponent_scene_ref = get_parent().get_parent().get_node("OpponentScene")
		card = opponent_scene_ref.get_node("CardManager/"+ card_name)
		card_slot = reverse_card_slot($"../Field/CardSlots".get_node(card_slot_name))
		opponent_scene_ref.get_node("OpponentHand").remove_card_from_hand(card)
		card.get_node("Area2D/CollisionShape2D").disabled = false
		var tween = get_tree().create_tween()
		tween.tween_property(card, "position", card_slot.position, DEFAULT_CARD_MOVE_SPEED)
		card.get_node("AnimationPlayer").play("card_flip")
		$"../BattleManager".opponent_cards_on_field.append(card)
	
	card.get_node("OnField/Attack/Label").text = str(card.attack)
	card.get_node("OnField/Health/Label").text = str(card.health)
	card.get_node("OnField/Image/CardBack").visible = false
	sfx.stream = load("res://assets/Music/SoundEffects/Place Card Special 4.wav")
	sfx.play()
	
	if card.key_words.size() != 0:
		for keyword in card.key_words:
			card.get_node("OnField/Keywords/PanelContainer/HBoxContainer/TextureRect").texture = load("res://assets/MOTS-CLES_"+keyword+".png")
	else:
		card.get_node("OnField/Keywords").visible = false
	card.scale = Vector2(1, 1)
	card.card_is_in_slot = card_slot
	card.z_index = -1
	card_slot.card_in_slot = true
	card_slot.card_in_the_slot = card
	cards_on_field.append(card)

@rpc("any_peer")
func play_spell_here_and_client_opponent(player_id, card_name):
	var card
	if player_id == multiplayer.get_unique_id():
		card = get_node(card_name)
		
		battle_manager.current_sugar = max(0, battle_manager.current_sugar - card.sugar_cost)
		$"../SugarCount".text = str(battle_manager.current_sugar)
		battle_manager.sugar_ui_update()
		player_hand_reference.remove_card_from_hand(card_being_dragged)
		
		#card.disconnect("hovered", on_hovered_over_card)
		#card.disconnect("hovered_off", on_hovered_off_card)
		
		battle_manager.spell_being_played = card
		
		var tween = get_tree().create_tween()
		var tween_position = Vector2(1432, 520)
		tween.tween_property(card, "position", tween_position, 0.5)
		card.get_node("AnimationPlayer").play("card_flip")
		await tween.finished
		
		var tween2 = get_tree().create_tween()
		tween2.tween_property(card, "scale", Vector2(1.5, 1.5), 0.3)
		await tween2.finished
		
		card.card_ability_script.trigger_ability(player_id, $"../BattleManager")
		
		$"../CanvasLayer/StopSpell".visible = true
		$"../CanvasLayer/StopSpell".disabled = false
		
	
	else:
		var opponent = get_parent().get_parent().get_node("OpponentScene")
		card = opponent.get_node("CardManager/"+card_name)
		#card.card_ability_script.trigger_ability(player_id, $"../BattleManager")
		opponent.get_node("OpponentHand").remove_card_from_hand(card)
		
		var tween = get_tree().create_tween()
		var tween_position = Vector2(1432, 520)
		tween.tween_property(card, "position", tween_position, 0.5)
		#card.get_node("AnimationPlayer").play("card_flip")
		await tween.finished
		
		var tween2 = get_tree().create_tween()
		tween2.tween_property(card, "scale", Vector2(1.5, 1.5), 0.3)
		await tween2.finished
		
		#card.get_node("Area2D/CollisionShape2D").disabled = false
	


func raycast_check_for_cards():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_CARD
	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		return get_card_with_highest_z_index(result)
	return null

func raycast_check_for_card_slot():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_CARD_SLOT
	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		return result[0].collider.get_parent()
	return null

func raycast_check_for_field():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_FIELD
	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		for i in range(result.size()):
			var result_collision_mask = result[i].collider.collision_mask
			if result_collision_mask == COLLISION_MASK_FIELD:
				return result[i].collider.get_parent()

func get_card_with_highest_z_index(cards):
	var highest_z_card = cards[0].collider.get_parent()
	var highest_z_index = highest_z_card.z_index
	
	for i in range(1, cards.size()):
		var current_card = cards[i].collider.get_parent()
		if current_card.z_index > highest_z_index:
			highest_z_card = current_card
			highest_z_index = current_card.z_index
	return highest_z_card

func connect_card_signals(card):
	card.connect("hovered", on_hovered_over_card)
	card.connect("hovered_off", on_hovered_off_card)

func on_hovered_over_card(card):
	if !is_hovering_on_card and card not in cards_on_field:
		is_hovering_on_card = true
		highlight_card(card, true)

func on_hovered_off_card(card):
	if !card.card_is_in_slot:
		if !card_being_dragged:
			highlight_card(card, false)
			var new_card = raycast_check_for_cards()
			if new_card:
				highlight_card(new_card, true)
			else:
				is_hovering_on_card = false

func highlight_card(card, hovered):
	if hovered:
		card.scale = Vector2(2, 2)
		card.z_index = 2
	else:
		card.scale = Vector2(1, 1)
		card.z_index = 1

func select_card(card):
	#print(card)
	if !card.is_selected:
		sfx.stream = load("res://assets/Music/SoundEffects/Card Select 3.wav")
		sfx.play()
		card.is_selected = true
		$"../InputManager".card_selected = card
		card.modulate = Color.CRIMSON
		card.scale = Vector2(1.25, 1.25)

		#Highlights adjacents card slots ; card slots available for movement
		
		if card.move_lefts != 0:
			for slot in card.adjacent_card_slots:
				slot.modulate = Color.SADDLE_BROWN
		if card.attack_lefts != 0:
			var provocation = false
			for opponent in card.opponent_cards_adjacent:
				if opponent.key_words and !provocation:
					for keyword in opponent.key_words:
						if keyword == "Provocation":
							battle_manager.highlight_cards([opponent], true)
							card.opponent_cards_adjacent.clear()
							card.opponent_cards_adjacent.append(opponent)
							provocation = true
						else:
							battle_manager.highlight_cards(card.opponent_cards_adjacent, true)
				else:
					battle_manager.highlight_cards(card.opponent_cards_adjacent, true)

	else :
		card.is_selected = false
		$"../InputManager".card_selected = null
		card.modulate = Color.WHITE
		card.scale = Vector2(1, 1)
		
		for i in card.adjacent_card_slots:
			i.modulate = Color.WHITE
		
		battle_manager.highlight_cards(card.opponent_cards_adjacent, false)

func enable_slot_detector(card):
	var card_detector = card.get_node("SlotDetector").get_children()
	for i in card_detector:
		if i.disabled:
			i.disabled = false
		else:
			i.disabled = true

@rpc("any_peer")
func card_move(player_id, card_slot_name, card_name, _ally : bool = true):
	var card
	var card_slot
	
	if _ally == true:
		if multiplayer.get_unique_id() == player_id:
			card = get_node(card_name)
			card_slot = $"../Field/CardSlots".get_node(card_slot_name)
			card.card_is_in_slot.card_in_slot = false
			card.card_is_in_slot.card_in_the_slot = null
			card.move_lefts -= 1
			var tween = get_tree().create_tween()
			tween.tween_property(card, "position", card_slot.position, 0.1)
			sfx.stream = load("res://assets/Music/SoundEffects/Misc Card Movement 1.wav")
			sfx.play()
			card_slot.card_in_slot = true
			card_slot.card_in_the_slot = card
			card.card_is_in_slot = card_slot
			for i in card.adjacent_card_slots:
				i.modulate = Color.WHITE
			card.adjacent_card_slots.clear()
			for ally in battle_manager.ally_cards_on_field:
				enable_slot_detector(ally)
				enable_slot_detector(ally)
			
		else:
			var opponent_scene_ref = get_parent().get_parent().get_node("OpponentScene")
			card = opponent_scene_ref.get_node("CardManager/"+card_name)
			card_slot = reverse_card_slot($"../Field/CardSlots".get_node(card_slot_name))
			card.card_is_in_slot.card_in_slot = false
			card.card_is_in_slot.card_in_the_slot = null
			var tween = get_tree().create_tween()
			tween.tween_property(card, "position", card_slot.position, 0.1)
			sfx.stream = load("res://assets/Music/SoundEffects/Misc Card Movement 1.wav")
			sfx.play()
			card_slot.card_in_slot = true
			card_slot.card_in_the_slot = card
			card.card_is_in_slot = card_slot
	else:
#		carte adverse manipulé
		if multiplayer.get_unique_id() == player_id:
			var opponent_scene_ref = get_parent().get_parent().get_node("OpponentScene")
			card = opponent_scene_ref.get_node("CardManager/"+card_name)
			card_slot = $"../Field/CardSlots".get_node(card_slot_name)
			card.card_is_in_slot.card_in_slot = false
			card.card_is_in_slot.card_in_the_slot = null
			var tween = get_tree().create_tween()
			tween.tween_property(card, "position", card_slot.position, 0.1)
			sfx.stream = load("res://assets/Music/SoundEffects/Misc Card Movement 1.wav")
			sfx.play()
			card_slot.card_in_slot = true
			card_slot.card_in_the_slot = card
			card.card_is_in_slot = card_slot
			
		else:
			card = get_node(card_name)
			card_slot = reverse_card_slot($"../Field/CardSlots".get_node(card_slot_name))
			card.card_is_in_slot.card_in_slot = false
			card.card_is_in_slot.card_in_the_slot = null
			var tween = get_tree().create_tween()
			tween.tween_property(card, "position", card_slot.position, 0.1)
			sfx.stream = load("res://assets/Music/SoundEffects/Misc Card Movement 1.wav")
			sfx.play()
			card_slot.card_in_slot = true
			card_slot.card_in_the_slot = card
			card.card_is_in_slot = card_slot

func switch_places(card_1, card_2):
	var card_slot_1 = card_1.card_is_in_slot
	var card_slot_2 = card_2.card_is_in_slot
	if card_1 in battle_manager.ally_cards_on_field and card_2 in battle_manager.ally_cards_on_field:
		card_move(Autoload.player_id, str(card_slot_1.name), str(card_2.name))
		rpc("card_move", Autoload.player_id, str(card_slot_1.name), str(card_2.name))
		card_move(Autoload.player_id, str(card_slot_2.name), str(card_1.name))
		rpc("card_move", Autoload.player_id, str(card_slot_2.name), str(card_1.name))
	if card_1 in battle_manager.ally_cards_on_field and card_2 in battle_manager.opponent_cards_on_field:
		card_move(Autoload.player_id, str(card_slot_1.name), str(card_2.name), false)
		rpc("card_move", Autoload.player_id, str(card_slot_1.name), str(card_2.name), false)
		card_move(Autoload.player_id, str(card_slot_2.name), str(card_1.name))
		rpc("card_move", Autoload.player_id, str(card_slot_2.name), str(card_1.name))


func reverse_card_slot(card_slot):
	var card_slots = $"../Field/CardSlots".get_children()
	var card_slot_id = card_slots.find(card_slot)
	for i in range(card_slots.size()):
		if card_slot_id == i:
			return card_slots[15-i]


func _on_stop_spell_pressed():
	battle_manager.emit_signal("spell_canceled_from_button")
	print("why are we here...just to suffer")
	Autoload.spell_canceled = true
	$"../CanvasLayer/StopSpell".visible = false
	$"../CanvasLayer/StopSpell".disabled = true
	Autoload.UI_selection.visible = false
	Autoload.UI_selection.text = ""
	battle_manager.highlight_cards(cards_on_field, false)
	spell_back_in_hand(Autoload.player_id, str(battle_manager.spell_being_played.name))
	rpc("spell_back_in_hand", Autoload.player_id, str(battle_manager.spell_being_played.name))
	battle_manager.spell_being_played = null
	
@rpc("any_peer")
func spell_back_in_hand(player_id, spell_name):
	var spell_card
	
	if  multiplayer.get_unique_id() == player_id:
		spell_card = get_node(spell_name)
		player_hand_reference.add_card_to_hand(spell_card, DEFAULT_CARD_MOVE_SPEED)
		battle_manager.current_sugar += spell_card.sugar_cost
		battle_manager.sugar_ui_update()
		spell_card.scale = Vector2(1, 1)
		Autoload.spell_canceled = false
	else:
		spell_card = Autoload.opponent_scene.get_node("CardManager/"+spell_name)
		Autoload.opponent_scene.get_node("OpponentHand").add_card_to_hand(spell_card, DEFAULT_CARD_MOVE_SPEED)


func _on_draw_pressed():
	if battle_manager.current_sugar >= 2:
		battle_manager.current_sugar -= 2
		$"../SugarCount".text = str(battle_manager.current_sugar)
		$"../Deck".deck_clicked()
		battle_manager.sugar_ui_update()
