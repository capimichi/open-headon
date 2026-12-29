class_name JsonModel
extends Resource

## Generic typed JSON <-> Resource mapper built on Godot's reflection
## (`get_property_list`). It is the project's stand-in for a schema library:
## subclasses declare `@export` fields (the JSON keys, or renamed through
## `_json_keys()`), optional per-field validation rules (`_rules()`) and
## fixed-length array policies (`_fixed_arrays()`).
##
## A GDScript static function does not know on which subclass it was called,
## so the work lives in the static `_deserialize()` and every subclass adds a
## typed one-liner, e.g.:
##     static func from_dict(data: Dictionary, warnings: Array[String] = []) -> GameConfig:
##         return _deserialize(GameConfig.new(), data, warnings) as GameConfig
##
## Rules for `_deserialize()`:
##   - `target` already holds the defaults (`T.new()`); the dictionary is
##     merged into it, so missing or invalid fields keep their default;
##   - every problem (missing field, wrong type, failed rule, unknown key) is
##     appended to `warnings`; no exception is ever raised;
##   - fixed-length arrays (`_fixed_arrays()`) are merged element by element
##     into the existing typed array, so `players[1]` keeps the P2 defaults;
##   - variable arrays (e.g. `keys`) are rebuilt element by element, each
##     element starting from its own default instance;
##   - a field rule is applied right after conversion: a failing value falls
##     back to the default (the field is not written at all).
##
## JSON numbers arrive as `float`: integer fields are converted with `int()`
## only when the value is an integral number; booleans require a real bool.

const _TYPE_BOOL := TYPE_BOOL
const _TYPE_INT := TYPE_INT
const _TYPE_FLOAT := TYPE_FLOAT
const _TYPE_STRING := TYPE_STRING
const _TYPE_ARRAY := TYPE_ARRAY
const _TYPE_OBJECT := TYPE_OBJECT

static var _class_paths: Dictionary = {}

## JSON key per field where it differs from the property name.
func _json_keys() -> Dictionary:
	return {}

## field -> Callable(value) -> bool. Checked after conversion (failing value
## -> default + warning) and again by `validate()`.
func _rules() -> Dictionary:
	return {}

## field -> fixed length for arrays that must be merged element by element
## onto the default instance instead of rebuilt from scratch.
func _fixed_arrays() -> Dictionary:
	return {}

func _json_label() -> String:
	var script: Script = get_script()
	if script != null:
		var global_name := script.get_global_name()
		if global_name != StringName():
			return String(global_name)
	return "JsonModel"

func to_dict() -> Dictionary:
	var out := {}
	var keys := _json_keys()
	for prop in _exported_properties():
		var field: String = prop["name"]
		out[keys.get(field, field)] = _value_to_json(get(field))
	return out

## Checks every rule, fixed length and nested model. A model produced by
## `from_dict()` always returns an empty array.
func validate() -> Array[String]:
	var errors: Array[String] = []
	var keys := _json_keys()
	var rules := _rules()
	var fixed := _fixed_arrays()
	for prop in _exported_properties():
		var field: String = prop["name"]
		var jkey: String = keys.get(field, field)
		var value = get(field)
		if value == null:
			if rules.has(field):
				var null_rule: Callable = rules[field]
				if not null_rule.call(value):
					errors.append("%s: invalid value null" % jkey)
			continue
		if value is JsonModel:
			for e in (value as JsonModel).validate():
				errors.append("%s.%s" % [jkey, e])
		elif value is Array:
			var array_value: Array = value
			if fixed.has(field) and array_value.size() != int(fixed[field]):
				errors.append("%s: expected %d items, got %d" % [jkey, int(fixed[field]), array_value.size()])
			for i in range(array_value.size()):
				var item = array_value[i]
				if item is JsonModel:
					for e in (item as JsonModel).validate():
						errors.append("%s[%d].%s" % [jkey, i, e])
				elif not _element_type_ok(prop, item):
					errors.append("%s[%d]: wrong element type" % [jkey, i])
		if rules.has(field):
			var rule: Callable = rules[field]
			if not rule.call(value):
				errors.append("%s: invalid value %s" % [jkey, str(value)])
	errors.append_array(_extra_errors())
	return errors

## Hook for cross-field checks (e.g. a field that must be false).
func _extra_errors() -> Array[String]:
	return []

## Exported script variables of the concrete subclass, in declaration order.
func _exported_properties() -> Array[Dictionary]:
	var props: Array[Dictionary] = []
	for p in get_property_list():
		var usage := int(p["usage"])
		if (usage & PROPERTY_USAGE_SCRIPT_VARIABLE) == 0:
			continue
		if (usage & PROPERTY_USAGE_EDITOR) == 0:
			continue
		if String(p["name"]).begins_with("_"):
			continue
		props.append(p)
	return props

static func _value_to_json(value: Variant) -> Variant:
	if value is JsonModel:
		return (value as JsonModel).to_dict()
	if value is Array:
		var out: Array = []
		for item in value:
			if item is JsonModel:
				out.append((item as JsonModel).to_dict())
			else:
				out.append(item)
		return out
	return value

## Merges `data` into `target` (already populated with defaults). Returns
## `target` for convenience. Never throws; problems go to `warnings`.
static func _deserialize(target: JsonModel, data: Dictionary,
		warnings: Array[String]) -> JsonModel:
	var keys := target._json_keys()
	var rules := target._rules()
	var fixed := target._fixed_arrays()
	var known := {}
	for prop in target._exported_properties():
		var field: String = prop["name"]
		var jkey: String = keys.get(field, field)
		known[jkey] = true
		if not data.has(jkey):
			warnings.append("%s: missing \"%s\", using default" % [target._json_label(), jkey])
			continue
		var previous: Variant = target.get(field)
		var result := _convert_field(target, field, prop, data[jkey], fixed, warnings)
		if not bool(result["ok"]):
			continue
		var converted: Variant = result["value"]
		if rules.has(field):
			# Rules receive the target instance: they read the converted
			# value from `field` and may look at sibling fields (converted
			# fields are already set, later ones still hold their defaults).
			# A failing rule restores the value the field had before.
			target.set(field, converted)
			var rule: Callable = rules[field]
			if not bool(rule.call(converted)):
				target.set(field, previous)
				warnings.append("%s.%s: invalid value %s, using default"
						% [target._json_label(), jkey, str(converted)])
				continue
		else:
			target.set(field, converted)
	for k in data.keys():
		if not known.has(k):
			warnings.append("%s: unknown key \"%s\" ignored" % [target._json_label(), str(k)])
	target._normalize(warnings)
	return target

## Hook for cross-field constraints applied after a deserialize (e.g. fields
## forced to a fixed value). Report anything changed in `warnings`.
func _normalize(_warnings: Array[String]) -> void:
	pass

static func _convert_field(target: JsonModel, field: String, prop: Dictionary,
		raw: Variant, fixed: Dictionary, warnings: Array[String]) -> Dictionary:
	var label := target._json_label()
	var type_code := int(prop["type"])
	match type_code:
		_TYPE_BOOL:
			if typeof(raw) == TYPE_BOOL:
				return {"ok": true, "value": raw}
			warnings.append("%s.%s: expected a boolean, got %s, using default"
					% [label, field, str(raw)])
			return {"ok": false}
		_TYPE_INT:
			if _is_integral(raw):
				return {"ok": true, "value": int(raw)}
			warnings.append("%s.%s: expected an integer, got %s, using default"
					% [label, field, str(raw)])
			return {"ok": false}
		_TYPE_FLOAT:
			if typeof(raw) == TYPE_INT or typeof(raw) == TYPE_FLOAT:
				return {"ok": true, "value": float(raw)}
			warnings.append("%s.%s: expected a number, got %s, using default"
					% [label, field, str(raw)])
			return {"ok": false}
		_TYPE_STRING:
			if typeof(raw) == TYPE_STRING:
				return {"ok": true, "value": raw}
			warnings.append("%s.%s: expected a string, got %s, using default"
					% [label, field, str(raw)])
			return {"ok": false}
		_TYPE_ARRAY:
			return _convert_array(target, field, prop, raw, fixed, warnings)
		_TYPE_OBJECT:
			return _convert_object(target, field, prop, raw, warnings)
	warnings.append("%s.%s: unsupported field type %d, using default" % [label, field, type_code])
	return {"ok": false}

static func _is_integral(raw: Variant) -> bool:
	if typeof(raw) == TYPE_INT:
		return true
	if typeof(raw) != TYPE_FLOAT:
		return false
	var f := float(raw)
	return not is_nan(f) and not is_inf(f) and f == floor(f)

static func _convert_array(target: JsonModel, field: String, prop: Dictionary,
		raw: Variant, fixed: Dictionary, warnings: Array[String]) -> Dictionary:
	var label := target._json_label()
	# The name used in messages is the JSON key (e.g. get_table -> get).
	var msg := "%s.%s" % [label, String(target._json_keys().get(field, field))]
	if typeof(raw) != TYPE_ARRAY:
		warnings.append("%s: expected an array, using default" % msg)
		return {"ok": false}
	var raw_array: Array = raw
	var element := _array_element(prop)
	var element_class := String(element["class"])
	var element_type := int(element["type"])
	var is_model := element_class != ""
	if is_model and _class_path(element_class) == "":
		warnings.append("%s: unknown model class %s, using default" % [msg, element_class])
		return {"ok": false}

	if fixed.has(field):
		# Fixed-length array: merge element by element onto the defaults.
		var count := int(fixed[field])
		var base: Array = target.get(field)
		if base.size() < count:
			warnings.append("%s: default array shorter than %d" % [msg, count])
			return {"ok": false}
		for i in range(count):
			if i >= raw_array.size():
				# Only warn for the first missing item to keep messages short.
				if i == raw_array.size():
					warnings.append("%s: missing items from index %d, using defaults" % [msg, i])
				continue
			var item_raw: Variant = raw_array[i]
			if is_model:
				if typeof(item_raw) != TYPE_DICTIONARY:
					warnings.append("%s[%d]: expected an object, using default" % [msg, i])
					continue
				var existing: Variant = base[i]
				if existing is JsonModel:
					_deserialize(existing as JsonModel, item_raw, warnings)
				else:
					var fresh := _new_model(element_class)
					if fresh == null:
						warnings.append("%s[%d]: cannot instantiate %s, using default" % [msg, i, element_class])
						continue
					_deserialize(fresh, item_raw, warnings)
					base[i] = fresh
			else:
				if not _primitive_matches(element_type, item_raw):
					warnings.append("%s[%d]: wrong element type, using default" % [msg, i])
					continue
				base[i] = _primitive_value(element_type, item_raw)
		if raw_array.size() > count:
			warnings.append("%s: %d extra items ignored" % [msg, raw_array.size() - count])
		return {"ok": true, "value": base}

	# Variable-length array: build a fresh typed array (duplicating the typed
	# default keeps Array[T] typing); the default instance is left untouched,
	# so a failing field rule restores it simply by not assigning.
	var typed_empty: Array = (target.get(field) as Array).duplicate()
	typed_empty.clear()
	for i in range(raw_array.size()):
		var item_raw: Variant = raw_array[i]
		if is_model:
			if typeof(item_raw) != TYPE_DICTIONARY:
				warnings.append("%s[%d]: expected an object, skipped" % [msg, i])
				continue
			var fresh := _new_model(element_class)
			if fresh == null:
				warnings.append("%s[%d]: cannot instantiate %s, skipped" % [msg, i, element_class])
				continue
			_deserialize(fresh, item_raw, warnings)
			if not fresh.validate().is_empty():
				warnings.append("%s[%d]: invalid item skipped" % [msg, i])
				continue
			typed_empty.append(fresh)
		else:
			if not _primitive_matches(element_type, item_raw):
				warnings.append("%s[%d]: wrong element type, skipped" % [msg, i])
				continue
			typed_empty.append(_primitive_value(element_type, item_raw))
	return {"ok": true, "value": typed_empty}

static func _convert_object(target: JsonModel, field: String, prop: Dictionary,
		raw: Variant, warnings: Array[String]) -> Dictionary:
	var label := target._json_label()
	var cls := _prop_class_name(prop)
	if raw == null:
		if target.get(field) == null:
			return {"ok": true, "value": null}
		if cls != "" and target.get(field) is JsonModel:
			# Optional nested model: null means "absent" (e.g. joystick).
			return {"ok": true, "value": null}
		warnings.append("%s.%s: null is not allowed, using default" % [label, field])
		return {"ok": false}
	if typeof(raw) != TYPE_DICTIONARY:
		warnings.append("%s.%s: expected an object, using default" % [label, field])
		return {"ok": false}
	var existing: Variant = target.get(field)
	if existing is JsonModel:
		_deserialize(existing as JsonModel, raw, warnings)
		return {"ok": true, "value": existing}
	if cls == "" or _class_path(cls) == "":
		warnings.append("%s.%s: unknown model class %s, using default" % [label, field, cls])
		return {"ok": false}
	var fresh := _new_model(cls)
	if fresh == null:
		warnings.append("%s.%s: cannot instantiate %s, using default" % [label, field, cls])
		return {"ok": false}
	_deserialize(fresh, raw, warnings)
	return {"ok": true, "value": fresh}

static func _primitive_matches(type_code: int, raw: Variant) -> bool:
	match type_code:
		_TYPE_STRING:
			return typeof(raw) == TYPE_STRING
		_TYPE_INT:
			return _is_integral(raw)
		_TYPE_FLOAT:
			return typeof(raw) == TYPE_INT or typeof(raw) == TYPE_FLOAT
		_TYPE_BOOL:
			return typeof(raw) == TYPE_BOOL
	return false

static func _primitive_value(type_code: int, raw: Variant) -> Variant:
	if type_code == _TYPE_INT:
		return int(raw)
	if type_code == _TYPE_FLOAT:
		return float(raw)
	return raw

static func _element_type_ok(prop: Dictionary, item: Variant) -> bool:
	var element := _array_element(prop)
	if String(element["class"]) != "":
		return item is JsonModel
	return _primitive_matches(int(element["type"]), item)

## Class name of an object-typed property. `hint_string` for Resource fields
## may be "24/17:PlayerControls" rather than the bare name.
static func _prop_class_name(prop: Dictionary) -> String:
	var cn := String(prop.get("class_name", ""))
	if cn != "":
		return cn
	var hs := String(prop.get("hint_string", ""))
	var idx := hs.rfind(":")
	if idx >= 0:
		hs = hs.substr(idx + 1)
	return hs

## Element type of a typed array property: {"type": int, "class": String}.
## `hint_string` looks like "24/17:PlayerControls" (object) or "4:" / "4"
## (primitive).
static func _array_element(prop: Dictionary) -> Dictionary:
	# Typed script arrays are reported with PROPERTY_HINT_TYPE_STRING (23) and
	# an element descriptor in hint_string; PROPERTY_HINT_ARRAY_TYPE (31) is
	# the editor-side variant and is accepted too.
	var hint := int(prop["hint"])
	if hint != PROPERTY_HINT_TYPE_STRING and hint != PROPERTY_HINT_ARRAY_TYPE:
		return {"type": 0, "class": ""}
	var hs := String(prop["hint_string"])
	var elem_class := ""
	var colon := hs.find(":")
	if colon >= 0:
		elem_class = hs.substr(colon + 1)
		hs = hs.substr(0, colon)
	var slash := hs.find("/")
	var type_code := 0
	if slash >= 0:
		type_code = int(hs.substr(0, slash))
		var rest := hs.substr(slash + 1)
		if elem_class == "":
			var c2 := rest.find(":")
			if c2 >= 0:
				elem_class = rest.substr(c2 + 1)
	else:
		type_code = int(hs)
	if elem_class.begins_with(":"):
		elem_class = elem_class.substr(1)
	return {"type": type_code, "class": elem_class}

## class_name -> script path, from the project's global class list (cached).
static func _class_path(cls: String) -> String:
	if _class_paths.is_empty():
		for entry in ProjectSettings.get_global_class_list():
			var entry_name := String(entry.get("class", ""))
			if entry_name != "":
				_class_paths[entry_name] = String(entry.get("path", ""))
	return String(_class_paths.get(cls, ""))

## `ClassDB.instantiate()` only knows native classes, so nested model fields
## are created from the global class list. Returns null when unavailable.
static func _new_model(cls: String) -> JsonModel:
	var path := _class_path(cls)
	if path == "":
		return null
	var script := load(path) as Script
	if script == null:
		return null
	var instance = script.new()
	if instance is JsonModel:
		return instance
	return null
