extends Control

const LOKASI := {
	"tkp": "res://scenes/pilih_tkp.tscn",
	"forensik": "res://scenes/forensik.tscn",
	"polisi": "res://scenes/polisi.tscn",
	"wawancara": "res://scenes/wawancara.tscn",
	"penjara": "res://scenes/penjara.tscn",
}

@onready var label_bintang: Label = $HeaderPanel/Margin/HBox/Kiri/LabelBintang
@onready var btn_menu_utama: Button = $HeaderPanel/Margin/HBox/Kanan/BtnMenuUtama
@onready var btn_suara: Button = $HeaderPanel/Margin/HBox/Kanan/BtnSuara
@onready var btn_reset_kasus: Button = $HeaderPanel/Margin/HBox/Kanan/BtnResetKasus
@onready var dialog_pembuka: Control = $DialogPembuka
@onready var potret_pembicara: TextureRect = $DialogPembuka/PotretPembicara
@onready var nama_pembicara: Label = $DialogPembuka/KotakDialog/Margin/VBox/NamaPembicara
@onready var teks_dialog: Label = $DialogPembuka/KotakDialog/Margin/VBox/TeksDialog
@onready var btn_lanjut_dialog: Button = $DialogPembuka/KotakDialog/Margin/VBox/BtnLanjut
@onready var potret_detektif: TextureRect = $PotretDetektif

var indeks_pembuka: int = 0
var baris_pembuka: Array = []
var label_dialog_stage: Label
var panel_dialog_stage: PanelContainer
var label_nama_stage: Label
var _tween_pintu: Dictionary = {}
var _tween_tombol: Dictionary = {}
var _tween_dialog_stage: Tween
var _sedang_pindah: bool = false

func _ready() -> void:
	get_tree().paused = false
	if not GameManager.pembuka_selesai:
		get_tree().change_scene_to_file("res://scenes/polisi.tscn")
		return
	GameManager.set_resume_scene("res://scenes/hub.tscn")
	AudioManager.play_music("lobby")
	_hubungkan_lokasi()
	_siapkan_hitbox_pintu()
	_bangun_dialog_stage()
	potret_detektif.mouse_filter = Control.MOUSE_FILTER_STOP
	potret_detektif.gui_input.connect(_on_detektif_gui_input)
	btn_suara.pressed.connect(_on_suara_pressed)
	btn_menu_utama.pressed.connect(GameManager.kembali_ke_menu_utama)
	btn_reset_kasus.pressed.connect(_on_reset_kasus)
	btn_lanjut_dialog.pressed.connect(_on_lanjut_pembuka)
	AudioManager.set_button_sound(btn_suara, "menu_button")
	AudioManager.set_button_sound(btn_menu_utama, "menu_button")
	AudioManager.set_button_sound(btn_reset_kasus, "menu_button")
	_pasang_hover_tombol(btn_suara)
	_pasang_hover_tombol(btn_menu_utama)
	_pasang_hover_tombol(btn_reset_kasus)
	_perbarui_tampilan()
	if not GameManager.pembuka_selesai:
		_mulai_pembuka()
	_tampilkan_dialog_stage(false)
	_animasi_masuk_hub()

func _hubungkan_lokasi() -> void:
	var peta_tombol := {
		"tkp": [$Pintu/PintuTKP, $BarLokasi/Margin/HBox/BtnTKP],
		"forensik": [$Pintu/PintuForensik, $BarLokasi/Margin/HBox/BtnForensik],
		"polisi": [$Pintu/PintuPolisi, $BarLokasi/Margin/HBox/BtnPolisi],
		"wawancara": [$Pintu/PintuWawancara, $BarLokasi/Margin/HBox/BtnWawancara],
		"penjara": [$Pintu/PintuPenjara, $BarLokasi/Margin/HBox/BtnPenjara],
	}
	for key in peta_tombol:
		var kunci: String = str(key)
		var path: String = str(LOKASI[kunci])
		var daftar_btn: Array = peta_tombol[kunci]
		for item in daftar_btn:
			var btn: Button = item
			AudioManager.set_button_sound(btn, "menu_button")
			btn.pressed.connect(_buka_lokasi.bind(path))
			if btn.get_parent().name == "HBox":
				_pasang_hover_tombol(btn)

func _buka_lokasi(scene_path: String) -> void:
	if _sedang_pindah:
		return
	_sedang_pindah = true
	GameManager.pindah_scene_halus(scene_path, 0.26, 0.24)

func _on_suara_pressed() -> void:
	GameManager.set_audio(GameManager.volume_linear, not GameManager.muted)
	_perbarui_tampilan()

func _on_reset_kasus() -> void:
	if _sedang_pindah:
		return
	_sedang_pindah = true
	GameManager.reset_kasus()
	GameManager.pindah_scene_halus("res://scenes/polisi.tscn", 0.26, 0.24)

func _mulai_pembuka() -> void:
	baris_pembuka = GameManager.kasus_data.get("pembuka", [])
	if baris_pembuka.is_empty():
		GameManager.pembuka_selesai = true
		return
	indeks_pembuka = 0
	dialog_pembuka.visible = true
	_tampilkan_baris_pembuka()

func _tampilkan_baris_pembuka() -> void:
	if indeks_pembuka >= baris_pembuka.size():
		dialog_pembuka.visible = false
		GameManager.pembuka_selesai = true
		GameManager.simpan()
		return
	var baris: Dictionary = baris_pembuka[indeks_pembuka]
	var kode: String = str(baris.get("kode", "polisi"))
	nama_pembicara.text = str(baris.get("pembicara", ""))
	teks_dialog.text = str(baris.get("teks", ""))
	var path_tex := "res://assets/characters/%s_default.png" % kode
	if ResourceLoader.exists(path_tex):
		potret_pembicara.texture = load(path_tex)
	btn_lanjut_dialog.text = "Mulai Investigasi" if indeks_pembuka == baris_pembuka.size() - 1 else "Lanjut"

func _on_lanjut_pembuka() -> void:
	indeks_pembuka += 1
	_tampilkan_baris_pembuka()

func _siapkan_hitbox_pintu() -> void:
	var pintu_info := {
		"PintuTKP": "TKP " + GameManager.get_lokasi_nama().capitalize(),
		"PintuForensik": "Lab Forensik",
		"PintuPolisi": "Kantor Polisi",
		"PintuWawancara": "Ruang Interogasi",
		"PintuPenjara": "Penjara",
	}
	for nama in pintu_info:
		var pintu: Button = $Pintu.get_node(nama)
		pintu.text = ""
		pintu.mouse_default_cursor_shape = Control.CURSOR_ARROW
		pintu.modulate = Color(1, 1, 1, 0)
		pintu.add_theme_stylebox_override("normal", _style_pintu(false))
		pintu.add_theme_stylebox_override("hover", _style_pintu(true))
		pintu.add_theme_stylebox_override("pressed", _style_pintu(true))

		var label := Label.new()
		label.text = str(pintu_info[nama])
		label.set_anchors_preset(Control.PRESET_TOP_WIDE)
		label.position = Vector2(pintu.position.x, pintu.position.y - 34)
		label.size = Vector2(pintu.size.x, 28)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.visible = false
		label.modulate.a = 0.0
		label.add_theme_font_size_override("font_size", 14)
		label.add_theme_color_override("font_color", Color(0.9098, 0.8627, 0.7843))
		label.add_theme_color_override("font_outline_color", Color(0.05, 0.07, 0.08))
		label.add_theme_constant_override("outline_size", 4)
		$Pintu.add_child(label)

		pintu.mouse_entered.connect(_on_pintu_enter.bind(pintu, label))
		pintu.mouse_exited.connect(_on_pintu_exit.bind(pintu, label))

func _style_pintu(hover: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.247, 0.663, 0.627, 0.22) if hover else Color(1, 1, 1, 0)
	style.border_width_left = 3 if hover else 0
	style.border_width_top = 3 if hover else 0
	style.border_width_right = 3 if hover else 0
	style.border_width_bottom = 3 if hover else 0
	style.border_color = Color(0.3098, 0.702, 0.6627, 0.8)
	style.set_corner_radius_all(6)
	return style

func _on_pintu_enter(pintu: Button, label: Label) -> void:
	pintu.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	label.visible = true
	if _tween_pintu.has(pintu) and is_instance_valid(_tween_pintu[pintu]):
		_tween_pintu[pintu].kill()
	var tw := create_tween().set_parallel(true)
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween_pintu[pintu] = tw
	tw.tween_property(pintu, "modulate:a", 1.0, 0.14)
	tw.tween_property(label, "modulate:a", 1.0, 0.14)

func _on_pintu_exit(pintu: Button, label: Label) -> void:
	pintu.mouse_default_cursor_shape = Control.CURSOR_ARROW
	if _tween_pintu.has(pintu) and is_instance_valid(_tween_pintu[pintu]):
		_tween_pintu[pintu].kill()
	var tw := create_tween().set_parallel(true)
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tween_pintu[pintu] = tw
	tw.tween_property(pintu, "modulate:a", 0.0, 0.14)
	tw.tween_property(label, "modulate:a", 0.0, 0.14)
	tw.chain().tween_callback(func() -> void:
		if is_instance_valid(label) and pintu.modulate.a <= 0.05:
			label.visible = false
	)

func _pasang_hover_tombol(btn: Button) -> void:
	btn.mouse_entered.connect(func() -> void:
		if btn.disabled:
			return
		_animasi_hover_kontrol(btn, Vector2(1.04, 1.04), Color(1.08, 1.08, 1.08, 1.0))
	)
	btn.mouse_exited.connect(func() -> void:
		_animasi_hover_kontrol(btn, Vector2.ONE, Color.WHITE)
	)

func _animasi_hover_kontrol(target: Control, skala: Vector2, warna: Color) -> void:
	target.pivot_offset = target.size * 0.5
	if _tween_tombol.has(target) and is_instance_valid(_tween_tombol[target]):
		_tween_tombol[target].kill()
	var tw := create_tween().set_parallel(true)
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween_tombol[target] = tw
	tw.tween_property(target, "scale", skala, 0.11)
	tw.tween_property(target, "modulate", warna, 0.11)

func _animasi_masuk_hub() -> void:
	if is_instance_valid(potret_detektif):
		potret_detektif.pivot_offset = Vector2(potret_detektif.size.x * 0.5, potret_detektif.size.y)
		potret_detektif.modulate.a = 0.0
		var tw_det := create_tween()
		tw_det.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw_det.tween_property(potret_detektif, "modulate:a", 1.0, 0.22)
	if is_instance_valid(panel_dialog_stage):
		panel_dialog_stage.modulate.a = 0.0
		var tw_dlg := create_tween()
		tw_dlg.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw_dlg.tween_property(panel_dialog_stage, "modulate:a", 1.0, 0.20)

func _bangun_dialog_stage() -> void:
	panel_dialog_stage = PanelContainer.new()
	panel_dialog_stage.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel_dialog_stage.offset_left = 32
	panel_dialog_stage.offset_right = -250
	panel_dialog_stage.offset_top = -210
	panel_dialog_stage.offset_bottom = -76
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1176, 0.1373, 0.1569, 0.92)
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.247, 0.663, 0.627, 0.9)
	style.set_corner_radius_all(8)
	panel_dialog_stage.add_theme_stylebox_override("panel", style)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 12)
	panel_dialog_stage.add_child(margin)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	margin.add_child(vbox)
	label_nama_stage = Label.new()
	label_nama_stage.text = "Detektif"
	label_nama_stage.add_theme_color_override("font_color", Color(0.247, 0.663, 0.627))
	label_nama_stage.add_theme_font_size_override("font_size", 20)
	vbox.add_child(label_nama_stage)
	label_dialog_stage = Label.new()
	label_dialog_stage.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label_dialog_stage.add_theme_color_override("font_color", Color(0.9098, 0.8627, 0.7843))
	label_dialog_stage.add_theme_font_size_override("font_size", 17)
	vbox.add_child(label_dialog_stage)
	add_child(panel_dialog_stage)

func _on_detektif_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_tampilkan_dialog_stage(true)

func _tampilkan_dialog_stage(dengan_animasi: bool = false) -> void:
	if not is_instance_valid(label_dialog_stage):
		return
	if bool(GameManager.bintang_habis_per_level.get(str(GameManager.level_aktif), false)):
		label_nama_stage.text = "Peringatan"
		label_nama_stage.add_theme_color_override("font_color", Color(0.95, 0.32, 0.48))
		label_dialog_stage.add_theme_color_override("font_color", Color(0.95, 0.32, 0.48))
		label_dialog_stage.text = "Bintang di TKP sudah habis. Kembali ke TKP dan cari barang bukti lagi untuk memulihkan bintang. Progres Lab Forensik dan Interogasi tetap tersimpan."
		return
	label_nama_stage.text = "Detektif"
	label_nama_stage.add_theme_color_override("font_color", Color(0.247, 0.663, 0.627))
	label_dialog_stage.add_theme_color_override("font_color", Color(0.9098, 0.8627, 0.7843))
	var lokasi: String = GameManager.get_lokasi_nama()
	var kalimat: String
	match GameManager.case_stage:
		"TKP_DONE":
			kalimat = "Barang bukti dari %s sudah aman. Bawa ke Lab Forensik, dr. Sari perlu memeriksa sidik jari dan kartu karyawan." % lokasi
		"LAB_DONE":
			kalimat = "Hasil lab sudah keluar. Sekarang kita tanya langsung ke tiga orang yang punya akses. Lihat siapa yang mulai goyah."
		"INTERVIEW_DONE":
			kalimat = "Ketiganya sudah kita interogasi. Susun kronologinya di Kantor Polisi, lalu tentukan siapa yang ceritanya paling tidak masuk akal."
		"POLICE_DONE":
			kalimat = "Kronologi sudah lengkap. Saatnya menghadapi tersangka di Penjara. Pilih dengan hati-hati, setiap tuduhan salah dihitung."
		"ACCUSED":
			kalimat = "Kasus ini selesai. Lihat hasilnya, lalu lanjut ke kasus berikutnya."
		_:
			kalimat = "Korban ditemukan pagi ini di %s. Mulai dari TKP. Jangan lewatkan apa pun, semua bukti bisa berarti." % lokasi
	label_dialog_stage.text = kalimat
	if dengan_animasi and is_instance_valid(panel_dialog_stage):
		if is_instance_valid(_tween_dialog_stage):
			_tween_dialog_stage.kill()
		panel_dialog_stage.modulate.a = 0.45
		potret_detektif.pivot_offset = Vector2(potret_detektif.size.x * 0.5, potret_detektif.size.y)
		_tween_dialog_stage = create_tween().set_parallel(true)
		_tween_dialog_stage.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_tween_dialog_stage.tween_property(panel_dialog_stage, "modulate:a", 1.0, 0.14)
		_tween_dialog_stage.tween_property(potret_detektif, "scale", Vector2(1.03, 1.03), 0.08)
		_tween_dialog_stage.chain().tween_property(potret_detektif, "scale", Vector2.ONE, 0.10)

func _perbarui_tampilan() -> void:
	var level: int = GameManager.level_aktif
	var b: int = int(GameManager.bintang.get(str(level), 0))
	var jml_bukti: int = GameManager.bukti_list.size()
	var total_bukti: int = GameManager.kasus_data.get("bukti", []).size()
	var jml_penentu: int = GameManager.hitung_petunjuk_penentu()
	var data_penjara: Dictionary = GameManager.kasus_data.get("penjara", {})
	var total_penentu: int = data_penjara.get("petunjuk_penentu", []).size()
	var tag_selesai: String = " [TERPECAHKAN]" if GameManager.kasus_selesai else ""
	label_bintang.text = "Skor Level %d: %s%s (%d/3) | Bukti: %d/%d | Petunjuk Penentu: %d/%d%s" % [
		level, "★".repeat(b), "☆".repeat(3 - b), b, jml_bukti, total_bukti, jml_penentu, total_penentu, tag_selesai
	]
	var mati: bool = GameManager.muted or GameManager.volume_linear <= 0.001
	btn_suara.text = "Suara: Mati" if mati else "Suara: %d%%" % roundi(GameManager.volume_linear * 100.0)
