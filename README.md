![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg)

# SPI Precision-Scalable INT8/INT4 3x3 Systolic Array

A [Tiny Tapeout](https://tinytapeout.com) project (sky130, 50 MHz). Derived from a 4x4 version by setting N = 3;
the RTL is parameterized by the array size `N` (top module sets `N = 3`).

A 3x3 output-stationary systolic array that computes one 3x3 matrix product per job, `C = A x B`, in INT8 or
INT4 precision. Each processing element is built from four 5x5 signed multipliers shared between the two modes.
The host loads a job and reads the 17-bit results back over SPI (Mode 0).

Hardened for 4x2 tiles: 92,860 µm² of standard cells (62% utilization), no setup or hold violations in the
nine signoff corners (worst setup slack +0.19 ns on the quasi-static `mode` path, +1.82 ns on data paths).

- **Usage, SPI protocol and pinout:** [docs/info.md](docs/info.md)
- **Design notes** (in Traditional Chinese: differences from the 4x4 version, odd N, the end-of-frame margin fix): [PLAN.md](PLAN.md)

## Repository layout

| Path | Contents |
|---|---|
| `src/` | Verilog RTL; top module `tt_um_sa3x3_int8int4` |
| `test/` | cocotb tests (`test.py`, run with `make` in `test/`) |
| `docs/info.md` | Datasheet text |
| `info.yaml` | Tiny Tapeout project configuration |

## Running the tests

Requires Icarus Verilog and cocotb 2.x (see `test/requirements.txt`).

```sh
cd test
make                  # RTL simulation
make GATES=yes        # gate-level simulation (needs gate_level_netlist.v and PDK_ROOT)
```

## License

Apache-2.0, see [LICENSE](LICENSE).
