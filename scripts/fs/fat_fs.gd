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
	fat_flush()

func fat_get(cluster: int) -> int:
	var low: int = MemOps.read_byte(fat_ptr + cluster * 2)
	var high: int = MemOps.read_byte(fat_ptr + cluster * 2 + 1)
	return low | (high << 8)

func fat_set(cluster: int, val: int) -> void:
	MemOps.store_byte(fat_ptr + cluster * 2, val & 0xFF)
	MemOps.store_byte(fat_ptr + cluster * 2 + 1, (val >> 8) & 0xFF)

func fat_flush() -> void:
	var buffer: PackedByteArray = []
	buffer.resize(Consts.BLOCK_SIZE)
	for i in range(Consts.SECTORS_PER_FAT):
		for j in range(Consts.BLOCK_SIZE):
			buffer[j] = MemOps.read_byte(fat_ptr + j + i * Consts.BLOCK_SIZE)
		Disk.write_sector(i + Consts.FIRST_FAT_OFF, buffer)

# A file metadata has 32 bytes:
# [0--7] name
# [8--10] ext
# [11] attributes
# [12--21] reserved
# [22--23] last modified time
# [24--25] last modified date
# [26--27] first cluster
# [28--31] file size
 
func fat_alloc_block(size: int) -> int:
	return 0

func fat_free_block(block_addr: int) -> bool:
	return false

func fat_create_file(parent_cluster: int, metadata: PackedByteArray) -> int:
	return 0

func fat_create_dir(parent_cluster: int) -> int:
	return 0

func fat_read_file(first_cluster: int) -> int:
	return 0

func fat_update_file(first_cluster: int, buf: PackedByteArray) -> int:
	return 0

func fat_delete_file(first_cluster: int) -> int:
	return 0

func fat_delete_dir(first_cluster: int) -> int:
	return 0
