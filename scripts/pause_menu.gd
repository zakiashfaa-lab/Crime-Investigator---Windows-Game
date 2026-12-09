extends Control

@onready var btn_resume: Button = $Panel/Margin/VBox/BtnResume
@onready var btn_restart: Button = $Panel/Margin/VBox/BtnRestart
@onready var btn_lobi: Button = $Panel/Margin/VBox/BtnLobi
@onready var btn_mute: Button = $Panel/Margin/VBox/KotakVolume/BarisVolume/BtnMute
@onready var label_persen: Label = $Panel/Margin/VBox/KotakVolume/BarisVolume/LabelPersen
@onready var slider_volume: HSlider = $Panel/Margin/VBox/KotakVolume/SliderVolume

var boleh_toggle: bool = true

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	btn_resume.pressed.connect(tutup)
	btn_restart.pressed.connect(_on_restart)
	btn_lobi.pressed.connect(_on_lobi)
	btn_mute.pressed.connect(_on_mute)
	AudioManager.set_button_sound(btn_resume, "menu_button")
	AudioManager.set_button_sound(btn_restart, "menu_button")
	AudioManager.set_button_sound(btn_lobi, "menu_button")
	AudioManager.set_button_sound(btn_mute, "menu_button")
	slider_volume.value_changed.connect(_on_volume_changed)
	_sinkron_audio()

func _input(event: InputEvent) -> void:
	if not boleh_toggle:
		return
	if event.is_action_pressed("ui_cancel"):
		if visible:
			tutup()
		else:
			buka()
		get_viewport().set_input_as_handled()

func buka(play_open_sound: bool = true) -> void:
	if not boleh_toggle:
		return
	_sinkron_audio()
	visible = true
	get_tree().paused = true
	if play_open_sound:
		AudioManager.play_ui_sound("menu_open")

func tutup() -> void:
	visible = false
	get_tree().paused = false

func _on_restart() -> void:
	get_tree().paused = false
	if GameManager.mode_hasil_penyelidikan:
		return
	if GameManager.mode_pemulihan_tkp:
		GameManager.simpan()
	else:
		GameManager.reset_level()
	get_tree().reload_current_scene()

func _on_lobi() -> void:
	get_tree().paused = false
	GameManager.mode_hasil_penyelidikan = false
	GameManager.pindah_scene_halus("res://scenes/hub.tscn", 0.25, 0.22)

func _on_mute() -> void:
	GameManager.set_audio(GameManager.volume_linear, not GameManager.muted)
	_sinkron_audio()

func _on_volume_changed(nilai: float) -> void:
	GameManager.set_audio(nilai, false if nilai > 0.001 else GameManager.muted)
	_sinkron_audio()

func _sinkron_audio() -> void:
	slider_volume.set_value_no_signal(GameManager.volume_linear)
	var persen := roundi(GameManager.volume_linear * 100.0)
	label_persen.text = "%d%%" % persen
	var mati := GameManager.muted or GameManager.volume_linear <= 0.001
	btn_mute.text = "Suara: Mati" if mati else "Suara: Nyala"
