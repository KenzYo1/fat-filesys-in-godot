class_name FatFs
extends Node

# in little endian

const entry_amount: int = Consts.BLOCK_COUNT / 2 # 2 byte

static var fat_ptr: int

func init_table() -> void:
	Disk.init_disk()
	fat_ptr = Mem.mem_malloc(entry_amount)
	fat_set(0, 0xFFF0)
	fat_set(1, 0xFFFF)
	flush_fat()


func fat_get(cluster: int) -> int:
	var low: int = MemOps.read_byte(fat_ptr + cluster * 2)
	var high: int = MemOps.read_byte(fat_ptr + cluster * 2 + 1)
	return low | (high << 8)

func fat_set(cluster: int, val: int) -> void:
	MemOps.store_byte(fat_ptr + cluster * 2, val & 0xFF)
	MemOps.store_byte(fat_ptr + cluster * 2 + 1, (val >> 8) & 0xFF)

func flush_fat() -> void:
	var buffer: PackedByteArray = []
	buffer.resize(Consts.BLOCK_SIZE)
	for i in range(Consts.SECTORS_PER_FAT):
		for j in range(Consts.BLOCK_SIZE):
			buffer[j] = MemOps.read_byte(fat_ptr + j + i * Consts.BLOCK_SIZE)
		Disk.write_sector(i + Consts.FIRST_FAT_OFF, buffer)
