extends Control

const SPLASH_IMAGE := "res://assets/ui/splash_screen.png"
const LOADING_IMAGE := "res://assets/ui/loading_screen.png"
const TITLE_IMAGE := "res://assets/ui/title_screen.png"
const MAIN_MENU_SCENE := "res://scenes/ui/title_screen.tscn"
const MIN_LOAD_TIME := 2.2

enum Stage { SPLASH, LOADING, TITLE, DONE }

@onready var slide_texture: TextureRect = $SlideTexture
@onready var loading_box: Control = $LoadingBox
@onready var label_status: Label = $LoadingBox/LoadingPanel/Margin/VBox/TopRow/LabelStatus
@onready var label_persen: Label = $LoadingBox/LoadingPanel/Margin/VBox/TopRow/LabelPersen
@onready var progress_bar: ProgressBar = $LoadingBox/LoadingPanel/Margin/VBox/ProgressBar
@onready var title_prompt: PanelContainer = $TitlePrompt
@onready var fade_overlay: ColorRect = $FadeOverlay

var _stage: Stage = Stage.SPLASH
var _tween_stage: Tween = null
var _tween_pulse: Tween = null
var _elapsed_load: float = 0.0
var _visual_percent: float = 0.0
var _load_requested: bool = false
var _load_finished: bool = false
var _transitioning_from_load: bool = false
var _packed_main_menu: PackedScene = null


func _ready() -> void:
	get_tree().paused = false
	fade_overlay.visible = true
	AudioManager.play_music("lobby")
	_mulai_splash()


func _process(delta: float) -> void:
	if _stage != Stage.LOADING or _transitioning_from_load:
		return

	_elapsed_load += delta
	var real_percent := 100.0
	if _load_requested and not _load_finished:
		var prog: Array = []
		var status := ResourceLoader.load_threaded_get_status(MAIN_MENU_SCENE, prog)
		if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			real_percent = float(prog[0]) * 100.0 if prog.size() > 0 else 50.0
		elif status == ResourceLoader.THREAD_LOAD_LOADED:
			real_percent = 100.0
			_load_finished = true
			var res := ResourceLoader.load_threaded_get(MAIN_MENU_SCENE)
			if res is PackedScene:
				_packed_main_menu = res
		else:
			real_percent = 100.0
			_load_finished = true

	var timed_percent := clampf((_elapsed_load / MIN_LOAD_TIME) * 100.0, 0.0, 100.0)
	var target_percent := minf(real_percent, timed_percent)
	_visual_percent = move_toward(_visual_percent, target_percent, delta * 120.0)
	_perbarui_tampilan_loading(_visual_percent)

	if _load_finished and _elapsed_load >= MIN_LOAD_TIME and _visual_percent >= 99.5:
		_transitioning_from_load = true
		_perbarui_tampilan_loading(100.0)
		_transisi_ke_title()


func _input(event: InputEvent) -> void:
	var pressed_input := false
	if event is InputEventMouseButton and event.pressed:
		pressed_input = true
	elif event is InputEventKey and event.pressed and not event.echo:
		pressed_input = true

	if not pressed_input:
		return

	if _stage == Stage.SPLASH:
		get_viewport().set_input_as_handled()
		_hentikan_tween_stage()
		_mulai_loading()
	elif _stage == Stage.TITLE:
		get_viewport().set_input_as_handled()
		_masuk_ke_main_menu()


func _mulai_splash() -> void:
	_stage = Stage.SPLASH
	loading_box.visible = false
	title_prompt.visible = false
	_pasang_gambar(SPLASH_IMAGE)
	fade_overlay.modulate.a = 1.0

	_hentikan_tween_stage()
	_tween_stage = create_tween()
	_tween_stage.tween_property(fade_overlay, "modulate:a", 0.0, 0.5)
	_tween_stage.tween_interval(1.5)
	_tween_stage.tween_property(fade_overlay, "modulate:a", 1.0, 0.45)
	_tween_stage.tween_callback(_mulai_loading)


func _mulai_loading() -> void:
	if _stage == Stage.LOADING:
		return
	_stage = Stage.LOADING
	_elapsed_load = 0.0
	_visual_percent = 0.0
	_load_finished = false
	_transitioning_from_load = false
	_packed_main_menu = null

	_pasang_gambar(LOADING_IMAGE)
	title_prompt.visible = false
	loading_box.visible = true
	_perbarui_tampilan_loading(0.0)

	var err := ResourceLoader.load_threaded_request(MAIN_MENU_SCENE)
	_load_requested = (err == OK)
	if not _load_requested:
		_load_finished = true

	_hentikan_tween_stage()
	fade_overlay.modulate.a = 1.0
	_tween_stage = create_tween()
	_tween_stage.tween_property(fade_overlay, "modulate:a", 0.0, 0.35)


func _transisi_ke_title() -> void:
	_hentikan_tween_stage()
	_tween_stage = create_tween()
	_tween_stage.tween_interval(0.2)
	_tween_stage.tween_property(fade_overlay, "modulate:a", 1.0, 0.35)
	_tween_stage.tween_callback(_mulai_title_screen)


func _mulai_title_screen() -> void:
	_stage = Stage.TITLE
	loading_box.visible = false
	_pasang_gambar(TITLE_IMAGE)
	title_prompt.visible = true
	title_prompt.modulate.a = 1.0

	_hentikan_tween_stage()
	_tween_stage = create_tween()
	_tween_stage.tween_property(fade_overlay, "modulate:a", 0.0, 0.45)

	if is_instance_valid(_tween_pulse):
		_tween_pulse.kill()
	_tween_pulse = create_tween().set_loops()
	_tween_pulse.tween_property(title_prompt, "modulate:a", 0.45, 0.8)
	_tween_pulse.tween_property(title_prompt, "modulate:a", 1.0, 0.8)


func _masuk_ke_main_menu() -> void:
	_stage = Stage.DONE
	AudioManager.play_ui_sound("menu_open")
	if is_instance_valid(_tween_pulse):
		_tween_pulse.kill()
	_hentikan_tween_stage()
	_tween_stage = create_tween()
	_tween_stage.tween_property(fade_overlay, "modulate:a", 1.0, 0.3)
	_tween_stage.tween_callback(_pindah_main_menu)


func _pindah_main_menu() -> void:
	if _packed_main_menu != null:
		get_tree().change_scene_to_packed(_packed_main_menu)
	else:
		get_tree().change_scene_to_file(MAIN_MENU_SCENE)


func _perbarui_tampilan_loading(persen: float) -> void:
	var nilai := clampi(roundi(persen), 0, 100)
	progress_bar.value = persen
	label_persen.text = "%d%%" % nilai
	if nilai < 35:
		label_status.text = "Memuat data kasus..."
	elif nilai < 75:
		label_status.text = "Menyiapkan markas investigasi..."
	elif nilai < 100:
		label_status.text = "Menyusun berkas penyelidikan..."
	else:
		label_status.text = "Siap!"


func _pasang_gambar(path: String) -> void:
	if ResourceLoader.exists(path):
		slide_texture.texture = load(path)
		slide_texture.visible = true
	else:
		slide_texture.visible = false


func _hentikan_tween_stage() -> void:
	if is_instance_valid(_tween_stage):
		_tween_stage.kill()
