# Module map

## Capabilities

Distribution `tigr_daomaidbt` exposes `import daomaidbt`.

| Capability | Public API | Verified targets |
| --- | --- | --- |
| Flat, bounds-checked guest RAM | `GuestMemory(size)`, `.load(data, base)`, `.read_u8/u16/u32`, `.write_u8/u16/u32`, `.read_i8_sext/i16_sext` | windows-x64 (`daomai run`) |
| MMIO device dispatch | `GuestMemory.map_mmio(base, size, read, write)` | windows-x64 (`daomai run`) |
| RV32I field decode (pure functions) | `opcode`, `rd`, `rs1`, `rs2`, `funct3`, `funct7`, `imm_i`, `imm_s`, `imm_b`, `imm_u`, `imm_j` | windows-x64 (`daomai run`) |
| RV32I pure-interpreter core | `Cpu(mem, entry)`, `.step()`, `.run(max_steps)`, `.get(index)`, `.halted`, `.exit_reason` | windows-x64 (`daomai run`) |

Covers the full RV32I base integer ISA: `LUI AUIPC JAL JALR BEQ BNE BLT BGE BLTU BGEU LB LH LW
LBU LHU SB SH SW ADDI SLTI SLTIU XORI ORI ANDI SLLI SRLI SRAI ADD SUB SLL SLT SLTU XOR SRL SRA
OR AND FENCE ECALL EBREAK`. `ECALL`/`EBREAK` currently just halt the core (`exit_reason` is
`"ecall"`/`"ebreak"`) — there is no syscall ABI yet.

## Why this is interpreter-only (Phase 1), and what unlocks later phases

This module is the first slice of what the project calls "DaoMaiVM": a VMM/CPU-emulator written
in Tigr. `GuestMemory` deliberately stays a `bytearray`-backed value (not a real `mmap`/
`VirtualAlloc` mapping) so it works identically under `daomai run` and in native builds; MMIO
dispatch (`map_mmio`) is built on top of it with plain function values, not a native memory
mapping.

As scoped on 2026-12-13 (`docs/development/design/daomaivm-prerequisites-scoping-2026-12-13.md`
in the Tigr repository), five compiler prerequisites blocked later phases: real `mmap`/
`VirtualAlloc` with page permissions, native-backend atomics, native-backend OS threads,
`@struct("C")` layout, and FFI hardening (Linux syscalls/variadic calls). All five landed in the
Tigr compiler as of 2026-12-15 (`mem.map`/`protect`/`unmap`, `mem.atomic_*`/`fence`,
`mem.thread_create`/`thread_join`, `@struct`, `mem.linux_syscall`; see `docs/ffi.md` in the Tigr
repository) — they are no longer the blocker. A JIT/dynamic-binary-translation engine, hardware
virtualization (KVM/WHP/HVF) and multi-core scheduling are still not built; that is now a
"someone needs to build it" gap, not a "the language can't do it yet" gap.

Ordinary `+`/`-`/`<<`/`>>` on fixed-width integers still trap on overflow with no way to disable
that per block/function, so every register operation in `_cpu.tg` deliberately uses
`.wrapping_add`/`.wrapping_sub`/`.wrapping_shl`/`.wrapping_shr` instead of the bare operators;
that is a deliberate language design choice, not a gap expected to close.

## Source ownership

Field layouts and immediate encodings follow the public RISC-V unprivileged ISA specification (an
open standard). No code was copied from any other emulator.

## Dependencies

- No import edges found.
