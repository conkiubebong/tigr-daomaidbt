# CPU interpreter

`Cpu` is a pure-interpreter core for the RV32I base integer ISA: it decodes and executes one
instruction at a time from a `GuestMemory`, with no JIT.

## API

```python
cpu = Cpu(mem, entry)      # mem: GuestMemory, entry: u32 starting pc
cpu.step()                 # execute exactly one instruction
cpu.run(max_steps)         # step() until halted or max_steps reached
cpu.get(index)             # read integer register x0..x31 (u32 index)
cpu.halted                 # bool
cpu.exit_reason            # str: "", "ecall", "ebreak", or an illegal-instruction message
```

`x0` always reads back as `0`, matching the ISA (writes to it are discarded).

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
respectively) — there is no syscall ABI yet, so a guest program cannot make real system calls.
An instruction word that decodes to none of the above (for example, all-zero memory) also halts,
with a message describing the unrecognized opcode/funct3/funct7 combination in `exit_reason`.

## Arithmetic semantics

Register arithmetic uses `.wrapping_add` / `.wrapping_sub` / `.wrapping_shl` / `.wrapping_shr`
throughout, matching RV32I's wraparound-on-overflow behavior (e.g. `ADD` wraps silently instead of
trapping) — see [Limitations and roadmap](limitations.md) for why that distinction matters in
Tigr specifically.

## Example: a countdown loop

```python
from daomaidbt import GuestMemory, Cpu

# addi x1, x0, 3      ; x1 = 3
# bne  x1, x0, -4+... ; placeholder — see tests/test_rv32i.tg for a full worked example
```

For a complete, runnable example (arithmetic, branches, loads/stores, JAL/JALR), see
[`tests/test_rv32i.tg`](../../tests/test_rv32i.tg) in the repository.
