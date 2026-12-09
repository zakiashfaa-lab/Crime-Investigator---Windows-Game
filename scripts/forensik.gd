extends "res://scripts/ruang_lokasi.gd"

@onready var daftar_lab: VBoxContainer = $PanelAksi/Margin/VBox/Scroll/DaftarLab
@onready var label_timer: Label = $PanelInfo/Margin/VBox/BarInfo/LabelTimer
@onready var label_judul: Label = $PanelInfo/Margin/VBox/BarInfo/Judul
@onready var label_ket: Label = $PanelInfo/Margin/VBox/Keterangan

var analisis_berjalan: Dictionary = {}
var _tween_dialog: Tween

func _ready() -> void:
	super._ready()
	AudioManager.play_music("lobby") # TODO: ganti ke musik khusus forensik nanti
	label_timer.visible = false
	_perbarui_dialog_lab()
	_muat_daftar_bukti()

func _process(_delta: float) -> void:
	_perbarui_timer_analisis()

func _perbarui_dialog_lab() -> void:
	var jumlah: int = GameManager.bukti_diproses.size()
	var daftar: Array = GameManager.kasus_data.get("bukti", [])
	var total: int = daftar.size()
	var kalimat: String
	if total == 0 or GameManager.bukti_list.size() < total:
		kalimat = "Barang bukti baru bisa diperiksa setelah semua temuan TKP selesai dicatat."
	elif jumlah == 0:
		kalimat = "Sidik jari butuh waktu. Pilih yang paling penting dulu, saya mulai dari sana."
	elif jumlah < total:
		kalimat = "Sudah ada hasil. Masih ada yang belum saya cek. Pilih barang berikutnya kalau mau."
	else:
		kalimat = "Semua barang sudah saya periksa. Laporannya saya taruh di meja, bawa ke ruang interogasi."
	label_judul.text = "dr. Sari"
	label_ket.text = kalimat

func _muat_daftar_bukti() -> void:
	bersihkan_anak(daftar_lab)
	var daftar: Array = GameManager.kasus_data.get("bukti", [])
	if daftar.is_empty() or GameManager.bukti_list.size() < daftar.size():
		return
	for item in daftar:
		if not (item is Dictionary):
			continue
		var id_b: String = str(item.get("id", ""))
		var nama_b: String = str(item.get("nama", id_b))
		var aksi_b: String = str(item.get("aksi_lab", "Periksa"))
		var diproses: bool = id_b in GameManager.bukti_diproses
		var sedang_diproses: bool = analisis_berjalan.has(id_b)

		var status: String = "[Hasil] " if diproses else ("[Menganalisis] " if sedang_diproses else "")
		var aksi: String = "Lihat Hasil" if diproses else ("Tunggu..." if sedang_diproses else aksi_b)
		var btn: Button = buat_tombol(
			"%s%s — %s" % [status, nama_b, aksi],
			_periksa_bukti.bind(id_b),
			not sedang_diproses
		)
		if diproses:
			btn.modulate = Color(0.75, 0.95, 0.85)
		elif sedang_diproses:
			btn.modulate = Color(0.75, 0.75, 0.75)
		else:
			btn.modulate = Color(0.35, 0.95, 0.88)
		daftar_lab.add_child(btn)

func _periksa_bukti(id_bukti: String) -> void:
	if analisis_berjalan.has(id_bukti):
		return
	var nama_bukti := id_bukti
	for item in GameManager.kasus_data.get("bukti", []):
		if item is Dictionary and str(item.get("id", "")) == id_bukti:
			nama_bukti = str(item.get("nama", id_bukti))
			break

	var data: Dictionary
	if id_bukti in GameManager.bukti_diproses:
		data = GameManager.proses_bukti_lab(id_bukti)
	else:
		analisis_berjalan[id_bukti] = Time.get_ticks_msec() + 3000
		_perbarui_timer_analisis()
		_muat_daftar_bukti()
		label_judul.text = "Analisis Dimulai"
		label_ket.text = "dr. Sari mulai menganalisis %s. Hasil tersedia dalam 3 detik." % nama_bukti
		_animasi_teks_dialog()
		await get_tree().create_timer(3.0).timeout
		if not is_instance_valid(self) or not is_inside_tree():
			return
		data = GameManager.proses_bukti_lab(id_bukti)
		analisis_berjalan.erase(id_bukti)
		_perbarui_timer_analisis()

	if data.is_empty():
		label_judul.text = "Analisis Gagal"
		label_ket.text = "Barang bukti ini belum tercatat dari TKP."
		_muat_daftar_bukti()
		return
	var nama_b: String = str(data.get("nama", id_bukti))
	var hasil_b: String = str(data.get("hasil", ""))
	var p_teks: String = str(data.get("petunjuk_teks", ""))
	label_judul.text = "Hasil Analisis — %s" % nama_b
	label_ket.text = "%s\n\n[Catatan] %s" % [hasil_b, p_teks]
	_animasi_teks_dialog()
	_muat_daftar_bukti()

func _animasi_teks_dialog() -> void:
	if is_instance_valid(_tween_dialog):
		_tween_dialog.kill()
	label_judul.modulate.a = 0.25
	label_ket.modulate.a = 0.25
	_tween_dialog = create_tween().set_parallel(true)
	_tween_dialog.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween_dialog.tween_property(label_judul, "modulate:a", 1.0, 0.13)
	_tween_dialog.tween_property(label_ket, "modulate:a", 1.0, 0.13)

func _perbarui_timer_analisis() -> void:
	if analisis_berjalan.is_empty():
		label_timer.visible = false
		return
	var waktu_terdekat_ms: int = 0
	var sekarang_ms: int = Time.get_ticks_msec()
	for waktu_selesai in analisis_berjalan.values():
		var sisa_ms: int = maxi(int(waktu_selesai) - sekarang_ms, 0)
		if waktu_terdekat_ms == 0 or sisa_ms < waktu_terdekat_ms:
			waktu_terdekat_ms = sisa_ms
	var detik_sisa: int = ceili(float(waktu_terdekat_ms) / 1000.0)
	label_timer.text = "%d aktif — berikutnya %d detik" % [
		analisis_berjalan.size(),
		detik_sisa,
	]
	label_timer.visible = true
