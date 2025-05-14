extends Node2D
class_name Card

signal hovered
signal hovered_off


var playable : bool = true
var is_floating : bool = true

var dragging : bool = false
var offset = Vector2.ZERO

var current_health : int 
var move_lefts : int = 1
var attack_lefts : int = 1
var bake_count : int = 0

var starting_position : Vector2
var card_is_in_slot
var is_selected : bool = false

var card_type : String
var attack
var sugar_cost
var health
var card_ability_script
var perfect_bake : int
var burnt_bake : int

var ally_cards_adjacent = []
var opponent_cards_adjacent = []
var adjacent_card_slots = []

# Called when the node enters the scene tree for the first time.
func _ready():
	# toutes les cartes doivent être enfant de CardManager
	get_parent().connect_card_signals(self)


func _on_area_2d_mouse_entered():
	emit_signal("hovered", self)
	var timer = get_tree().create_timer(0.5)
	if timer.timeout:
		if $Ability.text != null:
			$Ability.visible = true


func _on_area_2d_mouse_exited():
	emit_signal("hovered_off", self)
	$Ability.visible = false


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
	
	
