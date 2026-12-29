class_name Mem
extends Node

class mem_element:
	var size: int
	var addr: int
	var next: int

static var mem_heap: mem_element

func mem_malloc(size: int) -> int:
	return 0

func mem_free(ptr: int) -> void:
	pass
