class_name TraceControls
extends VBoxContainer
## Bedienleiste für den TracePlayer (Zurückspulen, Schritt zurück,
## Wiedergabe, Schritt vor, Ende, Tempo). Tastatur: siehe Tooltips.

var player: TracePlayer
var _play_button: Button
var _info: Label
var _slider: HSlider
var _speed: HSlider
var _buttons: Array[Button] = []
var _updating: bool = false


func _init(trace_player: TracePlayer) -> void:
	player = trace_player
	add_theme_constant_override("separation", 4)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	add_child(row)
	_buttons.append(_mk(row, "⏮", player.first, Ui.t("spur.anfang", "Zum Anfang (Pos1)")))
	_buttons.append(_mk(row, "◀", player.prev, Ui.t("spur.zurueck", "Schritt zurück (Alt + Pfeil links)")))
	_play_button = _mk(row, "▶", player.toggle_play, Ui.t("spur.abspielen", "Abspielen / Anhalten (Alt+Leertaste)"))
	_buttons.append(_play_button)
	_buttons.append(_mk(row, "▶|", player.next, Ui.t("spur.vor", "Schritt vor (Alt + Pfeil rechts)")))
	_buttons.append(_mk(row, "⏭", player.last, Ui.t("spur.ende", "Zum Ende (Ende)")))
	_info = Ui.label("", 0, Ui.c_text_dim)
	_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(_info)

	var row2 := HBoxContainer.new()
	add_child(row2)
	_slider = HSlider.new()
	_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slider.step = 1
	_slider.tooltip_text = Ui.t("spur.regler", "Ausführung zurückspulen oder vorspulen")
	_slider.value_changed.connect(_on_slider)
	row2.add_child(_slider)
	var speed_label := Ui.label(Ui.t("spur.tempo", "Tempo"), 0, Ui.c_text_dim)
	speed_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	row2.add_child(speed_label)
	_speed = HSlider.new()
	_speed.custom_minimum_size = Vector2(90, 0)
	_speed.min_value = 0.25
	_speed.max_value = 4.0
	_speed.step = 0.25
	_speed.value = float(Game.settings.get("tempo", 1.0))
	_speed.tooltip_text = Ui.t("spur.tempo", "Tempo")
	_speed.value_changed.connect(_on_speed)
	row2.add_child(_speed)
	player.speed = _speed.value

	player.step_changed.connect(_on_step)
	player.playing_changed.connect(_on_playing)
	_refresh()


func _mk(parent: Control, text: String, cb: Callable, tip: String) -> Button:
	var b := Ui.button(text, cb, tip)
	b.custom_minimum_size = Vector2(44, 40)
	parent.add_child(b)
	return b


func _on_step(index: int, step: Dictionary) -> void:
	_updating = true
	_slider.max_value = maxi(player.steps.size() - 1, 0)
	_slider.value = index
	_updating = false
	var line := int(step.get("z", 0))
	var kind := str(step.get("e", ""))
	var what := ""
	match kind:
		"ende":
			what = Ui.t("spur.programmende", "Programmende")
		"fehler":
			what = Ui.tf("spur.fehler_zeile", {"zeile": line}, "Fehler in Zeile {zeile}")
		"aufruf":
			what = Ui.tf("spur.aufruf", {"fn": step.get("fn", "")}, "Aufruf von {fn}()")
		"rueckgabe":
			what = Ui.tf("spur.rueckgabe", {"fn": step.get("fn", "")}, "Rückgabe aus {fn}()")
		_:
			what = Ui.tf("spur.naechste_zeile", {"zeile": line}, "Als Nächstes: Zeile {zeile}")
	_info.text = "%s %d/%d · %s" % [Ui.t("spur.schritt", "Schritt"), index + 1, player.steps.size(), what]
	_refresh()


func _on_playing(playing: bool) -> void:
	_play_button.text = "⏸" if playing else "▶"
	_refresh()


func _on_slider(value: float) -> void:
	if not _updating:
		player.go(int(value))


func _on_speed(value: float) -> void:
	player.speed = value
	Game.settings["tempo"] = value


func _refresh() -> void:
	var has := player.has_steps()
	for b in _buttons:
		b.disabled = not has
	_slider.editable = has
	if not has:
		_info.text = Ui.t("spur.leer", "Noch keine Ausführung. Starte dein Programm.")


## Tastenkürzel (vom Missionsbildschirm weitergereicht)
func handle_key(event: InputEventKey) -> bool:
	if not event.pressed or not player.has_steps():
		return false
	if event.alt_pressed and event.keycode == KEY_RIGHT:
		player.next()
		return true
	if event.alt_pressed and event.keycode == KEY_LEFT:
		player.prev()
		return true
	if event.alt_pressed and event.keycode == KEY_SPACE:
		player.toggle_play()
		return true
	return false
