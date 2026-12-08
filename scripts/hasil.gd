extends Control

func _ready() -> void:
	GameManager.set_resume_scene("res://scenes/hub.tscn")
	$Kotak/BtnUlangi.pressed.connect(_on_ulangi)
	$Kotak/BtnLanjut.pressed.connect(_on_lanjut)
	AudioManager.set_button_sound($Kotak/BtnUlangi, "menu_button")
	AudioManager.set_button_sound($Kotak/BtnLanjut, "menu_button")

func tampil(
	bintang: int,
	pesan: String = "Kasus Selesai!",
	tampilkan_bintang: bool = true,
	keterangan: String = "",
	tampilkan_ulangi: bool = true
) -> void:
	$Kotak/Judul.text = pesan
	$Kotak/LabelBintang.text = "★".repeat(bintang) + "☆".repeat(3 - bintang)
	$Kotak/LabelBintang.visible = tampilkan_bintang
	$Kotak/Keterangan.text = keterangan
	$Kotak/Keterangan.visible = not keterangan.is_empty()
	$Kotak/BtnUlangi.visible = tampilkan_ulangi
	if GameManager.bisa_mulai_kasus_berikutnya():
		$Kotak/BtnLanjut.text = "Lanjut ke Kantor Polisi"
	else:
		$Kotak/BtnLanjut.text = "Kembali ke Lobi" if bintang <= 0 else "Lanjut ke Lobi"
	if GameManager.memenuhi_syarat_ending() and not GameManager.ending_selesai:
		$Kotak/BtnLanjut.text = "Lanjut ke Ending"

func _on_ulangi() -> void:
	get_tree().paused = false
	if GameManager.mode_pemulihan_tkp:
		GameManager.simpan()
	else:
		GameManager.reset_level()
	get_tree().reload_current_scene()

func _on_lanjut() -> void:
	get_tree().paused = false
	if GameManager.memenuhi_syarat_ending() and not GameManager.ending_selesai:
		GameManager.set_resume_scene("res://scenes/ending.tscn")
		get_tree().change_scene_to_file("res://scenes/ending.tscn")
		return
	if GameManager.mulai_kasus_berikutnya():
		get_tree().change_scene_to_file("res://scenes/polisi.tscn")
		return
	GameManager.mode_hasil_penyelidikan = false
	GameManager.mode_pemulihan_tkp = false
	GameManager.simpan()
	get_tree().change_scene_to_file("res://scenes/hub.tscn")
