# Quick start

## Install

```sh
daomai install tigr-daomaidbt
```

## Import

```python
import daomaidbt
```

or import the pieces you need directly:

```python
from daomaidbt import GuestMemory, Cpu
```

## Run a tiny program

This loads two RV32I instructions (`ADDI x1, x0, 5` then `EBREAK`) into guest RAM at address 0 and
runs the core until it halts:

```python
from daomaidbt import GuestMemory, Cpu

program: bytearray = bytearray([
    0x93, 0x00, 0x50, 0x00,  # addi x1, x0, 5
    0x73, 0x00, 0x10, 0x00,  # ebreak
])

mem = GuestMemory(1 << 20)       # 1 MiB of guest RAM
mem.load(program, u32(0))
cpu = Cpu(mem, u32(0))           # entry point: address 0
cpu.run(100000)                  # step budget

print(cpu.get(u32(1)))           # 5
print(cpu.halted)                # True
print(cpu.exit_reason)           # "ebreak"
```

Next: [Guest memory](guest-memory.md), [Instruction decoding](decoding.md), [CPU interpreter](cpu.md).
