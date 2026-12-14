# Guest memory

`GuestMemory` is a flat, bounds-checked block of guest RAM, backed by a plain `bytearray`
(`list[u8]`). It is deliberately not backed by `mem`/`@extern` FFI or a real OS mapping, so it
behaves identically under `daomai run` (the interpreter) and in native builds — see
[Limitations and roadmap](limitations.md) for why a real memory mapping isn't available yet.

## API

```text
mem = GuestMemory(size)            # size: int, bytes of zero-initialized RAM at guest address 0
mem.load(data, base)               # data: list[u8] (e.g. a bytearray), base: u32
mem.size                           # int
mem.bytes                          # list[u8], the backing buffer

mem.read_u8(addr)        -> u32    # byte, zero-extended
mem.read_u16(addr)       -> u32    # little-endian halfword, zero-extended
mem.read_u32(addr)       -> u32    # little-endian word
mem.read_i8_sext(addr)   -> u32    # byte, sign-extended to 32 bits
mem.read_i16_sext(addr)  -> u32    # halfword, sign-extended to 32 bits

mem.write_u8(addr, value)          # stores the low 8 bits of value
mem.write_u16(addr, value)         # stores the low 16 bits, little-endian
mem.write_u32(addr, value)         # little-endian
```

Addresses and values are `u32`. An access or `load` that runs past the end of the allocated RAM is
not a Tigr exception you can catch: it traps and ends the process (see
[Limitations and roadmap](limitations.md#traps-are-not-catchable)). The bounds checking is the one
`bytearray` already gives every Tigr program.

A `read_*`/`write_*` call first checks whether `addr` falls inside a region mapped with
`map_mmio` (see [MMIO](mmio.md)); only then does it fall through to this bounds-checked RAM.

## Example: round-tripping a word

```tigr
from daomaidbt import GuestMemory

mem = GuestMemory(4096)
mem.write_u32(u32(0x100), u32(0xdeadbeef))
print(int(mem.read_u32(u32(0x100))))          # 3735928559
print(int(mem.read_u8(u32(0x100))))           # 239
print(int(mem.read_i8_sext(u32(0x100))))      # 4294967279 (0xFFFFFFEF)
```
