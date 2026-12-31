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

func dir_sectors(cluster: int) -> Array[int]:
	var sectors: Array[int] = []
	if (cluster == 0):
		for i in range(Consts.ROOT_SECTORS):
			sectors.append(i + Consts.FIRST_ROOT_OFF)
	else:
		while (cluster >= 2 and cluster <= Consts.FAT_EOF):
			var first: int = Consts.FIRST_DATA_OFF + (cluster - 2) * Consts.SECTOR_PER_CLUSTER
			for i in range(Consts.SECTOR_PER_CLUSTER):
				sectors.append(first + i)
			cluster = fat_get(cluster)
	return sectors

func fat_store_metadata(parent_cluster: int, metadata: PackedByteArray) -> int:
	if (len(metadata) != Consts.METADATA_SIZE):
		return Consts.ERROR.METADATA_ERROR
	var sectors: Array[int] = dir_sectors(parent_cluster)
	var s: int = sectors[0]
	var off: int = 0
	var found: bool = false
	var i: int = 0
	
	while (i < len(sectors) and not found):
		s = sectors[i]
		var buf: PackedByteArray = Disk.read_sector(s)
		for j in range(0, Consts.BLOCK_SIZE, 32):
			if (buf[j] == Consts.FREE or buf[j] == Consts.DELETED):
				found = true
				off = j
				break
		i += 1
	if (not found):
		return Consts.ERROR.ROOT_FULL if parent_cluster == 0 else Consts.ERROR.DIR_FULL
	Disk.disk.seek(s * Consts.BLOCK_SIZE + off)
	Disk.disk.store_buffer(metadata)
	return 0

func fat_free_chain(first_cluster: int) -> void:
	while (first_cluster >= 2 and first_cluster <= Consts.FAT_EOF):
		var next: int = fat_get(first_cluster)
		if (not fat_free_block(first_cluster)):
			break
		first_cluster = next

func fat_create_file(parent_cluster: int, metadata: PackedByteArray) -> int:
	if (len(metadata) != Consts.METADATA_SIZE):
		return Consts.ERROR.METADATA_ERROR
	var size: int = metadata.decode_u32(28)
	var cluster_size = Consts.SECTOR_PER_CLUSTER * Consts.BLOCK_SIZE
	var amount: int = Mem.align_up(size, cluster_size) / cluster_size
	var first: int = 0
	var prev: int = 0
	for i in range(amount):
		var cluster: int = fat_alloc_block(Consts.FAT_EOF)
		if (cluster == -1):
			fat_free_chain(first)
		if (amount == 0):
			first = cluster
		else:
			fat_set(prev, cluster)
		prev = cluster
	metadata.encode_u16(26, first)
	var res = fat_store_metadata(parent_cluster, metadata)
	if (res != 0):
		fat_free_chain(first)
	fat_flush()
	return res

func fat_create_dir(parent_cluster: int, metadata: PackedByteArray) -> int:
	if (len(metadata) != Consts.METADATA_SIZE or metadata[11] != 0x10):
		return Consts.ERROR.METADATA_ERROR
	var cluster: int = fat_alloc_block(Consts.FAT_EOF)
	if (cluster == -1):
		fat_free_chain(cluster)
		return Consts.ERROR.DIR_FULL
	var buf: PackedByteArray = []
	buf.resize(512)
	buf.fill(0)
	var first: int = Consts.FIRST_DATA_OFF + (cluster - 2) * Consts.SECTOR_PER_CLUSTER
	for i in range(Consts.SECTOR_PER_CLUSTER):
		Disk.write_sector(first + i, buf)
	# first entry
	buf[0] = '.'.unicode_at(0)
	buf[11] = 0x10
	buf.encode_s16(26, cluster)
	# second entry
	buf[32] = '.'.unicode_at(0)
	buf[33] = '.'.unicode_at(0)
	buf[32 + 11] = 0x10
	buf.encode_u16(32 + 26, parent_cluster)
	Disk.write_sector(first, buf)
	
	metadata.encode_u16(26, cluster)
	var result: int = fat_store_metadata(parent_cluster, metadata)
	if (result != 0):
		fat_free_chain(cluster)
	fat_flush()
	return result

func fat_read_file(first_cluster: int, amount: int) -> PackedByteArray:
	var buf: PackedByteArray = []
	var c: int = first_cluster
	while (c >= 2 and c < Consts.FAT_EOF and len(buf) < amount):
		var first: int = Consts.FIRST_DATA_OFF + (c - 2) * Consts.SECTOR_PER_CLUSTER
		for i in range(Consts.SECTOR_PER_CLUSTER):
			buf.append_array(Disk.read_sector(first + i))
		c = fat_get(c)
		if (len(buf) > amount):
			buf.resize(amount)
	return buf

func fat_update_file(first_cluster: int, buf: PackedByteArray) -> int:
	return 0

func fat_delete_file(first_cluster: int) -> int:
	return 0

func fat_delete_dir(first_cluster: int) -> int:
	return 0
