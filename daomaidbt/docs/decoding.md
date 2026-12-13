# Instruction decoding

Pure functions that pull fields out of a raw 32-bit RV32I instruction word. They do no I/O and
hold no state — useful on their own for tooling (disassemblers, static analysis) even without the
`Cpu` interpreter.

## Field extractors

```python
opcode(instr)   -> u32   # bits [6:0]
rd(instr)       -> u32   # destination register, bits [11:7]
rs1(instr)      -> u32   # source register 1, bits [19:15]
rs2(instr)      -> u32   # source register 2, bits [24:20]
funct3(instr)   -> u32   # bits [14:12]
funct7(instr)   -> u32   # bits [31:25]
```

## Immediate decoders

Each one sign-extends the immediate to 32 bits, per its instruction-format encoding (I/S/B/U/J):

```python
imm_i(instr) -> i32   # I-type (loads, ADDI, JALR, ...)
imm_s(instr) -> i32   # S-type (stores)
imm_b(instr) -> i32   # B-type (branches)
imm_u(instr) -> i32   # U-type (LUI, AUIPC)
imm_j(instr) -> i32   # J-type (JAL)
```

## Field layout and immediate encodings

Follow the public RISC-V unprivileged ISA specification (an open standard) — not copied from any
other emulator; see [MODULE_MAP.md](../MODULE_MAP.md#source-ownership).

Next: [CPU interpreter](cpu.md), which calls these on every `step()`.
