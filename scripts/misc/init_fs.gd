extends Node

# make the "init" node as the main scene, run, then wait till its completion

# roughly 32 MiB
const BLOCK_SIZE: int = 512
const BLOCK_COUNT: int = 65536

func _init() -> void:
	create_image("res://disk.img")

func create_image(path: String) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		print("Disk image creation failed")
		return
	var empty: PackedByteArray = PackedByteArray()
	empty.resize(BLOCK_SIZE)
	for i in range(BLOCK_COUNT):
		f.store_buffer(empty)
	print("Disk image creation success")
	f.close()
