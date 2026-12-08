extends Control

const JUMLAH_BAR := 3

var rasio_sisa: float = 1.0

func atur_progres(salah: int, batas: int) -> void:
	if batas <= 0:
		rasio_sisa = 0.0
	else:
		rasio_sisa = clampf(float(batas - salah) / float(batas), 0.0, 1.0)
	queue_redraw()

func _draw() -> void:
	var jarak := 6.0
	var lebar_total := size.x
	var tinggi := size.y
	var lebar_bar := (lebar_total - jarak * (JUMLAH_BAR - 1)) / float(JUMLAH_BAR)
	var progres_total := rasio_sisa * float(JUMLAH_BAR)
	var warna_isi := Color(0.32, 0.92, 0.35) if progres_total > 1.0 else Color(0.92, 0.32, 0.45)
	var warna_kilau := Color(0.72, 1.0, 0.74) if progres_total > 1.0 else Color(1.0, 0.65, 0.75)

	for i in range(JUMLAH_BAR):
		var x := float(i) * (lebar_bar + jarak)
		var rect_luar := Rect2(x, 0.0, lebar_bar, tinggi)
		var rect_dalam := Rect2(x + 2.0, 2.0, lebar_bar - 4.0, tinggi - 4.0)

		# Bingkai & latar gelap ala bar XP Minecraft
		draw_rect(rect_luar, Color(0.06, 0.08, 0.1))
		draw_rect(rect_dalam, Color(0.15, 0.18, 0.21))

		var isi_segmen := clampf(progres_total - float(i), 0.0, 1.0)
		if isi_segmen > 0.001:
			var w_isi := rect_dalam.size.x * isi_segmen
			draw_rect(Rect2(rect_dalam.position.x, rect_dalam.position.y, w_isi, rect_dalam.size.y), warna_isi)
			draw_rect(Rect2(rect_dalam.position.x, rect_dalam.position.y, w_isi, 3.0), warna_kilau)

		# Garis sekat tipis di dalam segmen
		for t in range(1, 4):
			var tx := rect_dalam.position.x + rect_dalam.size.x * (float(t) / 4.0)
			draw_line(Vector2(tx, rect_dalam.position.y), Vector2(tx, rect_dalam.end.y), Color(0.06, 0.08, 0.1, 0.55), 1.0)

		draw_rect(rect_luar, Color(0.55, 0.62, 0.64, 0.8), false, 1.5)
