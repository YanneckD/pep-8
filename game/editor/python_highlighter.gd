class_name PythonHighlighter
extends RefCounted
## Erzeugt einen CodeHighlighter mit Python-Syntaxhervorhebung.
## Farben sind auf hohen Kontrast gegen den dunklen Editor ausgelegt.

const KEYWORDS: PackedStringArray = [
	"False", "None", "True", "and", "as", "assert", "async", "await", "break",
	"class", "continue", "def", "del", "elif", "else", "except", "finally",
	"for", "from", "global", "if", "import", "in", "is", "lambda", "nonlocal",
	"not", "or", "pass", "raise", "return", "try", "while", "with", "yield",
]

const BUILTINS: PackedStringArray = [
	"print", "input", "int", "float", "str", "bool", "len", "range", "list",
	"dict", "round", "abs", "min", "max", "sum", "type", "sorted", "enumerate",
]

const COLOR_TEXT := Color("#e6edf3")
const COLOR_KEYWORD := Color("#ff9e64")
const COLOR_BUILTIN := Color("#7dcfff")
const COLOR_STRING := Color("#a5e075")
const COLOR_NUMBER := Color("#f7c95c")
const COLOR_COMMENT := Color("#8b9bb4")
const COLOR_FUNCTION := Color("#c3a6ff")
const COLOR_SYMBOL := Color("#c9d4e2")


static func create() -> CodeHighlighter:
	var h := CodeHighlighter.new()
	h.number_color = COLOR_NUMBER
	h.symbol_color = COLOR_SYMBOL
	h.function_color = COLOR_FUNCTION
	h.member_variable_color = COLOR_TEXT
	for word in KEYWORDS:
		h.add_keyword_color(word, COLOR_KEYWORD)
	for word in BUILTINS:
		h.add_keyword_color(word, COLOR_BUILTIN)
	h.add_color_region("#", "", COLOR_COMMENT, true)
	h.add_color_region("\"\"\"", "\"\"\"", COLOR_STRING)
	h.add_color_region("'''", "'''", COLOR_STRING)
	h.add_color_region("\"", "\"", COLOR_STRING, true)
	h.add_color_region("'", "'", COLOR_STRING, true)
	return h
