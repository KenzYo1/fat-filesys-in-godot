class_name Disk
extends Node

static var disk: FileAccess

static func init_disk() -> void:
	create_image("res://disk.img")
	disk = FileAccess.open("res://disk.img", FileAccess.READ_WRITE)
	var first_sector: PackedByteArray = []
	var name: PackedByteArray = "ILoveAha".to_ascii_buffer()
	first_sector.resize(Consts.BLOCK_SIZE)
	for i in range(3, 11):
		first_sector[i] = name[i-3]
	first_sector[11] = Consts.BLOCK_SIZE
	first_sector[13] = Consts.SECTOR_PER_CLUSTER
	first_sector[14] = Consts.RESERVED_SECTORS
	first_sector[16] = Consts.NUM_OF_FATS
	first_sector[17] = Consts.ROOT_ENTRIES
	first_sector[32] = Consts.BLOCK_COUNT
	first_sector[510] = 0x55
	first_sector[511] = 0xAA 
	write_sector(0, first_sector)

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
	disk.seek(sector * Consts.BLOCK_SIZE)
	return disk.get_buffer(Consts.BLOCK_SIZE)

static func write_sector(sector: int, buf: PackedByteArray) -> bool:
	if (sector < 0 or sector >= Consts.BLOCK_COUNT or len(buf) != Consts.BLOCK_SIZE):
		return false
	disk.seek(sector * Consts.BLOCK_SIZE)
	disk.store_buffer(buf)
	return disk.get_error() == OK

# Disk is partitioned as such (sectors):
# [0] boot
# [1--64] FAT
# [65--96] Root entries
# [97--65535] data 
