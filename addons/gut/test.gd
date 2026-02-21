class_name GutTest
extends Node

func assert_true(value, text: String = "") -> void:
	if not value:
		printerr("FAIL: ", text if text else "assert_true failed")
	else:
		print("PASS: ", text if text else "assert_true")

func assert_false(value, text: String = "") -> void:
	assert_true(not value, text if text else "assert_false")

func assert_eq(a, b, text: String = "") -> void:
	if a != b:
		printerr("FAIL: ", text, " (", a, " != ", b, ")")
	else:
		print("PASS: ", text if text else str("assert_eq ", a))

func assert_ne(a, b, text: String = "") -> void:
	if a == b:
		printerr("FAIL: ", text, " (values are equal: ", a, ")")
	else:
		print("PASS: ", text if text else str("assert_ne"))

func assert_not_null(value, text: String = "") -> void:
	assert_true(value != null, text if text else "assert_not_null")

func assert_null(value, text: String = "") -> void:
	assert_true(value == null, text if text else "assert_null")

func assert_has(obj, key, text: String = "") -> void:
	assert_true(key in obj, text if text else str("assert_has ", key))

func assert_gt(a, b, text: String = "") -> void:
	assert_true(a > b, text if text else str(a, " > ", b))

func assert_lt(a, b, text: String = "") -> void:
	assert_true(a < b, text if text else str(a, " < ", b))

func before_each() -> void:
	pass

func after_each() -> void:
	pass
