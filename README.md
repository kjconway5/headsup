# headsup

Real-time heads-up display generator on an iCEBreaker (iCE40UP5K) FPGA.

## Setup

1. Install Docker Desktop, VS Code, and the VS Code **Dev Containers** extension.
2. Open this folder in VS Code and choose **Reopen in Container** (the first build takes a few minutes).
3. Check that everything works:

   ```
   make test        # runs the example counter tests
   make bitstream   # builds build/top.bin
   ```

4. Flash from a **Mac terminal**, not inside Docker (Docker on macOS can't see USB):

   ```
   brew install openfpgaloader   # once
   make prog
   ```

## Layout

| Path | What goes there |
| --- | --- |
| `rtl/` | SystemVerilog sources. `top.sv` is the FPGA top level |
| `tests/` | cocotb unit tests, one `test_<module>.py` per module |
| `tests/runner.py` | Shared helper that compiles and runs a test |
| `constraints/icebreaker.pcf` | Pin assignments |
| `build/` | All generated output, including waveforms (git-ignored) |

## Make targets

| Command | What it does |
| --- | --- |
| `make test` | Run every unit test on Icarus Verilog |
| `make test SIM=verilator` | Same tests on Verilator |
| `make test K=counter` | Only tests whose name matches `counter` |
| `make lint` | Verilator lint on all RTL |
| `make bitstream` | Synthesis, place and route, then `build/top.bin` |
| `make timing` | Timing report in `build/top.rpt` |
| `make schematic MOD=counter` | Netlist diagram in `build/counter.pdf` |
| `make prog` | Flash the board (on the host) |
| `make clean` | Delete `build/` |

## Adding a module and its tests

1. Write `rtl/my_module.sv`.
2. Copy `tests/test_counter.py` to `tests/test_my_module.py`. Write `@cocotb.test()` functions, then point the pytest function at it:

   ```python
   def test_my_module():
       run_test(toplevel="my_module", sources=["my_module.sv"])
   ```

   List every file the module needs in `sources` (paths relative to `rtl/`).
3. `make test K=my_module`

Waveforms are saved as FST files under `build/sim/<module>/...`. Open them with the Surfer or VaporView extension.
