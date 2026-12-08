extends Control

const TITLE_BG_PATHS := [
	"res://assets/backgrounds/main_screen.png",
	"res://assets/ui/title_bg.png",
]
const POLICE_SCENE_PATH := "res://scenes/polisi.tscn"

@onready var background: TextureRect = $Background
@onready var btn_mulai: Button = $MenuContainer/BtnMulai
@onready var btn_continue: Button = $MenuContainer/BtnContinue
@onready var btn_pengaturan: Button = $MenuContainer/BtnPengaturan
@onready var btn_keluar: Button = $MenuContainer/BtnKeluar
@onready var overlay_pengaturan: Control = $OverlayPengaturan
@onready var music_slider: HSlider = $OverlayPengaturan/PanelPengaturan/Margin/VBox/BarisMusik/MusicSlider
@onready var music_value_label: Label = $OverlayPengaturan/PanelPengaturan/Margin/VBox/BarisMusik/MusicValueLabel
@onready var sfx_slider: HSlider = $OverlayPengaturan/PanelPengaturan/Margin/VBox/BarisSFX/SfxSlider
@onready var sfx_value_label: Label = $OverlayPengaturan/PanelPengaturan/Margin/VBox/BarisSFX/SfxValueLabel
@onready var btn_kembali: Button = $OverlayPengaturan/PanelPengaturan/Margin/VBox/BtnKembali


func _ready() -> void:
	get_tree().paused = false
	_muat_latar()
	_sinkron_slider()
	overlay_pengaturan.visible = false
	var ada_lanjutan: bool = GameManager.ada_lanjutan()
	btn_continue.text = "Lanjutkan Game"
	btn_continue.disabled = not ada_lanjutan
	btn_continue.modulate = Color.WHITE if ada_lanjutan else Color(0.55, 0.55, 0.55, 1.0)
	btn_mulai.pressed.connect(_on_mulai_pressed)
	btn_continue.pressed.connect(_on_continue_pressed)
	btn_pengaturan.pressed.connect(_on_pengaturan_pressed)
	btn_keluar.pressed.connect(_on_keluar_pressed)
	btn_kembali.pressed.connect(_on_kembali_pressed)
	AudioManager.set_button_sound(btn_mulai, "menu_button")
	AudioManager.set_button_sound(btn_continue, "menu_button")
	AudioManager.set_button_sound(btn_pengaturan, "menu_open")
	AudioManager.set_button_sound(btn_keluar, "menu_button")
	AudioManager.set_button_sound(btn_kembali, "menu_button")
	AudioManager.play_music("lobby")


func _muat_latar() -> void:
	for path in TITLE_BG_PATHS:
		if ResourceLoader.exists(path):
			background.texture = load(path)
			background.visible = true
			return
	background.visible = false


func _sinkron_slider() -> void:
	music_slider.set_value_no_signal(AudioManager.music_percent)
	music_value_label.text = str(AudioManager.music_percent)
	sfx_slider.set_value_no_signal(AudioManager.sfx_percent)
	sfx_value_label.text = str(AudioManager.sfx_percent)


func _on_mulai_pressed() -> void:
	GameManager.mulai_game_baru()
	get_tree().change_scene_to_file(POLICE_SCENE_PATH)

func _on_continue_pressed() -> void:
	GameManager.lanjutkan_game()


func _on_pengaturan_pressed() -> void:
	_sinkron_slider()
	overlay_pengaturan.visible = true


func _on_kembali_pressed() -> void:
	overlay_pengaturan.visible = false
	AudioManager.save_settings()


func _on_keluar_pressed() -> void:
	get_tree().quit()


func _on_music_slider_value_changed(value: float) -> void:
	AudioManager.set_music_percent(int(value))
	music_value_label.text = str(int(value))


func _on_sfx_slider_value_changed(value: float) -> void:
	AudioManager.set_sfx_percent(int(value))
	sfx_value_label.text = str(int(value))
