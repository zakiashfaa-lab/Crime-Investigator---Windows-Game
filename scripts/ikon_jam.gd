extends Control

var rasio: float = 1.0
var kritis: bool = false

func atur_rasio(nilai: float, mode_kritis: bool = false) -> void:
	rasio = clampf(nilai, 0.0, 1.0)
	kritis = mode_kritis
	queue_redraw()

func _draw() -> void:
	var pusat := size * 0.5
	var r := minf(size.x, size.y) * 0.42
	var warna_aksen := Color(0.88, 0.28, 0.46) if kritis else Color(0.247, 0.663, 0.627)

	# Kepala jam di atas
	draw_line(pusat + Vector2(0, -r), pusat + Vector2(0, -r - 4.0), Color(0.91, 0.86, 0.78), 3.0, true)
	draw_line(pusat + Vector2(-4.5, -r - 4.0), pusat + Vector2(4.5, -r - 4.0), Color(0.91, 0.86, 0.78), 3.0, true)

	# Badan jam
	draw_circle(pusat, r + 2.0, Color(0.07, 0.09, 0.11))
	draw_circle(pusat, r, Color(0.118, 0.137, 0.157))
	draw_arc(pusat, r, 0.0, TAU, 36, Color(0.91, 0.86, 0.78), 2.5, true)

	# Busur sisa waktu
	if rasio > 0.001:
		var mulai := -PI * 0.5
		var akhir := mulai + TAU * rasio
		draw_arc(pusat, r - 4.0, mulai, akhir, 32, warna_aksen, 4.0, true)

	# Jarum jam menunjuk progres
	var sudut := -PI * 0.5 + TAU * rasio
	var ujung := pusat + Vector2(cos(sudut), sin(sudut)) * (r * 0.65)
	draw_line(pusat, ujung, Color(0.91, 0.86, 0.78), 2.2, true)
	draw_circle(pusat, 2.5, warna_aksen)
