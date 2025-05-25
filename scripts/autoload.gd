extends Node

var game_state = GamePhase.FIRST_PLAYER

enum GamePhase {FIRST_PLAYER, LEADER_PLACEMENT_1, LEADER_PLACEMENT_2, GAME}

var host_name : String = "Host"
var client_name : String = "Client"

var leader

var leader_name

var card_select

var player_id 

var battle_manager 

var opponent_scene

var UI_selection

var input_manager

var card_manager
