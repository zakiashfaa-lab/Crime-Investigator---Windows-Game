extends Node2D

const WAKTU_MAKS_LEVEL_1: float = 60.0
const WAKTU_MAKS_LEVEL_2: float = 45.0
const WAKTU_MAKS_LEVEL_3: float = 30.0
const PENALTI_WAKTU: float = 5.0
const WARNA_NORMAL := Color(0.91, 0.863, 0.784)
const WARNA_KRITIS := Color(0.95, 0.32, 0.48)

@onready var bukti_node: Node2D = $Bukti
@onready var daftar: HBoxContainer = $UI/DaftarBukti
@onready var kotak_jam: HBoxContainer = $UI/HUDKiri/Margin/VBox/KotakJam
@onready var ikon_jam: Control = $UI/HUDKiri/Margin/VBox/KotakJam/IkonJam
@onready var label_waktu: Label = $UI/HUDKiri/Margin/VBox/KotakJam/LabelWaktu
@onready var label_penalti: Label = $UI/HUDKiri/Margin/VBox/KotakJam/LabelPenalti
@onready var kotak_bintang: VBoxContainer = $UI/HUDKiri/Margin/VBox/KotakBintang
@onready var label_bintang_hud: Label = $UI/HUDKiri/Margin/VBox/KotakBintang/InfoBintang/LabelBintangHUD
@onready var label_kesempatan: Label = $UI/HUDKiri/Margin/VBox/KotakBintang/InfoBintang/LabelKesempatan
@onready var bar_bintang_xp: Control = $UI/HUDKiri/Margin/VBox/KotakBintang/BarBintangXP
@onready var btn_pause: Button = $UI/BtnPause
@onready var toast_detektif: PanelContainer = $UI/ToastDetektif
@onready var label_toast: Label = $UI/ToastDetektif/Margin/LabelToast
@onready var pause_menu: Control = $UI/PauseMenu
@onready var btn_restart: Button = $UI/PauseMenu/Panel/Margin/VBox/BtnRestart

var waktu_maks: float = WAKTU_MAKS_LEVEL_1
var waktu: float = WAKTU_MAKS_LEVEL_1
var salah: int = 0
var batas_salah: int = 5
var sisa: int = 0
var labels: Dictionary = {}
var status_labels: Dictionary = {}
var nama_bukti: Dictionary = {}
var bukti_ditemukan_sesi: Dictionary = {}
var panel_bukti: PanelContainer
var isi_panel_bukti: VBoxContainer
var tabel_bukti: GridContainer
var tombol_panel_bukti: Button
var panel_bukti_terbuka: bool = false
var level_berakhir := false
var tween_getar: Dictionary = {}
var posisi_asal: Dictionary = {}
var tween_toast: Tween = null
var hasil_penyelidikan: bool = false

func _ready() -> void:
	get_tree().paused = false
	AudioManager.play_music("tension")
	hasil_penyelidikan = GameManager.mode_hasil_penyelidikan
	if not hasil_penyelidikan:
		GameManager.muat_data_kasus_level(GameManager.level_aktif)
	match GameManager.level_aktif:
		2:
			waktu_maks = WAKTU_MAKS_LEVEL_2
		3:
			waktu_maks = WAKTU_MAKS_LEVEL_3
		_:
			waktu_maks = WAKTU_MAKS_LEVEL_1
	waktu = waktu_maks
	if get_tree().current_scene and not hasil_penyelidikan:
		GameManager.set_resume_scene(get_tree().current_scene.scene_file_path)
	batas_salah = GameManager.get_batas_salah()
	AudioManager.set_button_sound(btn_pause, "menu_open")
	btn_pause.pressed.connect(pause_menu.buka.bind(false))
	if hasil_penyelidikan:
		kotak_jam.visible = false
		btn_restart.visible = false
	daftar.visible = false
	_bangun_panel_bukti(bukti_node.get_child_count())
	for b in bukti_node.get_children():
		var status := Label.new()
		status.custom_minimum_size = Vector2(28, 26)
		status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		status.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tabel_bukti.add_child(status)

		var l := RichTextLabel.new()
		l.bbcode_enabled = true
		l.fit_content = true
		l.scroll_active = false
		l.custom_minimum_size = Vector2(248, 26)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.add_theme_color_override("default_color", WARNA_NORMAL)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tabel_bukti.add_child(l)
		labels[b.id] = l
		status_labels[b.id] = status
		nama_bukti[b.id] = str(b.nama)
		b.diklik.connect(_on_bukti_diklik)
		if hasil_penyelidikan:
			b.ditemukan = true
			b.queue_redraw()
		elif b.id in GameManager.bukti_list and not GameManager.mode_pemulihan_tkp:
			b.ditemukan = true
			b.queue_redraw()
		else:
			sisa += 1
	_perbarui_panel_bukti()
	_perbarui_hud()
	if hasil_penyelidikan:
		label_kesempatan.text = "HASIL PENYELIDIKAN"
		label_bintang_hud.text = "★★★"
		label_toast.text = "Semua barang bukti yang tercatat dalam penyelidikan ini."
	elif GameManager.level_aktif == 1:
		label_toast.text = "Detektif: \"Dapur ini sudah dikunci. Sebelum menyentuh apa pun, lihat dulu posisi tubuhnya.\""
	elif GameManager.level_aktif == 2:
		label_toast.text = "Detektif: \"Apartemen ini sudah dikunci. Sebelum menyentuh apa pun, lihat dulu posisi tubuhnya.\""
	else:
		label_toast.text = "Detektif: \"Ruang arsip sekolah ini sudah diamankan. Amati sekeliling sebelum menyentuh apa pun.\""

func _bangun_panel_bukti(jumlah: int) -> void:
	panel_bukti = PanelContainer.new()
	panel_bukti.position = Vector2(16, 142)
	panel_bukti.size = Vector2(314, 0)
	panel_bukti.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = Color(0.08, 0.1, 0.12, 0.94)
	gaya.set_border_width_all(2)
	gaya.border_color = Color(0.247, 0.663, 0.627, 0.9)
	gaya.set_corner_radius_all(6)
	panel_bukti.add_theme_stylebox_override("panel", gaya)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_bukti.add_child(margin)

	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 5)
	kolom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(kolom)

	tombol_panel_bukti = Button.new()
	tombol_panel_bukti.custom_minimum_size = Vector2(280, 34)
	tombol_panel_bukti.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tombol_panel_bukti.add_theme_font_size_override("font_size", 14)
	tombol_panel_bukti.focus_mode = Control.FOCUS_NONE
	tombol_panel_bukti.pressed.connect(_toggle_panel_bukti)
	AudioManager.register_button(tombol_panel_bukti, "menu_button")
	kolom.add_child(tombol_panel_bukti)

	isi_panel_bukti = VBoxContainer.new()
	isi_panel_bukti.add_theme_constant_override("separation", 4)
	isi_panel_bukti.visible = panel_bukti_terbuka
	isi_panel_bukti.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kolom.add_child(isi_panel_bukti)

	var header := GridContainer.new()
	header.columns = 2
	header.add_theme_constant_override("h_separation", 8)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var header_status := Label.new()
	header_status.text = "Status"
	header_status.custom_minimum_size = Vector2(28, 22)
	header_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header_status.add_theme_font_size_override("font_size", 12)
	header_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(header_status)
	var header_nama := Label.new()
	header_nama.text = "Barang bukti"
	header_nama.custom_minimum_size = Vector2(248, 22)
	header_nama.add_theme_font_size_override("font_size", 12)
	header_nama.add_theme_color_override("font_color", Color(0.75, 0.78, 0.76))
	header_nama.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(header_nama)
	isi_panel_bukti.add_child(header)

	var scroll := ScrollContainer.new()
	var jumlah_baris: int = mini(maxi(jumlah, 1), 6)
	var tinggi_scroll: float = float(jumlah_baris * 30)
	scroll.custom_minimum_size = Vector2(0, tinggi_scroll)
	scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	isi_panel_bukti.add_child(scroll)

	tabel_bukti = GridContainer.new()
	tabel_bukti.columns = 2
	tabel_bukti.add_theme_constant_override("h_separation", 8)
	tabel_bukti.add_theme_constant_override("v_separation", 2)
	tabel_bukti.mouse_filter = Control.MOUSE_FILTER_STOP
	scroll.add_child(tabel_bukti)

	var tinggi_panel: float = 16.0 + 34.0 + 5.0 + 22.0 + 4.0 + tinggi_scroll
	panel_bukti.size = Vector2(314, tinggi_panel)
	$UI.add_child(panel_bukti)
	$UI.move_child(panel_bukti, pause_menu.get_index())
	_perbarui_tombol_panel_bukti()

func _toggle_panel_bukti() -> void:
	panel_bukti_terbuka = not panel_bukti_terbuka
	isi_panel_bukti.visible = panel_bukti_terbuka
	_perbarui_tombol_panel_bukti()

func _perbarui_tombol_panel_bukti() -> void:
	var ditemukan: int = 0
	for id in labels:
		if _bukti_sudah_ditemukan(str(id)):
			ditemukan += 1
	var penanda := "▲" if panel_bukti_terbuka else "▼"
	tombol_panel_bukti.text = "Barang Bukti  %d/%d  %s" % [
		ditemukan, labels.size(), penanda
	]

func _perbarui_panel_bukti() -> void:
	for id in labels:
		var kunci: String = str(id)
		var ditemukan := _bukti_sudah_ditemukan(kunci)
		var status: Label = status_labels[kunci]
		var nama: RichTextLabel = labels[kunci]
		if ditemukan:
			status.text = "✓"
			status.add_theme_color_override("font_color", Color(0.3, 0.9, 0.6))
			nama.text = "[color=#899297][s]%s[/s][/color]" % str(nama_bukti[kunci])
		else:
			status.text = "□"
			status.add_theme_color_override("font_color", WARNA_NORMAL)
			nama.text = str(nama_bukti[kunci])
	_perbarui_tombol_panel_bukti()

func _bukti_sudah_ditemukan(id: String) -> bool:
	if hasil_penyelidikan or bool(bukti_ditemukan_sesi.get(id, false)):
		return true
	return id in GameManager.bukti_list and not GameManager.mode_pemulihan_tkp

func _process(delta: float) -> void:
	if level_berakhir or hasil_penyelidikan:
		return
	waktu = maxf(0.0, waktu - delta)
	_perbarui_jam()
	if not level_berakhir and waktu <= 0.0:
		gagal("Waktu Habis!")

func _unhandled_input(event: InputEvent) -> void:
	if level_berakhir or hasil_penyelidikan:
		return
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		var query := PhysicsPointQueryParameters2D.new()
		query.position = get_global_mouse_position()
		query.collide_with_areas = true
		query.collide_with_bodies = false
		var hits := get_world_2d().direct_space_state.intersect_point(query)
		for hit in hits:
			var evidence_area := hit.get("collider") as Area2D
			if evidence_area != null and evidence_area.has_signal("diklik"):
				return
		_proses_klik_salah()

func _on_bukti_diklik(id: String) -> void:
	if level_berakhir or hasil_penyelidikan:
		return
	if not labels.has(id) or bukti_ditemukan_sesi.has(id):
		return
	bukti_ditemukan_sesi[id] = true
	waktu = waktu_maks
	GameManager.temukan_bukti(id)
	_tampilkan_dialog_bukti(id)
	_perbarui_panel_bukti()
	sisa = maxi(sisa - 1, 0)
	_perbarui_jam()
	if sisa == 0:
		label_toast.text = "Detektif: \"Semua yang perlu dicatat sudah ada. Kembali ke lobi dan bawa barangnya ke lab.\""
		toast_detektif.modulate.a = 1.0
		selesai()

func _proses_klik_salah() -> void:
	salah += 1
	waktu = maxf(0.0, waktu - PENALTI_WAKTU)
	_perbarui_hud()
	_getarkan(kotak_jam)
	_getarkan(kotak_bintang)
	_tampilkan_penalti()
	if salah >= batas_salah:
		gagal("Kesempatan Habis!")

func _perbarui_hud() -> void:
	_perbarui_jam()
	var sisa_klik := maxi(0, batas_salah - salah)
	var b := hitung_bintang()
	label_bintang_hud.text = "★".repeat(b) + "☆".repeat(3 - b)
	label_bintang_hud.add_theme_color_override(
		"font_color",
		Color(0.32, 0.92, 0.35) if b > 1 else WARNA_KRITIS
	)
	label_kesempatan.text = "%s | Sisa Salah: %d/%d" % [
		GameManager.get_kesulitan().capitalize(),
		sisa_klik,
		batas_salah
	]
	bar_bintang_xp.atur_progres(salah, batas_salah)

func _perbarui_jam() -> void:
	var detik := ceili(waktu)
	var menit := int(detik / 60.0)
	var sisa_detik := detik % 60
	var kritis := waktu <= 10.0
	label_waktu.text = "%02d:%02d" % [menit, sisa_detik]
	label_waktu.add_theme_color_override("font_color", WARNA_KRITIS if kritis else WARNA_NORMAL)
	ikon_jam.atur_rasio(waktu / waktu_maks, kritis)

func _tampilkan_penalti() -> void:
	label_penalti.text = "-5 dtk!"
	label_penalti.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_property(label_penalti, "modulate:a", 0.0, 0.75)

func _tampilkan_dialog_bukti(_id: String) -> void:
	label_toast.text = "Detektif: \"Ada yang janggal di sini. Catat dulu sebelum dipindah.\""
	if is_instance_valid(tween_toast):
		tween_toast.kill()
	toast_detektif.modulate.a = 0.0
	tween_toast = create_tween()
	tween_toast.tween_property(toast_detektif, "modulate:a", 1.0, 0.14) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween_toast.tween_interval(2.8)
	tween_toast.tween_property(toast_detektif, "modulate:a", 0.0, 0.45)

func _getarkan(target: Control) -> void:
	if not posisi_asal.has(target):
		posisi_asal[target] = target.position
	var asal: Vector2 = posisi_asal[target]
	if tween_getar.has(target) and is_instance_valid(tween_getar[target]):
		tween_getar[target].kill()
	target.position = asal
	target.rotation = 0.0
	target.pivot_offset = target.size * 0.5
	var tw := create_tween()
	tween_getar[target] = tw
	var offsets: Array[float] = [7.0, -7.0, 5.0, -5.0, 2.5, -2.5]
	for offset in offsets:
		tw.tween_property(target, "position", asal + Vector2(offset, 0.0), 0.04)
		tw.parallel().tween_property(target, "rotation", deg_to_rad(offset * 0.35), 0.04)
	tw.tween_property(target, "position", asal, 0.04)
	tw.parallel().tween_property(target, "rotation", 0.0, 0.04)

func hitung_bintang() -> int:
	if salah >= batas_salah:
		return 0
	var rasio := float(batas_salah - salah) / float(batas_salah)
	return clampi(ceili(rasio * 3.0), 1, 3)

func selesai() -> void:
	if level_berakhir:
		return
	level_berakhir = true
	pause_menu.boleh_toggle = false
	var b := hitung_bintang()
	GameManager.selesaikan_tkp(b)
	_tampilkan_hasil(b, "Barang Ditemukan")

func gagal(pesan: String) -> void:
	if level_berakhir:
		return
	level_berakhir = true
	pause_menu.boleh_toggle = false
	_tampilkan_hasil(0, pesan)

func _tampilkan_hasil(bintang: int, pesan: String) -> void:
	var hasil := preload("res://scenes/hasil.tscn").instantiate()
	$UI.add_child(hasil)
	hasil.tampil(bintang, pesan)
