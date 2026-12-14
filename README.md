# tigr_daomaidbt

Software CPU interpreter / dynamic binary translation building blocks for Tigr: starts with a pure RV32I interpreter (decode, register file, flat guest-memory model), no JIT yet.

## Install

```sh
daomai install tigr_daomaidbt
```

## Quick start

```tigr
from daomaidbt import GuestMemory, Cpu

mem = GuestMemory(4096)
mem.write_u32(u32(0), u32(0x00500093))    # addi x1, x0, 5
mem.write_u32(u32(4), u32(0x00100073))    # ebreak
cpu = Cpu(mem, u32(0))
cpu.run(100)
print(int(cpu.get(u32(1))), cpu.exit_reason)    # 5 ebreak
```

## Status

Phase 1: a pure-interpreter RV32I core (`daomaidbt.Cpu` over `daomaidbt.GuestMemory`), covering
the full RV32I base integer ISA, plus MMIO device dispatch (`GuestMemory.map_mmio`). No JIT, no
hardware virtualization, no multi-core scheduling yet. Those need language/compiler features
Tigr does not have today; see [Limitations and roadmap](daomaidbt/docs/limitations.md). Verified
on Windows x64.

## Imports

| Import | Gives | Page |
|---|---|---|
| `daomaidbt` | `GuestMemory`, flat guest RAM | [Guest memory](daomaidbt/docs/guest-memory.md) |
| `daomaidbt` | `GuestMemory.map_mmio`, device dispatch | [MMIO](daomaidbt/docs/mmio.md) |
| `daomaidbt` | `Cpu`, the RV32I interpreter | [CPU interpreter](daomaidbt/docs/cpu.md) |
| `daomaidbt` | `opcode`, `rd`, `imm_i` and the other field decoders | [Instruction decoding](daomaidbt/docs/decoding.md) |

Full index: [daomaidbt/docs/README.md](daomaidbt/docs/README.md). Module map:
[daomaidbt/MODULE_MAP.md](daomaidbt/MODULE_MAP.md). Licence: MIT or Apache-2.0.
