class_name Mem
extends Node

class mem_element:
	var size: int
	var addr: int

static var free_mem_heap: Array[mem_element]
static var used_mem_heap: Array[mem_element]
static var mem_heap_end: int

static func init_heap() -> void:
	Paging.paging_allocate_frame(0)
	var new_mem: mem_element = mem_element.new()
	new_mem.addr = 0
	new_mem.size = 4096
	free_mem_heap.append(new_mem)
	mem_heap_end = 0

func align_up(size: int, to: int) -> int:
	return ((size + to - 1) / to) * to

func can_allocate(size: int) -> bool:
	if (align_up(size, Consts.PAGE_FRAME_SIZE) > 
		Paging.page_frame_manager.free_frames * Consts.PAGE_FRAME_SIZE):
		return false
	return true

func grow_heap(size: int) -> bool:
	if (!can_allocate(size)):
		return false
	var actual_size: int = align_up(size, Consts.PAGE_FRAME_SIZE)
	var amount: int = actual_size / Consts.PAGE_FRAME_SIZE
	for i in range(amount):
		Paging.paging_allocate_frame(mem_heap_end + i * Consts.PAGE_FRAME_SIZE)
	var new_mem: mem_element = mem_element.new()
	new_mem.addr = mem_heap_end
	new_mem.size = actual_size
	free_mem_heap.append(new_mem)
	mem_heap_end += actual_size
	return true
	
# simple first fit
func mem_malloc(size: int) -> int:
	if (!can_allocate(size)):
		return 0
	var found: bool = false
	for i in range(len(mem_heap)):
		if (mem_heap[i].size >= size):
			found = true
			break
		
	
	return 0

func mem_free(ptr: int) -> void:
	pass
