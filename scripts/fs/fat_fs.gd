class_name FatFs
extends Node

# in little endian

const entry_amount: int = Consts.BLOCK_COUNT / 2 # 2 byte

static var fat_ptr: int

func init_table() -> void:
	
	fat_ptr = Mem.mem_malloc(entry_amount)
	fat_set(0, 0xFFF0)
	fat_set(1, 0xFFFF)


func fat_get(cluster: int) -> int:
	var low: int = MemOps.read_byte(fat_ptr + cluster * 2)
	var high: int = MemOps.read_byte(fat_ptr + cluster * 2 + 1)
	return low | (high << 8)

func fat_set(cluster: int, val: int) -> void:
	MemOps.store_byte(fat_ptr + cluster * 2, val & 0xFF)
	MemOps.store_byte(fat_ptr + cluster * 2 + 1, (val >> 8) & 0xFF)
