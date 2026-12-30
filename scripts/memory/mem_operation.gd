class_name MemOps
extends Node

static func translate(vaddr: int) -> int:
	if (!Paging.check_addr(vaddr)):
		return -1
	var pd_idx: int = vaddr >> 22
	var pt_idx: int = (vaddr >> 12) & 0x3FF
	var phys_base: int = (Paging.page_dir[pd_idx][pt_idx]) & ~0xFFF
	return (phys_base | (vaddr & 0xFFF))

static func load_bytes(vaddr: int, size: int) -> bool:
	return false

static func read_bytes(vaddr: int, size: int) -> bool:
	return false
