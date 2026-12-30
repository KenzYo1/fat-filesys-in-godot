class_name Disk
extends Node

static var disk: FileAccess

static func init_disk() -> void:
	create_image("res://disk.img")
	disk = FileAccess.open("res://disk.img", FileAccess.READ_WRITE)

static func create_image(path: String) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		print("Disk image creation failed")
		return
	var empty: PackedByteArray = PackedByteArray()
	empty.resize(Consts.BLOCK_SIZE)
	for i in range(Consts.BLOCK_COUNT):
		f.store_buffer(empty)
	print("Disk image creation success")
	f.close()

static func read_sector(sector: int) -> PackedByteArray:
	return []

static func write_sector(sector: int, buf: PackedByteArray) -> bool:
	return false
