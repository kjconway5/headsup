"""Shared helper for running cocotb unit tests from pytest.

Each test file defines its cocotb tests (async functions decorated with
@cocotb.test()) plus one plain pytest function that calls run_test().
pytest builds the simulator, runs the cocotb tests, and reports pass/fail.

Waveforms land in build/sim/<toplevel>/<params>/<simulator>/ (FST format);
open them with the Surfer or VaporView VS Code extension.
"""

import os
from pathlib import Path

from cocotb_test.simulator import run

REPO_ROOT = Path(__file__).resolve().parents[1]
RTL_DIR = REPO_ROOT / "rtl"
TESTS_DIR = Path(__file__).resolve().parent
SIM_BUILD_DIR = REPO_ROOT / "build" / "sim"


def run_test(toplevel, sources, module=None, parameters=None, defines=None,
             testcase=None, simulator=None):
    """Compile `sources` and run the cocotb tests in `module` against `toplevel`.

    toplevel   -- name of the HDL module under test
    sources    -- HDL files, relative to rtl/ (e.g. ["counter.sv"])
    module     -- Python module holding the cocotb tests (default: test_<toplevel>)
    parameters -- dict of HDL parameter overrides, e.g. {"WIDTH": 8}
    defines    -- list of `define strings, e.g. ["SIMULATION=1"]
    testcase   -- run only this cocotb test (default: all of them)
    simulator  -- "icarus" or "verilator" (default: $SIM, else icarus)
    """
    simulator = simulator or os.environ.get("SIM", "icarus")
    parameters = parameters or {}
    module = module or f"test_{toplevel}"

    param_tag = "_".join(f"{k}={v}" for k, v in sorted(parameters.items())) or "default"
    sim_build = SIM_BUILD_DIR / toplevel / param_tag / simulator

    if simulator == "icarus":
        compile_args = ["-g2012"]
    elif simulator == "verilator":
        compile_args = ["-Wno-fatal", "--trace-fst", "--trace-structs"]
    else:
        compile_args = []

    run(
        simulator=simulator,
        verilog_sources=[str(RTL_DIR / s) for s in sources],
        toplevel=toplevel,
        module=module,
        python_search=[str(TESTS_DIR)],
        parameters=parameters,
        defines=defines or [],
        compile_args=compile_args,
        sim_build=str(sim_build),
        timescale="1ns/1ps",
        waves=True,
        testcase=testcase,
    )
