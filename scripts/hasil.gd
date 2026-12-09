extends Control

func _ready() -> void:
	GameManager.set_resume_scene("res://scenes/hub.tscn")
	$Kotak/BtnUlangi.pressed.connect(_on_ulangi)
	$Kotak/BtnLanjut.pressed.connect(_on_lanjut)
	AudioManager.set_button_sound($Kotak/BtnUlangi, "menu_button")
	AudioManager.set_button_sound($Kotak/BtnLanjut, "menu_button")
	$Kotak.pivot_offset = $Kotak.size * 0.5
	$Kotak.modulate.a = 0.0
	$Kotak.scale = Vector2(0.92, 0.92)
	var tw := create_tween().set_parallel(true)
	tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property($Kotak, "modulate:a", 1.0, 0.20)
	tw.tween_property($Kotak, "scale", Vector2.ONE, 0.22)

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
		GameManager.pindah_scene_halus("res://scenes/ending.tscn", 0.28, 0.28)
		return
	if GameManager.mulai_kasus_berikutnya():
		GameManager.pindah_scene_halus("res://scenes/polisi.tscn", 0.26, 0.24)
		return
	GameManager.mode_hasil_penyelidikan = false
	GameManager.mode_pemulihan_tkp = false
	GameManager.simpan()
	GameManager.pindah_scene_halus("res://scenes/hub.tscn", 0.26, 0.24)
