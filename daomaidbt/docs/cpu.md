# CPU interpreter

`Cpu` is a pure-interpreter core for the RV32I base integer ISA: it decodes and executes one
instruction at a time from a `GuestMemory`, with no JIT.

## API

```text
cpu = Cpu(mem, entry)      # mem: GuestMemory, entry: u32 starting pc
cpu.step()                 # execute one instruction; does nothing once halted
cpu.run(max_steps) -> int  # step() until halted or max_steps reached; returns steps taken
cpu.get(index) -> u32      # read integer register x0..x31 (u32 index)
cpu.pc                     # u32
cpu.regs                   # list[u32], 32 entries
cpu.mem                    # the GuestMemory
cpu.halted                 # bool
cpu.exit_reason            # str: "", "ecall", "ebreak" or "illegal_instruction"
```

`x0` always reads back as `0`, matching the ISA (writes to it are discarded). When the core halts,
`pc` stays on the instruction that halted it.

## Covered instructions

The full RV32I base integer ISA:

```
LUI AUIPC JAL JALR BEQ BNE BLT BGE BLTU BGEU
LB LH LW LBU LHU SB SH SW
ADDI SLTI SLTIU XORI ORI ANDI SLLI SRLI SRAI
ADD SUB SLL SLT SLTU XOR SRL SRA OR AND
FENCE ECALL EBREAK
```

`ECALL` and `EBREAK` halt the core immediately (`exit_reason` becomes `"ecall"` / `"ebreak"`
respectively). There is no syscall ABI yet, so a guest program cannot make real system calls.
An unrecognized opcode (for example, all-zero memory), or an unrecognized `funct3` in a load,
store or branch, halts with `exit_reason = "illegal_instruction"`. Not every invalid encoding is
rejected; see [Limitations](limitations.md#not-yet-implemented-in-this-module-specifically).

Fetching, loading or storing outside guest RAM traps and ends the process.

## Arithmetic semantics

Register arithmetic uses `.wrapping_add` / `.wrapping_sub` / `.wrapping_shl` / `.wrapping_shr`
throughout, matching RV32I's wraparound-on-overflow behavior (e.g. `ADD` wraps silently instead of
trapping). See [Limitations and roadmap](limitations.md) for why that distinction matters in
Tigr specifically.

## Example: a countdown loop

```tigr
from daomaidbt import GuestMemory, Cpu

words: list[u32] = [
    u32(0x00300093),    # addi x1, x0, 3
    u32(0x00000113),    # addi x2, x0, 0
    u32(0x00110113),    # loop: addi x2, x2, 1
    u32(0xFFF08093),    # addi x1, x1, -1
    u32(0xFE009CE3),    # bne  x1, x0, loop
    u32(0x00100073),    # ebreak
]

mem = GuestMemory(4096)
i: int = 0
while i < len(words):
    mem.write_u32(u32(i * 4), words[i])
    i += 1

cpu = Cpu(mem, u32(0))
steps: int = cpu.run(100)
print(int(cpu.get(u32(1))), int(cpu.get(u32(2))))    # 0 3
print(steps, int(cpu.pc), cpu.exit_reason)           # 12 20 ebreak
```

For more (loads/stores, JAL/JALR), see
[`tests/test_rv32i.tg`](../../tests/test_rv32i.tg) in the repository.
