class_name Mem
extends Node

class mem_element:
	var size: int
	var addr: int

static var free_mem_heap: Array[mem_element]
static var used_mem_heap: Array[mem_element]
static var mem_heap_end: int

static func init_heap() -> void:
	Paging.paging_init()
	Paging.paging_allocate_frame(0)
	var new_mem: mem_element = mem_element.new()
	new_mem.addr = 0
	new_mem.size = 4096
	free_mem_heap.append(new_mem)
	mem_heap_end = 4096

static func align_up(size: int, to: int) -> int:
	return ((size + to - 1) / to) * to

static func can_allocate(size: int) -> bool:
	return (size <= Paging.page_frame_manager.free_frames * Consts.PAGE_FRAME_SIZE)

static func grow_heap(size: int) -> bool:
	if (!can_allocate(size)):
		return false
	var actual_size: int = align_up(size, Consts.PAGE_FRAME_SIZE)
	var amount: int = actual_size / Consts.PAGE_FRAME_SIZE
	for i in range(amount):
		Paging.paging_allocate_frame(mem_heap_end + i * Consts.PAGE_FRAME_SIZE)
	var heap_size = len(free_mem_heap)
	if (heap_size > 0 and free_mem_heap[heap_size - 1].addr + free_mem_heap[heap_size - 1].size == mem_heap_end):
		free_mem_heap[heap_size - 1].size += actual_size
	else:
		var new_mem: mem_element = mem_element.new()
		new_mem.addr = mem_heap_end
		new_mem.size = actual_size
		free_mem_heap.append(new_mem)
	mem_heap_end += actual_size
	return true
	
# simple first fit
static func mem_malloc(size: int) -> int:
	var found: bool = false
	var addr: int = -1
	var mem: mem_element = null
	for i in range(len(free_mem_heap)):
		if (free_mem_heap[i].size >= size):
			found = true
			addr = free_mem_heap[i].addr
			mem = free_mem_heap.pop_at(i)
			if (mem.size != size):
				var new: mem_element = mem_element.new()
				new.addr = mem.addr + size
				new.size = mem.size - size
				mem.size = size
				free_mem_heap.insert(i, new)
			break
	
	if (!found):
		if(!grow_heap(size)):
			return -1
		return mem_malloc(size)
	used_mem_heap.append(mem)
	return addr


static func mem_free(ptr: int) -> void:
	var found: bool = false
	var mem: mem_element = null
	for i in range(len(used_mem_heap)):
		if (used_mem_heap[i].addr == ptr):
			found = true
			mem = used_mem_heap.pop_at(i)
			break
	if (!found):
		return
	
	var el_1: int = -1
	var el_2: int = -1
	for i in range(len(free_mem_heap)):
		if (free_mem_heap[i].addr + free_mem_heap[i].size == ptr):
			el_1 = i
		if (free_mem_heap[i].addr == ptr + mem.size):
			el_2 = i
		if (free_mem_heap[i].addr > ptr):
			break
	if (el_2 != -1):
		mem.size += free_mem_heap[el_2].size
		free_mem_heap.pop_at(el_2)
	if (el_1 != -1):
		mem.addr = free_mem_heap[el_1].addr
		mem.size += free_mem_heap[el_1].size
		free_mem_heap.pop_at(el_1)
	for i in range(len(free_mem_heap)):
		if (free_mem_heap[i].addr > mem.addr):
			free_mem_heap.insert(i, mem)
			return
	free_mem_heap.append(mem)
