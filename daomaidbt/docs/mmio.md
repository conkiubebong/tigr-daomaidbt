# MMIO: intercepting memory accesses

`GuestMemory.map_mmio` lets host code intercept a range of guest addresses instead of backing
them with RAM. `Cpu` reaches every load, store and instruction fetch through `GuestMemory`'s
`read_*`/`write_*` methods (never the raw `bytes` buffer directly), so a mapped region intercepts
guest `LB`/`LH`/`LW`/`SB`/`SH`/`SW` exactly as a real memory-mapped device would.

## API

```text
mem.map_mmio(base, size, read, write)

read:  (addr: u32, width: int) -> u32     # width is 1, 2 or 4 (bytes)
write: (addr: u32, width: int, value: u32) -> None
```

`read`/`write` are ordinary function values: a top-level function, a lambda, or a bound method
(`device.on_read` closes over `device`). See [Limitations](limitations.md#closures-can-leak) for
the one thing to know about using a bound method here.

An access is intercepted whenever `base <= addr < base + size`, checked against `addr` only (the
first byte of the access). `load()` (bulk image loading) is never intercepted: it always writes
RAM directly, so loading a program image doesn't accidentally dispatch into a device.

## Example: a one-register counter device

```tigr
from daomaidbt import GuestMemory, Cpu

class CounterDevice:
    reads: u32

    def __init__(self) -> None:
        self.reads = u32(0)

    def on_read(self, addr: u32, width: int) -> u32:
        self.reads = self.reads.wrapping_add(u32(1))
        return self.reads

    def on_write(self, addr: u32, width: int, value: u32) -> None:
        print("wrote", int(value), "to", int(addr))

mem = GuestMemory(4096)
device = CounterDevice()
mem.map_mmio(u32(0x1000), u32(0x10), device.on_read, device.on_write)

print(int(mem.read_u32(u32(0x1000))))    # 1
print(int(mem.read_u32(u32(0x1000))))    # 2
mem.write_u32(u32(0x1000), u32(42))      # prints: wrote 42 to 4096
```

A guest program that does `lw`/`sw` through a register pointed at `0x1000` reaches the same
`on_read`/`on_write` calls — see
[`tests/test_mmio.tg`](../../tests/test_mmio.tg) for the full RV32I sequence (`lui`, `addi`, `sw`,
`lw`) proving that end to end.

## Caveats

- **No split or misaligned handling.** A width-2 or width-4 access is treated as entirely inside
  a region if its first byte (`addr`) is; the region is responsible for returning/consuming the
  right number of bytes for `width` itself. An access that starts in RAM and runs into a mapped
  region (or the other way around) is not detected or rejected.
- **Regions are not checked for overlap** with each other or for wrapping past `u32` max size.
  Map non-overlapping, reasonably sized regions.
- **No unmap.** Once mapped, a region stays mapped for the life of the `GuestMemory`.
- **Instruction fetch can be intercepted too.** `Cpu.step()` fetches through `read_u32`, so a
  mapped region that overlaps where code runs will have its `read` called for every fetch. This
  is usually not what you want; map devices at addresses outside your code/data ranges.
