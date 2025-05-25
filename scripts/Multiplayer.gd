extends Node2D

const PORT = 12345

# adress ipv4
#const SERVER_ADRESS = "192.168.0.36"
const SERVER_ADRESS = "localhost"

var peer = ENetMultiplayerPeer.new()

@export var player_scene : PackedScene
@export var opponent_scene : PackedScene

func _on_host_button_pressed():
	Autoload.host_name = $TextEdit.text
	
	disable_buttons()
	
	peer.create_server(PORT, 2)
	multiplayer.multiplayer_peer = peer
	
	multiplayer.peer_connected.connect(_on_peer_connected)
	
	var player = player_scene.instantiate()
	add_child(player)
	
	
func _on_join_button_pressed():
	Autoload.client_name = $TextEdit.text
	
	disable_buttons()
	
	peer.create_client(SERVER_ADRESS, PORT)
	multiplayer.multiplayer_peer = peer
	
	var player = player_scene.instantiate()
	add_child(player)
	
	var opponent = opponent_scene.instantiate()
	add_child(opponent)
	
	player.client_set_up()

func _on_peer_connected(peer_id):
	
	var opponent = opponent_scene.instantiate()
	add_child(opponent)
	
	
	
	get_node("PlayerScene").host_set_up()

func disable_buttons():
	$HostButton.visible = false
	$HostButton.disabled = true
	$JoinButton.visible = false
	$JoinButton.disabled = true
	$TextEdit.visible = false
	$IPAdress.visible = false
	
