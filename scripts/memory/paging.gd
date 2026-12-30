class_name Paging
extends Node

# vRAM 
static var VRAM: Array[PackedByteArray]

# the classsiccc two level paging for 32 bit address

# Both the page dirs and the table entries use a whole integer
# the bit fields follow the classic architecture:
# [0]: Present
# [1]: Read/Write
# [2]: User/Supervisor
# [3]: Write-Through
# [4]: Cache-Disable
# [5]: Accessed
# [6]: Available
# [7]: Page size, always 0
# [8--11]: reserved
# [12--31]: phys_base_addr

static var page_dir: Array[PackedInt32Array] = []

class pf_manager:
	var frames: PackedByteArray
	var free_frames: int

static var page_frame_manager: pf_manager = pf_manager.new()

static func paging_init() -> void:
	VRAM.resize(Consts.PAGE_FRAME_COUNT)
	for i in range(Consts.PAGE_FRAME_COUNT):
		VRAM[i].resize(Consts.PAGE_FRAME_SIZE)
	page_dir.resize(1024)
	page_frame_manager.frames.resize(Consts.PAGE_FRAME_COUNT)
	page_frame_manager.frames.fill(0)
	page_frame_manager.free_frames = Consts.PAGE_FRAME_COUNT

static func paging_get_table(d: int) -> PackedInt32Array:
	if page_dir[d].is_empty():
		page_dir[d].resize(1024)
		page_dir[d].fill(0)
	return page_dir[d]

static func paging_allocate_frame(virt_addr: int) -> bool:
	var i: int = 0
	while (i < page_frame_manager.free_frames && page_frame_manager.frames[i]):
		i+=1
	if (i >= Consts.PAGE_FRAME_COUNT):
		return false
	
	var pd_idx: int = virt_addr >> 22
	var pt_idx: int = (virt_addr >> 12) & 0x3FF
	
	var table: PackedInt32Array = paging_get_table(pd_idx) # to make sure that, if it doesnt exist yet we map it
	if (table[pt_idx] & 1): return false
	page_dir[pd_idx][pt_idx] = (i * Consts.PAGE_FRAME_SIZE) | (0b111)
	page_frame_manager.frames[i] = true
	page_frame_manager.free_frames -= 1
	return true

static func paging_free_frame(virt_addr: int) -> bool:
	var pd_idx: int = virt_addr >> 22
	var pt_idx: int = (virt_addr >> 12) & 0x3FF
	var table: PackedInt32Array = page_dir[pd_idx]
	if (table[pt_idx] & 0): return false
	var frame_idx: int = (table[pt_idx] >> 12) / Consts.PAGE_FRAME_SIZE
	if (frame_idx > Consts.PAGE_FRAME_COUNT): return false
	page_frame_manager.frames[frame_idx] = false
	page_frame_manager.free_frames += 1
	table[pt_idx] = 0
	return true

static func check_addr(virt_addr: int) -> bool:
	var pd_idx: int = virt_addr >> 22
	var pt_idx: int = (virt_addr >> 12) & 0x3FF
	return (page_dir[pd_idx][pt_idx] & 0)
