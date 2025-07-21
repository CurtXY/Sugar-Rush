extends Node2D
class_name Card

signal hovered
signal hovered_off
signal kill
signal boosted(atk_boost, hp_boost, card_name)
signal damaged(by_who)
signal dead
#signal attacking

var playable : bool = true
var is_floating : bool = true

var dragging : bool = false
var offset = Vector2.ZERO

var is_dead : bool = false
var current_health : int 
var move_lefts : int = 1
var attack_lefts : int = 1
var bake_count : int = 0

var starting_position : Vector2
var card_is_in_slot
var is_selected : bool = false


var card_type : String
var card_name : String
var key_words : Array 
var attack
var sugar_cost
var health
var card_ability_script
var perfect_bake : int
var burnt_bake : int
var damaged_this_turn : bool = false

var ally_cards_adjacent = []
var opponent_cards_adjacent = []
var adjacent_card_slots = []

# Called when the node enters the scene tree for the first time.
func _ready():
	# toutes les cartes doivent être enfant de CardManager
	get_parent().connect_card_signals(self)
	connect("kill", on_kill)
	connect("boosted", on_boosted)
	connect("damaged", on_damaged)
	connect("dead", on_death)
	#connect("attacking", on_attack)
	Autoload.battle_manager.connect("end_turn", on_end_turn)



func on_kill():
	if card_ability_script.has_method("trigger_kill"):
		card_ability_script.trigger_kill(Autoload.player_id, Autoload.battle_manager)
	if has_node("ExtraScript"):
		if get_node("ExtraScript").has_method("trigger_kill"):
			get_node("ExtraScript").trigger_kill(Autoload.player_id, Autoload.battle_manager)

func on_boosted(atk_boost, hp_boost, card_name):
	for ally in Autoload.battle_manager.ally_cards_on_field:
		if ally.card_type == "Unit":
			if ally.card_ability_script.has_method("trigger_perma") and str(ally.name) != card_name:
				ally.card_ability_script.trigger_perma(Autoload.player_id, Autoload.battle_manager, atk_boost, hp_boost)

func on_damaged(by_who):
	if card_type == "Unit":
		if by_who != null:
			if card_ability_script.has_method("trigger_damage_from_attack"):
				card_ability_script.trigger_damage_from_attack(Autoload.player_id, Autoload.battle_manager, self, by_who)
		else:
			if card_ability_script.has_method("trigger_damage"):
				card_ability_script.trigger_damage(Autoload.player_id, Autoload.battle_manager, self)

func on_attack():
	pass

func on_death():
	if card_type == "Unit":
		if !is_dead:
			if card_ability_script.has_method("trigger_last_breath"):
				card_ability_script.trigger_last_breath(Autoload.player_id, Autoload.battle_manager, self)

func on_end_turn():
	if card_type == "Unit" and self in Autoload.battle_manager.ally_cards_on_field:
		if card_ability_script.has_method("trigger_endturn"):
			card_ability_script.trigger_endturn(Autoload.player_id, Autoload.battle_manager, self)

func _on_area_2d_mouse_entered():
	emit_signal("hovered", self)


func _on_area_2d_mouse_exited():
	emit_signal("hovered_off", self)


func _on_slot_detector_area_entered(area):
	var collision_mask = area.collision_mask
	if collision_mask == 1:
		ally_cards_adjacent.append(area.get_parent())
	elif collision_mask == 2:
		adjacent_card_slots.append(area.get_parent())
	elif collision_mask == 8:
		opponent_cards_adjacent.append(area.get_parent())
	
	#for i in range(adjacent_card_slots.size()):
		#if adjacent_card_slots[i].card_in_the_slot in ally_cards_adjacent:
			#adjacent_card_slots.remove_at(i)
		#if adjacent_card_slots[i].card_in_the_slot in opponent_cards_adjacent:
			#adjacent_card_slots.remove_at(i)
	
	for slot in adjacent_card_slots:
		if slot.card_in_the_slot in ally_cards_adjacent:
			adjacent_card_slots.erase(slot)
		if slot.card_in_the_slot in opponent_cards_adjacent:
			adjacent_card_slots.erase(slot)
	
	
	
	
func _on_slot_detector_area_exited(area):
	if area.get_parent() in ally_cards_adjacent:
		ally_cards_adjacent.erase(area.get_parent())
	elif area.get_parent() in opponent_cards_adjacent:
		opponent_cards_adjacent.erase(area.get_parent())
	elif area.get_parent() in adjacent_card_slots:
		adjacent_card_slots.erase(area.get_parent())
	
	


func _on_image_mouse_entered():
	emit_signal("hovered", self)


func _on_image_mouse_exited():
	emit_signal("hovered_off", self)


#func _on_card_image_gui_input(event: InputEvent) -> void:
	#
	#print("ooooh my good")
	#var image_size = $CanvasLayer/Image/CardImage.size
	#var mouse_pos = get_local_mouse_position()
	#var diff = (position + image_size) - mouse_pos
	#
	#var lerp_val_x: float = remap(mouse_pos.x, 0.0, image_size.x, 0, 1)
	#var lerp_val_y: float = remap(mouse_pos.y, 0.0, image_size.y, 0, 1)
	#
	#var rot_x:float = rad_to_deg(lerp_angle(-30, 30, lerp_val_x))
	#var rot_y:float = rad_to_deg(lerp_angle(-30, 30, lerp_val_y))
	#
	#$CanvasLayer/Image/CardImage.material.set_shader_parameter("y_rot", rot_y)
	#$CanvasLayer/Image/CardImage.material.set_shader_parameter("x_rot", rot_x)
