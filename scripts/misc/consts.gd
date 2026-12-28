class_name Consts
extends Node

const BLOCK_SIZE: int = 512
const BLOCK_COUNT: int = 65536

const PAGE_FRAME_SIZE: int = (1 << 12) # 4096 or 4 KIB paging
const VRAM_SIZE: int = (1 << 22) # 4 MiB ram
const PAGE_FRAME_COUNT: int = VRAM_SIZE / PAGE_FRAME_SIZE
