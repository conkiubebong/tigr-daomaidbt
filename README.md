# tigr-daomaidbt

Software CPU interpreter / dynamic binary translation building blocks for Tigr: starts with a pure RV32I interpreter (decode, register file, flat guest-memory model), no JIT yet.

## Install

```sh
daomai install tigr-daomaidbt
```

## Import

```python
import daomaidbt
```

## Status

Phase 1: a pure-interpreter RV32I core (`daomaidbt.Cpu` over `daomaidbt.GuestMemory`), covering
the full RV32I base integer ISA. No JIT, no hardware virtualization, no multi-core scheduling yet
— those need language/compiler features Tigr does not have today; see MODULE_MAP.md.

```python
from daomaidbt import GuestMemory, Cpu

mem = GuestMemory(1 << 20)
mem.load(program_bytes, u32(0))
cpu = Cpu(mem, u32(0))
cpu.run(100000)
print(cpu.get(u32(10)), cpu.halted, cpu.exit_reason)
```

## Docs

- [Quick start](daomaidbt/docs/quick-start.md)
- [Guest memory](daomaidbt/docs/guest-memory.md)
- [Instruction decoding](daomaidbt/docs/decoding.md)
- [CPU interpreter](daomaidbt/docs/cpu.md)
- [Limitations and roadmap](daomaidbt/docs/limitations.md)
- [Module map](daomaidbt/MODULE_MAP.md)
