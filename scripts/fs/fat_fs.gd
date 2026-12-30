class_name FatFs
extends Node

# in little endian

const entry_amount: int = Consts.BLOCK_COUNT / 2 # 2 byte

static var fat_ptr: int
static var next_free: int

func init_table() -> void:
	Disk.init_disk()
	fat_ptr = Mem.mem_malloc(entry_amount)
	fat_set(0, 0xFFF0)
	fat_set(1, 0xFFFF)
	fat_flush()
	next_free = 2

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
 
func fat_alloc_block(val: int) -> int:
	var i: int = next_free
	while (i < Consts.BLOCK_COUNT and fat_get(i) != 0):
		i += 1
	if (i >= Consts.BLOCK_COUNT):
		return -1
	fat_set(i, val)
	next_free = i + 1
	return i

func fat_free_block(cluster: int) -> bool:
	if (cluster < 2 or cluster >= Consts.BLOCK_COUNT or fat_get(cluster) == 0):
		return false
	fat_set(cluster, 0x00)
	if (next_free > 2):
		next_free -= 1
	return true

func fat_store_metadata(parent_cluster: int, metadata: PackedByteArray) -> int:
	if (len(metadata) != Consts.METADATA_SIZE):
		return Consts.ERROR.METADATA_ERROR
	var sector: int = 0
	var offset: int = 0
	var found: bool = false
	if (parent_cluster == 0):
		var amount: int = Consts.ROOT_SECTORS
		while (sector < amount and not found):
			var buf: PackedByteArray = Disk.read_sector(Consts.FIRST_ROOT_OFF + sector)
			for j in range(0, Consts.BLOCK_SIZE, 32):
				if (buf[j] == Consts.FREE or buf[j] == Consts.DELETED):
					found = true
					offset = j
					break
			if (not found):
				sector += 1
		if (not found):
			return Consts.ERROR.ROOT_FULL
	else:
		sector = parent_cluster
		while (sector != Consts.FAT_EOF and not found):
			var buf: PackedByteArray = Disk.read_sector(sector)
			for j in range(0, Consts.BLOCK_SIZE, 32):
				if (buf[j] == Consts.FREE or buf[j] == Consts.DELETED):
					found = true
					offset = j
					break
			if (not found):
				sector = fat_get(sector)
		if (not found):
			return Consts.ERROR.DIR_FULL
	
	Disk.disk.seek(sector * Consts.BLOCK_SIZE + offset)
	Disk.disk.store_buffer(metadata)
	return 0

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
