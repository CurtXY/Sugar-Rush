extends Node

var game_state = GamePhase.FIRST_PLAYER

enum GamePhase {FIRST_PLAYER, LEADER_PLACEMENT_1, LEADER_PLACEMENT_2, GAME}

var host_name : String = "Host"
var client_name : String = "Client"

var leader

var leader_name

var opponent_leader_name

var card_select

var card_for_info

var player_id 

var battle_manager 

var opponent_scene

var opponent_deck = []

var UI_selection

var input_manager

var card_manager

var selection_text_ally = "Sélectionne une unité alliée"

var selection_text_opponent = "Sélectionne une unité adverse"

var selection_text_all = "Sélectionne une unité sur le terrain"

var spell_canceled : bool = false
