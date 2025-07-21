extends Control

var background_bus = AudioServer.get_bus_index("Background")
var sfx_bus = AudioServer.get_bus_index("SFX")

func _on_music_value_changed(value):
	AudioServer.set_bus_volume_db(background_bus, value)
	
	if value == -30:
		AudioServer.set_bus_mute(background_bus, true)
	else:
		AudioServer.set_bus_mute(background_bus, false)


func _on_sfx_value_changed(value):
	AudioServer.set_bus_volume_db(sfx_bus, value)
	
	if value == -30:
		AudioServer.set_bus_mute(sfx_bus, true)
	else:
		AudioServer.set_bus_mute(sfx_bus, false)
		

func _on_quit_pressed():
	get_parent().queue_free()


func _on_resume_pressed():
	queue_free()
