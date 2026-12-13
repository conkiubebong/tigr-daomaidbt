# Guest memory

`GuestMemory` is a flat, bounds-checked block of guest RAM, backed by a plain `bytearray`
(`list[u8]`). It is deliberately not backed by `mem`/`@extern` FFI or a real OS mapping, so it
behaves identically under `daomai run` (the interpreter) and in native builds — see
[Limitations and roadmap](limitations.md) for why a real memory mapping isn't available yet.

## API

```python
mem = GuestMemory(size)            # size bytes, zero-initialized
mem.load(data, base)               # copy `data` (a bytearray) into guest RAM at offset `base`

mem.read_u8(addr)   -> u8
mem.read_u16(addr)  -> u16
mem.read_u32(addr)  -> u32
mem.read_i8_sext(addr)  -> i32     # byte, sign-extended to 32 bits
mem.read_i16_sext(addr) -> i32     # halfword, sign-extended to 32 bits

mem.write_u8(addr, value)
mem.write_u16(addr, value)
mem.write_u32(addr, value)
```

All addresses and sizes are `u32`. An access past the end of the allocated RAM is not a Tigr
exception you can catch — it traps and ends the process (see
[Limitations and roadmap](limitations.md#traps-are-not-catchable)). This matches real hardware
behavior for an out-of-range guest access closely enough for an interpreter core, and is the same
bounds-checking `bytearray` already gives every Tigr program.

## Example: round-tripping a word

```python
mem = GuestMemory(4096)
mem.write_u32(u32(0x100), u32(0xdeadbeef))
print(mem.read_u32(u32(0x100)))      # 3735928559
```
