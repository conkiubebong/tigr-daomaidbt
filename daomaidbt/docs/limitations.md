# Limitations and roadmap

This module is phase 1 of a larger effort ("DaoMaiVM": a VMM/CPU-emulator project built around
Tigr). `GuestMemory` still uses `bytearray`, a heap-backed `list[u8]`, rather than a real
`mmap`/`VirtualAlloc` mapping — deliberately, so it behaves identically under `daomai run` and in
native builds. As of 2026-12-15 the five compiler prerequisites this project needed (real
`mmap`/`VirtualAlloc` with page permissions, native-backend atomics, native-backend OS threads,
`@struct("C")` layout, and FFI hardening beyond Windows x64) have all landed in the Tigr compiler
(`mem.map`/`protect`/`unmap`, `mem.atomic_*`/`fence`, `mem.thread_create`/`thread_join`,
`@struct`, `mem.linux_syscall`; see `docs/ffi.md` in the Tigr repository) — see
[What's tracked where](#whats-tracked-where). None of that is used by this module yet: it is
still a pure interpreter, single-threaded, with MMIO dispatch (`map_mmio`) built on plain Tigr
function values rather than real hypervisor-shared memory.

## Traps are not catchable

Ordinary `+`/`-`/`<<`/`>>` on fixed-width integers trap on overflow with no per-block/function way
to disable that, and the trap ends the process; it isn't a catchable Tigr exception outside a
`--lib` build. Every register operation in this module's `Cpu` deliberately uses `.wrapping_add` /
`.wrapping_sub` / `.wrapping_shl` / `.wrapping_shr` instead of the bare operators, and an
out-of-range `GuestMemory` access is expected to end the process, not raise something you can
`except`.

## Closures can leak

`map_mmio`'s `read`/`write` callbacks are ordinary Tigr function values (`Callable[...]`), so a
bound method (`device.on_read`) works and is the natural way to give a device persistent state.
Tigr's closures are not yet ownership-tracked (`docs/development/design/closure-value-ownership-
mem01-2026-12-14.md` in the Tigr repository): a closure that captures a counted value (an object,
a list, a string) retains it but is never itself released, so each `map_mmio` call with a bound
method leaks the capture for the life of the process. This is a known, already-tracked compiler
gap (filed as a separate milestone, not specific to this module), not a bug in `map_mmio`: it
leaks safely (no corruption) rather than risking a double-free. Expect it to matter only for a
long-running process that maps many short-lived devices; a VMM that maps its devices once at
startup and keeps them for the process lifetime is unaffected in practice.

## What's tracked where

The compiler-side prerequisites (real mmap, native atomics, native threads, `@struct` layout, FFI
hardening) were tracked as Tigr compiler work, not as changes to this module, and have landed —
see the Tigr repository's `docs/development/design/daomaivm-prerequisites-scoping-2026-12-13.md`.
Later phases of DaoMaiVM (dynamic binary translation / JIT, hardware virtualization, multi-core
scheduling) are no longer blocked at the language level, but none of them are built: this module
will grow new exports as they are, rather than move to a different repository.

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
