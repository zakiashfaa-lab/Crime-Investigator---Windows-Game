extends Control

func _ready() -> void:
	get_tree().paused = false
	if get_tree().current_scene:
		GameManager.set_resume_scene(get_tree().current_scene.scene_file_path)
	$BtnKembali.pressed.connect(_on_kembali)

func _on_kembali() -> void:
	GameManager.pindah_scene_halus("res://scenes/hub.tscn", 0.24, 0.22)

func bersihkan_anak(wadah: Node) -> void:
	for anak in wadah.get_children():
		wadah.remove_child(anak)
		anak.queue_free()

func buat_tombol(teks: String, aksi: Callable, aktif: bool = true) -> Button:
	var btn := Button.new()
	btn.text = teks
	btn.custom_minimum_size = Vector2(0, 40)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btn.disabled = not aktif
	AudioManager.register_button(btn)
	btn.pressed.connect(aksi)
	return btn
