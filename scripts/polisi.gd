extends "res://scripts/ruang_lokasi.gd"

@onready var daftar_polisi: VBoxContainer = $PanelAksi/Margin/VBox/DaftarPolisi
@onready var judul_aksi: Label = $PanelAksi/Margin/VBox/JudulAksi
@onready var label_judul: Label = $PanelInfo/Margin/VBox/Judul
@onready var label_ket: Label = $PanelInfo/Margin/VBox/Keterangan
@onready var btn_aksi_utama: Button = $PanelInfo/Margin/VBox/BtnAksiUtama
@onready var kotak_pilihan_tkp: HBoxContainer = $PanelInfo/Margin/VBox/KotakPilihanTKP
@onready var btn_langsung_tkp: Button = $PanelInfo/Margin/VBox/KotakPilihanTKP/BtnLangsungTKP
@onready var btn_nanti_dulu: Button = $PanelInfo/Margin/VBox/KotakPilihanTKP/BtnNantiDulu
@onready var btn_kembali: Button = $BtnKembali
@onready var potret_pembicara: TextureRect = $Karakter

var mode_briefing: bool = false
var indeks_pembuka: int = 0
var baris_pembuka: Array = []
var _kode_pembicara_aktif: String = ""
var _potret_left: float = 0.0
var _potret_right: float = 0.0
var _tween_briefing: Tween

func _ready() -> void:
	super._ready()
	AudioManager.play_music("lobby") # TODO: ganti ke musik khusus ruang polisi nanti
	_potret_left = potret_pembicara.offset_left
	_potret_right = potret_pembicara.offset_right
	btn_aksi_utama.pressed.connect(_on_btn_aksi_utama_pressed)
	btn_langsung_tkp.pressed.connect(_on_langsung_tkp_pressed)
	btn_nanti_dulu.pressed.connect(_on_nanti_dulu_pressed)
	AudioManager.set_button_sound(btn_langsung_tkp, "menu_button")
	AudioManager.set_button_sound(btn_nanti_dulu, "menu_button")
	kotak_pilihan_tkp.visible = false
	mode_briefing = not GameManager.pembuka_selesai \
		or (GameManager.case_stage == "NEW_CASE" and GameManager.bukti_list.is_empty() and not GameManager.kasus_selesai)
	if mode_briefing:
		btn_kembali.visible = false
		_muat_briefing()
		if GameManager.pembuka_selesai:
			_tampilkan_briefing_selesai()
		else:
			_mulai_pembuka()
	else:
		label_judul.text = "Kantor Polisi — Inspektur Hendra"
		if GameManager.case_stage == "POLICE_DONE":
			label_ket.text = "Kronologinya sudah rapi. Kita bisa ke Penjara sekarang."
		else:
			label_ket.text = "Kronologi harus runtut. Tarik semua keterangan yang sudah kamu dapat, lalu susun di papan ini."
		_muat_topik_polisi()

func _muat_briefing() -> void:
	judul_aksi.text = "Briefing Kasus — " + str(GameManager.kasus_data.get("judul", "Kasus"))
	bersihkan_anak(daftar_polisi)
	_tambah_label_briefing("Daftar Tersangka", 18, Color(0.247, 0.663, 0.627))
	for tersangka in GameManager.kasus_data.get("tersangka", []):
		if tersangka is Dictionary:
			var nama: String = str(tersangka.get("nama", "Tersangka"))
			var peran: String = str(tersangka.get("peran", ""))
			_tambah_label_briefing("• %s — %s" % [nama, peran], 15, Color(0.91, 0.863, 0.784))
	_tambah_label_briefing("Misi Penyelidikan", 18, Color(0.247, 0.663, 0.627))
	var daftar_misi: Array[String] = [
		"1. Cari barang bukti di TKP.",
		"2. Identifikasi barang bukti di Lab Forensik.",
		"3. Interogasi tersangka setelah hasil lab diperoleh.",
		"4. Tentukan pelaku berdasarkan bukti dan keterangan.",
	]
	for misi in daftar_misi:
		_tambah_label_briefing(misi, 14, Color(0.91, 0.863, 0.784))

func _tambah_label_briefing(teks: String, ukuran: int, warna: Color) -> void:
	var label := Label.new()
	label.text = teks
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", ukuran)
	label.add_theme_color_override("font_color", warna)
	daftar_polisi.add_child(label)

func _mulai_pembuka() -> void:
	baris_pembuka = GameManager.kasus_data.get("pembuka", [])
	indeks_pembuka = 0
	if baris_pembuka.is_empty():
		GameManager.pembuka_selesai = true
		GameManager.simpan()
		_tampilkan_briefing_selesai()
		return
	_tampilkan_baris_pembuka()

func _tampilkan_baris_pembuka() -> void:
	if indeks_pembuka >= baris_pembuka.size():
		GameManager.pembuka_selesai = true
		GameManager.simpan()
		_tampilkan_briefing_selesai()
		return
	var baris: Dictionary = baris_pembuka[indeks_pembuka]
	var kode: String = str(baris.get("kode", "polisi"))
	label_judul.text = str(baris.get("pembicara", ""))
	label_ket.text = str(baris.get("teks", ""))
	var path_potret: String = str(baris.get("potret", ""))
	if path_potret.is_empty():
		path_potret = "res://assets/characters/%s_default.png" % kode
	_animasi_ganti_pembicara(kode, path_potret)
	btn_aksi_utama.visible = true
	kotak_pilihan_tkp.visible = false
	btn_aksi_utama.text = "Lanjut"

func _tampilkan_briefing_selesai() -> void:
	label_judul.text = "Briefing Kasus"
	label_ket.text = "Tersangka dan daftar misi ada di panel. Setelah siap, mulai penyelidikan di TKP."
	btn_aksi_utama.visible = false
	kotak_pilihan_tkp.visible = true
	kotak_pilihan_tkp.modulate.a = 0.0
	btn_langsung_tkp.disabled = false
	btn_nanti_dulu.disabled = false
	var tw := create_tween()
	tw.tween_property(kotak_pilihan_tkp, "modulate:a", 1.0, 0.22) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_animasi_ganti_pembicara("polisi", "res://assets/characters/polisi_default.png")

func _geser_potret(delta_x: float) -> void:
	potret_pembicara.offset_left = _potret_left + delta_x
	potret_pembicara.offset_right = _potret_right + delta_x

func _animasi_ganti_pembicara(kode: String, path_potret: String) -> void:
	var ganti_karakter := kode != _kode_pembicara_aktif
	_kode_pembicara_aktif = kode
	if is_instance_valid(_tween_briefing):
		_tween_briefing.kill()
	label_judul.modulate.a = 0.25
	label_ket.modulate.a = 0.25
	_tween_briefing = create_tween().set_parallel(true)
	_tween_briefing.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween_briefing.tween_property(label_judul, "modulate:a", 1.0, 0.12)
	_tween_briefing.tween_property(label_ket, "modulate:a", 1.0, 0.12)
	if ganti_karakter and ResourceLoader.exists(path_potret):
		potret_pembicara.texture = load(path_potret)
		_geser_potret(24.0)
		potret_pembicara.modulate.a = 0.0
		_tween_briefing.tween_method(_geser_potret, 24.0, 0.0, 0.16)
		_tween_briefing.tween_property(potret_pembicara, "modulate:a", 1.0, 0.14)
	elif ResourceLoader.exists(path_potret):
		potret_pembicara.texture = load(path_potret)

func _on_btn_aksi_utama_pressed() -> void:
	if not GameManager.pembuka_selesai:
		indeks_pembuka += 1
		_tampilkan_baris_pembuka()

func _on_langsung_tkp_pressed() -> void:
	var scene_tkp: String = GameManager.get_scene_tkp(GameManager.level_aktif)
	if scene_tkp.is_empty() or not ResourceLoader.exists(scene_tkp):
		label_judul.text = "TKP Belum Tersedia"
		label_ket.text = "Lokasi penyelidikan untuk kasus ini belum tersedia."
		return
	btn_langsung_tkp.disabled = true
	btn_nanti_dulu.disabled = true
	GameManager.mode_hasil_penyelidikan = false
	GameManager.set_resume_scene(scene_tkp)
	GameManager.pindah_scene_halus(scene_tkp)

func _on_nanti_dulu_pressed() -> void:
	btn_langsung_tkp.disabled = true
	btn_nanti_dulu.disabled = true
	GameManager.mode_hasil_penyelidikan = false
	GameManager.set_resume_scene("res://scenes/hub.tscn")
	GameManager.pindah_scene_halus("res://scenes/hub.tscn")

func _muat_topik_polisi() -> void:
	bersihkan_anak(daftar_polisi)
	var daftar: Array = GameManager.kasus_data.get("petunjuk_polisi", [])
	for item in daftar:
		if not (item is Dictionary):
			continue
		var id_p: String = str(item.get("id", ""))
		var judul_p: String = str(item.get("judul", id_p))
		var syarat: String = str(item.get("syarat", ""))
		var sudah: bool = GameManager.punya_petunjuk(id_p)
		var siap: bool = GameManager.punya_petunjuk(syarat)

		var tag: String = "[Terbuka] " if sudah else ("[Siap] " if siap else "[Butuh Hasil Lab] ")
		var btn: Button = buat_tombol(tag + judul_p, _pilih_topik.bind(item), true)
		if sudah:
			btn.modulate = Color(0.75, 0.95, 0.85)
		elif siap:
			btn.modulate = Color(0.35, 0.95, 0.88)
		else:
			btn.modulate = Color(0.75, 0.75, 0.75)
		daftar_polisi.add_child(btn)

	var btn_ringkasan: Button = buat_tombol("Lihat Catatan Semua Petunjuk (%d)" % GameManager.petunjuk.size(), _tampilkan_ringkasan, true)
	daftar_polisi.add_child(btn_ringkasan)

func _pilih_topik(item: Dictionary) -> void:
	var id_p: String = str(item.get("id", ""))
	var judul_p: String = str(item.get("judul", id_p))
	var syarat: String = str(item.get("syarat", ""))
	if not GameManager.punya_petunjuk(syarat):
		label_judul.text = judul_p + " (Terkunci)"
		label_ket.text = str(item.get("teks_terkunci", "Periksa bukti di Lab Forensik terlebih dahulu."))
		return
	var hasil_p: String = str(item.get("hasil", ""))
	GameManager.buka_petunjuk(id_p, hasil_p)
	GameManager.perbarui_case_stage()
	label_judul.text = "Petunjuk Polisi: " + judul_p
	label_ket.text = "Inspektur Hendra: \"%s\"\n\n[Petunjuk Terbuka]" % hasil_p
	_muat_topik_polisi()

func _tampilkan_ringkasan() -> void:
	label_judul.text = "Catatan Petunjuk Investigasi"
	if GameManager.petunjuk.is_empty():
		label_ket.text = "Belum ada petunjuk yang terbuka. Kumpulkan bukti di TKP %s dan periksa di Lab Forensik." % GameManager.get_lokasi_nama().capitalize()
		return
	var baris: PackedStringArray = PackedStringArray()
	for k in GameManager.petunjuk:
		baris.append("• %s" % str(GameManager.petunjuk[k]))
	label_ket.text = "\n".join(baris)
