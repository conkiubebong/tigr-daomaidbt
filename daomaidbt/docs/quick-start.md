# Quick start

## Install

```sh
daomai install tigr-daomaidbt
```

## Import

```text
from daomaidbt import GuestMemory, Cpu
```

## Run a tiny program

This loads two RV32I instructions (`ADDI x1, x0, 5` then `EBREAK`) into guest RAM at address 0 and
runs the core until it halts:

```tigr
from daomaidbt import GuestMemory, Cpu

program: bytearray = bytearray(8)
program.write_u32_le(0, 0x00500093)    # addi x1, x0, 5
program.write_u32_le(4, 0x00100073)    # ebreak

mem = GuestMemory(1 << 20)       # 1 MiB of guest RAM
mem.load(program, u32(0))
cpu = Cpu(mem, u32(0))           # entry point: address 0
cpu.run(100000)                  # step budget

print(int(cpu.get(u32(1))))      # 5
print(cpu.halted)                # True
print(cpu.exit_reason)           # ebreak
```

Registers, addresses and instruction words are `u32`. `print()` does not take a `u32`, so convert
with `int()` first.

Next: [Guest memory](guest-memory.md), [Instruction decoding](decoding.md), [CPU interpreter](cpu.md).
