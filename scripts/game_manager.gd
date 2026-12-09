extends Node

signal bukti_ditemukan(id: String)
signal petunjuk_terbuka(id: String)
signal level_selesai(level: int, bintang: int)

const SAVE_PATH := "user://save.json"
const KASUS_PATHS := {
	1: "res://data/kasus_1.json",
	2: "res://data/kasus_2.json",
	3: "res://data/kasus_3.json",
}
const TKP_SCENE_PATHS := {
	1: "res://scenes/tkp_level1.tscn",
	2: "res://scenes/tkp_level2.tscn",
	3: "res://scenes/tkp_level3.tscn",
}
const BATAS_SALAH := {"easy": 5, "medium": 5, "hard": 5}
const KESULITAN_PER_LEVEL := {1: "easy", 2: "medium", 3: "hard"}
const STAGE_ORDER := ["NEW_CASE", "TKP_DONE", "LAB_DONE", "INTERVIEW_DONE", "POLICE_DONE", "ACCUSED"]

var level_aktif: int = 1
var game_started: bool = false
var resume_scene: String = "res://scenes/hub.tscn"
var volume_linear: float = 1.0
var muted: bool = false

var kasus_data: Dictionary = {}
var pembuka_selesai: bool = false
var bukti_list: Array = []            # bukti yang sudah ditemukan di TKP
var bukti_diproses: Array = []        # bukti yang sudah dicek di Lab Forensik
var petunjuk: Dictionary = {}         # id_petunjuk -> teks petunjuk
var status_tersangka: Dictionary = {}
var bintang_tkp: int = 0
var penalti_tuduhan: int = 0
var bintang_habis_per_level: Dictionary = {"1": false, "2": false, "3": false}
var kasus_selesai: bool = false
var case_stage: String = "NEW_CASE"
var tersangka_diwawancarai: Array = []
var catatan_interogasi: Dictionary = {}
var tersangka_interogasi_terakhir: Dictionary = {}
var mode_hasil_penyelidikan: bool = false
var bintang_tkp_per_level: Dictionary = {"1": 0, "2": 0, "3": 0}
var perlu_ulangi_tkp_per_level: Dictionary = {"1": false, "2": false, "3": false}
var kasus_terpecahkan: Dictionary = {"1": false, "2": false, "3": false}
var mode_pemulihan_tkp: bool = false
var ending_selesai: bool = false

var bintang: Dictionary = {"1": 0, "2": 0, "3": 0}
var level_terbuka: Dictionary = {"1": true, "2": false, "3": false}

var _transisi_layer: CanvasLayer = null
var _transisi_rect: ColorRect = null
var _sedang_transisi: bool = false

func get_kesulitan() -> String:
	return str(KESULITAN_PER_LEVEL.get(level_aktif, "easy"))

func get_batas_salah() -> int:
	return int(BATAS_SALAH.get(get_kesulitan(), 5))

func get_scene_tkp(level: int) -> String:
	return str(TKP_SCENE_PATHS.get(level, ""))

func bisa_hasil_penyelidikan(level: int) -> bool:
	var key := str(level)
	return bool(kasus_terpecahkan.get(key, false)) \
		and int(bintang_tkp_per_level.get(key, bintang.get(key, 0))) >= 3

func memenuhi_syarat_ending() -> bool:
	var key := "3"
	return level_aktif == 3 \
		and kasus_selesai \
		and int(bintang_tkp_per_level.get(key, bintang.get(key, 0))) >= 2

func bisa_mulai_kasus_berikutnya() -> bool:
	var level_berikutnya := level_aktif + 1
	var key := str(level_aktif)
	var path_data: String = str(KASUS_PATHS.get(level_berikutnya, ""))
	var path_tkp: String = get_scene_tkp(level_berikutnya)
	return kasus_selesai \
		and bool(kasus_terpecahkan.get(key, false)) \
		and bisa_hasil_penyelidikan(level_aktif) \
		and bool(level_terbuka.get(str(level_berikutnya), false)) \
		and not path_data.is_empty() \
		and FileAccess.file_exists(path_data) \
		and not path_tkp.is_empty() \
		and ResourceLoader.exists(path_tkp)

func mulai_kasus_berikutnya() -> bool:
	if not bisa_mulai_kasus_berikutnya():
		return false
	level_aktif += 1
	game_started = true
	pembuka_selesai = false
	mode_hasil_penyelidikan = false
	mode_pemulihan_tkp = false
	reset_level()
	muat_data_kasus_level(level_aktif)
	set_resume_scene("res://scenes/polisi.tscn")
	return true

func mulai_game_baru() -> void:
	level_aktif = 1
	game_started = true
	resume_scene = "res://scenes/hub.tscn"
	bintang = {"1": 0, "2": 0, "3": 0}
	level_terbuka = {"1": true, "2": false, "3": false}
	bintang_tkp_per_level = {"1": 0, "2": 0, "3": 0}
	perlu_ulangi_tkp_per_level = {"1": false, "2": false, "3": false}
	kasus_terpecahkan = {"1": false, "2": false, "3": false}
	bintang_habis_per_level = {"1": false, "2": false, "3": false}
	tersangka_interogasi_terakhir.clear()
	mode_pemulihan_tkp = false
	ending_selesai = false
	pembuka_selesai = false
	muat_data_kasus_level(level_aktif)
	reset_level()
	simpan()

func ada_lanjutan() -> bool:
	if game_started:
		return true
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var data = JSON.parse_string(f.get_as_text())
	if not (data is Dictionary):
		return false
	if bool(data.get("game_started", false)):
		return true
	var saved_evidence = data.get("bukti_list", [])
	var saved_stars: Dictionary = data.get("bintang", {})
	var has_stars := false
	for value in saved_stars.values():
		if int(value) > 0:
			has_stars = true
			break
	return bool(data.get("pembuka_selesai", false)) \
		or (saved_evidence is Array and not saved_evidence.is_empty()) \
		or has_stars \
		or int(data.get("bintang_tkp", 0)) > 0 \
		or bool(data.get("kasus_selesai", false))

func get_tujuan_lanjutkan() -> String:
	if not ada_lanjutan():
		return ""
	var tujuan := resume_scene
	if tujuan.is_empty() or not ResourceLoader.exists(tujuan):
		tujuan = "res://scenes/hub.tscn"
	muat_data_kasus_level(level_aktif)
	if memenuhi_syarat_ending() and not ending_selesai:
		tujuan = "res://scenes/ending.tscn"
		resume_scene = tujuan
		simpan()
	return tujuan

func lanjutkan_game() -> void:
	var tujuan := get_tujuan_lanjutkan()
	if tujuan.is_empty():
		return
	get_tree().change_scene_to_file(tujuan)

func lanjutkan_game_halus() -> void:
	var tujuan := get_tujuan_lanjutkan()
	if tujuan.is_empty():
		return
	pindah_scene_halus(tujuan)

func set_resume_scene(path: String) -> void:
	if path.is_empty():
		return
	resume_scene = path
	simpan()

func kembali_ke_menu_utama() -> void:
	get_tree().paused = false
	pindah_scene_halus("res://scenes/ui/title_screen.tscn", 0.4, 0.35)

func _siapkan_transisi_overlay() -> void:
	if is_instance_valid(_transisi_layer):
		return
	_transisi_layer = CanvasLayer.new()
	_transisi_layer.layer = 128
	_transisi_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_transisi_layer)

	_transisi_rect = ColorRect.new()
	_transisi_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_transisi_rect.color = Color(0, 0, 0, 1)
	_transisi_rect.modulate.a = 0.0
	_transisi_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_transisi_rect.visible = false
	_transisi_layer.add_child(_transisi_rect)

func pindah_scene_halus(tujuan: String, durasi_keluar: float = 0.55, durasi_masuk: float = 0.45) -> void:
	if _sedang_transisi or tujuan.is_empty():
		return
	_sedang_transisi = true
	_siapkan_transisi_overlay()
	_transisi_rect.visible = true
	_transisi_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	_transisi_rect.modulate.a = 0.0

	var tw_out := create_tween()
	tw_out.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw_out.set_trans(Tween.TRANS_CUBIC)
	tw_out.set_ease(Tween.EASE_IN_OUT)
	tw_out.tween_property(_transisi_rect, "modulate:a", 1.0, durasi_keluar)
	await tw_out.finished

	get_tree().paused = false
	get_tree().change_scene_to_file(tujuan)
	await get_tree().process_frame

	var tw_in := create_tween()
	tw_in.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw_in.set_trans(Tween.TRANS_SINE)
	tw_in.set_ease(Tween.EASE_OUT)
	tw_in.tween_property(_transisi_rect, "modulate:a", 0.0, durasi_masuk)
	await tw_in.finished

	_transisi_rect.visible = false
	_transisi_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sedang_transisi = false

func terapkan_audio() -> void:
	var bus := AudioServer.get_bus_index("Master")
	if bus == -1:
		return
	var efektif_mute := muted or volume_linear <= 0.001
	AudioServer.set_bus_mute(bus, efektif_mute)
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(volume_linear, 0.001)))

func set_audio(vol: float, is_muted: bool) -> void:
	volume_linear = clampf(vol, 0.0, 1.0)
	muted = is_muted
	terapkan_audio()
	simpan()

func muat_data_kasus() -> void:
	muat_data_kasus_level(level_aktif)

func muat_data_kasus_level(level: int) -> void:
	var path: String = str(KASUS_PATHS.get(level, KASUS_PATHS[1]))
	if not FileAccess.file_exists(path):
		return
	var f := FileAccess.open(path, FileAccess.READ)
	if not f:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		kasus_data = parsed
		perbarui_teks_petunjuk_tersimpan(level)

func perbarui_teks_petunjuk_tersimpan(level: int) -> void:
	if level < 2 or petunjuk.is_empty():
		return

	var teks_terbaru: Dictionary = {}
	for item in kasus_data.get("bukti", []):
		if item is Dictionary:
			var id_bukti_petunjuk: String = str(item.get("petunjuk_id", ""))
			if not id_bukti_petunjuk.is_empty():
				teks_terbaru[id_bukti_petunjuk] = str(item.get("petunjuk_teks", ""))
	for item in kasus_data.get("petunjuk_polisi", []):
		if item is Dictionary:
			var id_polisi_petunjuk: String = str(item.get("id", ""))
			if not id_polisi_petunjuk.is_empty():
				teks_terbaru[id_polisi_petunjuk] = str(item.get("hasil", ""))
	for tersangka in kasus_data.get("tersangka", []):
		if not (tersangka is Dictionary):
			continue
		for topik in tersangka.get("topik", []):
			if topik is Dictionary:
				var id_topik_petunjuk: String = str(topik.get("buka_petunjuk", ""))
				if not id_topik_petunjuk.is_empty():
					teks_terbaru[id_topik_petunjuk] = str(topik.get("petunjuk_teks", ""))

	var berubah: bool = false
	for id_petunjuk in teks_terbaru:
		if petunjuk.has(id_petunjuk) and str(petunjuk[id_petunjuk]) != str(teks_terbaru[id_petunjuk]):
			petunjuk[id_petunjuk] = teks_terbaru[id_petunjuk]
			berubah = true
	if berubah:
		simpan()

func temukan_bukti(id: String) -> void:
	if id in bukti_list:
		return
	bukti_list.append(id)
	bukti_ditemukan.emit(id)
	perbarui_case_stage()
	simpan()

func get_teks_dialog_bukti(id: String) -> String:
	var kamus: Dictionary = kasus_data.get("dialog_bukti_tkp", {})
	return str(kamus.get(id, ""))

func buka_petunjuk(id: String, teks: String) -> void:
	if id.is_empty():
		return
	if not petunjuk.has(id):
		petunjuk[id] = teks
		petunjuk_terbuka.emit(id)
		simpan()

func punya_petunjuk(id: String) -> bool:
	if id.is_empty():
		return true
	return petunjuk.has(id)

func proses_bukti_lab(id_bukti: String) -> Dictionary:
	var daftar: Array = kasus_data.get("bukti", [])
	if not (id_bukti in bukti_list):
		return {}
	for item in daftar:
		if item is Dictionary and str(item.get("id", "")) == id_bukti:
			if not (id_bukti in bukti_diproses):
				bukti_diproses.append(id_bukti)
			var p_id: String = str(item.get("petunjuk_id", ""))
			var p_teks: String = str(item.get("petunjuk_teks", ""))
			buka_petunjuk(p_id, p_teks)
			perbarui_case_stage()
			simpan()
			return item
	return {}

func hitung_petunjuk_penentu() -> int:
	var penjara: Dictionary = kasus_data.get("penjara", {})
	var daftar_penentu: Array = penjara.get("petunjuk_penentu", [])
	var jumlah: int = 0
	for p in daftar_penentu:
		if petunjuk.has(str(p)):
			jumlah += 1
	return jumlah

func selesaikan_tkp(bintang_baru: int) -> void:
	var key := str(level_aktif)
	var bintang_ada: int = int(bintang_tkp_per_level.get(key, 0))
	if bool(perlu_ulangi_tkp_per_level.get(key, false)):
		bintang_tkp = mini(3, bintang_ada + clampi(bintang_baru, 0, 3))
	else:
		bintang_tkp = maxi(bintang_ada, clampi(bintang_baru, 0, 3))
	bintang_tkp_per_level[key] = bintang_tkp
	bintang[key] = bintang_tkp
	if bintang_tkp > 0:
		bintang_habis_per_level[key] = false
	if bintang_tkp >= 3:
		perlu_ulangi_tkp_per_level[key] = false
	if bintang_tkp >= 3 and bool(kasus_terpecahkan.get(key, false)) and level_aktif < 3:
		level_terbuka[str(level_aktif + 1)] = true
	level_selesai.emit(level_aktif, bintang_tkp)
	simpan()

func kurangi_bintang_tkp() -> int:
	var key := str(level_aktif)
	var bintang_ada: int = clampi(int(bintang_tkp_per_level.get(key, bintang_tkp)), 0, 3)
	if bintang_ada == 0:
		bintang_habis_per_level[key] = true
		perlu_ulangi_tkp_per_level[key] = true
		simpan()
		return 0

	var bintang_sisa: int = bintang_ada - 1
	bintang_tkp = bintang_sisa
	bintang_tkp_per_level[key] = bintang_sisa
	bintang[key] = bintang_sisa
	penalti_tuduhan = 0
	bintang_habis_per_level[key] = bintang_sisa == 0
	perlu_ulangi_tkp_per_level[key] = true
	if level_aktif < 3 and bintang_sisa < 3:
		level_terbuka[str(level_aktif + 1)] = false
	simpan()
	return bintang_sisa

func selesaikan_kasus_akhir() -> int:
	var dasar: int = int(bintang_tkp_per_level.get(str(level_aktif), bintang_tkp))
	var akhir: int = clampi(dasar, 0, 3)
	kasus_selesai = true
	case_stage = "ACCUSED"
	var key := str(level_aktif)
	kasus_terpecahkan[key] = true
	bintang[key] = akhir
	if int(bintang_tkp_per_level.get(key, 0)) >= 3 and level_aktif < 3:
		level_terbuka[str(mini(level_aktif + 1, 3))] = true
	level_selesai.emit(level_aktif, akhir)
	simpan()
	return akhir

func selesai_level(level: int, bintang_baru: int) -> void:
	var key := str(level)
	bintang[key] = maxi(int(bintang.get(key, 0)), bintang_baru)
	level_selesai.emit(level, bintang_baru)
	simpan()

func reset_level() -> void:
	bukti_list.clear()
	bukti_diproses.clear()
	petunjuk.clear()
	status_tersangka.clear()
	bintang_tkp = 0
	penalti_tuduhan = 0
	kasus_selesai = false
	case_stage = "NEW_CASE"
	tersangka_diwawancarai.clear()
	catatan_interogasi.clear()
	tersangka_interogasi_terakhir.erase(str(level_aktif))
	mode_pemulihan_tkp = false
	mode_hasil_penyelidikan = false
	simpan()

func tandai_tersangka_diwawancarai(id: String) -> void:
	if not (id in tersangka_diwawancarai):
		tersangka_diwawancarai.append(id)
	perbarui_case_stage()
	simpan()

func perbarui_case_stage() -> void:
	var stage_baru := "NEW_CASE"
	var daftar_bukti: Array = kasus_data.get("bukti", [])
	if not daftar_bukti.is_empty() and bukti_list.size() >= daftar_bukti.size():
		stage_baru = "TKP_DONE"
		var semua_lab: bool = true
		for item in daftar_bukti:
			if item is Dictionary and not (str(item.get("id", "")) in bukti_diproses):
				semua_lab = false
				break
		if semua_lab:
			stage_baru = "LAB_DONE"

	var tersangka: Array = kasus_data.get("tersangka", [])
	if stage_baru == "LAB_DONE" and not tersangka.is_empty() \
			and tersangka_diwawancarai.size() >= tersangka.size():
		stage_baru = "INTERVIEW_DONE"

	var daftar_polisi: Array = kasus_data.get("petunjuk_polisi", [])
	if stage_baru == "INTERVIEW_DONE" and not daftar_polisi.is_empty():
		var semua_polisi: bool = true
		for item in daftar_polisi:
			if item is Dictionary and not punya_petunjuk(str(item.get("id", ""))):
				semua_polisi = false
				break
		if semua_polisi:
			stage_baru = "POLICE_DONE"

	if kasus_selesai or case_stage == "ACCUSED":
		stage_baru = "ACCUSED"
	case_stage = stage_baru
	simpan()

func get_lokasi_nama() -> String:
	match level_aktif:
		2:
			return "apartemen"
		3:
			return "ruang arsip sejarah"
		_:
			return "dapur"

func reset_kasus() -> void:
	pembuka_selesai = false
	reset_level()

func simpan() -> void:
	var data := {
		"bintang": bintang,
		"level_terbuka": level_terbuka,
		"level_aktif": level_aktif,
		"game_started": game_started,
		"resume_scene": resume_scene,
		"volume_linear": volume_linear,
		"muted": muted,
		"pembuka_selesai": pembuka_selesai,
		"bukti_list": bukti_list,
		"bukti_diproses": bukti_diproses,
		"petunjuk": petunjuk,
		"status_tersangka": status_tersangka,
		"bintang_tkp": bintang_tkp,
		"bintang_habis_per_level": bintang_habis_per_level,
		"penalti_tuduhan": penalti_tuduhan,
		"kasus_selesai": kasus_selesai,
		"case_stage": case_stage,
		"tersangka_diwawancarai": tersangka_diwawancarai,
		"catatan_interogasi": catatan_interogasi,
		"tersangka_interogasi_terakhir": tersangka_interogasi_terakhir,
		"bintang_tkp_per_level": bintang_tkp_per_level,
		"perlu_ulangi_tkp_per_level": perlu_ulangi_tkp_per_level,
		"mode_pemulihan_tkp": mode_pemulihan_tkp,
		"kasus_terpecahkan": kasus_terpecahkan,
		"ending_selesai": ending_selesai,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))

func muat() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return
	var data = JSON.parse_string(f.get_as_text())
	if data is Dictionary:
		level_aktif = clampi(int(data.get("level_aktif", level_aktif)), 1, 3)
		game_started = bool(data.get("game_started", game_started))
		resume_scene = str(data.get("resume_scene", resume_scene))
		bintang = data.get("bintang", bintang)
		level_terbuka = data.get("level_terbuka", level_terbuka)
		volume_linear = clampf(float(data.get("volume_linear", volume_linear)), 0.0, 1.0)
		muted = bool(data.get("muted", muted))
		pembuka_selesai = bool(data.get("pembuka_selesai", false))
		var bl = data.get("bukti_list", [])
		if bl is Array:
			bukti_list = bl
		var bp = data.get("bukti_diproses", [])
		if bp is Array:
			bukti_diproses = bp
		var pj = data.get("petunjuk", {})
		if pj is Dictionary:
			petunjuk = pj
		var st = data.get("status_tersangka", {})
		if st is Dictionary:
			status_tersangka = st
		bintang_tkp = int(data.get("bintang_tkp", 0))
		penalti_tuduhan = int(data.get("penalti_tuduhan", 0))
		kasus_selesai = bool(data.get("kasus_selesai", false))
		case_stage = str(data.get("case_stage", "NEW_CASE"))
		if not case_stage in STAGE_ORDER:
			case_stage = "NEW_CASE"
		var td = data.get("tersangka_diwawancarai", [])
		if td is Array:
			tersangka_diwawancarai = td
		var ci = data.get("catatan_interogasi", {})
		if ci is Dictionary:
			catatan_interogasi = ci
		var til = data.get("tersangka_interogasi_terakhir", {})
		if til is Dictionary:
			tersangka_interogasi_terakhir = til
		var btp = data.get("bintang_tkp_per_level", {})
		if btp is Dictionary:
			bintang_tkp_per_level = btp
		var rutp = data.get("perlu_ulangi_tkp_per_level", {})
		if rutp is Dictionary:
			perlu_ulangi_tkp_per_level = rutp
		mode_pemulihan_tkp = bool(data.get("mode_pemulihan_tkp", false))
		ending_selesai = bool(data.get("ending_selesai", false))
		var bhp = data.get("bintang_habis_per_level", {})
		if bhp is Dictionary:
			bintang_habis_per_level = bhp
			for key in bhp:
				if bool(bhp[key]):
					perlu_ulangi_tkp_per_level[str(key)] = true
		elif bool(data.get("bintang_habis", false)):
			bintang_habis_per_level[str(level_aktif)] = true
			perlu_ulangi_tkp_per_level[str(level_aktif)] = true
		var kt = data.get("kasus_terpecahkan", {})
		if data.has("kasus_terpecahkan") and kt is Dictionary:
			kasus_terpecahkan = kt
		elif level_aktif == 1 and kasus_selesai:
			kasus_terpecahkan["1"] = true
			bintang_tkp_per_level["1"] = bintang_tkp
			level_terbuka["2"] = bintang_tkp >= 3
		else:
			level_terbuka["2"] = false

func _ready() -> void:
	muat()
	muat_data_kasus()
	terapkan_audio()
