extends Node

# make the "init" node as the main scene, run, then wait till its completion

# roughly 32 MiB

func _init() -> void:
	create_image("res://disk.img")
	Mem.init_heap()
	
	# test
	var ptr: int = Mem.mem_malloc(1024)
	var ptr2: int = Mem.mem_malloc(12)
	var ptr3: int = Mem.mem_malloc(4096)
	var ptr4: int = Mem.mem_malloc(10000)
	print(ptr, ptr2, ptr3, ptr4)
	print(Mem.free_mem_heap, Mem.used_mem_heap)
	
	var bytes: PackedByteArray = "I Love Aha".to_ascii_buffer()
	for i in range(len(bytes)):
		MemOps.store_byte(ptr2 + i, bytes[i])
	for i in range(len(bytes)):
		print(String.chr(MemOps.read_byte(ptr2 + i)))

func create_image(path: String) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		print("Disk image creation failed")
		return
	var empty: PackedByteArray = PackedByteArray()
	empty.resize(Consts.BLOCK_SIZE)
	for i in range(Consts.BLOCK_COUNT):
		f.store_buffer(empty)
	print("Disk image creation success")
	f.close()
