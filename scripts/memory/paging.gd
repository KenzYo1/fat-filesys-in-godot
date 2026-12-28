class_name Paging
extends Node

# the classsiccc two level paging for 32 bit address

# Both the page dirs and the table entries use a whole integer
# the bit fields follow the classic architecture:
# [0]: Present
# [1]: Read/Write
# [2]: User/Supervisor
# [3]: Write-Through
# [4]: Cache-Disable
# [5]: Accessed
# [6]: Available
# [7]: Page size, always 0
# [8--11]: reserved
# [12--31]: phys_base_addr

var page_dir: Array[PackedInt32Array] = []

func _init() -> void:
	page_dir.resize(1024)

func get_table(d: int) -> PackedInt32Array:
	if page_dir[d].is_empty():
		page_dir[d].resize(1024)
		page_dir[d].fill(0)
	return page_dir[d]
