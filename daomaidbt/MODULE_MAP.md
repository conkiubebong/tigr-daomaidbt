# Module map

## Capabilities

Distribution `tigr-daomaidbt` exposes `import daomaidbt`.

| Capability | Public API | Verified targets |
| --- | --- | --- |
| Flat, bounds-checked guest RAM | `GuestMemory(size)`, `.load(data, base)`, `.read_u8/u16/u32`, `.write_u8/u16/u32`, `.read_i8_sext/i16_sext` | windows-x64 (`daomai run`) |
| RV32I field decode (pure functions) | `opcode`, `rd`, `rs1`, `rs2`, `funct3`, `funct7`, `imm_i`, `imm_s`, `imm_b`, `imm_u`, `imm_j` | windows-x64 (`daomai run`) |
| RV32I pure-interpreter core | `Cpu(mem, entry)`, `.step()`, `.run(max_steps)`, `.get(index)`, `.halted`, `.exit_reason` | windows-x64 (`daomai run`) |

Covers the full RV32I base integer ISA: `LUI AUIPC JAL JALR BEQ BNE BLT BGE BLTU BGEU LB LH LW
LBU LHU SB SH SW ADDI SLTI SLTIU XORI ORI ANDI SLLI SRLI SRAI ADD SUB SLL SLT SLTU XOR SRL SRA
OR AND FENCE ECALL EBREAK`. `ECALL`/`EBREAK` currently just halt the core (`exit_reason` is
`"ecall"`/`"ebreak"`) — there is no syscall ABI yet.

## Why this is interpreter-only (Phase 1), and what unlocks later phases

This module is the first slice of what the project calls "DaoMaiVM": a VMM/CPU-emulator written
in Tigr. A pure-interpreter core is **all that is buildable today**, because (checked against the
language on 2026-12-13):

- There is no real `mmap`/`VirtualAlloc` with page permissions in Tigr yet — `GuestMemory` uses
  `bytearray`, a heap-backed `list[u8]`, specifically because it works identically under
  `daomai run` and in native builds, unlike `@extern` FFI / the `mem` module (native-only, and
  "only Windows x64 is exercised" per `docs/ffi.md`). A real address space with executable pages
  is a prerequisite for any JIT engine or for mapping memory shared with a hypervisor (KVM/WHP).
- Atomics and native OS threads exist only in Tigr's Rust-hosted interpreter runtime, not in the
  self-hosted native x64/ARM64 backend that would actually ship. No multi-VM scheduler or
  JIT-compiled hot path can use them until that lands in the compiler.
- There is no `@struct` layout/alignment feature (only a design sketch) and FFI variadic calls are
  unsupported — calling `ioctl`/KVM/WHP/Hypervisor-framework APis is not realistically possible
  from Tigr yet.
- Ordinary `+`/`-`/`<<`/`>>` on fixed-width integers trap on overflow with no way to disable that
  per block/function, so every register operation in `_cpu.tg` deliberately uses
  `.wrapping_add`/`.wrapping_sub`/`.wrapping_shl`/`.wrapping_shr` instead of the bare operators.

Later phases (a JIT/dynamic-binary-translation engine, hardware virtualization via KVM/WHP/HVF,
multi-core scheduling) are blocked on those language/compiler features landing first; that work
belongs in the Tigr compiler itself (`compiler/`), not in this module. See the project memory note
"DaoMaiVM language gaps" for the full investigation.

## Source ownership

Field layouts and immediate encodings follow the public RISC-V unprivileged ISA specification (an
open standard). No code was copied from any other emulator.

## Dependencies

- No import edges found.
