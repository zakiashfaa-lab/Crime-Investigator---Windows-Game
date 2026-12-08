extends Area2D

@export var id: String = ""
@export var nama: String = ""
@export var ukuran: Vector2 = Vector2(80, 80)
@export var hitbox_polygon: PackedVector2Array = PackedVector2Array()
@export var debug_area: bool = false

signal diklik(id: String)

var ditemukan: bool = false

func _ready() -> void:
	var collision: CollisionShape2D = $CollisionShape2D
	if hitbox_polygon.size() >= 3:
		collision.disabled = true
		var polygon := CollisionPolygon2D.new()
		polygon.build_mode = CollisionPolygon2D.BUILD_SOLIDS
		polygon.polygon = hitbox_polygon
		add_child(polygon)
	else:
		var bentuk := RectangleShape2D.new()
		bentuk.size = ukuran
		collision.shape = bentuk
		collision.position = ukuran / 2.0
	$ColorRect.size = ukuran
	$ColorRect.color = Color(1, 1, 0, 0.3 if debug_area else 0.0)

func _input_event(viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		if ditemukan:
			return
		ditemukan = true
		queue_redraw()
		diklik.emit(id)

func _draw() -> void:
	if not ditemukan:
		return
	var pusat := ukuran / 2.0
	var radius := clampf(minf(ukuran.x, ukuran.y) * 0.22, 12.0, 34.0)
	draw_arc(pusat, radius, 0.0, TAU, 48, Color(0.25, 0.9, 0.45), 3.0, true)
	var u := radius * 0.45
	draw_polyline(
		PackedVector2Array([
			pusat + Vector2(-u, 0),
			pusat + Vector2(-u * 0.3, u * 0.7),
			pusat + Vector2(u, -u * 0.7)
		]),
		Color(0.25, 0.9, 0.45), 3.0, true)
