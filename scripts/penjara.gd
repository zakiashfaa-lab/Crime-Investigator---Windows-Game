extends "res://scripts/ruang_lokasi.gd"

@onready var label_status: Label = $PanelDakwaan/Margin/VBox/LabelStatus
@onready var daftar_petunjuk: Label = $PanelDakwaan/Margin/VBox/ScrollCatatan/DaftarPetunjuk
@onready var kotak_tuduh: HBoxContainer = $PanelDakwaan/Margin/VBox/KotakTuduh
@onready var judul_dakwaan: Label = $PanelDakwaan/Margin/VBox/JudulDakwaan
@onready var label_judul: Label = $PanelInfo/Margin/VBox/Judul
@onready var label_ket: Label = $PanelInfo/Margin/VBox/Keterangan
@onready var btn_lanjut_pengakuan: Button = $PanelInfo/Margin/VBox/BtnLanjutPengakuan

var langkah_pengakuan: int = -1
var daftar_pengakuan: Array = []
var tombol_tuduh: Array[Button] = []
var kartu_tersangka: Dictionary = {}
var _tween_kartu: Dictionary = {}
var _tween_info: Tween

func _ready() -> void:
	super._ready()
	AudioManager.play_music("tension")
	btn_lanjut_pengakuan.visible = false
	btn_lanjut_pengakuan.pressed.connect(_on_lanjut_pengakuan)
	judul_dakwaan.text = "Tuduhan Akhir — %s" % str(GameManager.kasus_data.get("judul", "Tentukan Pelaku"))
	label_judul.text = "Detektif"
	label_ket.text = "Ini kesempatan terakhir kita. Tuduh satu orang, dan ceritakan kenapa kamu yakin."
	_perbarui_dakwaan()
	_bangun_tombol_tuduh()

func _perbarui_dakwaan() -> void:
	var data_penjara: Dictionary = GameManager.kasus_data.get("penjara", {})
	var min_p: int = int(data_penjara.get("minimal_petunjuk", 3))
	var jumlah: int = GameManager.hitung_petunjuk_penentu()
	var daftar_penentu: Array = data_penjara.get("petunjuk_penentu", [])
	var bintang_tersisa: int = int(GameManager.bintang_tkp_per_level.get(str(GameManager.level_aktif), 0))
	label_status.text = "Petunjuk Penentu: %d / %d (Minimal %d) | Bintang TKP untuk menuduh: %d/3" % [
		jumlah, daftar_penentu.size(), min_p, bintang_tersisa
	]
	if bintang_tersisa <= 0:
		label_status.text += " — tuduhan terkunci; cari bukti di TKP untuk mendapat bintang"
	var baris: PackedStringArray = PackedStringArray()
	var catatan_lab: PackedStringArray = PackedStringArray()
	for item in GameManager.kasus_data.get("bukti", []):
		if not (item is Dictionary):
			continue
		var id_b: String = str(item.get("id", ""))
		if id_b in GameManager.bukti_diproses:
			var nama_b: String = str(item.get("nama", id_b))
			var catatan: String = str(item.get("catatan", item.get("petunjuk_teks", item.get("hasil", ""))))
			catatan_lab.append("• %s: %s" % [nama_b, catatan])
	if not catatan_lab.is_empty():
		baris.append("CATATAN LAB")
		baris.append_array(catatan_lab)
	var baris_petunjuk: PackedStringArray = PackedStringArray()
	for pid in daftar_penentu:
		var k: String = str(pid)
		if GameManager.petunjuk.has(k):
			baris_petunjuk.append("• [✓] %s" % str(GameManager.petunjuk[k]))
	if not baris_petunjuk.is_empty():
		baris.append("PETUNJUK INVESTIGASI")
		baris.append_array(baris_petunjuk)
	if baris.is_empty():
		daftar_petunjuk.text = "Belum ada petunjuk penentu terbuka. Kumpulkan bukti di TKP, analisis di Lab Forensik, lalu interogasi para tersangka."
	else:
		daftar_petunjuk.text = "\n".join(baris)
	for btn in tombol_tuduh:
		btn.disabled = bintang_tersisa <= 0 or GameManager.kasus_selesai

func _bangun_tombol_tuduh() -> void:
	bersihkan_anak(kotak_tuduh)
	tombol_tuduh.clear()
	kartu_tersangka.clear()
	_tween_kartu.clear()
	var tersangka: Array = GameManager.kasus_data.get("tersangka", [])
	var indeks: int = 0
	for t in tersangka:
		if not (t is Dictionary):
			continue
		var id_t: String = str(t.get("id", ""))
		var nama_t: String = str(t.get("nama", id_t))
		var kartu := VBoxContainer.new()
		kartu.custom_minimum_size = Vector2(220, 0)
		kartu.add_theme_constant_override("separation", 6)

		var btn := Button.new()
		btn.text = "Tuduh " + nama_t
		btn.custom_minimum_size = Vector2(190, 42)
		btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		btn.add_theme_stylebox_override("normal", _style_tombol_tuduh(Color(0.31, 0.07, 0.12, 0.96), Color(0.82, 0.18, 0.34, 1.0)))
		btn.add_theme_stylebox_override("hover", _style_tombol_tuduh(Color(0.48, 0.08, 0.16, 1.0), Color(1.0, 0.29, 0.4, 1.0)))
		btn.add_theme_stylebox_override("pressed", _style_tombol_tuduh(Color(0.2, 0.04, 0.08, 1.0), Color(0.9, 0.14, 0.28, 1.0)))
		btn.add_theme_stylebox_override("disabled", _style_tombol_tuduh(Color(0.16, 0.16, 0.18, 0.85), Color(0.38, 0.38, 0.4, 0.7)))
		btn.add_theme_color_override("font_color", Color(1.0, 0.84, 0.86))
		btn.add_theme_color_override("font_hover_color", Color(1.0, 0.93, 0.93))
		btn.add_theme_color_override("font_disabled_color", Color(0.5, 0.5, 0.52))
		AudioManager.register_button(btn)
		btn.pressed.connect(_ajukan_tuduhan.bind(id_t, nama_t))
		kartu.add_child(btn)

		var portrait := TextureRect.new()
		portrait.custom_minimum_size = Vector2(112, 78)
		portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var potret_path: String = str(t.get("potret", ""))
		if not potret_path.is_empty() and ResourceLoader.exists(potret_path):
			portrait.texture = load(potret_path)
		kartu.add_child(portrait)
		kotak_tuduh.add_child(kartu)
		tombol_tuduh.append(btn)
		kartu_tersangka[id_t] = kartu
		_pasang_hover_kartu_tuduh(kartu, btn, portrait)
		_animasi_masuk_kartu_tuduh(kartu, indeks)
		indeks += 1

	_perbarui_dakwaan()

func _animasi_masuk_kartu_tuduh(kartu: VBoxContainer, indeks: int) -> void:
	kartu.pivot_offset = Vector2(110, 65)
	kartu.modulate.a = 0.0
	kartu.scale = Vector2(0.94, 0.94)
	var tw := create_tween()
	if indeks > 0:
		tw.tween_interval(indeks * 0.05)
	tw.set_parallel(true)
	tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(kartu, "modulate:a", 1.0, 0.20)
	tw.tween_property(kartu, "scale", Vector2.ONE, 0.20)

func _pasang_hover_kartu_tuduh(kartu: VBoxContainer, btn: Button, portrait: TextureRect) -> void:
	btn.mouse_entered.connect(func() -> void:
		if btn.disabled:
			return
		_animasi_hover_kartu_tuduh(kartu, portrait, Vector2(1.05, 1.05), Color(1.14, 1.14, 1.14, 1.0))
	)
	btn.mouse_exited.connect(func() -> void:
		_animasi_hover_kartu_tuduh(kartu, portrait, Vector2.ONE, Color.WHITE)
	)

func _animasi_hover_kartu_tuduh(kartu: VBoxContainer, portrait: TextureRect, skala: Vector2, warna_potret: Color) -> void:
	kartu.pivot_offset = kartu.size * 0.5
	if _tween_kartu.has(kartu) and is_instance_valid(_tween_kartu[kartu]):
		_tween_kartu[kartu].kill()
	var tw := create_tween().set_parallel(true)
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween_kartu[kartu] = tw
	tw.tween_property(kartu, "scale", skala, 0.11)
	tw.tween_property(portrait, "modulate", warna_potret, 0.11)

func _getar_kartu(kartu: Control) -> void:
	if not is_instance_valid(kartu):
		return
	kartu.pivot_offset = kartu.size * 0.5
	var asal_rot := kartu.rotation
	var tw := create_tween()
	for sudut in [4.0, -4.0, 2.5, -2.5, 0.0]:
		tw.tween_property(kartu, "rotation", asal_rot + deg_to_rad(sudut), 0.035)

func _animasi_teks_info() -> void:
	if is_instance_valid(_tween_info):
		_tween_info.kill()
	label_judul.modulate.a = 0.25
	label_ket.modulate.a = 0.25
	_tween_info = create_tween().set_parallel(true)
	_tween_info.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween_info.tween_property(label_judul, "modulate:a", 1.0, 0.13)
	_tween_info.tween_property(label_ket, "modulate:a", 1.0, 0.13)

func _style_tombol_tuduh(warna_latar: Color, warna_bingkai: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = warna_latar
	style.set_border_width_all(2)
	style.border_color = warna_bingkai
	style.set_corner_radius_all(5)
	return style

func _ajukan_tuduhan(id_t: String, nama_t: String) -> void:
	if GameManager.kasus_selesai:
		return
	var bintang_tersisa: int = int(GameManager.bintang_tkp_per_level.get(str(GameManager.level_aktif), 0))
	if bintang_tersisa <= 0:
		label_judul.text = "Bintang TKP Habis"
		label_ket.text = "Kembali ke lobi, lalu cari barang bukti di TKP untuk mendapatkan bintang sebelum menuduh."
		_perbarui_dakwaan()
		return

	var data_penjara: Dictionary = GameManager.kasus_data.get("penjara", {})
	var pelaku: String = str(data_penjara.get("pelaku", "lestari"))
	var min_p: int = int(data_penjara.get("minimal_petunjuk", 3))
	var jumlah: int = GameManager.hitung_petunjuk_penentu()

	if id_t == pelaku:
		if jumlah < min_p:
			label_judul.text = "Bukti Belum Cukup"
			label_ket.text = str(data_penjara.get("pesan_kurang_bukti", "Bukti belum cukup untuk dakwaan."))
			_animasi_teks_info()
			return
		GameManager.case_stage = "ACCUSED"
		GameManager.simpan()
		_mulai_pengakuan(data_penjara)
		return

	bintang_tersisa = GameManager.kurangi_bintang_tkp()
	_perbarui_dakwaan()
	if kartu_tersangka.has(id_t):
		_getar_kartu(kartu_tersangka[id_t])
	label_judul.text = "Tuduhan Salah!"
	if bintang_tersisa > 0:
		label_ket.text = "Itu bukan dia. Satu bintang TKP hilang. Bintang tersisa: %d/3. Periksa lagi bukti dan catatan interogasi." % bintang_tersisa
	else:
		label_ket.text = "Itu bukan dia. Bintang TKP habis. Kembali ke lobi dan cari barang bukti di TKP untuk mendapatkan bintang sebelum menuduh lagi."
	_animasi_teks_info()

func _mulai_pengakuan(data_penjara: Dictionary) -> void:
	for btn in tombol_tuduh:
		btn.disabled = true
	$BtnKembali.disabled = true
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(kotak_tuduh, "modulate:a", 0.0, 0.18)
	tw.tween_callback(func() -> void:
		kotak_tuduh.visible = false
	)
	daftar_pengakuan = data_penjara.get("pengakuan", [])
	langkah_pengakuan = 0
	btn_lanjut_pengakuan.visible = true
	btn_lanjut_pengakuan.modulate.a = 0.0
	var tw_btn := create_tween()
	tw_btn.tween_property(btn_lanjut_pengakuan, "modulate:a", 1.0, 0.20)
	label_judul.text = "Detektif"
	label_ket.text = "Dia mengaku. Kasus ini tertutup."
	_tampilkan_langkah_pengakuan()

func _tampilkan_langkah_pengakuan() -> void:
	if langkah_pengakuan >= daftar_pengakuan.size():
		var bintang_akhir: int = GameManager.selesaikan_kasus_akhir()
		if GameManager.memenuhi_syarat_ending():
			GameManager.set_resume_scene("res://scenes/ending.tscn")
			GameManager.pindah_scene_halus("res://scenes/ending.tscn", 0.30, 0.30)
			return
		var hasil := preload("res://scenes/hasil.tscn").instantiate()
		add_child(hasil)
		var alasan_ending := ""
		var tampilkan_bintang := false
		var tampilkan_ulangi := true
		if GameManager.level_aktif == 3:
			tampilkan_bintang = true
			tampilkan_ulangi = false
			alasan_ending = "Untuk membuka ending dan menerima penghargaan, raih minimal 2 bintang di TKP terakhir."
		hasil.tampil(bintang_akhir, "Kasus Terpecahkan!", tampilkan_bintang, alasan_ending, tampilkan_ulangi)
		return
	var nama_pelaku: String = "Tersangka"
	for t in GameManager.kasus_data.get("tersangka", []):
		if t is Dictionary and str(t.get("id", "")) == str(GameManager.kasus_data.get("penjara", {}).get("pelaku", "")):
			nama_pelaku = str(t.get("nama", "Tersangka"))
			break
	label_judul.text = "Pengakuan %s (%d/%d)" % [nama_pelaku, langkah_pengakuan + 1, daftar_pengakuan.size()]
	label_ket.text = "Dia mengaku. Kasus ini tertutup.\n\n" + str(daftar_pengakuan[langkah_pengakuan])
	btn_lanjut_pengakuan.text = "Selesai & Lihat Hasil" if langkah_pengakuan == daftar_pengakuan.size() - 1 else "Lanjut"
	_animasi_teks_info()

func _on_lanjut_pengakuan() -> void:
	langkah_pengakuan += 1
	_tampilkan_langkah_pengakuan()
