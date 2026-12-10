class_name TracePlayer
extends Node
## Spielt eine Ausführungsspur ab: Einzelschritt, Wiedergabe, Tempo, Zurückspulen.
## Die Spur kommt fertig aus der Python-Laufzeit („erst ausführen, dann abspielen“).

signal step_changed(index: int, step: Dictionary)
signal playing_changed(playing: bool)
signal finished

## Schritte pro Sekunde bei Tempo 1.0
const BASE_RATE := 1.6

var steps: Array = []
var index: int = -1
var playing: bool = false
var speed: float = 1.0
var _accumulator: float = 0.0


func load_trace(trace: Array) -> void:
	steps = trace
	index = -1
	set_playing(false)
	if not steps.is_empty():
		go(0)


func clear() -> void:
	steps = []
	index = -1
	set_playing(false)


func has_steps() -> bool:
	return not steps.is_empty()


func current() -> Dictionary:
	if index < 0 or index >= steps.size():
		return {}
	return steps[index]


func previous_step() -> Dictionary:
	if index <= 0 or index > steps.size():
		return {}
	return steps[index - 1]


func go(i: int) -> void:
	if steps.is_empty():
		return
	var target := clampi(i, 0, steps.size() - 1)
	index = target
	step_changed.emit(index, steps[index])
	if index == steps.size() - 1:
		if playing:
			set_playing(false)
		finished.emit()


func next() -> void:
	go(index + 1)


func prev() -> void:
	go(index - 1)


func first() -> void:
	go(0)


func last() -> void:
	go(steps.size() - 1)


func is_at_end() -> bool:
	return index >= steps.size() - 1


func toggle_play() -> void:
	if not playing and is_at_end():
		go(0)
	set_playing(not playing)


func set_playing(value: bool) -> void:
	if playing == value:
		return
	playing = value
	_accumulator = 0.0
	playing_changed.emit(playing)


func _process(delta: float) -> void:
	if not playing:
		return
	_accumulator += delta * BASE_RATE * speed
	while _accumulator >= 1.0 and playing:
		_accumulator -= 1.0
		next()
