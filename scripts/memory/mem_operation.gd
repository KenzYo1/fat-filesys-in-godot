class_name MemOps
extends Node

static func translate(vaddr: int) -> int:
	if (!Paging.check_addr(vaddr)):
		return -1
	var pd_idx: int = vaddr >> 22
	var pt_idx: int = (vaddr >> 12) & 0x3FF
	var phys_base: int = (Paging.page_dir[pd_idx][pt_idx]) & ~0xFFF
	return (phys_base | (vaddr & 0xFFF))

static func store_byte(vaddr: int, val: int) -> bool:
	var frame_addr: int = translate(vaddr)
	if (frame_addr == -1):
		return false
	Paging.VRAM[frame_addr] = val
	return true

static func read_byte(vaddr: int) -> bool:
	var frame_addr: int = translate(vaddr)
	if (frame_addr == -1):
		return false
	return Paging.VRAM[frame_addr]
	
