class_name Consts
extends Node

const PAGE_FRAME_SIZE: int = (1 << 12) # 4096 or 4 KIB paging
const VRAM_SIZE: int = (1 << 22) # 4 MiB ram
const PAGE_FRAME_COUNT: int = VRAM_SIZE / PAGE_FRAME_SIZE

const METADATA_SIZE: int = 32
const DELETED: int = 0xE5
const FREE: int = 0

const BLOCK_SIZE: int = 512
const BLOCK_COUNT: int = 65536
const SECTOR_PER_CLUSTER: int = 4
const RESERVED_SECTORS: int = 1

const NUM_OF_FATS: int = 1
const SECTORS_PER_FAT: int = BLOCK_COUNT / 2 / BLOCK_SIZE
const ROOT_ENTRIES: int = 512
const ROOT_SECTORS: int = ROOT_ENTRIES * METADATA_SIZE / BLOCK_SIZE

const FIRST_FAT_OFF: int = 1
const FAT_EOF: int = 0xFFF8

const FIRST_ROOT_OFF: int = FIRST_FAT_OFF + SECTORS_PER_FAT - 1
const FIRST_DATA_OFF: int = FIRST_FAT_OFF + SECTORS_PER_FAT + ROOT_SECTORS
enum ERROR {
	METADATA_ERROR,
	ROOT_FULL,
	DIR_FULL,
	DISK_FULL,
}
