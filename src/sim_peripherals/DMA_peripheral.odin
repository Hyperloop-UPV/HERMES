#+vet style
#+vet unused
#+vet unused-variables
#+vet unused-imports
#+vet shadowing
package peripherals

/* File containing a DMA peripheral
 *
 * Created on: 1 Jan. 2027
 *   Author: aleks
 */

import "core:time"
import mcu "mcu:stm32h723xx"

// ============================================================================
// RCC_AHB1ENR DMA clock enable bits
// ============================================================================
@(private = "file")
RCC_AHB1ENR_DMA1EN_Offset :: 0
@(private = "file")
RCC_AHB1ENR_DMA2EN_Offset :: 1

// ============================================================================
// DMA_SxCR (Stream x Configuration Register)
// ============================================================================

// Memory burst transfer configuration
@(private = "file")
SxCR_MBURST_Offset :: 23
@(private = "file")
SxCR_MBURST_Mask :: 0b11 << SxCR_MBURST_Offset
@(private = "file")
SxCR_MBURST_Single :: 0b00 << SxCR_MBURST_Offset
@(private = "file")
SxCR_MBURST_INCR4 :: 0b01 << SxCR_MBURST_Offset
@(private = "file")
SxCR_MBURST_INCR8 :: 0b10 << SxCR_MBURST_Offset
@(private = "file")
SxCR_MBURST_INCR16 :: 0b11 << SxCR_MBURST_Offset

// Peripheral burst transfer configuration
@(private = "file")
SxCR_PBURST_Offset :: 21
@(private = "file")
SxCR_PBURST_Mask :: 0b11 << SxCR_PBURST_Offset
@(private = "file")
SxCR_PBURST_Single :: 0b00 << SxCR_PBURST_Offset
@(private = "file")
SxCR_PBURST_INCR4 :: 0b01 << SxCR_PBURST_Offset
@(private = "file")
SxCR_PBURST_INCR8 :: 0b10 << SxCR_PBURST_Offset
@(private = "file")
SxCR_PBURST_INCR16 :: 0b11 << SxCR_PBURST_Offset

// Bufferable transfers enable/disable
@(private = "file")
SxCR_TRBUFF_Offset :: 20

// Current target (only in double buffer mode: 0 -> M0AR, 1 -> M1AR)
@(private = "file")
SxCR_CT_Offset :: 19

// Double buffer mode
@(private = "file")
SxCR_DBM_Offset :: 18

// Priority level
@(private = "file")
SxCR_PL_Offset :: 16
@(private = "file")
SxCR_PL_Mask :: 0b11 << SxCR_PL_Offset
@(private = "file")
SxCR_PL_Low :: 0b00 << SxCR_PL_Offset
@(private = "file")
SxCR_PL_Medium :: 0b01 << SxCR_PL_Offset
@(private = "file")
SxCR_PL_High :: 0b10 << SxCR_PL_Offset
@(private = "file")
SxCR_PL_VeryHigh :: 0b11 << SxCR_PL_Offset

// Peripheral increment offset size (0 -> PSIZE, 1 -> fixed 32-bit)
@(private = "file")
SxCR_PINCOS_Offset :: 15

// Memory data size
@(private = "file")
SxCR_MSIZE_Offset :: 13
@(private = "file")
SxCR_MSIZE_Mask :: 0b11 << SxCR_MSIZE_Offset
@(private = "file")
SxCR_MSIZE_Byte :: 0b00 << SxCR_MSIZE_Offset // 8-bit
@(private = "file")
SxCR_MSIZE_Half :: 0b01 << SxCR_MSIZE_Offset // 16-bit
@(private = "file")
SxCR_MSIZE_Word :: 0b10 << SxCR_MSIZE_Offset // 32-bit

// Peripheral data size
@(private = "file")
SxCR_PSIZE_Offset :: 11
@(private = "file")
SxCR_PSIZE_Mask :: 0b11 << SxCR_PSIZE_Offset
@(private = "file")
SxCR_PSIZE_Byte :: 0b00 << SxCR_PSIZE_Offset // 8-bit
@(private = "file")
SxCR_PSIZE_Half :: 0b01 << SxCR_PSIZE_Offset // 16-bit
@(private = "file")
SxCR_PSIZE_Word :: 0b10 << SxCR_PSIZE_Offset // 32-bit

// Memory / Peripheral increment mode
@(private = "file")
SxCR_MINC_Offset :: 10
@(private = "file")
SxCR_PINC_Offset :: 9

// Circular mode
@(private = "file")
SxCR_CIRC_Offset :: 8

// Data transfer direction
@(private = "file")
SxCR_DIR_Offset :: 6
@(private = "file")
SxCR_DIR_Mask :: 0b11 << SxCR_DIR_Offset
@(private = "file")
SxCR_DIR_P2M :: 0b00 << SxCR_DIR_Offset // Peripheral-to-memory
@(private = "file")
SxCR_DIR_M2P :: 0b01 << SxCR_DIR_Offset // Memory-to-peripheral
@(private = "file")
SxCR_DIR_M2M :: 0b10 << SxCR_DIR_Offset // Memory-to-memory

// Peripheral flow controller
@(private = "file")
SxCR_PFCTRL_Offset :: 5

// Interrupt enables
@(private = "file")
SxCR_TCIE_Offset :: 4 // Transfer complete
@(private = "file")
SxCR_HTIE_Offset :: 3 // Half transfer
@(private = "file")
SxCR_TEIE_Offset :: 2 // Transfer error
@(private = "file")
SxCR_DMEIE_Offset :: 1 // Direct mode error

// Stream enable
@(private = "file")
SxCR_EN_Offset :: 0

// ============================================================================
// DMA_SxNDTR (Stream x Number of Data Register)
// ============================================================================
@(private = "file")
SxNDT_Offset :: 0
@(private = "file")
SxNDT_Mask :: 0xFFFF << SxNDT_Offset

// ============================================================================
// DMA_SxFCR (Stream x FIFO Control Register)
// ============================================================================
@(private = "file")
SxFCR_FEIE_Offset :: 7 // FIFO error interrupt enable
@(private = "file")
SxFCR_FS_Offset :: 3 // FIFO status (ReadOnly)
@(private = "file")
SxFCR_FS_Mask :: 0b111 << SxFCR_FS_Offset
@(private = "file")
SxFCR_DMDIS_Offset :: 2 // Direct mode disable (1 = FIFO mode)
@(private = "file")
SxFCR_FTH_Offset :: 0 // FIFO threshold selection
@(private = "file")
SxFCR_FTH_Mask :: 0b11 << SxFCR_FTH_Offset

// ============================================================================
// DMA_LISR / HISR / LIFCR / HIFCR (Interrupt Status & Flag Clear Registers)
// ============================================================================
// Each register holds 4 streams (LISR/LIFCR: streams 0..3, HISR/HIFCR: streams 4..7)
// Base bit offset within LISR/HISR/LIFCR/HIFCR for stream (stream_idx % 4):
//   0 -> 0,  1 -> 6,  2 -> 16,  3 -> 22
// Relative flag bit offsets from the stream's base offset:
@(private = "file")
ISR_FEIF_RelOffset :: 0 // FIFO error
@(private = "file")
ISR_DMEIF_RelOffset :: 2 // Direct mode error
@(private = "file")
ISR_TEIF_RelOffset :: 3 // Transfer error
@(private = "file")
ISR_HTIF_RelOffset :: 4 // Half transfer
@(private = "file")
ISR_TCIF_RelOffset :: 5 // Transfer complete

// Valid clearable flag mask for LISR/HISR/LIFCR/HIFCR (all 4 streams' 5 flags)
@(private = "file")
ISR_STREAM_FLAGS_Mask :: (1 << 0) | (1 << 2) | (1 << 3) | (1 << 4) | (1 << 5)

@(private = "file")
DMA_Controller :: struct {
	registers:         ^mcu.DMA,
	AHB1ENR:           ^u32,
	controller_number: u8,
	RCC_bit:           u8,
}

@(private = "file")
DMA_Stream :: struct {
	registers:            ^mcu.DMA_Stream,
	controller_registers: ^mcu.DMA,
	interruption_number:  u8,
	AHB1ENR:              ^u32,
	RCC_bit:              u8,
	stream_number:        u8,
}
// DMA controllers
DMA_Controller_generic_setup :: proc(memory: ^Memory, ctx: ^DMA_Controller) -> rawptr {
	ctx.AHB1ENR = &memory.RCC_base.AHB1ENR
	ctx.registers.HISR = 0 // on starting a new controller LISR/HISR/LIFCR/HIFCR are 0
	ctx.registers.LISR = 0 // on starting a new controller LISR/HISR/LIFCR/HIFCR are 0
	ctx.registers.HIFCR = 0 // on starting a new controller LISR/HISR/LIFCR/HIFCR are 0
	ctx.registers.LIFCR = 0 // on starting a new controller LISR/HISR/LIFCR/HIFCR are 0

	return cast(rawptr)ctx
}
DMA1_setup :: proc(rawctx: rawptr) -> rawptr {

	memory := cast(^Memory)rawctx
	ctx := new(DMA_Controller, memory.arena_allocator)
	ctx.RCC_bit = RCC_AHB1ENR_DMA1EN_Offset
	ctx.controller_number = 1
	ctx.registers = memory.DMA1_base
	return DMA_Controller_generic_setup(memory, ctx)
}
DMA2_setup :: proc(rawctx: rawptr) -> rawptr {
	memory := cast(^Memory)rawctx
	ctx := new(DMA_Controller, memory.arena_allocator)
	ctx.RCC_bit = RCC_AHB1ENR_DMA2EN_Offset
	ctx.controller_number = 2
	ctx.registers = memory.DMA2_base
	return DMA_Controller_generic_setup(memory, ctx)
}
DMA_controller_handler :: proc(rawctx, this_rawctx: rawptr) {
	ctx := cast(^DMA_Controller)this_rawctx
	if ctx.AHB1ENR^ & (1 << ctx.RCC_bit) == 0 { 	// controller is down
		return
	}
	if ctx.registers.LIFCR != 0 {
		ctx.registers.LISR &~= ctx.registers.LIFCR
		ctx.registers.LIFCR = 0
	}
	if ctx.registers.HIFCR != 0 {
		ctx.registers.HISR &~= ctx.registers.HIFCR
		ctx.registers.HIFCR = 0
	}
}

DMA_controller_step :: proc(rawctx, this_rawctx: rawptr, step_time: time.Duration) {}

//DMA streams

DMA_Stream_generic_setup :: proc(memory: ^Memory, ctx: ^DMA_Stream) -> rawptr {
	ctx.AHB1ENR = &memory.RCC_base.AHB1ENR
	ctx.registers.CR = 0 // on starting a new stream CR/M0AR/M1AR/NDTR are 0
	ctx.registers.M0AR = 0 // on starting a new stream CR/M0AR/M1AR/NDTR are 0
	ctx.registers.M1AR = 0 // on starting a new stream CR/M0AR/M1AR/NDTR are 0
	ctx.registers.NDTR = 0 // on starting a new stream CR/M0AR/M1AR/NDTR are 0
	ctx.registers.PAR = 0 // on starting a new stream CR/M0AR/M1AR/NDTR are 0
	ctx.registers.FCR = 0x21 // on starting a new stream FCR is 0x21
	return cast(rawptr)ctx
}

DMA1_Stream0_setup :: proc(rawctx: rawptr) -> rawptr {
	memory := cast(^Memory)rawctx
	ctx := new(DMA_Stream, memory.arena_allocator)
	ctx.registers = memory.DMA1_Stream0_base
	ctx.controller_registers = memory.DMA1_base
	ctx.stream_number = 0
	ctx.RCC_bit = RCC_AHB1ENR_DMA1EN_Offset
	ctx.interruption_number = mcu.DMA1_Stream0_IRQn
	return DMA_Stream_generic_setup(memory, ctx)
}

DMA1_Stream1_setup :: proc(rawctx: rawptr) -> rawptr {
	memory := cast(^Memory)rawctx
	ctx := new(DMA_Stream, memory.arena_allocator)
	ctx.registers = memory.DMA1_Stream1_base
	ctx.controller_registers = memory.DMA1_base
	ctx.stream_number = 1
	ctx.RCC_bit = RCC_AHB1ENR_DMA1EN_Offset
	ctx.interruption_number = mcu.DMA1_Stream1_IRQn
	return DMA_Stream_generic_setup(memory, ctx)
}

DMA1_Stream2_setup :: proc(rawctx: rawptr) -> rawptr {
	memory := cast(^Memory)rawctx
	ctx := new(DMA_Stream, memory.arena_allocator)
	ctx.registers = memory.DMA1_Stream2_base
	ctx.controller_registers = memory.DMA1_base
	ctx.stream_number = 2
	ctx.RCC_bit = RCC_AHB1ENR_DMA1EN_Offset
	ctx.interruption_number = mcu.DMA1_Stream2_IRQn
	return DMA_Stream_generic_setup(memory, ctx)
}

DMA1_Stream3_setup :: proc(rawctx: rawptr) -> rawptr {
	memory := cast(^Memory)rawctx
	ctx := new(DMA_Stream, memory.arena_allocator)
	ctx.registers = memory.DMA1_Stream3_base
	ctx.controller_registers = memory.DMA1_base
	ctx.stream_number = 3
	ctx.RCC_bit = RCC_AHB1ENR_DMA1EN_Offset
	ctx.interruption_number = mcu.DMA1_Stream3_IRQn
	return DMA_Stream_generic_setup(memory, ctx)
}

DMA1_Stream4_setup :: proc(rawctx: rawptr) -> rawptr {
	memory := cast(^Memory)rawctx
	ctx := new(DMA_Stream, memory.arena_allocator)
	ctx.registers = memory.DMA1_Stream4_base
	ctx.controller_registers = memory.DMA1_base
	ctx.stream_number = 4
	ctx.RCC_bit = RCC_AHB1ENR_DMA1EN_Offset
	ctx.interruption_number = mcu.DMA1_Stream4_IRQn
	return DMA_Stream_generic_setup(memory, ctx)
}

DMA1_Stream5_setup :: proc(rawctx: rawptr) -> rawptr {
	memory := cast(^Memory)rawctx
	ctx := new(DMA_Stream, memory.arena_allocator)
	ctx.registers = memory.DMA1_Stream5_base
	ctx.controller_registers = memory.DMA1_base
	ctx.stream_number = 5
	ctx.RCC_bit = RCC_AHB1ENR_DMA1EN_Offset
	ctx.interruption_number = mcu.DMA1_Stream5_IRQn
	return DMA_Stream_generic_setup(memory, ctx)
}

DMA1_Stream6_setup :: proc(rawctx: rawptr) -> rawptr {
	memory := cast(^Memory)rawctx
	ctx := new(DMA_Stream, memory.arena_allocator)
	ctx.registers = memory.DMA1_Stream6_base
	ctx.controller_registers = memory.DMA1_base
	ctx.stream_number = 6
	ctx.RCC_bit = RCC_AHB1ENR_DMA1EN_Offset
	ctx.interruption_number = mcu.DMA1_Stream6_IRQn
	return DMA_Stream_generic_setup(memory, ctx)
}

DMA1_Stream7_setup :: proc(rawctx: rawptr) -> rawptr {
	memory := cast(^Memory)rawctx
	ctx := new(DMA_Stream, memory.arena_allocator)
	ctx.registers = memory.DMA1_Stream7_base
	ctx.controller_registers = memory.DMA1_base
	ctx.stream_number = 7
	ctx.RCC_bit = RCC_AHB1ENR_DMA1EN_Offset
	ctx.interruption_number = mcu.DMA1_Stream7_IRQn
	return DMA_Stream_generic_setup(memory, ctx)
}

DMA2_Stream0_setup :: proc(rawctx: rawptr) -> rawptr {
	memory := cast(^Memory)rawctx
	ctx := new(DMA_Stream, memory.arena_allocator)
	ctx.registers = memory.DMA2_Stream0_base
	ctx.controller_registers = memory.DMA2_base
	ctx.stream_number = 0
	ctx.RCC_bit = RCC_AHB1ENR_DMA2EN_Offset
	ctx.interruption_number = mcu.DMA2_Stream0_IRQn
	return DMA_Stream_generic_setup(memory, ctx)
}

DMA2_Stream1_setup :: proc(rawctx: rawptr) -> rawptr {
	memory := cast(^Memory)rawctx
	ctx := new(DMA_Stream, memory.arena_allocator)
	ctx.registers = memory.DMA2_Stream1_base
	ctx.controller_registers = memory.DMA2_base
	ctx.stream_number = 1
	ctx.RCC_bit = RCC_AHB1ENR_DMA2EN_Offset
	ctx.interruption_number = mcu.DMA2_Stream1_IRQn
	return DMA_Stream_generic_setup(memory, ctx)
}

DMA2_Stream2_setup :: proc(rawctx: rawptr) -> rawptr {
	memory := cast(^Memory)rawctx
	ctx := new(DMA_Stream, memory.arena_allocator)
	ctx.registers = memory.DMA2_Stream2_base
	ctx.controller_registers = memory.DMA2_base
	ctx.stream_number = 2
	ctx.RCC_bit = RCC_AHB1ENR_DMA2EN_Offset
	ctx.interruption_number = mcu.DMA2_Stream2_IRQn
	return DMA_Stream_generic_setup(memory, ctx)
}

DMA2_Stream3_setup :: proc(rawctx: rawptr) -> rawptr {
	memory := cast(^Memory)rawctx
	ctx := new(DMA_Stream, memory.arena_allocator)
	ctx.registers = memory.DMA2_Stream3_base
	ctx.controller_registers = memory.DMA2_base
	ctx.stream_number = 3
	ctx.RCC_bit = RCC_AHB1ENR_DMA2EN_Offset
	ctx.interruption_number = mcu.DMA2_Stream3_IRQn
	return DMA_Stream_generic_setup(memory, ctx)
}

DMA2_Stream4_setup :: proc(rawctx: rawptr) -> rawptr {
	memory := cast(^Memory)rawctx
	ctx := new(DMA_Stream, memory.arena_allocator)
	ctx.registers = memory.DMA2_Stream4_base
	ctx.controller_registers = memory.DMA2_base
	ctx.stream_number = 4
	ctx.RCC_bit = RCC_AHB1ENR_DMA2EN_Offset
	ctx.interruption_number = mcu.DMA2_Stream4_IRQn
	return DMA_Stream_generic_setup(memory, ctx)
}


DMA2_Stream5_setup :: proc(rawctx: rawptr) -> rawptr {
	memory := cast(^Memory)rawctx
	ctx := new(DMA_Stream, memory.arena_allocator)
	ctx.registers = memory.DMA2_Stream5_base
	ctx.controller_registers = memory.DMA2_base
	ctx.stream_number = 5
	ctx.RCC_bit = RCC_AHB1ENR_DMA2EN_Offset
	ctx.interruption_number = mcu.DMA2_Stream5_IRQn
	return DMA_Stream_generic_setup(memory, ctx)
}

DMA2_Stream6_setup :: proc(rawctx: rawptr) -> rawptr {
	memory := cast(^Memory)rawctx
	ctx := new(DMA_Stream, memory.arena_allocator)
	ctx.registers = memory.DMA2_Stream6_base
	ctx.controller_registers = memory.DMA2_base
	ctx.stream_number = 6
	ctx.RCC_bit = RCC_AHB1ENR_DMA2EN_Offset
	ctx.interruption_number = mcu.DMA2_Stream6_IRQn
	return DMA_Stream_generic_setup(memory, ctx)
}

DMA2_Stream7_setup :: proc(rawctx: rawptr) -> rawptr {
	memory := cast(^Memory)rawctx
	ctx := new(DMA_Stream, memory.arena_allocator)
	ctx.registers = memory.DMA2_Stream7_base
	ctx.controller_registers = memory.DMA2_base
	ctx.stream_number = 7
	ctx.RCC_bit = RCC_AHB1ENR_DMA2EN_Offset
	ctx.interruption_number = mcu.DMA2_Stream7_IRQn
	return DMA_Stream_generic_setup(memory, ctx)
}


DMA_Stream_handler :: proc(rawctx, this_rawctx: rawptr) {}

DMA_Stream_step :: proc(rawctx, this_rawctx: rawptr, step_time: time.Duration) {}
