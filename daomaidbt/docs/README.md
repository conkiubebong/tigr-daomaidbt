# tigr_daomaidbt docs

Software CPU interpreter / dynamic-binary-translation building blocks for Tigr. This page is the
index; each topic below has its own page.

- [Quick start](quick-start.md) — install, import, run a tiny program
- [Guest memory](guest-memory.md) — `GuestMemory`: flat, bounds-checked guest RAM
- [MMIO](mmio.md) — intercepting memory accesses with `map_mmio`, for device dispatch
- [Instruction decoding](decoding.md) — pure RV32I field-decode functions
- [CPU interpreter](cpu.md) — `Cpu`: the RV32I interpreter loop, registers, exit reasons
- [Limitations and roadmap](limitations.md) — why this is interpreter-only today, what phase 2+ needs

See [MODULE_MAP.md](../MODULE_MAP.md) for the capability table and verified targets.
