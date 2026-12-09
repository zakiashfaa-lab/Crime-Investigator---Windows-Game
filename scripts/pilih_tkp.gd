extends Control

const TKP_LIST_PATH := "res://data/tkp_list.json"

@onready var grid_tkp: GridContainer = $Konten/GridTKP
@onready var btn_kembali: Button = $Header/Margin/HBox/BtnKembali

var _tween_kartu: Dictionary = {}
var _sedang_pindah: bool = false

func _ready() -> void:
	get_tree().paused = false
	GameManager.set_resume_scene("res://scenes/pilih_tkp.tscn")
	AudioManager.play_music("lobby")
	AudioManager.set_button_sound(btn_kembali, "menu_button")
	btn_kembali.pressed.connect(_on_kembali)
	_muat_kartu()

func _muat_kartu() -> void:
	_tween_kartu.clear()
	for anak in grid_tkp.get_children():
		anak.queue_free()

	var daftar: Array = _baca_tkp_list()
	var indeks: int = 0
	for item in daftar:
		if item is Dictionary:
			var kartu := _buat_kartu(item)
			grid_tkp.add_child(kartu)
			_animasi_masuk_kartu(kartu, indeks)
			indeks += 1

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
		_pasang_hover_kartu(kartu, btn)
	vbox.add_child(btn)

	return kartu

func _animasi_masuk_kartu(kartu: PanelContainer, indeks: int) -> void:
	kartu.pivot_offset = kartu.custom_minimum_size * 0.5
	kartu.modulate.a = 0.0
	kartu.scale = Vector2(0.94, 0.94)
	var tw := create_tween()
	if indeks > 0:
		tw.tween_interval(indeks * 0.05)
	tw.set_parallel(true)
	tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(kartu, "modulate:a", 1.0, 0.20)
	tw.tween_property(kartu, "scale", Vector2.ONE, 0.22)

func _pasang_hover_kartu(kartu: PanelContainer, btn: Button) -> void:
	var on_enter := func() -> void:
		if _sedang_pindah:
			return
		_animasi_hover_kartu(kartu, Vector2(1.03, 1.03), Color(1.07, 1.07, 1.07, 1.0))
	var on_exit := func() -> void:
		if kartu.get_global_rect().has_point(get_viewport().get_mouse_position()):
			return
		_animasi_hover_kartu(kartu, Vector2.ONE, Color.WHITE)
	kartu.mouse_entered.connect(on_enter)
	kartu.mouse_exited.connect(on_exit)
	btn.mouse_entered.connect(on_enter)
	btn.mouse_exited.connect(on_exit)

func _animasi_hover_kartu(kartu: PanelContainer, skala: Vector2, warna: Color) -> void:
	kartu.pivot_offset = kartu.size * 0.5
	if _tween_kartu.has(kartu) and is_instance_valid(_tween_kartu[kartu]):
		_tween_kartu[kartu].kill()
	var tw := create_tween().set_parallel(true)
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween_kartu[kartu] = tw
	tw.tween_property(kartu, "scale", skala, 0.11)
	tw.tween_property(kartu, "modulate", warna, 0.11)

func _pilih_tkp(level: int, scene_path: String, hasil_penyelidikan: bool) -> void:
	if _sedang_pindah:
		return
	_sedang_pindah = true
	if hasil_penyelidikan:
		GameManager.mode_hasil_penyelidikan = true
		GameManager.pindah_scene_halus(scene_path, 0.25, 0.23)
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
		GameManager.pindah_scene_halus(scene_polisi, 0.25, 0.23)
		return
	GameManager.set_resume_scene(scene_path)
	GameManager.pindah_scene_halus(scene_path, 0.25, 0.23)

func _on_kembali() -> void:
	if _sedang_pindah:
		return
	_sedang_pindah = true
	GameManager.pindah_scene_halus("res://scenes/hub.tscn", 0.25, 0.23)
