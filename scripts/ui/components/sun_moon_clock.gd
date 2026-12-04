extends Control

const DAY_SKY := Color(0.32, 0.62, 0.92, 1.0)
const NIGHT_SKY := Color(0.05, 0.07, 0.16, 1.0)
const BORDER_COLOR := Color(0.45, 0.72, 1.0, 0.9)
const SUN_COLOR := Color(1.0, 0.84, 0.25, 1.0)
const MOON_COLOR := Color(0.86, 0.91, 1.0, 1.0)
const STAR_COLOR := Color(1.0, 1.0, 1.0, 0.85)
const TRANSITION_TIME := 1.2

@export var draw_border := true
@export var day_texture: Texture2D
@export var night_texture: Texture2D

var _is_day := true
var _blend := 0.0
var _tween: Tween

func _ready() -> void:
	queue_redraw()

func set_day_night(is_day: bool, animate: bool = true) -> void:
	_is_day = is_day
	var target := 0.0 if is_day else 1.0
	if _tween and _tween.is_valid():
		_tween.kill()
	if not animate:
		_set_blend(target)
		return
	_tween = create_tween()
	_tween.tween_method(_set_blend, _blend, target, TRANSITION_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _set_blend(value: float) -> void:
	_blend = value
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.42
	var sky := DAY_SKY.lerp(NIGHT_SKY, _blend)

	draw_circle(center, radius, sky)
	if day_texture and night_texture:
		var rect := Rect2(center - Vector2(radius, radius), Vector2(radius, radius) * 2.0)
		draw_texture_rect(day_texture, rect, false)
		if _blend > 0.0:
			draw_texture_rect(night_texture, rect, false, Color(1.0, 1.0, 1.0, _blend))
	else:
		_draw_stars(center, radius)
		_draw_moon(center + Vector2(0.0, radius * 0.12 * (1.0 - _blend)), radius * (0.28 + 0.06 * _blend), sky)
		_draw_sun(center + Vector2(0.0, -radius * 0.12 * _blend), radius * (0.34 - 0.06 * _blend))
	if draw_border:
		draw_arc(center, radius, 0.0, TAU, 64, BORDER_COLOR, 2.0, true)

func _draw_sun(center: Vector2, radius: float) -> void:
	var alpha := 1.0 - _blend
	if alpha <= 0.0:
		return
	var color := _with_alpha(SUN_COLOR, alpha)
	draw_circle(center, radius, color)
	for i in range(12):
		var angle := TAU * float(i) / 12.0
		var dir := Vector2(cos(angle), sin(angle))
		draw_line(center + dir * (radius + 4.0), center + dir * (radius + 10.0), color, 3.0)

func _draw_moon(center: Vector2, radius: float, sky: Color) -> void:
	if _blend <= 0.0:
		return
	draw_circle(center, radius, _with_alpha(MOON_COLOR, _blend))
	draw_circle(center + Vector2(radius * 0.55, -radius * 0.25), radius * 0.9, sky)

func _draw_stars(center: Vector2, radius: float) -> void:
	if _blend <= 0.0:
		return
	var color := _with_alpha(STAR_COLOR, _blend)
	var stars := [
		Vector2(-0.45, -0.45),
		Vector2(0.35, -0.55),
		Vector2(0.55, -0.15),
		Vector2(-0.55, 0.25),
		Vector2(0.15, 0.45),
	]
	for star in stars:
		draw_circle(center + star * radius, 2.5, color)

func _with_alpha(color: Color, alpha: float) -> Color:
	return Color(color.r, color.g, color.b, color.a * alpha)
