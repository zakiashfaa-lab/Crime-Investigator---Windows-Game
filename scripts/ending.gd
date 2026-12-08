extends Control

const HADIAH := {
	"badge": {
		"nama": "Lencana Kehormatan",
		"tekstur": preload("res://assets/ui/rewards/badge.png"),
	},
	"trophy": {
		"nama": "Piala Penyelidikan",
		"tekstur": preload("res://assets/ui/rewards/piala.png"),
	},
}

@onready var panel_hadiah: PanelContainer = $PanelHadiah
@onready var daftar_hadiah: HBoxContainer = $PanelHadiah/Margin/VBox/DaftarHadiah
@onready var label_bintang: Label = $BintangAkhir
@onready var nama_pembicara: Label = $PanelDialog/Margin/VBox/NamaPembicara
@onready var teks_dialog: Label = $PanelDialog/Margin/VBox/TeksDialog
@onready var tombol_lanjut: Button = $PanelDialog/Margin/VBox/BtnLanjut

var baris_dialog: Array[Dictionary] = []
var indeks_dialog: int = 0
var hadiah_ditampilkan: Array[String] = []

func _ready() -> void:
	get_tree().paused = false
	if not GameManager.memenuhi_syarat_ending():
		GameManager.set_resume_scene("res://scenes/hub.tscn")
		get_tree().change_scene_to_file("res://scenes/hub.tscn")
		return

	GameManager.set_resume_scene("res://scenes/ending.tscn")
	AudioManager.play_music("lobby")
	tombol_lanjut.pressed.connect(_on_tombol_lanjut)
	AudioManager.set_button_sound(tombol_lanjut, "menu_button")
	daftar_hadiah.alignment = BoxContainer.ALIGNMENT_CENTER
	panel_hadiah.visible = false
	var bintang_akhir := int(GameManager.bintang_tkp_per_level.get("3", 0))
	label_bintang.text = "Kasus terakhir: " + "★".repeat(bintang_akhir) + "☆".repeat(3 - bintang_akhir)
	_siapkan_dialog()
	_tampilkan_dialog()

func _siapkan_dialog() -> void:
	baris_dialog = [
		{
			"teks": "Kasus terakhir akhirnya tuntas. Berkat ketelitianmu, kita berhasil menyusun kejadian dengan jelas.",
		},
		{
			"teks": "Atas nama kepolisian, saya menyerahkan lencana kehormatan ini. Kamu layak menerimanya.",
			"hadiah": "badge",
		},
	]
	if int(GameManager.bintang_tkp_per_level.get("3", 0)) >= 3:
		baris_dialog.append({
			"teks": "Kamu juga meraih tiga bintang di TKP. Piala penyelidikan ini sebagai penghargaan atas hasil kerjamu yang luar biasa.",
			"hadiah": "trophy",
		})
	baris_dialog.append({
		"teks": "Selamat, Detektif. Seluruh rangkaian kasus telah selesai. Terima kasih sudah membantu kami.",
	})

func _tampilkan_dialog() -> void:
	var baris: Dictionary = baris_dialog[indeks_dialog]
	nama_pembicara.text = "Inspektur Hendra"
	teks_dialog.text = str(baris.get("teks", ""))
	var id_hadiah: String = str(baris.get("hadiah", ""))
	if not id_hadiah.is_empty():
		_tampilkan_hadiah(id_hadiah)
	tombol_lanjut.text = "Kembali ke Lobi" \
		if indeks_dialog == baris_dialog.size() - 1 else "Lanjut"

func _tampilkan_hadiah(id: String) -> void:
	if id in hadiah_ditampilkan:
		return
	var data: Dictionary = HADIAH.get(id, {})
	if data.is_empty():
		push_error("Data hadiah tidak ditemukan: " + id)
		return
	var tekstur := data.get("tekstur") as Texture2D
	if tekstur == null:
		push_error("Aset hadiah gagal dimuat untuk: " + id)
		return

	var kartu := VBoxContainer.new()
	kartu.custom_minimum_size = Vector2(158, 220)
	kartu.add_theme_constant_override("separation", 6)
	var gambar := TextureRect.new()
	gambar.custom_minimum_size = Vector2(150, 170)
	gambar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gambar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gambar.texture = tekstur
	gambar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kartu.add_child(gambar)
	var nama := Label.new()
	nama.text = str(data.get("nama", id))
	nama.custom_minimum_size = Vector2(150, 0)
	nama.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nama.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nama.add_theme_font_size_override("font_size", 15)
	nama.add_theme_color_override("font_color", Color(0.91, 0.863, 0.784))
	nama.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kartu.add_child(nama)
	daftar_hadiah.add_child(kartu)
	hadiah_ditampilkan.append(id)
	panel_hadiah.visible = true

func _on_tombol_lanjut() -> void:
	if indeks_dialog >= baris_dialog.size() - 1:
		GameManager.ending_selesai = true
		GameManager.set_resume_scene("res://scenes/hub.tscn")
		get_tree().change_scene_to_file("res://scenes/hub.tscn")
		return
	indeks_dialog += 1
	_tampilkan_dialog()
