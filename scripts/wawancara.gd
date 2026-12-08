extends "res://scripts/ruang_lokasi.gd"

@onready var bar_tersangka: HBoxContainer = $BarTersangka
@onready var panel_aksi: PanelContainer = $PanelAksi
@onready var judul_aksi: Label = $PanelAksi/Margin/VBox/JudulAksi
@onready var daftar_topik: VBoxContainer = $PanelAksi/Margin/VBox/Scroll/DaftarTopik
@onready var potret_tersangka: TextureRect = $Tersangka
@onready var badge_tersangka: PanelContainer = $BadgeTersangka
@onready var label_badge: Label = $BadgeTersangka/Margin/LabelBadge
@onready var label_judul: Label = $PanelInfo/Margin/VBox/Judul
@onready var label_ket: Label = $PanelInfo/Margin/VBox/Keterangan
@onready var btn_lanjut: Button = $PanelInfo/Margin/VBox/BtnLanjut

var id_aktif: String = "budi"
var tombol_tab: Dictionary = {}
var topik_terbuka: Dictionary = {}
var tahap_dialog: String = "salam"
var topik_aktif: Dictionary = {}
var tween_topik: Tween

func _ready() -> void:
	super._ready()
	AudioManager.play_music("tension")
	panel_aksi.visible = false
	_bangun_tab_tersangka()
	btn_lanjut.pressed.connect(_lanjut_dialog)
	AudioManager.set_button_sound(btn_lanjut, "menu_button")
	var tersangka: Array = GameManager.kasus_data.get("tersangka", [])
	var id_default := "budi"
	if not tersangka.is_empty() and tersangka[0] is Dictionary:
		id_default = str(tersangka[0].get("id", id_default))
	var terakhir: String = str(
		GameManager.tersangka_interogasi_terakhir.get(str(GameManager.level_aktif), id_default)
	)
	if _cari_tersangka(terakhir).is_empty():
		terakhir = id_default
	_pilih_tersangka(terakhir)

func _bangun_tab_tersangka() -> void:
	bersihkan_anak(bar_tersangka)
	tombol_tab.clear()
	var daftar: Array = GameManager.kasus_data.get("tersangka", [])
	for item in daftar:
		if not (item is Dictionary):
			continue
		var id_t: String = str(item.get("id", ""))
		var nama_t: String = str(item.get("nama", id_t))
		var peran_t: String = str(item.get("peran", ""))
		var btn := Button.new()
		btn.text = "%s (%s)" % [nama_t, peran_t]
		btn.custom_minimum_size = Vector2(210, 40)
		AudioManager.register_button(btn)
		btn.pressed.connect(_pilih_tersangka.bind(id_t))
		bar_tersangka.add_child(btn)
		tombol_tab[id_t] = btn

func _cari_tersangka(id_t: String) -> Dictionary:
	var daftar: Array = GameManager.kasus_data.get("tersangka", [])
	for item in daftar:
		if item is Dictionary and str(item.get("id", "")) == id_t:
			return item
	return {}

func _teks_dialog(data: Dictionary, field: String, konteks: String, fallback: String) -> String:
	var teks: String = str(data.get(field, "")).strip_edges()
	if teks.is_empty():
		push_error("Teks dialog '%s' kosong untuk %s." % [field, konteks])
		return fallback
	return teks

func _id_topik(topik: Dictionary) -> String:
	var id_topik: String = str(topik.get("id", "")).strip_edges()
	return id_topik if not id_topik.is_empty() else str(topik.get("label", "")).strip_edges()

func _bukti_topik(topik: Dictionary) -> String:
	var id_bukti: String = str(topik.get("syarat_bukti", ""))
	if not id_bukti.is_empty():
		return id_bukti
	var syarat: String = str(topik.get("syarat", ""))
	if syarat.is_empty():
		return ""
	for item in GameManager.kasus_data.get("bukti", []):
		if item is Dictionary and str(item.get("petunjuk_id", "")) == syarat:
			return str(item.get("id", ""))
	return ""

func _topik_berkaitan_bukti(topik: Dictionary) -> bool:
	return not _bukti_topik(topik).is_empty()

func _catatan_tersangka(id_t: String) -> Array:
	var kunci: String = "%d:%s" % [GameManager.level_aktif, id_t]
	var catatan = GameManager.catatan_interogasi.get(kunci, [])
	return catatan if catatan is Array else []

func _topik_sudah_ditanyakan(id_t: String, id_topik: String) -> bool:
	for catatan in _catatan_tersangka(id_t):
		if catatan is Dictionary and str(catatan.get("id", "")) == id_topik:
			return true
	return false

func _catat_topik(id_t: String, topik: Dictionary, jawaban: String) -> void:
	var id_topik: String = _id_topik(topik)
	if _topik_sudah_ditanyakan(id_t, id_topik):
		return
	var catatan: Array = _catatan_tersangka(id_t)
	catatan.append({
		"id": id_topik,
		"pertanyaan": str(topik.get("label", "")),
		"jawaban": jawaban,
	})
	var kunci: String = "%d:%s" % [GameManager.level_aktif, id_t]
	GameManager.catatan_interogasi[kunci] = catatan
	GameManager.simpan()

func _semua_topik_sudah_ditanyakan(id_t: String) -> bool:
	var data: Dictionary = _cari_tersangka(id_t)
	var topik_list: Array = data.get("topik", [])
	if topik_list.is_empty():
		return false
	for topik in topik_list:
		if not (topik is Dictionary) or str(topik.get("efek", "")) == "tuduh_salah":
			continue
		if not _topik_tersedia(topik):
			continue
		if not _topik_sudah_ditanyakan(id_t, _id_topik(topik)):
			return false
	return true

func _topik_dapat_dibuka(topik: Dictionary) -> bool:
	var syarat_petunjuk: String = str(topik.get("syarat", ""))
	var syarat_bukti: String = _bukti_topik(topik)
	var syarat_tersangka: String = str(topik.get("syarat_tersangka", ""))
	var bersyarat: bool = not syarat_petunjuk.is_empty() \
		or not syarat_bukti.is_empty() \
		or not syarat_tersangka.is_empty()
	if not bersyarat:
		return true

	if not syarat_petunjuk.is_empty() and not GameManager.punya_petunjuk(syarat_petunjuk):
		return false
	if not syarat_bukti.is_empty() \
			and (not (syarat_bukti in GameManager.bukti_list) \
			or not (syarat_bukti in GameManager.bukti_diproses)):
		return false
	if not syarat_tersangka.is_empty() \
			and not (syarat_tersangka in GameManager.tersangka_diwawancarai):
		return false
	return true

func _topik_tersedia(topik: Dictionary) -> bool:
	var id_topik: String = _id_topik(topik)
	var kunci: String = "%d:%s:%s" % [GameManager.level_aktif, id_aktif, id_topik]
	if bool(topik_terbuka.get(kunci, false)):
		return true
	if not _topik_dapat_dibuka(topik):
		return false
	topik_terbuka[kunci] = true
	return true

func _pilih_tersangka(id_t: String) -> void:
	id_aktif = id_t
	GameManager.tersangka_interogasi_terakhir[str(GameManager.level_aktif)] = id_t
	GameManager.simpan()
	_hilangkan_panel_topik()
	for key in tombol_tab:
		var k: String = str(key)
		var btn: Button = tombol_tab[k]
		btn.modulate = Color(0.25, 0.9, 0.8) if k == id_aktif else Color(0.85, 0.85, 0.85)

	var data: Dictionary = _cari_tersangka(id_aktif)
	var nama_t: String = str(data.get("nama", id_aktif))
	var peran_t: String = str(data.get("peran", ""))
	var path_potret: String = str(data.get("potret", ""))
	if not path_potret.is_empty() and ResourceLoader.exists(path_potret):
		potret_tersangka.texture = load(path_potret)
		potret_tersangka.visible = true
		badge_tersangka.visible = false
	else:
		potret_tersangka.visible = false
		badge_tersangka.visible = true
		label_badge.text = "%s\n(%s)" % [nama_t, peran_t]

	label_judul.text = "%s — %s" % [nama_t, peran_t]
	label_ket.text = _teks_dialog(
		data,
		"salam",
		nama_t,
		"Percakapan belum tersedia. Silakan pilih tersangka lain."
	)
	tahap_dialog = "salam"
	topik_aktif.clear()
	btn_lanjut.text = "Lanjut"
	btn_lanjut.visible = true
	_muat_topik()
	if _semua_topik_sudah_ditanyakan(id_aktif):
		GameManager.tandai_tersangka_diwawancarai(id_aktif)
		_tampilkan_catatan_tersangka(id_aktif)

func _muat_topik() -> void:
	bersihkan_anak(daftar_topik)
	var data: Dictionary = _cari_tersangka(id_aktif)
	var topik_list: Array = data.get("topik", [])

	for t in topik_list:
		if not (t is Dictionary):
			continue
		var label_t: String = str(t.get("label", ""))
		var efek: String = str(t.get("efek", ""))
		if label_t.strip_edges().is_empty():
			push_error("Topik interogasi '%s' tidak memiliki label." % str(t.get("id", "tanpa id")))
			continue
		if efek == "tuduh_salah":
			continue
		if not _topik_tersedia(t):
			continue

		var bersyarat: bool = not str(t.get("syarat", "")).is_empty() \
			or not str(t.get("syarat_bukti", "")).is_empty() \
			or not str(t.get("syarat_tersangka", "")).is_empty()
		if _topik_berkaitan_bukti(t) and _topik_sudah_ditanyakan(id_aktif, _id_topik(t)):
			continue
		var awalan: String = "🔓 " if bersyarat else ""
		daftar_topik.add_child(buat_tombol(awalan + label_t, _pilih_topik.bind(t)))
	if daftar_topik.get_child_count() == 0:
		var kosong := Label.new()
		kosong.text = "Belum ada topik terbuka. Temukan dan periksa barang bukti di Lab Forensik."
		kosong.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		daftar_topik.add_child(kosong)

func _lanjut_dialog() -> void:
	match tahap_dialog:
		"salam":
			label_judul.text = "Detektif"
			label_ket.text = "Saya ingin memahami apa yang terjadi. Ceritakan saja apa yang Anda ingat."
			tahap_dialog = "pengantar"
		"pengantar", "jawaban":
			_buka_panel_topik()
		"pertanyaan":
			_tampilkan_jawaban_topik()
		"jawaban_terakhir":
			_tampilkan_catatan_tersangka(id_aktif)

func _buka_panel_topik() -> void:
	tahap_dialog = "topik"
	judul_aksi.text = "Topik Interogasi"
	_muat_topik()
	btn_lanjut.visible = false
	panel_aksi.visible = true
	panel_aksi.pivot_offset = panel_aksi.size / 2.0
	panel_aksi.scale = Vector2(0.88, 0.88)
	panel_aksi.modulate.a = 0.0
	if is_instance_valid(tween_topik):
		tween_topik.kill()
	tween_topik = create_tween().set_parallel(true)
	tween_topik.tween_property(panel_aksi, "scale", Vector2.ONE, 0.24) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween_topik.tween_property(panel_aksi, "modulate:a", 1.0, 0.18)

func _hilangkan_panel_topik() -> void:
	if is_instance_valid(tween_topik):
		tween_topik.kill()
	panel_aksi.visible = false
	panel_aksi.scale = Vector2.ONE
	panel_aksi.modulate.a = 1.0
	btn_lanjut.visible = true

func _pilih_topik(topik: Dictionary) -> void:
	if not _topik_tersedia(topik):
		return
	if _topik_berkaitan_bukti(topik) and _topik_sudah_ditanyakan(id_aktif, _id_topik(topik)):
		return
	topik_aktif = topik
	_hilangkan_panel_topik()
	label_judul.text = "Detektif"
	label_ket.text = _teks_dialog(
		topik,
		"label",
		"%s/%s" % [id_aktif, str(topik.get("id", "tanpa id"))],
		"Pertanyaan untuk topik ini belum tersedia. Silakan pilih topik lain."
	)
	tahap_dialog = "pertanyaan"

func _tampilkan_jawaban_topik() -> void:
	if topik_aktif.is_empty():
		_buka_panel_topik()
		return
	var respon: String = str(topik_aktif.get("respon", "")).strip_edges()
	if respon.is_empty():
		push_error(
			"Jawaban topik '%s' untuk tersangka '%s' kosong."
			% [str(topik_aktif.get("id", "tanpa id")), id_aktif]
		)
		label_judul.text = "Interogasi"
		label_ket.text = "Jawaban untuk topik ini belum tersedia. Silakan pilih topik lain."
		tahap_dialog = "jawaban"
		return
	var efek: String = str(topik_aktif.get("efek", ""))
	var p_id: String = str(topik_aktif.get("buka_petunjuk", ""))
	var p_teks: String = str(topik_aktif.get("petunjuk_teks", ""))
	var pertama_kali: bool = not _topik_sudah_ditanyakan(id_aktif, _id_topik(topik_aktif))

	var tambahan: String = ""
	if pertama_kali:
		if not p_id.is_empty():
			GameManager.buka_petunjuk(p_id, p_teks)
			tambahan = "\n\n[Petunjuk Baru] %s" % p_teks

		if efek == "terdesak" and id_aktif == "lestari":
			GameManager.status_tersangka["lestari_terdesak"] = true
			GameManager.simpan()
			tambahan = "\n\n[Lestari mulai terdesak. Kamu dapat menuju Penjara untuk mengajukan dakwaan bila bukti cukup.]"
		elif efek == "curiga" and id_aktif == "lestari":
			var c: int = int(GameManager.status_tersangka.get("lestari_curiga", 0)) + 1
			GameManager.status_tersangka["lestari_curiga"] = c
			GameManager.simpan()
			tambahan = "\n\n[Kecurigaan terhadap Lestari meningkat.]"

	var data_tersangka: Dictionary = _cari_tersangka(id_aktif)
	label_judul.text = str(data_tersangka.get("nama", id_aktif))
	label_ket.text = respon + tambahan
	_catat_topik(id_aktif, topik_aktif, label_ket.text)
	if _semua_topik_sudah_ditanyakan(id_aktif):
		GameManager.tandai_tersangka_diwawancarai(id_aktif)
		btn_lanjut.text = "Lihat Hasil Interogasi"
		tahap_dialog = "jawaban_terakhir"
	else:
		tahap_dialog = "jawaban"

func _tampilkan_catatan_tersangka(id_t: String) -> void:
	var data: Dictionary = _cari_tersangka(id_t)
	var nama_t: String = str(data.get("nama", id_t))
	var peran_t: String = str(data.get("peran", ""))
	label_judul.text = "%s — Interogasi Selesai" % nama_t
	label_ket.text = "Semua pertanyaan untuk %s sudah dibahas. Berikut catatan hasil interogasi." % nama_t
	btn_lanjut.visible = false
	topik_aktif.clear()
	tahap_dialog = "selesai"
	potret_tersangka.visible = false
	badge_tersangka.visible = false
	panel_aksi.visible = true
	panel_aksi.scale = Vector2.ONE
	panel_aksi.modulate.a = 1.0
	judul_aksi.text = "Catatan Hasil Interogasi — %s (%s)" % [nama_t, peran_t]
	bersihkan_anak(daftar_topik)

	var tabel := GridContainer.new()
	tabel.columns = 2
	tabel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabel.add_theme_constant_override("h_separation", 12)
	tabel.add_theme_constant_override("v_separation", 10)
	daftar_topik.add_child(tabel)
	_tambah_sel_catatan(tabel, "Pertanyaan", true)
	_tambah_sel_catatan(tabel, "Jawaban", true)
	for catatan in _catatan_tersangka(id_t):
		if not catatan is Dictionary:
			continue
		_tambah_sel_catatan(tabel, str(catatan.get("pertanyaan", "")), false)
		_tambah_sel_catatan(tabel, str(catatan.get("jawaban", "")), false)

func _tambah_sel_catatan(tabel: GridContainer, teks: String, judul: bool) -> void:
	var label := Label.new()
	label.text = teks
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	label.add_theme_font_size_override("font_size", 15 if judul else 13)
	label.add_theme_color_override(
		"font_color",
		Color(0.247059, 0.662745, 0.627451, 1) if judul else Color(0.909804, 0.862745, 0.784314, 1)
	)
	tabel.add_child(label)
