# Limitations and roadmap

This module is phase 1 of a larger effort ("DaoMaiVM": a VMM/CPU-emulator project built around
Tigr). A pure-interpreter core is what's buildable today, checked directly against the language
and compiler as of 2026-12-13:

- **No real `mmap`/`VirtualAlloc` with page permissions.** `GuestMemory` uses `bytearray`, a
  heap-backed `list[u8]`, specifically because it behaves identically under `daomai run` and in
  native builds — unlike `@extern` FFI / the `mem` module, which is native-only and documented as
  exercising only Windows x64. A real address space with executable pages is a prerequisite for
  any JIT engine, or for memory shared with a hardware hypervisor (KVM/WHP/HVF).
- **No native-backend atomics or OS threads.** They exist in Tigr's interpreter runtime, not in
  the self-hosted native x64/ARM64 backend that would actually ship a VMM. No multi-core scheduler
  or JIT-compiled hot path can use them until that lands in the compiler.
- **No `@struct` layout/alignment feature**, and FFI variadic calls are unsupported — calling
  `ioctl`/KVM/WHP/Hypervisor-framework APIs isn't realistically possible from Tigr yet.

## Traps are not catchable

Ordinary `+`/`-`/`<<`/`>>` on fixed-width integers trap on overflow with no per-block/function way
to disable that, and the trap ends the process; it isn't a catchable Tigr exception outside a
`--lib` build. Every register operation in this module's `Cpu` deliberately uses `.wrapping_add` /
`.wrapping_sub` / `.wrapping_shl` / `.wrapping_shr` instead of the bare operators, and an
out-of-range `GuestMemory` access is expected to end the process, not raise something you can
`except`.

## What's tracked where

The compiler-side prerequisites above (real mmap, native atomics, native threads, `@struct`
layout, FFI hardening) are tracked as Tigr compiler work, not as changes to this module — see the
Tigr repository's `docs/development/design/daomaivm-prerequisites-scoping-2026-12-13.md`. As those
land, later phases of DaoMaiVM (dynamic binary translation / JIT, hardware virtualization,
multi-core scheduling) become possible; this module will grow new exports rather than move to a
different repository.

## Not yet implemented in this module specifically

- No syscall ABI: `ECALL` just halts the core (`exit_reason = "ecall"`) instead of dispatching a
  guest system call.
- No RV32M (multiply/divide), RV64, or compressed (RVC) instruction support — RV32I base integer
  only.
- Encoding checks are incomplete. Register-register instructions look only at bit 5 of `funct7`,
  so an RV32M word is not rejected: it runs as a base-ISA operation (`MUL x3, x1, x2` executes as
  `ADD`). `JALR` does not check `funct3`, and any `SYSTEM` word other than `EBREAK` (CSR
  instructions included) halts as `"ecall"`. Feed the core RV32I code only.
- No disassembler/pretty-printer built on top of the decode functions (the functions themselves
  are usable for that, but nothing in this module formats their output as text).
