extends Control

const TKP_LIST_PATH := "res://data/tkp_list.json"

@onready var grid_tkp: GridContainer = $Konten/GridTKP
@onready var btn_kembali: Button = $Header/Margin/HBox/BtnKembali

func _ready() -> void:
	get_tree().paused = false
	GameManager.set_resume_scene("res://scenes/pilih_tkp.tscn")
	AudioManager.play_music("lobby")
	AudioManager.set_button_sound(btn_kembali, "menu_button")
	btn_kembali.pressed.connect(_on_kembali)
	_muat_kartu()

func _muat_kartu() -> void:
	for anak in grid_tkp.get_children():
		anak.queue_free()

	var daftar: Array = _baca_tkp_list()
	for item in daftar:
		if item is Dictionary:
			grid_tkp.add_child(_buat_kartu(item))

func _baca_tkp_list() -> Array:
	if not FileAccess.file_exists(TKP_LIST_PATH):
		return []
	var f := FileAccess.open(TKP_LIST_PATH, FileAccess.READ)
	if not f:
		return []
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed is Array:
		return parsed
	return []

func _buat_kartu(data: Dictionary) -> PanelContainer:
	var level: int = int(data.get("level", 1))
	var nama: String = str(data.get("nama", "TKP"))
	var scene_path: String = str(data.get("scene", ""))
	var thumb_path: String = str(data.get("thumbnail", ""))
	var terbuka: bool = bool(GameManager.level_terbuka.get(str(level), false)) and (not scene_path.is_empty())
	var skor: int = clampi(int(GameManager.bintang.get(str(level), 0)), 0, 3)
	var hasil_penyelidikan: bool = GameManager.bisa_hasil_penyelidikan(level)

	var kartu := PanelContainer.new()
	kartu.custom_minimum_size = Vector2(340, 360)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.118, 0.137, 0.157, 0.94)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.247, 0.663, 0.627, 0.95) if terbuka else Color(0.29, 0.353, 0.416, 0.7)
	style.set_corner_radius_all(8)
	kartu.add_theme_stylebox_override("panel", style)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	kartu.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	# Area thumbnail / gembok
	var kotak_thumb := Panel.new()
	kotak_thumb.custom_minimum_size = Vector2(312, 180)
	var thumb_style := StyleBoxFlat.new()
	thumb_style.bg_color = Color(0.08, 0.1, 0.12, 1.0)
	thumb_style.set_corner_radius_all(6)
	kotak_thumb.add_theme_stylebox_override("panel", thumb_style)
	vbox.add_child(kotak_thumb)

	if terbuka and not thumb_path.is_empty() and ResourceLoader.exists(thumb_path):
		var tex := TextureRect.new()
		tex.set_anchors_preset(Control.PRESET_FULL_RECT)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tex.texture = load(thumb_path)
		kotak_thumb.add_child(tex)
	else:
		var lbl_gembok := Label.new()
		lbl_gembok.set_anchors_preset(Control.PRESET_FULL_RECT)
		lbl_gembok.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl_gembok.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl_gembok.add_theme_font_size_override("font_size", 32)
		lbl_gembok.add_theme_color_override("font_color", Color(0.55, 0.6, 0.65))
		lbl_gembok.text = "🔒\nTerkunci"
		kotak_thumb.add_child(lbl_gembok)

	var lbl_nama := Label.new()
	lbl_nama.text = "Level %d — %s" % [level, nama]
	lbl_nama.add_theme_font_size_override("font_size", 20)
	lbl_nama.add_theme_color_override("font_color", Color(0.91, 0.863, 0.784) if terbuka else Color(0.6, 0.63, 0.66))
	vbox.add_child(lbl_nama)

	var lbl_bintang := Label.new()
	var status_terkunci: String = "Syarat: 3★ dan pelaku Level 2 ditemukan" if level == 3 else (
		"Syarat: 3★ dan pelaku Level 1 ditemukan" if level == 2 else "Status: Terkunci"
	)
	lbl_bintang.text = status_terkunci if not terbuka else "Bintang: %s%s (%d/3)" % [
		"★".repeat(skor), "☆".repeat(3 - skor), skor
	]
	lbl_bintang.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_bintang.add_theme_font_size_override("font_size", 16)
	lbl_bintang.add_theme_color_override("font_color", Color(0.247, 0.663, 0.627) if terbuka else Color(0.761, 0.275, 0.498))
	vbox.add_child(lbl_bintang)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 42)
	btn.text = ("Hasil Penyelidikan" if hasil_penyelidikan else "Buka TKP") if terbuka else "🔒 Terkunci"
	btn.disabled = not terbuka
	if terbuka:
		AudioManager.register_button(btn, "menu_button")
		btn.pressed.connect(_pilih_tkp.bind(level, scene_path, hasil_penyelidikan))
	vbox.add_child(btn)

	return kartu

func _pilih_tkp(level: int, scene_path: String, hasil_penyelidikan: bool) -> void:
	if hasil_penyelidikan:
		GameManager.mode_hasil_penyelidikan = true
		get_tree().change_scene_to_file(scene_path)
		return
	GameManager.mode_hasil_penyelidikan = false
	var perlu_briefing := not GameManager.pembuka_selesai or level != GameManager.level_aktif
	var pulihkan_tkp: bool = bool(GameManager.perlu_ulangi_tkp_per_level.get(str(level), false)) \
		or (GameManager.mode_pemulihan_tkp and GameManager.level_aktif == level)
	GameManager.level_aktif = level
	if perlu_briefing:
		GameManager.pembuka_selesai = false
	GameManager.muat_data_kasus_level(level)
	if pulihkan_tkp:
		GameManager.mode_pemulihan_tkp = true
		GameManager.simpan()
	else:
		GameManager.reset_level()
	if perlu_briefing:
		var scene_polisi := "res://scenes/polisi.tscn"
		GameManager.set_resume_scene(scene_polisi)
		get_tree().change_scene_to_file(scene_polisi)
		return
	GameManager.set_resume_scene(scene_path)
	get_tree().change_scene_to_file(scene_path)

func _on_kembali() -> void:
	get_tree().change_scene_to_file("res://scenes/hub.tscn")
