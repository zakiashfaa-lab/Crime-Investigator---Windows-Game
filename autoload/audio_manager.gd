extends Node

const TRACKS := {
	"lobby": "res://assets/audio/music/lobby_dr_sinister.ogg",
	"tension": "res://assets/audio/music/tension_noir.mp3",
}
const UI_SOUNDS := {
	"button": preload("res://assets/audio/sfx/button_click.mp3"),
	"menu_open": preload("res://assets/audio/sfx/menu_open.mp3"),
	"menu_button": preload("res://assets/audio/sfx/menu_button_click.mp3"),
}
const SETTINGS_PATH := "user://settings.cfg"

var _music_player: AudioStreamPlayer
var _ui_players: Dictionary = {}
var _current_key := ""
var music_percent := 80
var sfx_percent := 80


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Music"
	add_child(_music_player)
	for sound_key in UI_SOUNDS:
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		player.stream = UI_SOUNDS[sound_key]
		add_child(player)
		_ui_players[sound_key] = player
	get_tree().node_added.connect(_on_tree_node_added)
	_register_buttons(get_tree().root)
	load_settings()
	apply_volumes()


func _on_tree_node_added(node: Node) -> void:
	if node is Button:
		register_button(node)


func _register_buttons(node: Node) -> void:
	if node is Button:
		register_button(node)
	for child in node.get_children():
		_register_buttons(child)


func register_button(button: Button, sound_key: String = "button") -> void:
	if not button.has_meta("_ui_sound_registered"):
		button.set_meta("_ui_sound_registered", true)
		button.pressed.connect(_on_button_pressed.bind(button))
	if sound_key in UI_SOUNDS:
		button.set_meta("_ui_sound_key", sound_key)


func set_button_sound(button: Button, sound_key: String) -> void:
	register_button(button, sound_key)


func _on_button_pressed(button: Button) -> void:
	var sound_key: String = str(button.get_meta("_ui_sound_key", "button"))
	play_ui_sound(sound_key)


func play_ui_sound(sound_key: String) -> void:
	var player := _ui_players.get(sound_key) as AudioStreamPlayer
	if player == null:
		return
	player.stop()
	player.play()


func play_music(key: String) -> void:
	if key == _current_key:
		return
	_current_key = key
	var path: String = TRACKS.get(key, "")
	if path == "" or not ResourceLoader.exists(path):
		_music_player.stop()
		return
	var stream := load(path) as AudioStream
	if stream == null:
		_music_player.stop()
		return
	if stream is AudioStreamOggVorbis:
		stream.loop = true
	elif stream is AudioStreamMP3:
		stream.loop = true
	_music_player.stream = stream
	_music_player.play()


func set_music_percent(value: int) -> void:
	music_percent = clampi(value, 0, 100)
	_set_bus_percent("Music", music_percent)


func set_sfx_percent(value: int) -> void:
	sfx_percent = clampi(value, 0, 100)
	_set_bus_percent("SFX", sfx_percent)


func apply_volumes() -> void:
	_set_bus_percent("Music", music_percent)
	_set_bus_percent("SFX", sfx_percent)


func _set_bus_percent(bus_name: String, percent: int) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	AudioServer.set_bus_mute(idx, percent == 0)
	AudioServer.set_bus_volume_db(idx, linear_to_db(percent / 100.0))


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music", music_percent)
	cfg.set_value("audio", "sfx", sfx_percent)
	cfg.save(SETTINGS_PATH)


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	music_percent = int(cfg.get_value("audio", "music", 80))
	sfx_percent = int(cfg.get_value("audio", "sfx", 80))
